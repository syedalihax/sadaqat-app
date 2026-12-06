-- Only the owner may soft-delete or restore a delivery.
-- Applying this migration to the remote database requires owner approval.

create or replace function public.prevent_delivery_soft_delete_by_staff()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.deleted_at is distinct from old.deleted_at
     and not public.is_owner() then
    raise exception 'Only the owner can remove a delivery.'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger deliveries_owner_soft_delete
  before update of deleted_at on public.deliveries
  for each row execute function public.prevent_delivery_soft_delete_by_staff();
