create or replace function public.detailed_business_report_for_date_range(
  p_start_date date,
  p_end_date date
)
returns jsonb
language plpgsql
stable
security invoker
set search_path = public, pg_temp
as $$
declare
  report jsonb;
begin
  if p_start_date is null or p_end_date is null or p_start_date > p_end_date then
    raise exception using
      errcode = '22023',
      message = 'A valid report date range is required.';
  end if;

  with period_deliveries as (
    select d.vehicle_id, d.loads, d.total
    from public.deliveries d
    where d.deleted_at is null
      and d.delivery_date between p_start_date and p_end_date
  ),
  period_services as (
    select s.vehicle_id, s.total
    from public.services s
    where s.deleted_at is null
      and s.service_date between p_start_date and p_end_date
  ),
  period_expenses as (
    select e.vehicle_id, e.amount
    from public.expenses e
    where e.deleted_at is null
      and e.expense_date between p_start_date and p_end_date
  ),
  vehicle_activity as (
    select
      d.vehicle_id,
      'delivery'::text as activity_type,
      1::bigint as record_count,
      d.loads::bigint as load_count,
      d.total::numeric as amount
    from period_deliveries d
    union all
    select
      s.vehicle_id,
      'service'::text,
      1::bigint,
      0::bigint,
      s.total::numeric
    from period_services s
    union all
    select
      e.vehicle_id,
      'expense'::text,
      1::bigint,
      0::bigint,
      e.amount::numeric
    from period_expenses e
  ),
  vehicle_summary as (
    select
      va.vehicle_id,
      coalesce(v.name, 'Unassigned') as vehicle_name,
      v.driver_name,
      count(*) filter (where va.activity_type = 'delivery')::int as delivery_count,
      coalesce(sum(va.load_count) filter (where va.activity_type = 'delivery'), 0)::bigint as total_loads,
      coalesce(sum(va.amount) filter (where va.activity_type = 'delivery'), 0)::numeric(14,2) as total_billed,
      count(*) filter (where va.activity_type = 'service')::int as service_count,
      coalesce(sum(va.amount) filter (where va.activity_type = 'service'), 0)::numeric(14,2) as total_service_amount,
      count(*) filter (where va.activity_type = 'expense')::int as expense_count,
      coalesce(sum(va.amount) filter (where va.activity_type = 'expense'), 0)::numeric(14,2) as total_expenses
    from vehicle_activity va
    left join public.vehicles v on v.id = va.vehicle_id
    group by va.vehicle_id, v.name, v.driver_name
  )
  select jsonb_build_object(
    'delivery_count', (
      select count(*)::int from period_deliveries
    ),
    'total_loads', (
      select coalesce(sum(loads), 0)::bigint from period_deliveries
    ),
    'total_billed', (
      select coalesce(sum(total), 0)::numeric(14,2)::text from period_deliveries
    ),
    'payment_count', (
      select count(*)::int
      from public.payments p
      where p.deleted_at is null
        and p.payment_date between p_start_date and p_end_date
    ),
    'total_paid', (
      select coalesce(sum(p.amount), 0)::numeric(14,2)::text
      from public.payments p
      where p.deleted_at is null
        and p.payment_date between p_start_date and p_end_date
    ),
    'service_count', (
      select count(*)::int from period_services
    ),
    'total_service_amount', (
      select coalesce(sum(total), 0)::numeric(14,2)::text from period_services
    ),
    'purchase_count', (
      select count(*)::int
      from public.purchases p
      where p.deleted_at is null
        and p.purchase_date between p_start_date and p_end_date
    ),
    'total_purchases', (
      select coalesce(sum(p.total), 0)::numeric(14,2)::text
      from public.purchases p
      where p.deleted_at is null
        and p.purchase_date between p_start_date and p_end_date
    ),
    'diesel_count', (
      select count(*)::int
      from public.diesel_purchases d
      where d.deleted_at is null
        and d.purchase_date between p_start_date and p_end_date
    ),
    'total_diesel', (
      select coalesce(sum(d.total), 0)::numeric(14,2)::text
      from public.diesel_purchases d
      where d.deleted_at is null
        and d.purchase_date between p_start_date and p_end_date
    ),
    'expense_count', (
      select count(*)::int from period_expenses
    ),
    'total_expenses', (
      select coalesce(sum(amount), 0)::numeric(14,2)::text from period_expenses
    ),
    'vehicles', coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'vehicle_id', vehicle_id,
            'vehicle_name', vehicle_name,
            'driver_name', driver_name,
            'delivery_count', delivery_count,
            'total_loads', total_loads,
            'total_billed', total_billed::text,
            'service_count', service_count,
            'total_service_amount', total_service_amount::text,
            'expense_count', expense_count,
            'total_expenses', total_expenses::text
          )
          order by vehicle_name
        )
        from vehicle_summary
      ),
      '[]'::jsonb
    ),
    'cash_accounts', coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'id', cab.id,
            'name', cab.name,
            'kind', cab.kind,
            'balance', cab.balance::text
          )
          order by cab.kind
        )
        from public.cash_account_balances cab
        where cab.is_active = true
      ),
      '[]'::jsonb
    )
  )
  into report;

  return report;
end;
$$;

revoke all on function public.detailed_business_report_for_date_range(date, date)
  from public, anon;
grant execute on function public.detailed_business_report_for_date_range(date, date)
  to authenticated;
