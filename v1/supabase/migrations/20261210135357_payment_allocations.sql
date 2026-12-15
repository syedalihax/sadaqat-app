create table public.payment_allocations (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null references public.payments (id),
  delivery_id uuid not null references public.deliveries (id),
  amount numeric(14, 2) not null check (amount > 0),
  created_by uuid not null references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now()
);

create index payment_allocations_payment_idx
  on public.payment_allocations (payment_id, created_at);
create index payment_allocations_delivery_idx
  on public.payment_allocations (delivery_id, created_at);

create table public.payment_allocation_reversals (
  id uuid primary key,
  allocation_id uuid not null unique
    references public.payment_allocations (id),
  replacement_allocation_id uuid not null unique
    references public.payment_allocations (id),
  reason text not null check (length(btrim(reason)) > 0),
  created_by uuid not null references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now()
);

alter table public.payment_allocations enable row level security;
alter table public.payment_allocation_reversals enable row level security;

create policy payment_allocations_select_authenticated
  on public.payment_allocations
  for select to authenticated
  using (true);

create policy payment_allocation_reversals_select_authenticated
  on public.payment_allocation_reversals
  for select to authenticated
  using (true);

revoke all on public.payment_allocations
  from public, anon, authenticated;
revoke all on public.payment_allocation_reversals
  from public, anon, authenticated;
grant select on public.payment_allocations, public.payment_allocation_reversals
  to authenticated;

