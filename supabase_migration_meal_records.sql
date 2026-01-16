-- ================================================
-- Mealink: Meal Records & Calendar Feature
-- Database Migration Script
-- ================================================
-- Run this script in your Supabase SQL Editor
-- ================================================

-- 1. Create meal_records table
-- ================================================

CREATE TABLE IF NOT EXISTS public.meal_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    record_date DATE NOT NULL,
    meal_slot TEXT NOT NULL CHECK (meal_slot IN ('breakfast', 'lunch', 'dinner', 'snack')),
    daily_plan_id UUID REFERENCES daily_plans(id) ON DELETE SET NULL,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT unique_meal_record UNIQUE (user_id, record_date, meal_slot)
);

COMMENT ON TABLE public.meal_records IS 'Records of meals actually cooked/eaten by users';
COMMENT ON COLUMN public.meal_records.daily_plan_id IS 'Optional link to the original plan that was executed';


-- 2. Create meal_record_recipes junction table
-- ================================================

CREATE TABLE IF NOT EXISTS public.meal_record_recipes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_record_id UUID NOT NULL REFERENCES meal_records(id) ON DELETE CASCADE,
    recipe_id UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    sort_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT unique_meal_record_recipe UNIQUE (meal_record_id, recipe_id)
);

COMMENT ON TABLE public.meal_record_recipes IS 'Junction table linking meal records to recipes';


-- 3. Create performance indexes
-- ================================================

CREATE INDEX IF NOT EXISTS idx_meal_records_user_date_slot
ON meal_records(user_id, record_date DESC, meal_slot);

CREATE INDEX IF NOT EXISTS idx_meal_records_user_date_range
ON meal_records(user_id, record_date DESC);

CREATE INDEX IF NOT EXISTS idx_meal_record_recipes_record_id
ON meal_record_recipes(meal_record_id, sort_order);

CREATE INDEX IF NOT EXISTS idx_meal_record_recipes_recipe_id
ON meal_record_recipes(recipe_id);


-- 4. Create update trigger function (if not exists)
-- ================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_meal_records_updated_at
    BEFORE UPDATE ON meal_records
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();


-- 5. Enable Row Level Security (RLS)
-- ================================================

ALTER TABLE meal_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE meal_record_recipes ENABLE ROW LEVEL SECURITY;


-- 6. Create RLS policies for meal_records
-- ================================================

-- Drop existing policies if they exist (for re-running script)
DROP POLICY IF EXISTS "Users can view own meal records" ON meal_records;
DROP POLICY IF EXISTS "Users can insert own meal records" ON meal_records;
DROP POLICY IF EXISTS "Users can update own meal records" ON meal_records;
DROP POLICY IF EXISTS "Users can delete own meal records" ON meal_records;

-- Create policies
CREATE POLICY "Users can view own meal records"
ON meal_records FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own meal records"
ON meal_records FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own meal records"
ON meal_records FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own meal records"
ON meal_records FOR DELETE
USING (auth.uid() = user_id);


-- 7. Create RLS policies for meal_record_recipes
-- ================================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own meal record recipes" ON meal_record_recipes;
DROP POLICY IF EXISTS "Users can insert own meal record recipes" ON meal_record_recipes;
DROP POLICY IF EXISTS "Users can delete own meal record recipes" ON meal_record_recipes;

-- Create policies
CREATE POLICY "Users can view own meal record recipes"
ON meal_record_recipes FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM meal_records mr
        WHERE mr.id = meal_record_recipes.meal_record_id
        AND mr.user_id = auth.uid()
    )
);

CREATE POLICY "Users can insert own meal record recipes"
ON meal_record_recipes FOR INSERT
WITH CHECK (
    EXISTS (
        SELECT 1 FROM meal_records mr
        WHERE mr.id = meal_record_recipes.meal_record_id
        AND mr.user_id = auth.uid()
    )
);

CREATE POLICY "Users can delete own meal record recipes"
ON meal_record_recipes FOR DELETE
USING (
    EXISTS (
        SELECT 1 FROM meal_records mr
        WHERE mr.id = meal_record_recipes.meal_record_id
        AND mr.user_id = auth.uid()
    )
);


-- 8. Create RPC: rpc_record_meal
-- ================================================

