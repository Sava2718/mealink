-- マイレシピに編集済み手順を保持する（マスタの recipe_steps は書き換えない）
alter table public.my_recipes
  add column if not exists steps jsonb;
