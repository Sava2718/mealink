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
- `default_shelf_days` INTEGER (nullable) — 未開封・冷蔵想定の標準日持ち日数。nullは目安計算の対象外
- `created_at` TIMESTAMP

### inventory
- `id` UUID (Primary Key)
- `user_id` UUID (Foreign Key to auth.users)
- `ingredients_id` UUID (Foreign Key to ingredients.id) ⚠️ Note: plural "ingredients_id"
- `quantity` NUMERIC
- `unit` TEXT
- `expires_at` TIMESTAMP (nullable) — 任意の上書き期限。入力時はこちらを優先
- `purchased_at` DATE not null default current_date — 購入日。在庫追加時に自動設定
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

### meal_records (Meal Recording)
- `id` UUID (Primary Key)
- `user_id` UUID (Foreign Key to auth.users)
- `record_date` DATE ✓ (Date when meal was actually consumed)
- `meal_slot` TEXT ('breakfast', 'lunch', 'dinner', 'snack')
- `daily_plan_id` UUID (Foreign Key to daily_plans.id) - Optional link to original plan
- `cooking_event_id` UUID (Foreign Key to cooking_events.id) - Optional link to cooked leftover source
- `consumed_percent` NUMERIC (0-100, nullable)
- `free_text` TEXT (nullable) - Eating out, convenience store meals, etc.
- `notes` TEXT (nullable)
- `created_at` TIMESTAMPTZ ✓
- `updated_at` TIMESTAMPTZ ✓
- 同じ日・同じ `meal_slot` に複数件追加できる。食事記録は更新ではなく追記する。

### meal_record_recipes (Junction Table)
- `id` UUID (Primary Key)
- `meal_record_id` UUID (Foreign Key to meal_records.id)
- `recipe_id` UUID (Foreign Key to recipes.id)
- `sort_order` INT (0-indexed)
- `created_at` TIMESTAMPTZ ✓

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

DECLARE
  v_user_id UUID;
  v_plan_id UUID;
  v_next_order INT;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Get or create dinner plan for specified date
  SELECT rpc_get_or_create_daily_plan(p_plan_date, 'dinner') INTO v_plan_id;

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


2. rpc_get_or_create_daily_plan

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


5. rpc_remove_recipe_from_today_dinner

DECLARE
  v_user_id UUID;
  v_plan_id UUID;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Find dinner plan for specified date
  SELECT id INTO v_plan_id
  FROM daily_plans
  WHERE user_id = v_user_id
    AND plan_date = p_plan_date
    AND meal_slot = 'dinner'
  LIMIT 1;

  IF v_plan_id IS NULL THEN
    RETURN;
  END IF;

  -- Delete recipe from junction table
  DELETE FROM daily_plan_recipes
  WHERE daily_plan_id = v_plan_id AND recipe_id = p_recipe_id;
END;



6. rpc_replace_recipe_in_today_dinner

DECLARE
  v_user_id UUID;
  v_plan_id UUID;
  v_sort_order INT;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Find dinner plan for specified date
  SELECT id INTO v_plan_id
  FROM daily_plans
  WHERE user_id = v_user_id
    AND plan_date = p_plan_date
    AND meal_slot = 'dinner'
  LIMIT 1;

  IF v_plan_id IS NULL THEN
    RAISE EXCEPTION 'No dinner plan found for specified date';
  END IF;

  -- Get sort_order of old recipe
  SELECT sort_order INTO v_sort_order
  FROM daily_plan_recipes
  WHERE daily_plan_id = v_plan_id AND recipe_id = p_old_recipe_id;

  IF v_sort_order IS NULL THEN
    RAISE EXCEPTION 'Old recipe not found in dinner plan';
  END IF;

  -- Delete old recipe
  DELETE FROM daily_plan_recipes
  WHERE daily_plan_id = v_plan_id AND recipe_id = p_old_recipe_id;

  -- Insert new recipe with same sort_order
  INSERT INTO daily_plan_recipes (daily_plan_id, recipe_id, sort_order)
  VALUES (v_plan_id, p_new_recipe_id, v_sort_order)
  ON CONFLICT (daily_plan_id, recipe_id) DO NOTHING;
END;


7. rpc_today_dinner_recipes

