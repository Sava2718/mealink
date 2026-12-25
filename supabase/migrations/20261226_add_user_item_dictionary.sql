-- 買い物リストの食品／非食品仕分けをユーザーごとに覚える辞書
-- 認証ユーザー（Apple ID / メール共通の Supabase Auth ユーザー）に紐づくため、
-- 端末を替えても同じアカウントで引き継げる
create table if not exists public.user_item_dictionary (
  user_id uuid not null references auth.users (id) on delete cascade,
  normalized_name text not null,
  is_food boolean not null,
  ingredient_id uuid references public.ingredients (id) on delete set null,
  updated_at timestamptz not null default now(),
  primary key (user_id, normalized_name)
);

alter table public.user_item_dictionary enable row level security;

drop policy if exists "user_item_dictionary_select_own" on public.user_item_dictionary;
create policy "user_item_dictionary_select_own"
  on public.user_item_dictionary
  for select
  using (auth.uid() = user_id);

drop policy if exists "user_item_dictionary_insert_own" on public.user_item_dictionary;
create policy "user_item_dictionary_insert_own"
  on public.user_item_dictionary
  for insert
  with check (auth.uid() = user_id);

drop policy if exists "user_item_dictionary_update_own" on public.user_item_dictionary;
create policy "user_item_dictionary_update_own"
  on public.user_item_dictionary
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "user_item_dictionary_delete_own" on public.user_item_dictionary;
create policy "user_item_dictionary_delete_own"
  on public.user_item_dictionary
  for delete
  using (auth.uid() = user_id);
