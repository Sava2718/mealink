alter table public.shopping_list_items
add column if not exists sort_order integer;

with ranked as (
  select
    id,
    row_number() over (
      partition by user_id
      order by created_at asc, id asc
    ) * 1024 as next_sort_order
  from public.shopping_list_items
  where sort_order is null
)
update public.shopping_list_items sli
set sort_order = ranked.next_sort_order
from ranked
where sli.id = ranked.id;

alter table public.shopping_list_items
alter column sort_order set default 0;

update public.shopping_list_items
set sort_order = 0
where sort_order is null;

alter table public.shopping_list_items
alter column sort_order set not null;

create index if not exists idx_shopping_list_items_user_active_sort
on public.shopping_list_items(user_id, added_to_inventory_at, sort_order, created_at);

drop policy if exists "shopping_list_select_own" on public.shopping_list_items;
create policy "shopping_list_select_own"
on public.shopping_list_items for select
to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "shopping_list_insert_own" on public.shopping_list_items;
create policy "shopping_list_insert_own"
on public.shopping_list_items for insert
to authenticated
with check ((select auth.uid()) = user_id);

drop policy if exists "shopping_list_update_own" on public.shopping_list_items;
create policy "shopping_list_update_own"
on public.shopping_list_items for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "shopping_list_delete_own" on public.shopping_list_items;
create policy "shopping_list_delete_own"
on public.shopping_list_items for delete
to authenticated
using ((select auth.uid()) = user_id);
