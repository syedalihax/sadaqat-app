create table public.services(
  id uuid primary key default gen_random_uuid(),
  service_date date not null default current_date,
  category text not null,
  customer_id uuid references public.customers(id),
  project_id uuid,
  vehicle_id uuid references public.vehicles(id),
  quantity numeric(14,2),
  unit text,
  rate numeric(14,2),
  total numeric(14,2) not null check(total>=0),
  notes text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid
);

create table public.projects(
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  customer_id uuid references public.customers(id),
  start_date date,
  notes text,
  is_active boolean not null default true,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid
);

create table public.project_costs(
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id),
  cost_date date not null default current_date,
  category text not null,
  amount numeric(14,2) not null check(amount>0),
  notes text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid
);

alter table public.services
  add constraint services_project_fkey foreign key(project_id) references public.projects(id);
alter table public.expenses
  add constraint expenses_project_fkey foreign key(project_id) references public.projects(id);

alter table public.services enable row level security;
alter table public.projects enable row level security;
alter table public.project_costs enable row level security;

create policy services_auth on public.services
  for all to authenticated using(true) with check(true);
create policy projects_auth on public.projects
  for all to authenticated using(true) with check(true);
create policy project_costs_auth on public.project_costs
  for all to authenticated using(true) with check(true);
