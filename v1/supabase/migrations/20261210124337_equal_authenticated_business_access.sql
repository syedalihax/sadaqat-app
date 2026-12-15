-- Give authenticated business users equal access to ordinary rate and mark
-- maintenance, and allow them to soft-delete or restore deliveries.
-- Hard deletes remain owner-only. Anonymous access is unchanged.

drop policy if exists item_prices_insert_owner on public.item_prices;
create policy item_prices_insert_authenticated on public.item_prices
  for insert to authenticated
  with check (true);

drop policy if exists item_prices_update_owner on public.item_prices;
create policy item_prices_update_authenticated on public.item_prices
  for update to authenticated
  using (true)
  with check (true);

drop policy if exists brick_marks_update_owner on public.brick_marks;
create policy brick_marks_update_authenticated on public.brick_marks
  for update to authenticated
  using (true)
  with check (true);

drop trigger if exists deliveries_owner_soft_delete on public.deliveries;