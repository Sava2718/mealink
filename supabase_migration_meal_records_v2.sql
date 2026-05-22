-- ================================================
-- Mealink: Meal Records v2
-- meal_records-first calendar/detail RPCs
-- ================================================

ALTER TABLE public.meal_records
    ADD COLUMN IF NOT EXISTS cooking_event_id UUID REFERENCES public.cooking_events(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS consumed_percent NUMERIC CHECK (consumed_percent IS NULL OR (consumed_percent >= 0 AND consumed_percent <= 100)),
    ADD COLUMN IF NOT EXISTS free_text TEXT;

COMMENT ON COLUMN public.meal_records.cooking_event_id IS 'Reference to the cooking event whose dish was eaten';
COMMENT ON COLUMN public.meal_records.consumed_percent IS 'How much of the cooked dish was eaten (0-100)';
COMMENT ON COLUMN public.meal_records.free_text IS 'For non-cooked meals (eating out, convenience store, etc)';

UPDATE public.meal_records
SET free_text = notes
WHERE free_text IS NULL
  AND notes IS NOT NULL
  AND cooking_event_id IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM public.meal_record_recipes mrr
      WHERE mrr.meal_record_id = meal_records.id
  );

DROP FUNCTION IF EXISTS public.rpc_get_meal_calendar(DATE, DATE, TEXT);
DROP FUNCTION IF EXISTS public.rpc_get_meal_record_detail(DATE, TEXT);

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
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_user_id UUID;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_meal_slot IS NOT NULL AND p_meal_slot NOT IN ('breakfast', 'lunch', 'dinner', 'snack') THEN
        RAISE EXCEPTION 'Invalid meal_slot: %', p_meal_slot;
    END IF;

    RETURN QUERY
    WITH meal_records_in_range AS (
        SELECT
            mr.id,
            mr.record_date,
            mr.meal_slot::TEXT AS meal_slot,
            mr.cooking_event_id,
            mr.consumed_percent,
            mr.free_text,
            mr.notes
        FROM public.meal_records mr
        WHERE mr.user_id = v_user_id
          AND mr.record_date BETWEEN p_start_date AND p_end_date
          AND (p_meal_slot IS NULL OR mr.meal_slot::TEXT = p_meal_slot)
    ),
    record_recipes AS (
        SELECT
            mrr.meal_record_id,
            mrr.recipe_id,
            mrr.sort_order,
            r.name AS recipe_name,
            r.photo_url
        FROM public.meal_record_recipes mrr
        INNER JOIN public.recipes r ON r.id = mrr.recipe_id
        WHERE mrr.meal_record_id IN (SELECT id FROM meal_records_in_range)
    ),
    aggregated_records AS (
        SELECT
            mr.id AS record_id,
            mr.record_date,
            mr.meal_slot,
            mr.cooking_event_id,
            mr.consumed_percent,
            mr.free_text,
            mr.notes,
            ce.title AS cooking_event_title,
            COUNT(rr.recipe_id)::INT AS recipe_count,
            COALESCE(ARRAY_AGG(rr.recipe_id ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_id IS NOT NULL), ARRAY[]::UUID[]) AS recipe_ids,
            COALESCE(ARRAY_AGG(rr.recipe_name ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_name IS NOT NULL), ARRAY[]::TEXT[]) AS recipe_names,
            (ARRAY_AGG(rr.recipe_id ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_id IS NOT NULL))[1] AS first_recipe_id,
            (ARRAY_AGG(rr.recipe_name ORDER BY rr.sort_order) FILTER (WHERE rr.recipe_name IS NOT NULL))[1] AS first_recipe_name,
            (ARRAY_AGG(rr.photo_url ORDER BY rr.sort_order) FILTER (WHERE rr.photo_url IS NOT NULL))[1] AS first_recipe_photo_url
        FROM meal_records_in_range mr
        LEFT JOIN record_recipes rr ON rr.meal_record_id = mr.id
        LEFT JOIN public.cooking_events ce ON ce.id = mr.cooking_event_id
        GROUP BY
            mr.id,
            mr.record_date,
            mr.meal_slot,
            mr.cooking_event_id,
            mr.consumed_percent,
            mr.free_text,
            mr.notes,
            ce.title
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
        ar.recipe_names,
        ar.cooking_event_id,
        ar.consumed_percent,
        ar.free_text,
        COALESCE(ar.free_text, ar.cooking_event_title, ar.first_recipe_name, ar.notes) AS display_title,
        CASE
            WHEN ar.free_text IS NOT NULL THEN 'free_text'
            WHEN ar.cooking_event_id IS NOT NULL THEN 'cooking_event'
            WHEN ar.recipe_count > 0 THEN 'recipe'
            ELSE 'note'
        END AS source_type
    FROM aggregated_records ar
    ORDER BY ar.record_date DESC, ar.meal_slot;
END;
$$;

COMMENT ON FUNCTION public.rpc_get_meal_calendar IS 'Fetches meal_records-first calendar data including free text, cooking events, consumed percent, and recipe links';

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
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_user_id UUID;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_meal_slot IS NOT NULL AND p_meal_slot NOT IN ('breakfast', 'lunch', 'dinner', 'snack') THEN
        RAISE EXCEPTION 'Invalid meal_slot: %', p_meal_slot;
    END IF;

    RETURN QUERY
    SELECT
        mr.id AS record_id,
        mr.record_date,
        mr.meal_slot::TEXT AS meal_slot,
        mr.notes,
        mr.cooking_event_id,
        mr.consumed_percent,
        mr.free_text,
        COALESCE(mr.free_text, ce.title, r.name, mr.notes) AS display_title,
        CASE
            WHEN mr.free_text IS NOT NULL THEN 'free_text'
            WHEN mr.cooking_event_id IS NOT NULL THEN 'cooking_event'
            WHEN r.id IS NOT NULL THEN 'recipe'
            ELSE 'note'
        END AS source_type,
        r.id AS recipe_id,
        r.name AS recipe_name,
        r.photo_url AS recipe_photo_url,
        r.cook_time,
        r.servings,
        COALESCE(mrr.sort_order, 0)::INT AS sort_order
    FROM public.meal_records mr
    LEFT JOIN public.meal_record_recipes mrr ON mrr.meal_record_id = mr.id
    LEFT JOIN public.recipes r ON r.id = mrr.recipe_id
    LEFT JOIN public.cooking_events ce ON ce.id = mr.cooking_event_id
    WHERE mr.user_id = v_user_id
      AND mr.record_date = p_record_date
      AND (p_meal_slot IS NULL OR mr.meal_slot::TEXT = p_meal_slot)
    ORDER BY mr.meal_slot, COALESCE(mrr.sort_order, 0);
END;
$$;

COMMENT ON FUNCTION public.rpc_get_meal_record_detail IS 'Gets meal_records-first daily details including recipe, cooking-event, and free-text records';
