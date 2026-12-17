create or replace function public.transfer_cash(
  p_transfer_id uuid,
  p_from_account_id uuid,
  p_to_account_id uuid,
  p_amount numeric,
  p_notes text default null
)
returns uuid
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_from public.cash_accounts%rowtype;
  v_to public.cash_accounts%rowtype;
begin
  if p_amount <= 0 then
    raise exception 'Amount must be positive';
  end if;
  if p_from_account_id = p_to_account_id then
    raise exception 'Cannot transfer to the same cash account';
  end if;
  select * into v_from from public.cash_accounts where id=p_from_account_id for update;
  select * into v_to from public.cash_accounts where id=p_to_account_id for update;
  if v_from.id is null or v_to.id is null then
    raise exception 'Cash account not found';
  end if;
  insert into public.cash_ledger_entries(id,cash_account_id,entry_type,amount,direction,occurred_at,reference_id,notes)
  values (gen_random_uuid(),p_from_account_id,'transfer_out',p_amount,-1,now(),p_transfer_id::text,p_notes);
  insert into public.cash_ledger_entries(id,cash_account_id,entry_type,amount,direction,occurred_at,reference_id,notes)
  values (gen_random_uuid(),p_to_account_id,'transfer_in',p_amount,1,now(),p_transfer_id::text,p_notes);
  return p_transfer_id;
end;
$$;

grant execute on function public.transfer_cash(uuid,uuid,uuid,numeric,text) to authenticated;