DECLARE
  v_user_id uuid;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  RETURN QUERY
  WITH dinner_plan AS (
    SELECT dp.id AS plan_id
    FROM daily_plans dp
    WHERE dp.user_id = v_user_id
      AND dp.plan_date = p_plan_date
      AND dp.meal_slot = 'dinner'
    LIMIT 1
  ),
  plan_recipes AS (
    SELECT
      dpr.recipe_id,
      dpr.sort_order
    FROM daily_plan_recipes dpr
    INNER JOIN dinner_plan dp ON dpr.daily_plan_id = dp.plan_id
    ORDER BY dpr.sort_order
  ),
  user_inventory AS (
    SELECT
      ingredients_id,
      SUM(quantity) AS total_quantity
    FROM inventory
    WHERE user_id = v_user_id
    GROUP BY ingredients_id
  ),
  recipe_details AS (
    SELECT
      r.id AS recipe_id,
      r.name AS recipe_name,
      r.cuisine,
      r.cook_time,
      r.servings,
      r.photo_url,
      pr.sort_order,
      COALESCE(
        (
          SELECT COUNT(*)::integer
          FROM recipes_ingredients ri
          LEFT JOIN user_inventory ui ON ui.ingredients_id = ri.ingredients_id
          WHERE ri.recipes_id = r.id
            AND COALESCE(ui.total_quantity, 0) < COALESCE(ri.amount, 0)
        ),
        0
      ) AS shortage_items_count
    FROM recipes r
    INNER JOIN plan_recipes pr ON r.id = pr.recipe_id
  )
  SELECT
    rd.recipe_id,
    rd.recipe_name,
    rd.cuisine,
    rd.cook_time,
    rd.servings,
    rd.photo_url,
    rd.shortage_items_count,
    (rd.shortage_items_count = 0) AS can_cook,
    rd.sort_order
  FROM recipe_details rd
  ORDER BY rd.sort_order;
END;


## Meal Recording RPCs

8. rpc_record_meal
Records a completed meal by copying recipes from daily plan to meal_records.

```sql
CREATE OR REPLACE FUNCTION public.rpc_record_meal(
    p_plan_date DATE,
    p_meal_slot TEXT DEFAULT 'dinner'
)
RETURNS UUID
```

Parameters:
- `p_plan_date`: Date in YYYY-MM-DD format
- `p_meal_slot`: Meal slot (breakfast, lunch, dinner, snack)

Returns: UUID of the created meal record

9. rpc_get_meal_calendar
Fetches meal records with recipe details for calendar display.

```sql
CREATE OR REPLACE FUNCTION public.rpc_get_meal_calendar(
    p_start_date DATE,
    p_end_date DATE,
    p_meal_slot TEXT DEFAULT NULL
)
RETURNS TABLE(
    record_id UUID,
    record_date DATE,
    meal_slot TEXT,
    recipe_count INT,
    first_recipe_id UUID,
    first_recipe_name TEXT,
    first_recipe_photo_url TEXT,
    recipe_ids UUID[],
    recipe_names TEXT[],
    cooking_event_id UUID,
    consumed_percent NUMERIC,
    free_text TEXT,
    display_title TEXT,
    source_type TEXT
)
```

Parameters:
- `p_start_date`: Start date for calendar range
- `p_end_date`: End date for calendar range
- `p_meal_slot`: Meal slot to filter by. `NULL` returns all meal slots for the date range.

10. rpc_get_meal_record_detail
Gets detailed meal record with all recipes for detail view.

```sql
CREATE OR REPLACE FUNCTION public.rpc_get_meal_record_detail(
    p_record_date DATE,
    p_meal_slot TEXT DEFAULT NULL
)
RETURNS TABLE(
    record_id UUID,
    record_date DATE,
    meal_slot TEXT,
    notes TEXT,
    cooking_event_id UUID,
    consumed_percent NUMERIC,
    free_text TEXT,
    display_title TEXT,
    source_type TEXT,
    recipe_id UUID,
    recipe_name TEXT,
    recipe_photo_url TEXT,
    cook_time INT,
    servings INT,
    sort_order INT
)
```

Parameters:
- `p_record_date`: Date to fetch record for
- `p_meal_slot`: Meal slot to fetch. `NULL` returns all meal slots for the date.
