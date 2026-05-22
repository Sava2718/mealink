-- ================================================
-- Mealink: Meal Records append-only
-- Allow multiple eaten records per day and slot.
-- ================================================

ALTER TABLE public.meal_records
    DROP CONSTRAINT IF EXISTS unique_meal_record,
    DROP CONSTRAINT IF EXISTS meal_records_user_date_slot_key;

CREATE INDEX IF NOT EXISTS idx_meal_records_user_date_slot_created
ON public.meal_records(user_id, record_date DESC, meal_slot, created_at DESC);

DROP FUNCTION IF EXISTS public.rpc_record_meal(DATE, TEXT);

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
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_meal_slot NOT IN ('breakfast', 'lunch', 'dinner', 'snack') THEN
        RAISE EXCEPTION 'Invalid meal_slot: %', p_meal_slot;
    END IF;

    SELECT id INTO v_plan_id
    FROM public.daily_plans
    WHERE user_id = v_user_id
      AND plan_date = p_plan_date
      AND meal_slot::TEXT = p_meal_slot
    LIMIT 1;

    IF v_plan_id IS NULL THEN
        RAISE EXCEPTION 'No meal plan found for date % and slot %', p_plan_date, p_meal_slot;
    END IF;

    INSERT INTO public.meal_records (user_id, record_date, meal_slot, daily_plan_id)
    VALUES (v_user_id, p_plan_date, p_meal_slot, v_plan_id)
    RETURNING id INTO v_record_id;

    FOR v_recipe IN
        SELECT recipe_id, sort_order
        FROM public.daily_plan_recipes
        WHERE daily_plan_id = v_plan_id
        ORDER BY sort_order
    LOOP
        INSERT INTO public.meal_record_recipes (meal_record_id, recipe_id, sort_order)
        VALUES (v_record_id, v_recipe.recipe_id, v_recipe.sort_order);
    END LOOP;

    RETURN v_record_id;
END;
$$;

COMMENT ON FUNCTION public.rpc_record_meal IS 'Appends a completed meal record by copying recipes from a daily plan';
