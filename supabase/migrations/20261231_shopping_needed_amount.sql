-- 買い物リストに、レシピで必要な量を残す列を足す（実行済み（2026-12-31））
-- quantity / unit は買う量（1パック）、needed_quantity / needed_unit はレシピの不足量（150g）。手動で足した項目は null
-- 冪等: 列が既にあれば何もしない。既存の行は変わらない
alter table public.shopping_list_items
  add column if not exists needed_quantity numeric,
  add column if not exists needed_unit text;

-- API のスキーマキャッシュを更新する（しないと新しい列への書き込みが失敗する）
notify pgrst, 'reload schema';
