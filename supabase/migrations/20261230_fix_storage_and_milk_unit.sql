-- storage_type 英語統一と牛乳等の「本」単位対応（2026-12-30、冪等）
--
-- 背景（Supabase実データ確認 2026-12-30）:
-- - ingredients.storage_type の既存値は英語（fridge 107 / pantry 32）。
--   日本語値（冷蔵 10 / 常温 6 / 野菜室 1）は
--   20261230_ingredient_unit_basis.sql が NULL 行に入れたもので混在している。
-- - 牛乳は unit=パック / base_unit=ml / standard_amount=1000 だが、
--   在庫行が quantity=1, unit=本 で入っており、換算表に「本」が無いため
--   調理時に消費できなかった（「単位が合わないので消費していません」）。
-- - category の既存 taxonomy は
--   野菜 / 肉類 / 調味料 / 魚介類 / 卵・乳製品 / 主食・粉類 / 加工食品 /
--   その他 / 果物 / 飲み物。これを正とし、改名はしない。

-- 1) storage_type を英語に統一する（既存の fridge / pantry はそのまま）
update public.ingredients
set storage_type = case storage_type
  when '冷蔵' then 'fridge'
  when '冷凍' then 'freezer'
  when '常温' then 'pantry'
  when '野菜室' then 'fridge'  -- 既存 taxonomy に野菜室が無いため fridge に寄せる
  else storage_type
end
where storage_type in ('冷蔵', '冷凍', '常温', '野菜室');

-- 2) パック売りの液体食材は在庫が「本」で入っていても引けるようにする
--    sub_unit='本', sub_unit_amount=1（1本 = 1パック）。
--    既に sub_unit がある食材は上書きしない。
update public.ingredients
set sub_unit = '本',
    sub_unit_amount = 1
where unit = 'パック'
  and base_unit = 'ml'
  and sub_unit is null;

-- 3) category は既存 taxonomy を正とし、NULL のみ その他 で埋める（改名しない）
update public.ingredients
set category = 'その他'
where category is null;

-- 検証クエリ（実行後に確認用）:
-- select storage_type, count(*) from public.ingredients group by storage_type order by 2 desc;
-- select name, unit, base_unit, standard_amount, sub_unit, sub_unit_amount
--   from public.ingredients where unit = 'パック' and base_unit = 'ml';
-- select category, count(*) from public.ingredients group by category order by 2 desc;
