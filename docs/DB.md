# mealink DB テーブル構成

正確なスキーマ定義は `supabase/migrations/` を正とする。この文書はテーブル構成の概要だけを書く。
カラムの追加・変更は migrations で行い、ここには推測で書かない。

## テーブル一覧

| テーブル | 役割 |
|---|---|
| `profiles` | ユーザープロフィール。オンボーディング完了状態（`onboarded_at`）を持つ |
| `ingredients` | 食材マスタ + ユーザー固有食材 |
| `inventory` | ユーザーの在庫 |
| `recipes` | レシピ（マスタ + ユーザー作成） |
| `recipe_ingredients` | レシピ材料（中間テーブル） |
| `recipe_steps` | レシピ手順 |
| `my_recipes` | ユーザーの編集済みレシピ（材料・自分用メモ）。マスタは汚染しない |
| `favorites` | お気に入りレシピ |
| `shopping_list_items` | 買い物リスト項目（TODO + 食材紐づけ） |
| `cooking_events` | 調理履歴 |
| `meal_records` | 食事記録（食べたカレンダーの起点） |
| `meal_record_recipes` | 食事記録とレシピの中間テーブル |
| `leftover_stock` | 作り置き残量 |
| `daily_plans` | 日次献立計画 |
| `daily_plan_recipes` | 日次献立計画とレシピの中間テーブル |
| `travel_trips` / `travel_pins` | 旅行関連（詳細は migrations 参照） |

ビュー: `v_recipe_summary`、`v_recipe_requirements_with_stock`（レシピ提案・不足食材計算用）

## 主要テーブルのカラム

### recipes

| カラム | 型 | 備考 |
|---|---|---|
| `id` | uuid | PK、`gen_random_uuid()` |
| `name` | text | 料理名 |
| `description` | text | 紹介文 |
| `cook_time` | integer | 調理時間（分） |
| `servings` | integer | 人分 |
| `cuisine` | text | 例: `japanese` / `western` / `chinese` / `korean` / `ethnic` |
| `category` | text | 例: `main` / `side` / `soup` / `donburi` / `noodle` / `pasta` / `salad` / `breakfast` |
| `difficulty` | text | 例: `easy` |
| `name_kana` | text | 読み仮名 |
| `scope` | text | `master` 等。マスタレシピは直接編集しない |
| `owner_user_id` | uuid | ユーザー作成レシピの所有者 |
| `photo_url` / `thumb_url` | text | 画像 URL |
| `created_at` | timestamptz | |

### recipe_ingredients

| カラム | 型 | 備考 |
|---|---|---|
| `id` | uuid | PK |
| `recipe_id` | uuid | `recipes.id` |
| `ingredient_id` | uuid | `ingredients.id` |
| `amount` | numeric | 分量（1 人分）。適量表記では null になり得る |
| `unit` | text | 単位（`g` / `個` / `本` 等）。null になり得るため、読む側は「適量」等にフォールバックする |
| `note` | text | 補足（例: `切り身`） |
| `created_at` | timestamptz | |

並び順カラムはない。

### recipe_steps

| カラム | 型 | 備考 |
|---|---|---|
| `id` | uuid | PK |
| `recipe_id` | uuid | `recipes.id` |
| `step_number` | integer | 手順番号 |
| `title` | text | 手順の見出し |
| `description` | text | 手順文 |
| `duration_seconds` | integer | 所要時間（任意） |
| `tips` | text | コツ（任意） |
| `created_at` | timestamptz | |

### ingredients

| カラム | 型 | 備考 |
|---|---|---|
| `id` | uuid | PK |
| `name` | text | 食材名 |
| `category` | text | 分類 |
| `unit` | text | 標準単位 |
| `normalized_name` | text | 表記揺れ検索用の正規化名 |
| `name_kana` / `name_kana_plain` | text | 読み仮名（検索用） |
| `storage_type` | text | 保存場所の種別 |
| `default_shelf_life_days` / `default_shelf_days` | integer | 標準日持ち日数（Freshness Engine が使う） |
| `icon_emoji` | text | アイコン |
| `scope` | enum | `master` / ユーザー固有 |
| `status` | enum | `active` 等 |
| `owner_user_id` | uuid | ユーザー固有食材の所有者 |
| `merged_into_id` | uuid | 統合先食材（名寄せ用） |
| `created_at` | timestamptz | |

### その他

`profiles` / `inventory` / `my_recipes` / `shopping_list_items` / `cooking_events` / `meal_records` / `leftover_stock` / `daily_plans` 等のカラム定義は migrations を正とする。
`shopping_list_items` は `ingredient_id` の有無で食材／非食材を区別し、`checked_at` / `added_to_inventory_at` / `sort_order` を持つ（仕様は [requirements.md](requirements.md) 4.3 参照）。

## 原則

- ユーザーデータのアクセス制御は RLS で行う
- マスタデータ（`scope=master` のレシピ・食材）はユーザー操作で直接書き換えない。ユーザー編集は `my_recipes` 等のユーザー側テーブルに保持する
- スキーマ変更は `supabase/migrations/` に SQL を追加して適用する。この文書と食い違ったら migrations が正