create or replace function public._payment_allocation_result(p_payment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select jsonb_build_object(
    'payment_id', p.id,
    'amount', p.amount::text,
    'allocated_amount', coalesce(a.allocated_amount, 0)::text,
    'unallocated_amount', (p.amount - coalesce(a.allocated_amount, 0))::text,
    'allocations', coalesce(a.allocations, '[]'::jsonb)
  )
  from public.payments p
  left join lateral (
    select
      sum(pa.amount) filter (where r.id is null) as allocated_amount,
      jsonb_agg(
        jsonb_build_object(
          'id', pa.id,
          'delivery_id', pa.delivery_id,
          'amount', pa.amount::text,
          'is_reversed', r.id is not null,
          'reversal_reason', r.reason,
          'replacement_allocation_id', r.replacement_allocation_id,
          'created_at', pa.created_at
        )
        order by d.delivery_date, d.created_at, d.id, pa.created_at, pa.id
      ) as allocations
    from public.payment_allocations pa
    join public.deliveries d on d.id = pa.delivery_id
    left join public.payment_allocation_reversals r
      on r.allocation_id = pa.id
    where pa.payment_id = p.id
  ) a on true
  where p.id = p_payment_id;
$$;

revoke all on function public._payment_allocation_result(uuid)
  from public, anon, authenticated;

create or replace function public.record_customer_payment(
  p_payment_id uuid,
  p_customer_id uuid,
  p_payment_date date,
  p_amount numeric,
  p_method text,
  p_notes text default null,
  p_manual_allocations jsonb default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_existing public.payments%rowtype;
  v_delivery record;
  v_requested jsonb;
  v_delivery_id uuid;
  v_requested_amount numeric;
  v_already_allocated numeric;
  v_available numeric;
  v_remaining numeric;
begin
  if auth.uid() is null then
    raise exception using errcode = '42501', message = 'Authentication required.';
  end if;
  if p_payment_id is null or p_customer_id is null or p_payment_date is null
     or p_amount is null or p_amount <= 0
     or p_amount > 999999999999.99
     or p_amount <> round(p_amount, 2)
     or p_method is null or length(btrim(p_method)) = 0 then
    raise exception using errcode = '22023', message = 'Invalid payment details.';
  end if;
  if p_manual_allocations is not null
     and jsonb_typeof(p_manual_allocations) <> 'array' then
    raise exception using errcode = '22023', message = 'Manual allocations must be an array.';
  end if;

  select * into v_existing
  from public.payments
  where id = p_payment_id
  for update;
  if found then
    if v_existing.customer_id is distinct from p_customer_id
       or v_existing.payment_date is distinct from p_payment_date
       or v_existing.amount is distinct from p_amount
       or v_existing.method is distinct from btrim(p_method)
       or v_existing.notes is distinct from nullif(btrim(p_notes), '')
       or v_existing.created_by is distinct from auth.uid() then
      raise exception using errcode = '23505',
        message = 'Payment ID already exists with different details.';
    end if;
    return public._payment_allocation_result(p_payment_id);
  end if;

  perform 1
  from public.customers
  where id = p_customer_id
  for update;
  if not found then
    raise exception using errcode = '23503', message = 'Customer was not found.';
  end if;

  insert into public.payments (
    id, customer_id, payment_date, amount, method, notes, created_by
  )
  values (
    p_payment_id, p_customer_id, p_payment_date, p_amount, btrim(p_method),
    nullif(btrim(p_notes), ''), auth.uid()
  );
  v_remaining := p_amount;

  if p_manual_allocations is null then
    for v_delivery in
      select d.id, d.total
      from public.deliveries d
      where d.customer_id = p_customer_id
        and d.deleted_at is null
      order by d.delivery_date, d.created_at, d.id
      for update
    loop
      select coalesce(sum(pa.amount), 0)
      into v_already_allocated
      from public.payment_allocations pa
      join public.payments pm on pm.id = pa.payment_id
      left join public.payment_allocation_reversals r
        on r.allocation_id = pa.id
      where pa.delivery_id = v_delivery.id
        and pm.deleted_at is null
        and r.id is null;

      v_available := v_delivery.total - v_already_allocated;
      if v_available < 0 then
        raise exception using errcode = '23514',
          message = 'Existing allocations exceed a delivery total.';
      end if;
      if v_available > 0 and v_remaining > 0 then
        insert into public.payment_allocations (
          payment_id, delivery_id, amount, created_by
        )
        values (
          p_payment_id, v_delivery.id, least(v_available, v_remaining), auth.uid()
        );
        v_remaining := v_remaining - least(v_available, v_remaining);
      end if;
      exit when v_remaining = 0;
    end loop;
  else
    for v_requested in
      select value
      from jsonb_array_elements(p_manual_allocations)
    loop
      if jsonb_typeof(v_requested) <> 'object'
         or nullif(v_requested ->> 'delivery_id', '') is null
         or nullif(v_requested ->> 'amount', '') is null then
        raise exception using errcode = '22023',
          message = 'Each manual allocation needs a delivery and amount.';
      end if;
      v_delivery_id := (v_requested ->> 'delivery_id')::uuid;
      v_requested_amount := (v_requested ->> 'amount')::numeric;
      if v_requested_amount <= 0
         or v_requested_amount <> round(v_requested_amount, 2) then
        raise exception using errcode = '22023',
          message = 'Allocation amounts must be positive with at most two decimals.';
      end if;
      if v_requested_amount > v_remaining then
        raise exception using errcode = '23514',
          message = 'Allocations cannot exceed the payment amount.';
      end if;

      select d.total into v_delivery
      from public.deliveries d
      where d.id = v_delivery_id
        and d.customer_id = p_customer_id
        and d.deleted_at is null
      for update;
      if not found then
        raise exception using errcode = '23503',
          message = 'Selected delivery was not found for this customer.';
      end if;

      select coalesce(sum(pa.amount), 0)
      into v_already_allocated
      from public.payment_allocations pa
      join public.payments pm on pm.id = pa.payment_id
      left join public.payment_allocation_reversals r
        on r.allocation_id = pa.id
      where pa.delivery_id = v_delivery_id
        and pm.deleted_at is null
        and r.id is null;
      v_available := v_delivery.total - v_already_allocated;
      if v_requested_amount > v_available then
        raise exception using errcode = '23514',
          message = 'Allocation exceeds the delivery outstanding amount.';
      end if;

      insert into public.payment_allocations (
        payment_id, delivery_id, amount, created_by
      )
      values (
        p_payment_id, v_delivery_id, v_requested_amount, auth.uid()
      );
      v_remaining := v_remaining - v_requested_amount;
    end loop;
  end if;

  return public._payment_allocation_result(p_payment_id);
end;
$$;

revoke all on function public.record_customer_payment(
  uuid, uuid, date, numeric, text, text, jsonb
) from public, anon;
grant execute on function public.record_customer_payment(
  uuid, uuid, date, numeric, text, text, jsonb
) to authenticated;

create or replace function public.replace_payment_allocation(
  p_reversal_id uuid,
  p_allocation_id uuid,
  p_replacement_delivery_id uuid,
  p_reason text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_existing_reversal public.payment_allocation_reversals%rowtype;
  v_allocation public.payment_allocations%rowtype;
  v_payment public.payments%rowtype;
  v_replacement_delivery public.deliveries%rowtype;
  v_replacement_allocation_id uuid;
  v_existing_payment_id uuid;
  v_existing_replacement_delivery_id uuid;
  v_already_allocated numeric;
  v_available numeric;
begin
  if auth.uid() is null then
    raise exception using errcode = '42501', message = 'Authentication required.';
  end if;
  if p_reversal_id is null or p_allocation_id is null
     or p_replacement_delivery_id is null
     or p_reason is null or length(btrim(p_reason)) = 0 then
    raise exception using errcode = '22023',
      message = 'A replacement delivery and correction reason are required.';
  end if;

  select * into v_existing_reversal
  from public.payment_allocation_reversals
  where id = p_reversal_id;
  if found then
    if v_existing_reversal.allocation_id is distinct from p_allocation_id
       or v_existing_reversal.reason is distinct from btrim(p_reason) then
      raise exception using errcode = '23505',
        message = 'Correction ID already exists with different details.';
    end if;
    select pa.payment_id into v_existing_payment_id
    from public.payment_allocations pa
    where pa.id = v_existing_reversal.allocation_id;
    select pa.delivery_id into v_existing_replacement_delivery_id
    from public.payment_allocations pa
    where pa.id = v_existing_reversal.replacement_allocation_id;
    if v_existing_replacement_delivery_id is distinct from p_replacement_delivery_id then
      raise exception using errcode = '23505',
        message = 'Correction ID already exists with a different replacement.';
    end if;
    return public._payment_allocation_result(v_existing_payment_id);
  end if;

  select * into v_allocation
  from public.payment_allocations
  where id = p_allocation_id
  for update;
  if not found then
    raise exception using errcode = '23503', message = 'Allocation was not found.';
  end if;
  if exists (
    select 1
    from public.payment_allocation_reversals
    where allocation_id = p_allocation_id
  ) then
    raise exception using errcode = '23514', message = 'Allocation was already corrected.';
  end if;

  select * into v_payment
  from public.payments
  where id = v_allocation.payment_id
  for update;
  if not found or v_payment.deleted_at is not null then
    raise exception using errcode = '23514', message = 'Payment is not active.';
  end if;

  perform 1
  from public.customers
  where id = v_payment.customer_id
  for update;
  if not found then
    raise exception using errcode = '23503', message = 'Customer was not found.';
  end if;

  perform 1
  from public.deliveries
  where id = v_allocation.delivery_id
  for update;
  if not found then
    raise exception using errcode = '23503', message = 'Original delivery was not found.';
  end if;

  if p_replacement_delivery_id = v_allocation.delivery_id then
    raise exception using errcode = '22023',
      message = 'Choose a different delivery for the replacement.';
  end if;
  select * into v_replacement_delivery
  from public.deliveries
  where id = p_replacement_delivery_id
    and customer_id = v_payment.customer_id
    and deleted_at is null
  for update;
  if not found then
    raise exception using errcode = '23503',
      message = 'Replacement delivery was not found for this customer.';
  end if;

  select coalesce(sum(pa.amount), 0)
  into v_already_allocated
  from public.payment_allocations pa
  join public.payments pm on pm.id = pa.payment_id
  left join public.payment_allocation_reversals r
    on r.allocation_id = pa.id
  where pa.delivery_id = p_replacement_delivery_id
    and pm.deleted_at is null
    and r.id is null;
  v_available := v_replacement_delivery.total - v_already_allocated;
  if v_allocation.amount > v_available then
    raise exception using errcode = '23514',
      message = 'Replacement exceeds the delivery outstanding amount.';
  end if;

  insert into public.payment_allocations (
    payment_id, delivery_id, amount, created_by
  )
  values (
    v_payment.id, p_replacement_delivery_id, v_allocation.amount, auth.uid()
  )
  returning id into v_replacement_allocation_id;

  insert into public.payment_allocation_reversals (
    id, allocation_id, replacement_allocation_id, reason, created_by
  )
  values (
    p_reversal_id, p_allocation_id, v_replacement_allocation_id,
    btrim(p_reason), auth.uid()
  );

  return public._payment_allocation_result(v_payment.id);
end;
$$;

revoke all on function public.replace_payment_allocation(uuid, uuid, uuid, text)
  from public, anon;
grant execute on function public.replace_payment_allocation(uuid, uuid, uuid, text)
  to authenticated;

create or replace function public.customer_delivery_outstanding_balances(
  p_customer_id uuid
)
returns table (
  delivery_id uuid,
  total text,
  allocated_amount text,
  outstanding_amount text
)
language sql
stable
security invoker
set search_path = public, pg_temp
as $$
  select
    d.id,
    d.total::text,
    a.allocated_amount::text,
    (d.total - a.allocated_amount)::text
  from public.deliveries d
  cross join lateral (
    select coalesce(sum(pa.amount), 0) as allocated_amount
    from public.payment_allocations pa
    join public.payments pm on pm.id = pa.payment_id
    left join public.payment_allocation_reversals r
      on r.allocation_id = pa.id
    where pa.delivery_id = d.id
      and pm.deleted_at is null
      and r.id is null
  ) a
  where d.customer_id = p_customer_id
    and d.deleted_at is null
  order by d.delivery_date, d.created_at, d.id;
$$;

revoke all on function public.customer_delivery_outstanding_balances(uuid)
  from public, anon;
grant execute on function public.customer_delivery_outstanding_balances(uuid)
  to authenticated;

create or replace function public.prevent_allocated_payment_changes()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  v_delivery_id uuid;
  v_delivery_total numeric;
  v_allocated numeric;
  v_other_allocated numeric;
begin
  if (new.customer_id is distinct from old.customer_id
      or new.amount is distinct from old.amount)
     and exists (
       select 1 from public.payment_allocations pa
       where pa.payment_id = old.id
     ) then
    raise exception using errcode = '23514',
      message = 'A payment with allocation history cannot change customer or amount.';
  end if;

  if old.deleted_at is not null and new.deleted_at is null then
    for v_delivery_id in
      select distinct pa.delivery_id
      from public.payment_allocations pa
      left join public.payment_allocation_reversals r
        on r.allocation_id = pa.id
      where pa.payment_id = old.id
        and r.id is null
      order by pa.delivery_id
    loop
      select d.total into v_delivery_total
      from public.deliveries d
      where d.id = v_delivery_id
      for update;

      select
        coalesce(sum(pa.amount) filter (where pm.id = old.id), 0),
        coalesce(
          sum(pa.amount) filter (
            where pm.id <> old.id and pm.deleted_at is null
          ),
          0
        )
      into v_allocated, v_other_allocated
      from public.payment_allocations pa
      join public.payments pm on pm.id = pa.payment_id
      left join public.payment_allocation_reversals r
        on r.allocation_id = pa.id
      where pa.delivery_id = v_delivery_id
        and r.id is null;

      if v_allocated + v_other_allocated > v_delivery_total then
        raise exception using errcode = '23514',
          message = 'Restoring this payment would over-allocate a delivery.';
      end if;
    end loop;
  end if;
  return new;
end;
$$;

create trigger payments_allocation_guard
  before update of customer_id, amount, deleted_at on public.payments
  for each row execute function public.prevent_allocated_payment_changes();

create or replace function public.prevent_overallocating_delivery()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  v_new_total numeric;
  v_allocated numeric;
begin
  if new.customer_id is distinct from old.customer_id
     and exists (
       select 1 from public.payment_allocations pa
       where pa.delivery_id = old.id
     ) then
    raise exception using errcode = '23514',
      message = 'A delivery with allocation history cannot change customer.';
  end if;

  v_new_total := round(new.loads * new.quantity * new.rate, 2);
  select coalesce(sum(pa.amount), 0)
  into v_allocated
  from public.payment_allocations pa
  join public.payments pm on pm.id = pa.payment_id
  left join public.payment_allocation_reversals r
    on r.allocation_id = pa.id
  where pa.delivery_id = old.id
    and pm.deleted_at is null
    and r.id is null;
  if v_new_total < v_allocated then
    raise exception using errcode = '23514',
      message = 'Delivery total cannot be lower than its active allocations.';
  end if;
  return new;
end;
$$;

create trigger deliveries_allocation_guard
  before update of customer_id, loads, quantity, rate on public.deliveries
  for each row execute function public.prevent_overallocating_delivery();