# mealink DB テーブル構成

2026-12-30 に Supabase 実データ（プロジェクト `qokfcspctxftspiyzgpb`）で確認した内容を正とする。
カラム一覧は実テーブルから取得したもので、型・制約は未確認のものは書かない。
カラムの追加・変更は `supabase/migrations/` の SQL で行い、適用したらこの文書も実データに合わせて更新する。

## テーブル一覧

| テーブル | 役割 |
|---|---|
| `profiles` | ユーザープロフィール（カラム未確認） |
| `ingredients` | 食材マスタ + ユーザー固有食材 |
| `inventory` | ユーザーの在庫 |
| `recipes` | レシピ（マスタ + ユーザー作成） |
| `recipe_ingredients` | レシピ材料（中間テーブル） |
| `recipe_steps` | レシピ手順（カラム未確認） |
| `my_recipes` | ユーザーの編集済みレシピ（材料・自分用メモ）。マスタは汚染しない |
| `favorites` | お気に入りレシピ（カラム未確認） |
| `shopping_list_items` | 買い物リスト項目（TODO + 食材紐づけ） |
| `cooking_events` | 調理履歴（カラム未確認） |
| `meal_records` | 食事記録（カラム未確認） |
| `meal_record_recipes` | 食事記録とレシピの中間テーブル（カラム未確認） |
| `leftover_stock` | 作り置き残量（カラム未確認） |
| `daily_plans` | 日次献立計画（カラム未確認） |
| `daily_plan_recipes` | 日次献立計画とレシピの中間テーブル（カラム未確認） |
| `travel_trips` / `travel_pins` | 旅行関連（カラム未確認） |

ビュー: `v_recipe_summary`、`v_recipe_requirements_with_stock`（レシピ提案・不足食材計算用）

## 主要テーブルのカラム（実データ確認済み）

### ingredients

カラム: `id`, `name`, `category`, `unit`, `created_at`, `normalized_name`, `scope`, `status`,
`owner_user_id`, `merged_into_id`, `name_kana`, `storage_type`, `default_shelf_life_days`,
`icon_emoji`, `name_kana_plain`, `default_shelf_days`, `base_unit`, `standard_amount`,
`sub_unit`, `sub_unit_amount`

| カラム | 備考 |
|---|---|
| `name` | 食材名（表示名） |
| `category` | 分類。既存 taxonomy は `野菜` / `肉類` / `調味料` / `魚介類` / `卵・乳製品` / `主食・粉類` / `加工食品` / `その他` / `果物` / `飲み物`（2026-12-30 時点で合計156件 = master 150 + user 6）。改名しない |
| `unit` | メイン単位（表示・在庫の単位。例: 牛乳=パック、豆腐=丁、卵=個） |
| `base_unit` | 換算の物差し。`g` / `ml` / `個` のどれか |
| `standard_amount` | `unit` 1つあたりの `base_unit` 量（約の標準値。例: 牛乳1パック=1000ml、卵1個=約80g） |
| `sub_unit` | 買い物単位（該当食材のみ。例: 卵=パック、牛乳=本） |
| `sub_unit_amount` | `sub_unit` 1つあたりの `unit` 量（例: 卵1パック=10個、牛乳1本=1パック） |
| `normalized_name` | 重複チェック・検索用の正規化名（trim + lowercase）。表示には使わない |
| `name_kana` / `name_kana_plain` | 読み仮名（検索用）。ひらがな表記に統一。`_plain` は濁音を清音化したもの |
| `storage_type` | 保存場所の種別。**英語で管理**する: `fridge` / `pantry` / `freezer`（2026-12-30 時点の分布は fridge 107 / pantry 32、残りは日本語値が混在し `20261230_fix_storage_and_milk_unit.sql` で英語に統一する） |
| `default_shelf_life_days` / `default_shelf_days` | 標準日持ち日数（Freshness Engine が使う） |
| `icon_emoji` | アイコン |
| `scope` | `master` / `user`（ユーザー固有） |
| `status` | `active` / `pending` 等 |
| `owner_user_id` | ユーザー固有食材の所有者 |
| `merged_into_id` | 統合先食材（名寄せ用） |

