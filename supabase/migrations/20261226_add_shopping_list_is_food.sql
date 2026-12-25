-- 買い物リスト項目の食品／非食品区分（追加時にユーザーが選択。デフォルトは食品）
-- null は未設定（旧データ・レシピ不足からの自動生成）で、仕分け時は
-- ユーザー辞書（user_item_dictionary）→食材マスタ一致の順で判定する
alter table public.shopping_list_items
  add column if not exists is_food boolean;