CREATE OR REPLACE FUNCTION public.rpc_record_meal(
    p_plan_date DATE,
    p_meal_slot TEXT DEFAULT 'dinner'
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_user_id UUID;
    v_plan_id UUID;
    v_record_id UUID;
    v_recipe RECORD;
BEGIN
    -- Authenticate user
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    -- Validate meal_slot
    IF p_meal_slot NOT IN ('breakfast', 'lunch', 'dinner', 'snack') THEN
        RAISE EXCEPTION 'Invalid meal_slot: %', p_meal_slot;
    END IF;

    -- Find the daily plan for this date/slot
    SELECT id INTO v_plan_id
    FROM daily_plans
    WHERE user_id = v_user_id
        AND plan_date = p_plan_date
        AND meal_slot = p_meal_slot
    LIMIT 1;

    -- If no plan exists, raise exception
    IF v_plan_id IS NULL THEN
        RAISE EXCEPTION 'No meal plan found for date % and slot %', p_plan_date, p_meal_slot;
    END IF;

    -- Create or update meal record
    INSERT INTO meal_records (user_id, record_date, meal_slot, daily_plan_id)
    VALUES (v_user_id, p_plan_date, p_meal_slot, v_plan_id)
    ON CONFLICT (user_id, record_date, meal_slot)
    DO UPDATE SET
        daily_plan_id = EXCLUDED.daily_plan_id,
        updated_at = now()
    RETURNING id INTO v_record_id;

    -- Delete existing recipe links (for idempotency)
    DELETE FROM meal_record_recipes
    WHERE meal_record_id = v_record_id;

    -- Copy recipes from daily_plan_recipes to meal_record_recipes
    FOR v_recipe IN
        SELECT recipe_id, sort_order
        FROM daily_plan_recipes
        WHERE daily_plan_id = v_plan_id
        ORDER BY sort_order
    LOOP
        INSERT INTO meal_record_recipes (meal_record_id, recipe_id, sort_order)
        VALUES (v_record_id, v_recipe.recipe_id, v_recipe.sort_order);
    END LOOP;

    RETURN v_record_id;
END;
$$;

COMMENT ON FUNCTION public.rpc_record_meal IS 'Records a completed meal by copying recipes from daily plan';


-- 9. Create RPC: rpc_get_meal_calendar
-- ================================================

CREATE OR REPLACE FUNCTION public.rpc_get_meal_calendar(
    p_start_date DATE,
    p_end_date DATE,
    p_meal_slot TEXT DEFAULT 'dinner'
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
    recipe_names TEXT[]
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_user_id UUID;
BEGIN
    -- Authenticate user
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    -- Validate meal_slot
    IF p_meal_slot NOT IN ('breakfast', 'lunch', 'dinner', 'snack') THEN
        RAISE EXCEPTION 'Invalid meal_slot: %', p_meal_slot;
    END IF;

    RETURN QUERY
    WITH meal_records_in_range AS (
        SELECT mr.id, mr.record_date, mr.meal_slot
        FROM meal_records mr
        WHERE mr.user_id = v_user_id
            AND mr.record_date BETWEEN p_start_date AND p_end_date
            AND mr.meal_slot = p_meal_slot
    ),
    record_recipes AS (
        SELECT
            mrr.meal_record_id,
            mrr.recipe_id,
            mrr.sort_order,
            r.name AS recipe_name,
            r.photo_url
        FROM meal_record_recipes mrr
        INNER JOIN recipes r ON r.id = mrr.recipe_id
        WHERE mrr.meal_record_id IN (SELECT id FROM meal_records_in_range)
        ORDER BY mrr.meal_record_id, mrr.sort_order
    ),
    aggregated_records AS (
        SELECT
            mr.id AS record_id,
            mr.record_date,
            mr.meal_slot,
            COALESCE(COUNT(rr.recipe_id), 0)::INT AS recipe_count,
            COALESCE(ARRAY_AGG(rr.recipe_id ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_id IS NOT NULL), ARRAY[]::UUID[]) AS recipe_ids,
            COALESCE(ARRAY_AGG(rr.recipe_name ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_name IS NOT NULL), ARRAY[]::TEXT[]) AS recipe_names,
            (ARRAY_AGG(rr.recipe_id ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_id IS NOT NULL))[1] AS first_recipe_id,
            (ARRAY_AGG(rr.recipe_name ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_name IS NOT NULL))[1] AS first_recipe_name,
            (ARRAY_AGG(rr.photo_url ORDER BY rr.sort_order) FILTER (WHERE rr.photo_url IS NOT NULL))[1] AS first_recipe_photo_url
        FROM meal_records_in_range mr
        LEFT JOIN record_recipes rr ON rr.meal_record_id = mr.id
        GROUP BY mr.id, mr.record_date, mr.meal_slot
    )
    SELECT
        ar.record_id,
        ar.record_date,
        ar.meal_slot,
        ar.recipe_count,
        ar.first_recipe_id,
        ar.first_recipe_name,
        ar.first_recipe_photo_url,
        ar.recipe_ids,
        ar.recipe_names
    FROM aggregated_records ar
    ORDER BY ar.record_date DESC;
END;
$$;

COMMENT ON FUNCTION public.rpc_get_meal_calendar IS 'Fetches meal records with recipe details for calendar display';


-- 10. Create RPC: rpc_get_meal_record_detail
-- ================================================

CREATE OR REPLACE FUNCTION public.rpc_get_meal_record_detail(
    p_record_date DATE,
    p_meal_slot TEXT DEFAULT 'dinner'
)
RETURNS TABLE(
    record_id UUID,
    record_date DATE,
    meal_slot TEXT,
    notes TEXT,
    recipe_id UUID,
    recipe_name TEXT,
    recipe_photo_url TEXT,
    cook_time INT,
    servings INT,
    sort_order INT
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_user_id UUID;
BEGIN
    -- Authenticate user
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    RETURN QUERY
    SELECT
        mr.id AS record_id,
        mr.record_date,
        mr.meal_slot,
        mr.notes,
        r.id AS recipe_id,
        r.name AS recipe_name,
        r.photo_url AS recipe_photo_url,
        r.cook_time,
        r.servings,
        mrr.sort_order
    FROM meal_records mr
    INNER JOIN meal_record_recipes mrr ON mrr.meal_record_id = mr.id
    INNER JOIN recipes r ON r.id = mrr.recipe_id
    WHERE mr.user_id = v_user_id
        AND mr.record_date = p_record_date
        AND mr.meal_slot = p_meal_slot
    ORDER BY mrr.sort_order;
END;
$$;

COMMENT ON FUNCTION public.rpc_get_meal_record_detail IS 'Gets detailed meal record with all recipes for detail view';


-- ================================================
-- Migration Complete!
-- ================================================
-- Next steps:
-- 1. Run this script in Supabase SQL Editor
-- 2. Verify tables created successfully
-- 3. Test RPCs with sample data
-- ================================================
