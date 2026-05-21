create table if not exists public.shopping_list_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  ingredient_id uuid references public.ingredients(id),
  name text not null,
  quantity numeric default 1,
  unit text,
  source text not null default 'manual',
  source_recipe_id uuid references public.recipes(id),
  checked_at timestamptz,
  added_to_inventory_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.shopping_list_items enable row level security;

drop policy if exists "shopping_list_select_own" on public.shopping_list_items;
create policy "shopping_list_select_own"
on public.shopping_list_items for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "shopping_list_insert_own" on public.shopping_list_items;
create policy "shopping_list_insert_own"
on public.shopping_list_items for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "shopping_list_update_own" on public.shopping_list_items;
create policy "shopping_list_update_own"
on public.shopping_list_items for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "shopping_list_delete_own" on public.shopping_list_items;
create policy "shopping_list_delete_own"
on public.shopping_list_items for delete
to authenticated
using (auth.uid() = user_id);
