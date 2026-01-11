# Mealink Database Schema

## Tables and Columns

### recipes
- `id` UUID (Primary Key)
- `name` TEXT
- `cuisine` TEXT
- `cook_time` INT (調理時間 in minutes)
- `servings` INT
- `photo_url` TEXT
- `user_id` UUID (Foreign Key to auth.users)
- `created_at` TIMESTAMP
- `updated_at` TIMESTAMP

### recipes_ingredients (Junction Table)
- `id` UUID (Primary Key)
- `recipes_id` UUID (Foreign Key to recipes.id) ⚠️ Note: plural "recipes_id"
- `ingredients_id` UUID (Foreign Key to ingredients.id) ⚠️ Note: plural "ingredients_id"
- `amount` NUMERIC
- `unit` TEXT
- `created_at` TIMESTAMP

### ingredients
- `id` UUID (Primary Key)
- `name` TEXT
- `category` TEXT
- `unit` TEXT
- `created_at` TIMESTAMP

### inventory
- `id` UUID (Primary Key)
- `user_id` UUID (Foreign Key to auth.users)
- `ingredients_id` UUID (Foreign Key to ingredients.id) ⚠️ Note: plural "ingredients_id"
- `quantity` NUMERIC
- `unit` TEXT
- `expires_at` TIMESTAMP
- `updated_at` TIMESTAMP
- `created_at` TIMESTAMP

### daily_plans
- `id` UUID (Primary Key)
- `user_id` UUID (Foreign Key to auth.users)
- `plan_date` DATE
- `meal_slot` TEXT ('breakfast', 'lunch', 'dinner', 'snack')
- `planned_recipe_id` UUID (Foreign Key to recipes.id) - ⚠️ Deprecated, use daily_plan_recipes instead
- `status` TEXT (nullable)
- `created_at` TIMESTAMP
- `updated_at` TIMESTAMP
- **UNIQUE CONSTRAINT**: (user_id, plan_date, meal_slot)

### daily_plan_recipes (Junction Table)
- `id` UUID (Primary Key)
- `daily_plan_id` UUID (Foreign Key to daily_plans.id)
- `recipe_id` UUID (Foreign Key to recipes.id)
- `sort_order` INT (0-indexed)
- `created_at` TIMESTAMP

## Important Notes

1. **Plural Column Names**:
   - `recipes_ingredients.recipes_id` (not `recipe_id`)
   - `recipes_ingredients.ingredients_id` (not `ingredient_id`)
   - `inventory.ingredients_id` (not `ingredient_id`)

2. **Time Column Names**:
   - `recipes.cook_time` (not `cook_time_min`)

3. **Junction Tables**:
   - Use `daily_plan_recipes` for multi-recipe dinner plans (not `planned_recipe_id`)
   - `recipes_ingredients` links recipes to ingredients with amounts

4. **Indexes**:
   ```sql
   CREATE INDEX idx_daily_plans_user_date_slot ON daily_plans(user_id, plan_date, meal_slot);
   CREATE INDEX idx_daily_plan_recipes_plan_id ON daily_plan_recipes(daily_plan_id, sort_order);
   CREATE INDEX idx_inventory_user_ingredient ON inventory(user_id, ingredients_id);
   ```

5. **Authentication**:
   - Use `auth.uid()` in RPC functions to get current user's UUID
   - Always use `SECURITY INVOKER` (not `SECURITY DEFINER`)



RPC一覧
1. rpc_add_recipe_to_today_dinner
CREATE OR REPLACE FUNCTION public.rpc_add_recipe_to_today_dinner(p_recipe_id uuid)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_user_id UUID;
  v_plan_id UUID;
  v_next_order INT;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Get or create today's dinner plan
  SELECT rpc_get_or_create_daily_plan(CURRENT_DATE, 'dinner') INTO v_plan_id;

  -- Check if recipe already exists in plan
  IF EXISTS (
    SELECT 1 FROM daily_plan_recipes
    WHERE daily_plan_id = v_plan_id AND recipe_id = p_recipe_id
  ) THEN
    RETURN;
  END IF;

  -- Get next sort_order (start from 0)
  SELECT COALESCE(MAX(sort_order), -1) + 1 INTO v_next_order
  FROM daily_plan_recipes
  WHERE daily_plan_id = v_plan_id;

  -- Insert recipe
  INSERT INTO daily_plan_recipes (daily_plan_id, recipe_id, sort_order)
  VALUES (v_plan_id, p_recipe_id, v_next_order);
END;
$function$

2. rpc_get_or_create_daily_plan
CREATE OR REPLACE FUNCTION public.rpc_get_or_create_daily_plan(p_plan_date date, p_meal_slot text)
 RETURNS uuid
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_user_id UUID;
  v_plan_id UUID;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Try to find existing plan
  SELECT id INTO v_plan_id
  FROM daily_plans
  WHERE user_id = v_user_id
    AND plan_date = p_plan_date
    AND meal_slot = p_meal_slot
  LIMIT 1;

  IF v_plan_id IS NOT NULL THEN
    RETURN v_plan_id;
  END IF;

  -- Create new plan if not found
  INSERT INTO daily_plans (user_id, plan_date, meal_slot)
  VALUES (v_user_id, p_plan_date, p_meal_slot)
  ON CONFLICT (user_id, plan_date, meal_slot) DO UPDATE SET id = daily_plans.id
  RETURNING id INTO v_plan_id;

  RETURN v_plan_id;
