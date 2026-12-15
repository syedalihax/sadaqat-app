alter table public.deliveries
  add column if not exists project_id uuid references public.projects(id);

create index if not exists deliveries_active_project_idx
  on public.deliveries(project_id)
  where deleted_at is null;

create or replace function public.record_project_expense(
  p_id uuid,
  p_date date,
  p_category text,
  p_amount numeric,
  p_cash_account_id uuid,
  p_project_id uuid,
  p_notes text default null
)
returns uuid
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
begin
  if p_amount <= 0 then
    raise exception using errcode = '22023', message = 'Amount must be positive.';
  end if;
  if p_project_id is null or not exists (
    select 1 from public.projects
    where id = p_project_id and deleted_at is null
  ) then
    raise exception using errcode = '23503', message = 'Project not found.';
  end if;
  if p_cash_account_id is not null then
    perform 1
    from public.cash_accounts
    where id = p_cash_account_id and is_active = true
    for share;
    if not found then
      raise exception using errcode = '23503',
        message = 'The selected cash account is not active.';
    end if;
  end if;

  insert into public.expenses(
    id, expense_date, category, amount, cash_account_id, project_id, notes
  )
  values (
    p_id, p_date, p_category, p_amount, p_cash_account_id, p_project_id, p_notes
  );

  if p_cash_account_id is not null then
    insert into public.cash_ledger_entries(
      cash_account_id, entry_type, amount, direction, occurred_at, reference_id, notes
    )
    values (
      p_cash_account_id, 'expense', p_amount, -1, now(), p_id::text, p_notes
    );
  end if;
  return p_id;
end;
$$;

revoke all on function public.record_project_expense(
  uuid, date, text, numeric, uuid, uuid, text
) from public, anon;
grant execute on function public.record_project_expense(
  uuid, date, text, numeric, uuid, uuid, text
) to authenticated;

create or replace function public.project_summaries()
returns table(
  project_id uuid,
  project_name text,
  start_date date,
  is_active boolean,
  delivery_count bigint,
  delivery_income numeric,
  service_count bigint,
  service_income numeric,
  expense_count bigint,
  direct_expenses numeric,
  recorded_income numeric,
  recorded_net numeric
)
language sql
stable
security invoker
set search_path = public, pg_temp
as $$
  with delivery_totals as (
    select d.project_id, count(*)::bigint as entry_count,
           coalesce(sum(d.total), 0::numeric) as total
    from public.deliveries d
    where d.project_id is not null and d.deleted_at is null
    group by d.project_id
  ),
  service_totals as (
    select s.project_id, count(*)::bigint as entry_count,
           coalesce(sum(s.total), 0::numeric) as total
    from public.services s
    where s.project_id is not null and s.deleted_at is null
    group by s.project_id
  ),
  expense_totals as (
    select e.project_id, count(*)::bigint as entry_count,
           coalesce(sum(e.amount), 0::numeric) as total
    from public.expenses e
    where e.project_id is not null and e.deleted_at is null
    group by e.project_id
  )
  select p.id,
         p.name,
         p.start_date,
         p.is_active,
         coalesce(d.entry_count, 0),
         coalesce(d.total, 0::numeric),
         coalesce(s.entry_count, 0),
         coalesce(s.total, 0::numeric),
         coalesce(e.entry_count, 0),
         coalesce(e.total, 0::numeric),
         coalesce(d.total, 0::numeric)
           + coalesce(s.total, 0::numeric),
         coalesce(d.total, 0::numeric)
           + coalesce(s.total, 0::numeric)
           - coalesce(e.total, 0::numeric)
  from public.projects p
  left join delivery_totals d on d.project_id = p.id
  left join service_totals s on s.project_id = p.id
  left join expense_totals e on e.project_id = p.id
  where p.deleted_at is null
  order by p.name;
$$;

revoke all on function public.project_summaries() from public, anon;
grant execute on function public.project_summaries() to authenticated;
