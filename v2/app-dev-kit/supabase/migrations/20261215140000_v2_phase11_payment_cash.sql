create unique index if not exists cash_payment_reference_unique
  on public.cash_ledger_entries(reference_id)
  where entry_type = 'payment' and reference_id is not null;

create or replace function public.record_customer_payment_with_cash(
  p_payment_id uuid,
  p_customer_id uuid,
  p_payment_date date,
  p_amount numeric,
  p_method text,
  p_cash_account_id uuid,
  p_notes text default null,
  p_manual_allocations jsonb default null
)
returns jsonb
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_result jsonb;
  v_payment public.payments%rowtype;
  v_cash_account_id uuid;
begin
  if lower(btrim(coalesce(p_method, ''))) = 'cash' then
    if p_cash_account_id is null then
      raise exception using errcode = '22023',
        message = 'A cash custodian is required for cash payments.';
    end if;

    perform 1
    from public.cash_accounts
    where id = p_cash_account_id and is_active = true
    for share;
    if not found then
      raise exception using errcode = '23503',
        message = 'The selected cash account is not active.';
    end if;
  elsif p_cash_account_id is not null then
    raise exception using errcode = '22023',
      message = 'Non-cash payments cannot change a cash account.';
  end if;

  v_result := public.record_customer_payment(
    p_payment_id,
    p_customer_id,
    p_payment_date,
    p_amount,
    p_method,
    p_notes,
    p_manual_allocations
  );

  if lower(btrim(p_method)) = 'cash' then
    select * into v_payment
    from public.payments
    where id = p_payment_id
    for update;

    select cash_account_id into v_cash_account_id
    from public.cash_ledger_entries
    where entry_type = 'payment'
      and reference_id = p_payment_id::text
    for update;

    if found and v_cash_account_id <> p_cash_account_id then
      raise exception using errcode = '23505',
        message = 'This payment is already assigned to another cash account.';
    end if;

    insert into public.cash_ledger_entries (
      cash_account_id, entry_type, amount, direction, occurred_at, reference_id, notes
    )
    values (
      p_cash_account_id,
      'payment',
      v_payment.amount,
      1,
      v_payment.payment_date::timestamptz,
      p_payment_id::text,
      v_payment.notes
    )
    on conflict (reference_id)
      where entry_type = 'payment' and reference_id is not null
      do nothing;
  end if;

  return v_result;
end;
$$;

revoke all on function public.record_customer_payment_with_cash(
  uuid, uuid, date, numeric, text, uuid, text, jsonb
) from public, anon;
grant execute on function public.record_customer_payment_with_cash(
  uuid, uuid, date, numeric, text, uuid, text, jsonb
) to authenticated;
