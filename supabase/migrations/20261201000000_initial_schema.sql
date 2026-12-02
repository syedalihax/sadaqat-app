-- Initial schema for the Hisaab Kitab app
-- Put this file in: supabase/migrations/20261201000000_initial_schema.sql
-- Apply with: supabase db push   (owner approval required for remote database)

-- ---------------------------------------------------------------
-- Helper: auto-update updated_at
-- ---------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------
-- Profiles (one row per login user, holds the role)
-- ---------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  role text not null default 'staff' check (role in ('owner', 'staff')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', new.email));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.is_owner()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'owner'
  );
$$;

-- ---------------------------------------------------------------
-- Customers
-- ---------------------------------------------------------------
create table public.customers (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) > 0),
  phone text,
  address text,
  notes text,
  is_active boolean not null default true,
  created_by uuid references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger customers_updated_at
  before update on public.customers
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------
-- Vehicles (tractors and dumper)
-- ---------------------------------------------------------------
create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  type text not null check (type in ('tractor', 'dumper')),
  driver_name text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------
-- Items (what is sold)
-- ---------------------------------------------------------------
create table public.items (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  default_unit text,
  default_rate numeric(12, 2) check (default_rate is null or default_rate >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------
-- Deliveries (one row = one load delivered to a customer)
-- ---------------------------------------------------------------
create table public.deliveries (
  id uuid primary key default gen_random_uuid(),
  delivery_date date not null default current_date,
  customer_id uuid not null references public.customers (id),
  vehicle_id uuid references public.vehicles (id),
  item_id uuid not null references public.items (id),
  quantity numeric(12, 2) not null check (quantity > 0),
  unit text not null,
  rate numeric(12, 2) not null check (rate >= 0),
  total numeric(14, 2) generated always as (round(quantity * rate, 2)) stored,
  notes text,
  deleted_at timestamptz,
  created_by uuid references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index deliveries_customer_date_idx
  on public.deliveries (customer_id, delivery_date desc);
create index deliveries_date_idx
  on public.deliveries (delivery_date desc);

create trigger deliveries_updated_at
  before update on public.deliveries
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------
-- Payments (money received from a customer)
-- ---------------------------------------------------------------
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.customers (id),
  payment_date date not null default current_date,
  amount numeric(14, 2) not null check (amount > 0),
  method text not null default 'cash',
  notes text,
  deleted_at timestamptz,
  created_by uuid references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index payments_customer_date_idx
  on public.payments (customer_id, payment_date desc);

create trigger payments_updated_at
  before update on public.payments
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------
-- View: balance per customer (ignores soft-deleted rows)
-- ---------------------------------------------------------------
create or replace view public.customer_balances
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

-- ---------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------
alter table public.profiles enable row level security;

create policy profiles_select on public.profiles
  for select to authenticated using (true);

create policy profiles_update_owner on public.profiles
  for update to authenticated
  using (public.is_owner()) with check (public.is_owner());

do $$
declare
  t text;
begin
  foreach t in array array['customers', 'vehicles', 'items', 'deliveries', 'payments']
  loop
    execute format('alter table public.%I enable row level security', t);

    execute format(
      'create policy %I on public.%I for select to authenticated using (true)',
      t || '_select', t);

    execute format(
      'create policy %I on public.%I for insert to authenticated with check (true)',
      t || '_insert', t);

    execute format(
      'create policy %I on public.%I for update to authenticated using (true) with check (true)',
      t || '_update', t);

    execute format(
      'create policy %I on public.%I for delete to authenticated using (public.is_owner())',
      t || '_delete_owner', t);
  end loop;
end;
$$;

revoke all on public.customer_balances from anon;

-- ---------------------------------------------------------------
-- Starter data (edit units/rates later in the app or dashboard)
-- ---------------------------------------------------------------
insert into public.vehicles (name, type) values
  ('Tractor 1', 'tractor'),
  ('Tractor 2', 'tractor'),
  ('Dumper', 'dumper')
on conflict (name) do nothing;

insert into public.items (name, default_unit) values
  ('Ret (Sand)', 'trolley'),
  ('Int (Bricks)', '1000 pieces'),
  ('Bajri (Gravel)', 'trolley')
on conflict (name) do nothing;
