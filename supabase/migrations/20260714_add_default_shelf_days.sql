alter table public.ingredients
  add column if not exists default_shelf_days integer;

comment on column public.ingredients.default_shelf_days is
  '未開封・冷蔵想定の標準日持ち日数（保守的な値）。nullは目安計算の対象外';