2026-12-30 時点で `unit` / `base_unit` / `standard_amount` / `storage_type` の NULL は 0 件。

### inventory

カラム: `id`, `user_id`, `ingredients_id`, `quantity`, `unit`, `expires_at`, `updated_at`,
`location`, `purchased_at`

- `ingredients_id` が `ingredients.id` を指す（単数形の `ingredient_id` ではない）
- `location` は保存場所の表示値（例: `冷蔵`）。`ingredients.storage_type`（英語）とは別管理
- 在庫行の `unit` は食材のメイン単位と違うことがある（例: 牛乳の在庫が `本`）。
  消費計算は単位基盤で換算する

### recipes

カラム: `id`, `name`, `description`, `cook_time`, `servings`, `created_at`, `cuisine`,
`scope`, `owner_user_id`, `photo_url`, `name_kana`, `category`, `difficulty`, `thumb_url`

- `name_kana` はひらがな表記に統一する
- マスタレシピ（`scope=master`）は直接編集しない

### recipe_ingredients

カラム: `id`, `recipe_id`, `ingredient_id`, `unit`, `created_at`, `amount`, `note`

- `amount` は分量。適量表記では null になり得る。`unit` も null になり得るため、
  読む側は「適量」等にフォールバックする
- 並び順カラムはない

### my_recipes

カラム: `id`, `user_id`, `source_recipe_id`, `title`, `servings`, `ingredients`, `notes`,
`created_at`, `updated_at`, `steps`

- `steps` はマイグレーション `20261226_add_my_recipe_steps.sql` で追加済み（実カラムあり）

### shopping_list_items

カラム: `id`, `user_id`, `ingredient_id`, `name`, `quantity`, `unit`, `source`,
`source_recipe_id`, `checked`, `created_at`, `updated_at`, `storage_type`

- チェック状態は `checked`（boolean）で持つ。`checked_at` / `added_to_inventory_at` /
  `sort_order` というカラムは**無い**
- `is_food` カラムも**無い**。マイグレーション
  `20261226_add_shopping_list_is_food.sql` は未実行（2026-12-30 確認）。
  実行するまでは食品／非食品の判定はユーザー辞書のみで行う
- `ingredient_id` の有無で食材／非食材を区別する

## ingredients の名前まわりとユーザー登録

- `name` は表示名。`normalized_name` は重複チェックと検索の照合キーで、現行は trim + lowercase（表記揺れの吸収は検索側の `ingredientMatchKey()` と `name_kana` / `name_kana_plain` が担う）
- `name_kana` はひらがな表記に統一する
- ユーザー個人登録（`insertUserIngredient`）は `scope=user` / `status=pending` / `owner_user_id` 付きで作成し、`category=その他` / `unit=個` / `base_unit=個` / `standard_amount=1` / `storage_type=fridge` をデフォルトで入れる。名前がかなのみなら `name_kana` にひらがな化して入れる（漢字の読みは推測しない）。同一ユーザーの `normalized_name` 一致は重複として既存行を返す
- 単位換算の経路は `sub_unit` →(`sub_unit_amount`) `unit` →(`standard_amount`) `base_unit`。全食材共通の換算（kg↔g、L↔ml、大さじ=15ml、小さじ=5ml）と、パック売り液体の `本`=1パックのエイリアスはコード側（`UnitConverter`）の定数

## 原則

- ユーザーデータのアクセス制御は RLS で行う
- マスタデータ（`scope=master` のレシピ・食材）はユーザー操作で直接書き換えない。ユーザー編集は `my_recipes` 等のユーザー側テーブルに保持する
- スキーマ変更は `supabase/migrations/` に SQL を追加して適用する。既存データの値の形式（`storage_type` の英語表記、category の taxonomy 等）を実データで確認してから触る。この文書と実データが食い違ったら実データが正
