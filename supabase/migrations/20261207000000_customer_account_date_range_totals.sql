create or replace function public.customer_account_totals_for_date_range(
  p_customer_id uuid,
  p_start_date date,
  p_end_date date
)
returns table (
  total_billed numeric,
  total_paid numeric,
  balance numeric
)
language plpgsql
stable
security invoker
set search_path = public, pg_temp
as $$
begin
  if p_start_date is null or p_end_date is null or p_start_date > p_end_date then
    raise exception 'A valid start and end date are required.';
  end if;

  return query
  with billed as (
    select sum(d.total) as total
    from public.deliveries d
    where d.customer_id = p_customer_id
      and d.deleted_at is null
      and d.delivery_date between p_start_date and p_end_date
  ), paid as (
    select sum(p.amount) as total
    from public.payments p
    where p.customer_id = p_customer_id
      and p.deleted_at is null
      and p.payment_date between p_start_date and p_end_date
  )
  select
    coalesce(billed.total, 0),
    coalesce(paid.total, 0),
    coalesce(billed.total, 0) - coalesce(paid.total, 0)
  from billed cross join paid;
end;
$$;

revoke all on function public.customer_account_totals_for_date_range(uuid, date, date)
  from public, anon;
grant execute on function public.customer_account_totals_for_date_range(uuid, date, date)
  to authenticated;
