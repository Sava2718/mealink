-- 不要カラムの整理（2026-12-31 棚卸し）
--
-- 【実行前確認事項】破壊的変更（drop column）を含む。実行前に必ず確認すること:
--   1. Supabase ダッシュボードでバックアップ／復旧手段があること
--      （Database > Backups。無料プラン等で自動バックアップが無い場合は
--       対象テーブルの CSV エクスポートを先に取る）
--   2. 末尾コメントの依存確認クエリで、ビュー・RPC（関数）が
--      削除対象カラムを参照していないこと。参照があれば先にそちらを直す
--   3. アプリの最新コード（checked_at / sort_order 等を使う現行コード）が
--      配布済みであること。旧コードは shopping_list_items.checked を読まないため
--      問題ないが、逆に本SQL未実行の間は買い物リスト取得が失敗し得る
--
-- 棚卸しの根拠（コード参照の洗い出しは docs/DB.md）:
--   - ingredients.default_shelf_life_days: コード未参照。
--     標準日持ち日数は default_shelf_days が正（FreshnessEstimator が使用）。
--     default_shelf_days が NULL で旧カラムにだけ値がある行は先に寄せる
--   - shopping_list_items.checked: コード未参照。チェック状態は
--     checked_at（コードが読み書きするが実テーブルに無い）へ移行する
--   - shopping_list_items.storage_type: コード未参照。保存場所は
--     ingredients.storage_type（マスタ）と inventory.location で管理する
--   - あわせて、コードが参照するのに実テーブルに無い
--     checked_at / added_to_inventory_at / sort_order / is_food を追加する
--     （is_food は 20261226_add_shopping_list_is_food.sql の内容を含むため、
--       本SQLを実行すればそちらは実行不要）
--
-- 冪等: 再実行しても壊れない（add/drop は if exists / if not exists、
-- 移行 UPDATE は移行元カラムがある場合のみ実行する）。

-- ============================================================
-- 1) shopping_list_items: コードが使うカラムを追加し、checked を移行
-- ============================================================
alter table public.shopping_list_items
  add column if not exists checked_at timestamptz,
  add column if not exists added_to_inventory_at timestamptz,
  add column if not exists sort_order integer,
  add column if not exists is_food boolean;

-- checked = true の行は checked_at に移す（時刻は updated_at → created_at → now()）
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'shopping_list_items'
      and column_name = 'checked'
  ) then
    execute $sql$
      update public.shopping_list_items
      set checked_at = coalesce(updated_at, created_at, now())
      where checked is true and checked_at is null
    $sql$;
  end if;
end $$;

-- sort_order 未設定行に作成順の初期値を入れる（アプリは 1024 刻みで管理）
update public.shopping_list_items s
set sort_order = ranked.rn * 1024
from (
  select id, row_number() over (partition by user_id order by created_at, id) as rn
  from public.shopping_list_items
  where sort_order is null
) ranked
where s.id = ranked.id and s.sort_order is null;

-- ============================================================
-- 2) ingredients: 日持ち日数を default_shelf_days に寄せる
-- ============================================================
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'ingredients'
      and column_name = 'default_shelf_life_days'
  ) then
    execute $sql$
      update public.ingredients
      set default_shelf_days = default_shelf_life_days
      where default_shelf_days is null
        and default_shelf_life_days is not null
    $sql$;
  end if;
end $$;

-- ============================================================
-- 3) 不要カラムを削除
-- ============================================================
alter table public.ingredients
  drop column if exists default_shelf_life_days;

alter table public.shopping_list_items
  drop column if exists checked,
  drop column if exists storage_type;

-- ============================================================
-- 検証・依存確認クエリ（実行前後に手で確認する）
-- ============================================================
-- [実行前] ビューが削除対象カラムを参照していないか（0件が期待値）:
-- select viewname, definition from pg_views
-- where schemaname = 'public'
--   and (definition ilike '%default_shelf_life_days%'
--        or definition ilike '%shopping_list_items%checked%'
--        or definition ilike '%shopping_list_items%storage_type%');
--
-- [実行前] RPC・関数が削除対象カラムを参照していないか（0件が期待値）:
-- select proname from pg_proc p
-- join pg_namespace n on n.oid = p.pronamespace
-- where n.nspname = 'public'
--   and (p.prosrc ilike '%default_shelf_life_days%'
--        or p.prosrc ilike '%shopping_list_items%');
--   ※ shopping_list_items に触る関数があれば、checked / storage_type を
--     読んでいないか定義を目視確認する
--
-- [実行前] 移行で値が変わる行の確認:
-- select count(*) from public.ingredients
-- where default_shelf_days is null and default_shelf_life_days is not null;
-- select count(*) from public.shopping_list_items where checked is true;
--
-- [実行後] カラム一覧の再確認（docs/DB.md と突き合わせる）:
-- select table_name, column_name, data_type, is_nullable
-- from information_schema.columns
-- where table_schema = 'public'
-- order by table_name, ordinal_position;
--
-- [実行後] 買い物リストの移行結果:
-- select count(*) filter (where checked_at is not null) as checked_rows,
--        count(*) filter (where sort_order is null) as sort_null_rows,
--        count(*) as total
-- from public.shopping_list_items;
--
-- [参考] コード未参照テーブルの行数確認（travel 系はコード参照なし。
-- 行が無ければテーブルごと削除を検討する。削除は本SQLに含めていない）:
-- select 'travel_trips' as t, count(*) from public.travel_trips
-- union all select 'travel_pins', count(*) from public.travel_pins;
