-- 不足判定ビューの在庫集計をログイン中の本人だけに絞る（実行済み（2026-12-31））
-- 背景: ビューは所有者権限で動くため inventory の RLS が効かず、全ユーザーの在庫を合算していた
-- 前提: 20261231_fix_units_and_main_ingredients.sql（換算関数）を先に実行。冪等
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
      case when inv.ingredient_id is not null then 0 else ri.amount end
    when ri.amount is null then null
    else greatest(round(ri.amount - coalesce(s.in_stock, 0), 3), 0)
  end as shortage_amount,
  i.category as ingredient_category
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
