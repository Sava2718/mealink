-- 「食材がそろえば作れる」への判定変更 + 基本調味料セットの自動投入（実行済み（2026-12-31））
-- 1) ingredients.seasoning_role: basic=全ユーザーの在庫に最初から入れる / key=無いと別の料理になる味の決め手 / null=その他
-- 2) 不足判定: 食材と key の不足だけが「作れない」。その他の調味料の不足は missing_seasonings で名前を返す
-- 3) プロフィール作成時に basic を在庫へ1回だけ投入（既存ユーザーにも1回だけ）。消したものは入れ直さない
-- 冪等
begin;

-- 1. 調味料の役割
alter table public.ingredients add column if not exists seasoning_role text;
alter table public.ingredients drop constraint if exists ingredients_seasoning_role_check;
alter table public.ingredients add constraint ingredients_seasoning_role_check check (seasoning_role in ('basic','key'));
update public.ingredients set seasoning_role='basic' where scope='master' and category='調味料' and name in
  ('しょうゆ','塩','砂糖','こしょう','みりん','酒','酢','味噌','サラダ油','ごま油','オリーブオイル','バター','だしの素','鶏がらスープの素','コンソメ','小麦粉','片栗粉','白ごま','ケチャップ','マヨネーズ','黒こしょう','薄力粉');
update public.ingredients set seasoning_role='key' where scope='master' and category='調味料' and name in
  ('カレールー','カレー粉','クリームシチュールー','ビーフシチュールー','ハヤシライスルー','デミグラスソース','ミートソース','ホワイトソース','グリーンカレーペースト','焼肉のたれ','塩昆布','ゼラチン','白玉粉','上新粉');

-- 2. 不足判定
create or replace view public.v_recipe_requirements_with_stock as
select
  ri.recipe_id,
  ri.ingredient_id,
  i.name as ingredient_name,
  ri.amount as required_amount,
  ri.unit as required_unit,
  coalesce(s.in_stock, 0) as in_stock_amount,
  case
    when i.category = '調味料' then
      case when inv.ingredient_id is not null then 0 else coalesce(ri.amount, 1) end
    when ri.amount is null then null
    else greatest(round(ri.amount - coalesce(s.in_stock, 0), 3), 0)
  end as shortage_amount,
  i.category as ingredient_category,
  (i.category = '調味料' and i.seasoning_role is not distinct from 'key') is true as is_key_seasoning
from public.recipe_ingredients ri
join public.ingredients i on i.id = ri.ingredient_id
left join (
  select n.ingredients_id as ingredient_id,
    sum(n.quantity * coalesce(
      public.ingredient_base_per_unit(n.unit, g.unit, g.base_unit, g.standard_amount, g.sub_unit, g.sub_unit_amount),
      public.ingredient_base_per_unit(g.unit, g.unit, g.base_unit, g.standard_amount, g.sub_unit, g.sub_unit_amount), 1)) as stock_base
  from public.inventory n
  join public.ingredients g on g.id = n.ingredients_id
  where n.user_id = (select auth.uid())
  group by n.ingredients_id
) inv on inv.ingredient_id = ri.ingredient_id
left join lateral (
  select round(inv.stock_base / coalesce(
    public.ingredient_base_per_unit(ri.unit, i.unit, i.base_unit, i.standard_amount, i.sub_unit, i.sub_unit_amount),
    public.ingredient_base_per_unit(i.unit, i.unit, i.base_unit, i.standard_amount, i.sub_unit, i.sub_unit_amount), 1), 3) as in_stock
) s on true;

create or replace view public.v_recipe_summary as
select
  v.recipe_id,
  r.name as recipe_name,
  r.cuisine,
  r.cook_time,
  r.servings,
  count(*) filter (where v.shortage_amount > 0 and (v.ingredient_category is distinct from '調味料' or v.is_key_seasoning)) = 0 as can_cook,
  count(*) filter (where v.shortage_amount > 0 and (v.ingredient_category is distinct from '調味料' or v.is_key_seasoning))::integer as shortage_items_count,
  coalesce(array_agg(v.ingredient_name order by v.ingredient_name)
    filter (where v.shortage_amount > 0 and v.ingredient_category = '調味料' and not v.is_key_seasoning), '{}') as missing_seasonings
from public.v_recipe_requirements_with_stock v
join public.recipes r on r.id = v.recipe_id
group by v.recipe_id, r.name, r.cuisine, r.cook_time, r.servings;

