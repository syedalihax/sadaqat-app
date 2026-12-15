alter table public.customers add column if not exists deleted_at timestamptz;
alter table public.customers add column if not exists deleted_by uuid;
create index if not exists customers_deleted_at_idx on public.customers(deleted_at);

create or replace view public.customer_balances as
select c.id as customer_id,
       c.name,
       c.phone,
       c.is_active,
       b.total_billed,
       p.total_paid,
       b.total_billed-p.total_paid as balance
from public.customers c
cross join lateral (
  select coalesce(sum(d.total),0::numeric) as total_billed
  from public.deliveries d
  where d.customer_id=c.id and d.deleted_at is null
) b
cross join lateral (
  select coalesce(sum(pm.amount),0::numeric) as total_paid
  from public.payments pm
  where pm.customer_id=c.id and pm.deleted_at is null
) p
where c.deleted_at is null;
