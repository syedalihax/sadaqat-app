create table public.purchases(
  id uuid primary key default gen_random_uuid(),
  purchase_date date not null default current_date,
  supplier text not null,
  material text not null,
  quantity numeric(14,2),
  unit text,
  total numeric(14,2) not null check(total>0),
  method text not null default 'cash',
  cash_account_id uuid references public.cash_accounts(id),
  notes text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid
);

create table public.diesel_purchases(
  id uuid primary key default gen_random_uuid(),
  purchase_date date not null default current_date,
  litres numeric(14,2) not null check(litres>0),
  rate numeric(14,2) not null check(rate>0),
  total numeric(14,2) not null check(total>0),
  pump_reference text,
  cash_account_id uuid references public.cash_accounts(id),
  saving numeric(14,2) not null default 0,
  notes text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid
);

create table public.expenses(
  id uuid primary key default gen_random_uuid(),
  expense_date date not null default current_date,
  category text not null,
  amount numeric(14,2) not null check(amount>0),
  cash_account_id uuid references public.cash_accounts(id),
  vehicle_id uuid references public.vehicles(id),
  project_id uuid,
  notes text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid
);

alter table public.purchases enable row level security;
alter table public.diesel_purchases enable row level security;
alter table public.expenses enable row level security;

create policy purchases_auth on public.purchases
  for all to authenticated using(true) with check(true);
create policy diesel_purchases_auth on public.diesel_purchases
  for all to authenticated using(true) with check(true);
create policy expenses_auth on public.expenses
  for all to authenticated using(true) with check(true);

create or replace function public.record_purchase(
  p_id uuid,p_date date,p_supplier text,p_material text,p_quantity numeric,
  p_unit text,p_total numeric,p_method text,p_cash_account_id uuid,p_notes text
) returns uuid language plpgsql security invoker set search_path=public as $$
begin
  insert into public.purchases(id,purchase_date,supplier,material,quantity,unit,total,method,cash_account_id,notes)
  values(p_id,p_date,p_supplier,p_material,p_quantity,p_unit,p_total,p_method,p_cash_account_id,p_notes);
  if p_cash_account_id is not null then
    insert into public.cash_ledger_entries(cash_account_id,entry_type,amount,direction,occurred_at,reference_id,notes)
    values(p_cash_account_id,'expense',p_total,-1,now(),p_id::text,p_notes);
  end if;
  return p_id;
end;
$$;
grant execute on function public.record_purchase(uuid,date,text,text,numeric,text,numeric,text,uuid,text) to authenticated;

create or replace function public.record_diesel(
  p_id uuid,p_date date,p_litres numeric,p_rate numeric,p_total numeric,
  p_pump text,p_cash_account_id uuid,p_saving numeric,p_notes text
) returns uuid language plpgsql security invoker set search_path=public as $$
begin
  insert into public.diesel_purchases(id,purchase_date,litres,rate,total,pump_reference,cash_account_id,saving,notes)
  values(p_id,p_date,p_litres,p_rate,p_total,p_pump,p_cash_account_id,p_saving,p_notes);
  if p_cash_account_id is not null then
    insert into public.cash_ledger_entries(cash_account_id,entry_type,amount,direction,occurred_at,reference_id,notes)
    values(p_cash_account_id,'expense',p_total,-1,now(),p_id::text,p_notes);
  end if;
  return p_id;
end;
$$;
grant execute on function public.record_diesel(uuid,date,numeric,numeric,numeric,text,uuid,numeric,text) to authenticated;

create or replace function public.record_expense(
  p_id uuid,p_date date,p_category text,p_amount numeric,p_cash_account_id uuid,p_notes text
) returns uuid language plpgsql security invoker set search_path=public as $$
begin
  insert into public.expenses(id,expense_date,category,amount,cash_account_id,notes)
  values(p_id,p_date,p_category,p_amount,p_cash_account_id,p_notes);
  if p_cash_account_id is not null then
    insert into public.cash_ledger_entries(cash_account_id,entry_type,amount,direction,occurred_at,reference_id,notes)
    values(p_cash_account_id,'expense',p_amount,-1,now(),p_id::text,p_notes);
  end if;
  return p_id;
end;
$$;
grant execute on function public.record_expense(uuid,date,text,numeric,uuid,text) to authenticated;