END;
$function$

3. rpc_recipe_requirements
CREATE OR REPLACE FUNCTION public.rpc_recipe_requirements(p_recipe_id uuid)
 RETURNS TABLE(ingredient_name text, required_amount integer, required_unit text, in_stock_amount numeric, shortage_amount numeric)
 LANGUAGE sql
AS $function$
  select
    ingredient_name,
    required_amount,
    required_unit,
    in_stock_amount,
    shortage_amount
  from v_recipe_requirements_with_stock
  where recipe_id = p_recipe_id;
$function$


4. rpc_recipe_summary
CREATE OR REPLACE FUNCTION public.rpc_recipe_summary()
 RETURNS TABLE(recipe_id uuid, recipe_name text, photo_url text, cook_time integer, servings integer, can_cook boolean, shortage_items_count integer)
 LANGUAGE sql
AS $function$
  select
    r.id as recipe_id,
    r.name as recipe_name,
    r.photo_url,
    r.cook_time,
    r.servings,
    v.can_cook,
    v.shortage_items_count
  from v_recipe_summary v
  join recipes r on r.id = v.recipe_id
  order by
    v.can_cook desc,
    v.shortage_items_count asc,
    r.cook_time asc;
$function$

5. rpc_remove_recipe_from_today_dinner
CREATE OR REPLACE FUNCTION public.rpc_remove_recipe_from_today_dinner(p_recipe_id uuid)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_user_id UUID;
  v_plan_id UUID;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Find today's dinner plan
  SELECT id INTO v_plan_id
  FROM daily_plans
  WHERE user_id = v_user_id
    AND plan_date = CURRENT_DATE
    AND meal_slot = 'dinner'
  LIMIT 1;

  IF v_plan_id IS NULL THEN
    RETURN;
  END IF;

  -- Delete recipe from junction table
  DELETE FROM daily_plan_recipes
  WHERE daily_plan_id = v_plan_id AND recipe_id = p_recipe_id;
END;
$function$


6. rpc_replace_recipe_in_today_dinner
CREATE OR REPLACE FUNCTION public.rpc_replace_recipe_in_today_dinner(p_old_recipe_id uuid, p_new_recipe_id uuid)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_user_id UUID;
  v_plan_id UUID;
  v_sort_order INT;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Find today's dinner plan
  SELECT id INTO v_plan_id
  FROM daily_plans
  WHERE user_id = v_user_id
    AND plan_date = CURRENT_DATE
    AND meal_slot = 'dinner'
  LIMIT 1;

  IF v_plan_id IS NULL THEN
    RAISE EXCEPTION 'No dinner plan found for today';
  END IF;

  -- Get sort_order of old recipe
  SELECT sort_order INTO v_sort_order
  FROM daily_plan_recipes
  WHERE daily_plan_id = v_plan_id AND recipe_id = p_old_recipe_id;

  IF v_sort_order IS NULL THEN
    RAISE EXCEPTION 'Old recipe not found in today''s dinner plan';
  END IF;

  -- Delete old recipe
  DELETE FROM daily_plan_recipes
  WHERE daily_plan_id = v_plan_id AND recipe_id = p_old_recipe_id;

  -- Insert new recipe with same sort_order
  INSERT INTO daily_plan_recipes (daily_plan_id, recipe_id, sort_order)
  VALUES (v_plan_id, p_new_recipe_id, v_sort_order)
  ON CONFLICT (daily_plan_id, recipe_id) DO NOTHING;
END;
$function$

7. rpc_today_dinner_recipes
CREATE OR REPLACE FUNCTION public.rpc_today_dinner_recipes(p_plan_date date DEFAULT CURRENT_DATE)
 RETURNS TABLE(recipe_id uuid, recipe_name text, cuisine text, cook_time integer, servings integer, photo_url text, shortage_items_count integer, can_cook boolean, sort_order integer)
 LANGUAGE plpgsql
AS $function$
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
    from daily_plans dp
    where dp.user_id = v_user_id
      and dp.plan_date = p_plan_date
      and dp.meal_slot = 'dinner'
    limit 1
  ),
  plan_recipes as (
    select
      dpr.recipe_id,
      dpr.sort_order
    from daily_plan_recipes dpr
    inner join dinner_plan dp on dpr.daily_plan_id = dp.plan_id
    order by dpr.sort_order
  ),
  user_inventory as (
    select
      ingredients_id,
      sum(quantity) as total_quantity
    from inventory
    where user_id = v_user_id
    group by ingredients_id
  ),
  recipe_details as (
    select
      r.id as recipe_id,
      r.name as recipe_name,
      r.cuisine,
      r.cook_time as cook_time,
      r.servings,
      r.photo_url,
      pr.sort_order,
      coalesce(
        (
          select count(*)
          from recipes_ingredients ri
          left join user_inventory ui on ui.ingredients_id = ri.ingredients_id
          where ri.recipes_id = r.id
            and coalesce(ui.total_quantity, 0) < coalesce(ri.amount, 0)
        ),
        0
      ) as shortage_items_count
    from recipes r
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
$function$
