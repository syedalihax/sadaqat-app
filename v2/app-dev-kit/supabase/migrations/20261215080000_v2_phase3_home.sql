create table public.cash_accounts (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  kind text not null check (kind in ('business','driver')),
  is_active boolean not null default true,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.cash_ledger_entries (
  id uuid primary key default gen_random_uuid(),
  cash_account_id uuid not null references public.cash_accounts(id),
  entry_type text not null check (entry_type in ('payment','expense','transfer_in','transfer_out','adjustment')),
  amount numeric(14,2) not null check (amount > 0),
  direction smallint not null check (direction in (-1, 1)),
  occurred_at timestamptz not null default now(),
  reference_id text,
  notes text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid
);

insert into public.cash_accounts (name, kind)
values ('Business/Owner','business'), ('Driver Syed Ahmed','driver');

alter table public.cash_accounts enable row level security;
alter table public.cash_ledger_entries enable row level security;

create policy cash_accounts_select_authenticated on public.cash_accounts
  for select to authenticated using (true);
create policy cash_accounts_insert_authenticated on public.cash_accounts
  for insert to authenticated with check (true);
create policy cash_accounts_update_authenticated on public.cash_accounts
  for update to authenticated using (true) with check (true);
create policy cash_accounts_delete_owner on public.cash_accounts
  for delete to authenticated using (public.is_owner());

create policy cash_ledger_entries_select_authenticated on public.cash_ledger_entries
  for select to authenticated using (true);
create policy cash_ledger_entries_insert_authenticated on public.cash_ledger_entries
  for insert to authenticated with check (true);
create policy cash_ledger_entries_update_authenticated on public.cash_ledger_entries
  for update to authenticated using (true) with check (true);
create policy cash_ledger_entries_delete_owner on public.cash_ledger_entries
  for delete to authenticated using (public.is_owner());

create or replace view public.cash_account_balances with (security_invoker=true) as
select ca.id, ca.name, ca.kind, ca.is_active,
       coalesce(sum(cle.amount * cle.direction), 0)::numeric(14,2) as balance
from public.cash_accounts ca
left join public.cash_ledger_entries cle
  on cle.cash_account_id = ca.id and cle.deleted_at is null
where ca.is_active = true
group by ca.id, ca.name, ca.kind, ca.is_active;

create or replace function public.home_dashboard_summary(p_today date default current_date)
returns jsonb language sql stable security invoker set search_path = public
as $$
  select jsonb_build_object(
    'today_deliveries_count', (
      select count(*)::int from public.deliveries d
      where d.delivery_date=p_today and d.deleted_at is null
    ),
    'today_deliveries_total', (
      select coalesce(sum(d.total),0)::numeric(14,2)
      from public.deliveries d
      where d.delivery_date=p_today and d.deleted_at is null
    ),
    'today_payments_count', (
      select count(*)::int from public.payments p
      where p.payment_date=p_today and p.deleted_at is null
    ),
    'today_payments_total', (
      select coalesce(sum(p.amount),0)::numeric(14,2)
      from public.payments p
      where p.payment_date=p_today and p.deleted_at is null
    ),
    'customer_outstanding_total', (
      select coalesce(sum(cb.balance),0)::numeric(14,2)
      from public.customer_balances cb
      where cb.is_active=true and cb.balance>0
    ),
    'cash_accounts', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id',cab.id,
        'name',cab.name,
        'kind',cab.kind,
        'balance',cab.balance
      ) order by cab.kind desc),'[]'::jsonb)
      from public.cash_account_balances cab
      where cab.is_active=true
    )
  );
$$;

grant execute on function public.home_dashboard_summary(date) to authenticated;
