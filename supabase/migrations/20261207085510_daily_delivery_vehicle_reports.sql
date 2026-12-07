create or replace function public.delivery_report_for_date_range(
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
    select
      d.vehicle_id,
      d.loads,
      d.total,
      v.name as vehicle_name,
      v.driver_name
    from public.deliveries d
    left join public.vehicles v on v.id = d.vehicle_id
    where d.deleted_at is null
      and d.delivery_date between p_start_date and p_end_date
  ),
  summary as (
    select
      count(*) as delivery_count,
      coalesce(sum(loads), 0) as total_loads,
      coalesce(sum(total), 0) as total_billed
    from period_deliveries
  ),
  vehicle_summary as (
    select
      vehicle_id,
      coalesce(vehicle_name, 'Unassigned') as vehicle_name,
      driver_name,
      count(*) as delivery_count,
      coalesce(sum(loads), 0) as total_loads,
      coalesce(sum(total), 0) as total_billed
    from period_deliveries
    group by vehicle_id, vehicle_name, driver_name
  ),
  payment_summary as (
    select
      count(*) as payment_count,
      coalesce(sum(amount), 0) as total_paid
    from public.payments
    where deleted_at is null
      and payment_date between p_start_date and p_end_date
  )
  select jsonb_build_object(
    'delivery_count', summary.delivery_count,
    'total_loads', summary.total_loads,
    'total_billed', summary.total_billed::text,
    'payment_count', payment_summary.payment_count,
    'total_paid', payment_summary.total_paid::text,
    'vehicles', coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'vehicle_id', vehicle_id,
            'vehicle_name', vehicle_name,
            'driver_name', driver_name,
            'delivery_count', delivery_count,
            'total_loads', total_loads,
            'total_billed', total_billed::text
          )
          order by vehicle_name
        )
        from vehicle_summary
      ),
      '[]'::jsonb
    )
  )
  into report
  from summary
  cross join payment_summary;

  return report;
end;
$$;

revoke all on function public.delivery_report_for_date_range(date, date)
  from public, anon;
grant execute on function public.delivery_report_for_date_range(date, date)
  to authenticated;