-- 戻り値の列を増やすため作り直す（追加は末尾のみ。旧アプリは未知のキーを無視する）
drop function if exists public.rpc_recipe_requirements(uuid);
create function public.rpc_recipe_requirements(p_recipe_id uuid)
returns table(ingredient_id uuid, ingredient_name text, required_amount numeric, required_unit text, in_stock_amount numeric, shortage_amount numeric, ingredient_category text, is_key_seasoning boolean)
language sql
as $$
  select v.ingredient_id, v.ingredient_name, v.required_amount, v.required_unit,
         v.in_stock_amount, v.shortage_amount, v.ingredient_category, v.is_key_seasoning
  from public.v_recipe_requirements_with_stock v
  where v.recipe_id = p_recipe_id;
$$;

drop function if exists public.rpc_recipe_summary();
create function public.rpc_recipe_summary()
returns table(recipe_id uuid, recipe_name text, name_kana text, photo_url text, thumb_url text, cuisine text, cook_time integer, servings integer, can_cook boolean, shortage_items_count integer, category text, missing_seasonings text[])
language sql
as $$
  select r.id, r.name, r.name_kana, r.photo_url, r.thumb_url, r.cuisine, r.cook_time, r.servings,
         v.can_cook, v.shortage_items_count, r.category, v.missing_seasonings
  from public.v_recipe_summary v
  join public.recipes r on r.id = v.recipe_id
  order by v.can_cook desc, v.shortage_items_count asc, cardinality(v.missing_seasonings) asc, r.cook_time asc;
$$;

drop function if exists public.rpc_today_dinner_recipes(date);
create function public.rpc_today_dinner_recipes(p_plan_date date)
returns table(recipe_id uuid, recipe_name text, cuisine text, cook_time integer, servings integer, photo_url text, shortage_items_count integer, can_cook boolean, sort_order integer, missing_seasonings text[])
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Not authenticated';
  end if;

  return query
  with dinner_plan as (
    select dp.id as plan_id
    from public.daily_plans dp
    where dp.user_id = v_user_id
      and dp.plan_date = p_plan_date
      and dp.meal_slot = 'dinner'
    limit 1
  )
  select r.id, r.name, r.cuisine, r.cook_time, r.servings, r.photo_url,
         coalesce(s.shortage_items_count, 0), coalesce(s.can_cook, true), dpr.sort_order,
         coalesce(s.missing_seasonings, '{}')
  from public.daily_plan_recipes dpr
  join dinner_plan p on p.plan_id = dpr.daily_plan_id
  join public.recipes r on r.id = dpr.recipe_id
  left join public.v_recipe_summary s on s.recipe_id = r.id
  order by dpr.sort_order;
end;
$function$;

-- 3. 基本調味料の投入。購入日は空にして期限アラートの対象から外す
alter table public.inventory alter column purchased_at drop not null;
alter table public.profiles add column if not exists basic_seasonings_seeded_at timestamptz;

create or replace function public.seed_basic_seasonings_for(p_user_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  insert into public.inventory (user_id, ingredients_id, quantity, unit, location, purchased_at)
  select p_user_id, i.id, 1, case when i.unit = 'g' then '袋' else i.unit end,
         case i.storage_type when 'fridge' then '冷蔵' when 'freezer' then '冷凍' else '常温' end, null
  from public.ingredients i
  where i.scope = 'master' and i.status = 'active' and i.seasoning_role = 'basic'
    and exists (select 1 from public.profiles p where p.id = p_user_id and p.basic_seasonings_seeded_at is null)
    and not exists (select 1 from public.inventory n where n.user_id = p_user_id and n.ingredients_id = i.id);
  update public.profiles set basic_seasonings_seeded_at = now()
  where id = p_user_id and basic_seasonings_seeded_at is null;
end;
$$;

-- 投入に失敗してもユーザー登録は止めない
create or replace function public.seed_basic_seasonings_on_profile()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform public.seed_basic_seasonings_for(new.id);
  return new;
exception when others then
  raise warning 'seed_basic_seasonings failed for %: %', new.id, sqlerrm;
  return new;
end;
$$;

-- アプリから直接呼べないようにする
revoke all on function public.seed_basic_seasonings_for(uuid) from public, anon, authenticated;
revoke all on function public.seed_basic_seasonings_on_profile() from public, anon, authenticated;

drop trigger if exists trg_seed_basic_seasonings on public.profiles;
create trigger trg_seed_basic_seasonings after insert on public.profiles
for each row execute function public.seed_basic_seasonings_on_profile();

select public.seed_basic_seasonings_for(id) from public.profiles where basic_seasonings_seeded_at is null;

commit;
