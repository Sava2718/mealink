-- 今日の夕食の不足数を、レシピ一覧と同じ判定に揃える（実行済み（2026-12-31））
-- 背景: この関数だけ在庫数量とレシピ分量を直接比べており、単位換算と調味料の存在判定が入っていなかった
-- 不足数は v_recipe_requirements_with_stock から数える（本人の在庫への絞り込みもビュー側の auth.uid()）。戻り値・権限は変更なし。冪等
-- 前提: 20261231_scope_stock_to_current_user.sql を先に実行
create or replace function public.rpc_today_dinner_recipes(p_plan_date date)
returns table(recipe_id uuid, recipe_name text, cuisine text, cook_time integer, servings integer, photo_url text, shortage_items_count integer, can_cook boolean, sort_order integer)
language plpgsql
security definer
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
  ),
  plan_recipes as (
    select dpr.recipe_id, dpr.sort_order
    from public.daily_plan_recipes dpr
    inner join dinner_plan dp on dpr.daily_plan_id = dp.plan_id
  ),
  recipe_details as (
    select
      r.id as recipe_id,
      r.name as recipe_name,
      r.cuisine,
      r.cook_time,
      r.servings,
      r.photo_url,
      pr.sort_order,
      (
        select count(*)::integer
        from public.v_recipe_requirements_with_stock v
        where v.recipe_id = r.id
          and v.shortage_amount > 0
      ) as shortage_items_count
    from public.recipes r
    inner join plan_recipes pr on r.id = pr.recipe_id
  )
  select
    rd.recipe_id,
    rd.recipe_name,
    rd.cuisine,
    rd.cook_time,
    rd.servings,
    rd.photo_url,
    rd.shortage_items_count,
    (rd.shortage_items_count = 0) as can_cook,
    rd.sort_order
  from recipe_details rd
  order by rd.sort_order;
end;
$function$;
