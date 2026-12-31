-- 調味料は存在判定（在庫にあれば量によらず充足、無ければ不足）。2026-12-31実行。
-- あわせて inventory.amount（実カラムはquantity）と、存在しない列を参照していた
-- v_recipe_summary を現行スキーマに合わせて作り直す。
drop view if exists public.v_recipe_summary;
drop view if exists public.v_recipe_requirements_with_stock;

create view public.v_recipe_requirements_with_stock as
select
  ri.recipe_id,
  ri.ingredient_id,
  i.name as ingredient_name,
  ri.amount as required_amount,
  ri.unit as required_unit,
  coalesce(inv.in_stock_amount, 0) as in_stock_amount,
  case
    when i.category = '調味料' then
      case when inv.ingredient_id is not null then 0 else ri.amount end
    when coalesce(inv.in_stock_amount, 0) >= ri.amount then 0
    else ri.amount - coalesce(inv.in_stock_amount, 0)
  end as shortage_amount,
  i.category as ingredient_category
from public.recipe_ingredients ri
join public.ingredients i on i.id = ri.ingredient_id
left join (
  select ingredients_id as ingredient_id, sum(quantity) as in_stock_amount
  from public.inventory
  group by ingredients_id
) inv on inv.ingredient_id = ri.ingredient_id;

create view public.v_recipe_summary as
select
  v.recipe_id,
  r.name as recipe_name,
  r.cuisine,
  r.cook_time,
  r.servings,
  count(*) filter (where v.shortage_amount > 0) = 0 as can_cook,
  count(*) filter (where v.shortage_amount > 0)::integer as shortage_items_count
from public.v_recipe_requirements_with_stock v
join public.recipes r on r.id = v.recipe_id
group by v.recipe_id, r.name, r.cuisine, r.cook_time, r.servings;

drop function if exists public.rpc_recipe_requirements(uuid);
create function public.rpc_recipe_requirements(p_recipe_id uuid)
returns table(ingredient_id uuid, ingredient_name text, required_amount numeric, required_unit text, in_stock_amount numeric, shortage_amount numeric, ingredient_category text)
language sql
as $$
  select v.ingredient_id, v.ingredient_name, v.required_amount, v.required_unit,
         v.in_stock_amount, v.shortage_amount, v.ingredient_category
  from public.v_recipe_requirements_with_stock v
  where v.recipe_id = p_recipe_id;
$$;
