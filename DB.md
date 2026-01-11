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
