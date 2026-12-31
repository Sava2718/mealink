-- アカウント削除時に、本人が追加した食材・レシピも消す（実行済み（2026-12-31））
-- 背景: owner_user_id に auth.users への外部キーが無く、退会後も食材名と元のユーザーIDが残っていた
-- recipes を先に作る: 自分のレシピ→材料→自分の食材の順に連動して消え、recipe_ingredients の RESTRICT に当たらない
-- 冪等
begin;

-- 退会済みユーザーの食材・レシピ（既に持ち主がいない行）を消す
delete from public.recipes r
where r.owner_user_id is not null and r.scope <> 'master'
  and not exists (select 1 from auth.users u where u.id = r.owner_user_id);
delete from public.ingredients i
where i.owner_user_id is not null and i.scope = 'user'
  and not exists (select 1 from auth.users u where u.id = i.owner_user_id);

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'recipes_owner_user_id_fkey') then
    alter table public.recipes add constraint recipes_owner_user_id_fkey
      foreign key (owner_user_id) references auth.users(id) on delete cascade;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'ingredients_owner_user_id_fkey') then
    alter table public.ingredients add constraint ingredients_owner_user_id_fkey
      foreign key (owner_user_id) references auth.users(id) on delete cascade;
  end if;
end $$;

commit;
