-- Migration 2: pricing, loads, marks, rate list
-- Put this file in: supabase/migrations/20261205000000_pricing_and_delivery_flow.sql
-- Run AFTER 20261201000000_initial_schema.sql. Apply with `supabase db push` (owner approval required).
-- Does not delete any data.

-- ---------------------------------------------------------------
-- 1. Items: product or service (Kachra is a service)
-- ---------------------------------------------------------------
alter table public.items
  add column if not exists kind text not null default 'product'
  check (kind in ('product', 'service'));

-- Rename starter items to match PRICING.md
update public.items set name = 'Ret'   where name = 'Ret (Sand)';
update public.items set name = 'Brick' where name = 'Int (Bricks)';
update public.items set name = 'Bajri' where name = 'Bajri (Gravel)';

insert into public.items (name, kind) values
  ('Purana', 'product'),
  ('Kachra', 'service')
on conflict (name) do nothing;

-- ---------------------------------------------------------------
-- 2. Deliveries: loads, mark, variant. Total = loads x quantity x rate
-- ---------------------------------------------------------------
alter table public.deliveries
  add column if not exists loads integer not null default 1 check (loads > 0),
  add column if not exists mark text,      -- brick factory mark, e.g. NSR
  add column if not exists variant text;   -- brick quality (1 No, 2 No, Kanker) or bajri size (zero, adha, pona, khaka, 3/8)

-- The view depends on deliveries.total, so drop it first and recreate it after.
drop view if exists public.customer_balances;

alter table public.deliveries drop column total;
alter table public.deliveries
  add column total numeric(14, 2)
  generated always as (round(loads * quantity * rate, 2)) stored;

create view public.customer_balances
with (security_invoker = true)
as
select
  c.id as customer_id,
  c.name,
  c.phone,
  c.is_active,
  b.total_billed,
  p.total_paid,
  b.total_billed - p.total_paid as balance
from public.customers c
cross join lateral (
  select coalesce(sum(d.total), 0) as total_billed
  from public.deliveries d
  where d.customer_id = c.id and d.deleted_at is null
) b
cross join lateral (
  select coalesce(sum(pm.amount), 0) as total_paid
  from public.payments pm
  where pm.customer_id = c.id and pm.deleted_at is null
) p;

revoke all on public.customer_balances from anon;

-- ---------------------------------------------------------------
-- 3. Brick marks (editable list; custom marks get added by the app)
-- ---------------------------------------------------------------
create table public.brick_marks (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (length(trim(name)) > 0 and name = upper(trim(name))),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

insert into public.brick_marks (name) values
  ('NSR'), ('105'), ('102'), ('101'), ('HZR')
on conflict (name) do nothing;

-- ---------------------------------------------------------------
-- 4. Rate list: default rate per item and measure (paimana)
--    The rate on a delivery is typed/confirmed per delivery and stored with it.
--    This table only provides the pre-filled value.
-- ---------------------------------------------------------------
create table public.item_prices (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.items (id),
  unit text not null,                       -- measure: redi, zarang, single tractor, dabala tractor, double tractor, dumper, brick
  rate numeric(12, 2) not null check (rate >= 0),
  redi_per_unit numeric(8, 2),              -- how many redi this measure holds (ret only), for reports
  asks_quantity boolean not null default false, -- true = app asks for a quantity (redi, zarang, brick); false = quantity is 1
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (item_id, unit)
);

create trigger item_prices_updated_at
  before update on public.item_prices
  for each row execute function public.set_updated_at();

insert into public.item_prices (item_id, unit, rate, redi_per_unit, asks_quantity, sort_order)
select i.id, v.unit, v.rate, v.redi, v.asks, v.ord
from public.items i
join (values
  ('Ret',    'redi',           300,   1,    true,  1),
  ('Ret',    'zarang',         300,   1,    true,  2),
  ('Ret',    'single tractor', 5500,  20,   false, 3),
  ('Ret',    'dabala tractor', 8500,  30,   false, 4),
  ('Ret',    'double tractor', 11000, 40,   false, 5),
  ('Ret',    'dumper',         24000, null, false, 6),
  ('Brick',  'brick',          20,    null, true,  1),
  ('Bajri',  'single tractor', 5000,  null, false, 1),
  ('Bajri',  'dabala tractor', 7500,  null, false, 2),
  ('Bajri',  'double tractor', 10000, null, false, 3),
  ('Bajri',  'dumper',         22000, null, false, 4),
  ('Purana', 'double tractor', 5000,  null, false, 3),
  ('Purana', 'dumper',         10000, null, false, 4),
  ('Kachra', 'single tractor', 1500,  null, false, 1),
  ('Kachra', 'double tractor', 2500,  null, false, 2)
) as v(item_name, unit, rate, redi, asks, ord)
  on v.item_name = i.name
on conflict (item_id, unit) do nothing;

-- ---------------------------------------------------------------
-- 5. Row Level Security for the new tables
-- ---------------------------------------------------------------
alter table public.item_prices enable row level security;

create policy item_prices_select on public.item_prices
  for select to authenticated using (true);
-- Only the owner may change the rate list
create policy item_prices_insert_owner on public.item_prices
  for insert to authenticated with check (public.is_owner());
create policy item_prices_update_owner on public.item_prices
  for update to authenticated using (public.is_owner()) with check (public.is_owner());
create policy item_prices_delete_owner on public.item_prices
  for delete to authenticated using (public.is_owner());

alter table public.brick_marks enable row level security;

create policy brick_marks_select on public.brick_marks
  for select to authenticated using (true);
-- Any logged-in user may add a custom mark while entering a delivery
create policy brick_marks_insert on public.brick_marks
  for insert to authenticated with check (true);
create policy brick_marks_update_owner on public.brick_marks
  for update to authenticated
  using (public.is_owner()) with check (public.is_owner());
create policy brick_marks_delete_owner on public.brick_marks
  for delete to authenticated using (public.is_owner());
