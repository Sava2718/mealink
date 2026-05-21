create table if not exists public.leftover_stock (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  cooking_event_id uuid not null references public.cooking_events(id) on delete cascade,
  best_before date,
  storage_location text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  remaining_ratio numeric not null default 1 check (remaining_ratio >= 0 and remaining_ratio <= 1)
);

alter table public.leftover_stock enable row level security;

drop policy if exists "leftover_stock_select_own" on public.leftover_stock;
create policy "leftover_stock_select_own"
on public.leftover_stock for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "leftover_stock_insert_own" on public.leftover_stock;
create policy "leftover_stock_insert_own"
on public.leftover_stock for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "leftover_stock_update_own" on public.leftover_stock;
create policy "leftover_stock_update_own"
on public.leftover_stock for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "leftover_stock_delete_own" on public.leftover_stock;
create policy "leftover_stock_delete_own"
on public.leftover_stock for delete
to authenticated
using (auth.uid() = user_id);
