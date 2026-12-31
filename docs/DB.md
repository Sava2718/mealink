# mealink DB テーブル構成とカラム棚卸し

2026-12-30 に Supabase 実データ（プロジェクト `qokfcspctxftspiyzgpb`）で確認したカラムと、
2026-12-31 にコード全体（`mealink/` 配下 Swift 66ファイル）の参照を洗い出した結果を正とする。
カラムの追加・変更は `supabase/migrations/` の SQL で行い、適用したらこの文書も実データに合わせて更新する。

凡例（要否）:

- **必須**: コードが読み書きする、または RLS・主キー・外部キーとして要る
- **保持**: コード未参照だが、コンテンツ資産・監査・将来用途として残す（削除しない判断）
- **削除予定**: 不要と判断し、マイグレーションで落とす
- 必須: コードが参照するのに実テーブルに無い。マイグレーションで足す

## テーブル一覧

| テーブル | 役割 | カラム確認 |
|---|---|---|
| `profiles` | ユーザープロフィール・オンボーディング完了状態 | コードから推定 |
| `ingredients` | 食材マスタ + ユーザー固有食材 | 実データ確認済み（20列） |
| `inventory` | ユーザーの在庫 | 実データ確認済み（9列） |
| `recipes` | レシピ（マスタ + ユーザー作成） | 実データ確認済み（14列） |
| `recipe_ingredients` | レシピ材料（中間テーブル） | 実データ確認済み（7列） |
| `recipe_steps` | レシピ手順 | コードから推定 |
| `my_recipes` | ユーザーの編集済みレシピ。マスタは汚染しない | 実データ確認済み（10列） |
| `favorites` | お気に入りレシピ | コードから推定 |
| `shopping_list_items` | 買い物リスト項目（TODO + 食材紐づけ） | 実データ確認済み（12列） |
| `user_item_dictionary` | 食品／非食品の仕分け辞書（ユーザーごと） | マイグレーション定義。実行有無は要確認 |
| `cooking_events` | 調理履歴 | コードから推定 |
| `meal_records` | 食事記録 | コードから推定 |
| `meal_record_recipes` | 食事記録とレシピの中間テーブル | コードから推定 |
| `leftover_stock` | 作り置き残量 | コードから推定 |
| `daily_plans` | 日次献立計画 | コードから推定 |
| `daily_plan_recipes` | 日次献立計画とレシピの中間テーブル | RPC 経由のみ。カラム未確認 |

ビュー: `v_recipe_summary`、`v_recipe_requirements_with_stock`（レシピ提案・不足食材計算用。定義は `20261231_seasoning_tiers_and_basic_set.sql`。換算は関数 `ingredient_base_per_unit` で、`UnitConverter` と規則を揃える。片方を変えたらもう片方も直す）
RPC: `rpc_recipe_summary`、`rpc_recipe_requirements`、`rpc_today_dinner_recipes`、
`rpc_add_recipe_to_today_dinner`、`rpc_remove_recipe_from_today_dinner`、
`rpc_replace_recipe_in_today_dinner`、`rpc_record_meal`、`rpc_get_meal_calendar`、
`rpc_get_meal_record_detail`（定義は DB 側のみ。リポジトリに無い）

## 実データ確認済みテーブル

### ingredients（19列）

| カラム | 何に使われているか | 要否 |
|---|---|---|
| `id` | 主キー。在庫・レシピ材料からの参照先 | 必須 |
| `name` | 表示名。検索・サジェスト表示（`SupabaseInventoryRepository`） | 必須 |
| `category` | 分類表示・絵文字・並び順（`DataProvider`、`InventoryView`）。既存 taxonomy は `野菜` / `肉類` / `調味料` / `魚介類` / `卵・乳製品` / `主食・粉類` / `加工食品` / `その他` / `果物` / `飲み物`（2026-12-30 時点で合計156件 = master 150 + user 6）。改名しない | 必須 |
| `unit` | メイン単位（レシピ・在庫の単位。牛乳=パック、豆腐=丁、卵=個）。サジェスト・消費換算（`InventoryDeductionService`） | 必須 |
| `created_at` | コード未参照。監査用 | 保持 |
| `normalized_name` | 重複チェック・検索キー（trim + lowercase）。表示には使わない（`SupabaseInventoryRepository`） | 必須 |
| `scope` | `master` / `user`。検索の絞り込み条件 | 必須 |
| `status` | `active` / `pending`。検索の絞り込み条件 | 必須 |
| `owner_user_id` | ユーザー固有食材の所有者。絞り込み・登録 | 必須 |
| `merged_into_id` | コード未参照。名寄せ（統合先）用に用意された列。値が入っている行があるか要確認 | 保持（要確認） |
| `name_kana` | 読み仮名（ひらがな統一）。検索・一致判定 | 必須 |
| `storage_type` | 保存場所の種別。**英語で管理**: `fridge` / `pantry` / `freezer`。買い物完了時に在庫の `location` を決める（`ShoppingListRepository.addItemToInventory`） | 必須 |
| `icon_emoji` | コード未参照（絵文字は `DataProvider.emojiFor` が category から決めている）。マスタ資産として残すか、表示に使うか要判断 | 保持（要確認） |
| `name_kana_plain` | 濁音を清音化した検索用読み（`searchIngredients` の `ilike` 条件） | 必須 |
| `default_shelf_days` | 標準日持ち日数。購入日 + この日数で鮮度推定（`DataProvider` → `FreshnessEstimator`） | 必須 |
| `base_unit` | 換算の物差し（`g` / `ml` / `個`）。消費換算 | 必須 |
| `standard_amount` | `unit` 1つあたりの `base_unit` 量（牛乳1パック=1000ml、卵1個=約80g）。消費換算 | 必須 |
| `sub_unit` | 買う時の単位（卵=パック、豚こま切れ肉=パック）。`unit` より小さい単位は入れない。空なら `unit` のまま買う。買い物リストの単位・消費換算 | 必須 |
| `sub_unit_amount` | `sub_unit` 1つあたりの `unit` 量（卵1パック=10個、鶏手羽元1パック=8本、豚こま切れ肉1パック=200g）。買い物完了時に在庫の量へ直す時と、消費換算 | 必須 |
| `seasoning_role` | 調味料の役割。`basic`=全ユーザーの在庫に最初から入れる / `key`=無いと「作れない」扱いにする味の決め手 / null=その他。調味料を追加する時に判断して入れる | 必須 |

2026-12-30 時点で `unit` / `base_unit` / `standard_amount` / `storage_type` の NULL は 0 件。

### inventory（9列）

| カラム | 何に使われているか | 要否 |
|---|---|---|
| `id` | 主キー。編集・削除・Undo の対象特定 | 必須 |
| `user_id` | 所有者。RLS と全クエリの絞り込み | 必須 |
| `ingredients_id` | `ingredients.id` への参照（単数形の `ingredient_id` ではない）。join の起点 | 必須 |
| `quantity` | 在庫量。表示・消費減算 | 必須 |
| `unit` | 在庫行の単位。メイン単位と違うことがある（牛乳が `本`）。消費計算は単位基盤で換算 | 必須 |
| `expires_at` | 期限（手入力）。鮮度判定で最優先、消費は古い順 | 必須 |
| `updated_at` | 最近使った食材の並び順（`fetchRecentIngredients`）、編集時に更新 | 必須 |
| `location` | 保存場所の表示値（例: `冷蔵`）。`ingredients.storage_type`（英語）とは別管理。表示・絞り込み・編集 | 必須 |
| `purchased_at` | 購入日。鮮度推定の起点。追加時に当日を入れる。基本調味料の自動投入分は null（期限判定の対象外） | 必須 |

### recipes（14列）

レシピの読み取りは主に RPC（`rpc_recipe_summary` / `rpc_recipe_requirements`）経由で、
テーブルを直接 select するコードは無い。以下は RPC の戻り値と突き合わせた棚卸し。

| カラム | 何に使われているか | 要否 |
|---|---|---|
| `id` | 主キー。RPC 戻り値の `recipe_id` | 必須 |
| `name` | 料理名（RPC の `recipe_name`） | 必須 |
| `description` | コード未参照（RPC 戻り値にも無い）。レシピ紹介文のコンテンツ資産 | 保持 |
| `cook_time` | 調理時間。RPC 経由で表示 | 必須 |
| `servings` | 人分。RPC 経由で表示・調理記録 | 必須 |
| `created_at` | コード未参照。監査用 | 保持 |
| `cuisine` | 料理ジャンル。RPC 経由で表示・絞り込み | 必須 |
| `scope` | `master` / ユーザー作成の区別。コード未参照だがマスタ保護の前提 | 保持 |
| `owner_user_id` | ユーザー作成レシピの所有者。コード未参照 | 保持 |
| `photo_url` | 料理写真。RPC 経由で表示 | 必須 |
| `name_kana` | 読み仮名（ひらがな統一）。検索 | 必須 |
| `category` | 主菜／副菜等の分類。RPC 経由で表示・絞り込み | 必須 |
| `difficulty` | コード未参照（RPC 戻り値にも無い） | 保持（要確認） |
| `thumb_url` | サムネイル。RPC 経由で表示（`photo_url` より優先） | 必須 |

### recipe_ingredients（7列）

読み取りは RPC（`rpc_recipe_requirements`）と、食材→レシピ逆引きの直接 select。

| カラム | 何に使われているか | 要否 |
|---|---|---|
| `id` | 主キー | 必須 |
| `recipe_id` | レシピへの参照。逆引き select | 必須 |
| `ingredient_id` | 食材への参照。逆引きの絞り込み、RPC の不足計算 | 必須 |
| `unit` | 分量の単位。null の場合は「適量」に寄せる | 必須 |
| `created_at` | コード未参照。監査用 | 保持 |
| `amount` | 分量。適量表記では null | 必須 |
| `note` | 補足（例: 切り身）。コード未参照（RPC 戻り値にも無い） | 保持 |

並び順カラムはない。

### my_recipes（10列）

| カラム | 何に使われているか | 要否 |
|---|---|---|
| `id` | 主キー。削除対象の特定 | 必須 |
| `user_id` | 所有者。絞り込み・upsert の競合キー | 必須 |
| `source_recipe_id` | 元レシピ。upsert の競合キー、取得の絞り込み | 必須 |
| `title` | 編集済みレシピ名。一覧表示 | 必須 |
| `servings` | 人分。一覧・再調理 | 必須 |
| `ingredients` | 編集済み材料（jsonb）。保存・復元 | 必須 |
| `notes` | 自分用メモ。保存・表示 | 必須 |
| `created_at` | 一覧の並び順（新しい順） | 必須 |
| `updated_at` | コード未参照（upsert でも書いていない）。DB 側デフォルト／トリガ想定 | 保持 |
| `steps` | 編集済み手順（jsonb）。`20261226_add_my_recipe_steps.sql` で追加済み。保存・復元 | 必須 |

### shopping_list_items（15列、2026-12-31実データ確認済み）

2026-12-31に `20261231_drop_unused_columns.sql` を実行済み。実行前の実テーブルには `checked_at` / `added_to_inventory_at` / `is_food` が既にあり（12/30確認時点の記録と異なる）、`checked` / `storage_type` / `sort_order` は無かった。実行後は下表の `needed_quantity` / `needed_unit` を除く13列（この2列は `20261231_shopping_needed_amount.sql` で追加。`updated_at` は実在しない）。

| カラム | 何に使われているか | 要否 |
|---|---|---|
| `id` | 主キー | 必須 |
| `user_id` | 所有者。絞り込み | 必須 |
| `ingredient_id` | 食材への紐づけ。在庫反映の対象判定 | 必須 |
| `name` | 項目名（フリーテキスト可） | 必須 |
| `quantity` | 買う量 | 必須 |
| `unit` | 買う量の単位（食材マスタの `sub_unit`、空なら `unit`） | 必須 |
| `needed_quantity` | レシピの不足量（150g の 150）。手動追加は null。「150g必要」の表示と、別レシピの不足を足す時に使う | 必須 |
| `needed_unit` | `needed_quantity` の単位 | 必須 |
| `source` | 生成元（`manual` / `recipe_shortage` / `one_more_item`）。表示ラベル | 必須 |
| `source_recipe_id` | 生成元レシピ | 必須 |
| `created_at` | 並び順の第2キー | 必須 |
| `checked_at` | チェック時刻。`isChecked` 判定・更新 | 必須 |
| `added_to_inventory_at` | 在庫追加済み時刻。表示対象の絞り込み・Undo | 必須 |
| `sort_order` | 並び順（1024刻み）。取得の第1キー、並べ替え保存 | 必須 |
| `is_food` | 食品／非食品の区分。仕分け初期値（`20261226_add_shopping_list_is_food.sql` の内容を含む） | 必須 |

## コードから推定したテーブル（実カラム未確認）

以下はコードの select / insert / payload から推定したカラムで、実テーブルとの突き合わせは未実施。
検証クエリは本書末尾と `20261231_drop_unused_columns.sql` のコメント参照。

### profiles（推定5列）

`ProfileRepository` が読み書きする。

| カラム | 用途 | 要否 |
|---|---|---|
| `id` | ユーザーID（auth.users と同一） | 必須 |
| `created_at` / `updated_at` | 監査。`updated_at` はオンボーディング完了時に更新 | 必須 |
| `onboarded_at` | オンボーディング完了判定（`SessionGateView`）。null なら未完了 | 必須 |
| `onboarding_version` | 完了時のガイド版数（現行 `v0.4`） | 必須 |
| `basic_seasonings_seeded_at` | 基本調味料を投入した日時。DBトリガー `trg_seed_basic_seasonings` が書く。値があれば再投入しない | 必須 |

### recipe_steps（推定7列）

`RecipeStepRepository` が `select()`（全列）で読み、`RecipeStep` モデルでデコードする。

| カラム | 用途 | 要否 |
|---|---|---|
| `id` / `recipe_id` | 主キー／レシピへの参照 | 必須 |
| `step_number` | 手順の並び順 | 必須 |
| `title` / `description` | 手順の見出し・本文 | 必須 |
| `duration_seconds` | 所要時間（任意） | 必須 |
| `tips` | コツ（任意） | 必須 |

実テーブルにこれ以外の列があれば未確認。

### favorites（推定3列以上）

`FavoriteRepository` は `user_id` / `source_recipe_id` のみ読み書きする。
モデル `Favorite`（Models.swift）は `id` / `favorited_at` も定義するが未使用。

| カラム | 用途 | 要否 |
|---|---|---|
| `user_id` / `source_recipe_id` | お気に入りの所有者とレシピ。upsert の競合キー | 必須 |
| `id` / `favorited_at` 等 | コード未参照（モデル定義のみ） | 保持（要確認） |

### user_item_dictionary（マイグレーション定義5列）

`20261226_add_user_item_dictionary.sql` の定義。**実行有無は未確認**（コードは失敗時に辞書なしで動く）。

| カラム | 用途 | 要否 |
|---|---|---|
| `user_id` / `normalized_name` | 主キー。認証ユーザーに紐づく仕分け辞書 | 必須 |
| `is_food` | 食品／非食品 | 必須 |
| `ingredient_id` | 紐づけ先食材 | 必須 |
| `updated_at` | 更新時刻 | 必須 |

### cooking_events（推定10列）

書き込みは `InventoryDeductionService` と `LeftoverStockRepository`、
読み取りは `CookingEventRepository`。

| カラム | 用途 | 要否 |
|---|---|---|
| `id` | 主キー。作り置き・食事記録からの参照先 | 必須 |
| `user_id` | 所有者。絞り込み | 必須 |
| `source_recipe_id` | 元レシピ（自由入力の作り置きでは null） | 必須 |
| `title` | 料理名。履歴・作り置き表示 | 必須 |
| `cooked_at` | 調理日時。履歴の並び順・期間絞り込み。書き込み payload に無いため DB デフォルト想定 | 必須 |
| `servings_made` | 作った人分 | 必須 |
| `used_ingredients` | 使った材料のスナップショット（jsonb） | 必須 |
| `was_edited` | 材料を編集したか | 必須 |
| `notes` | メモ | 必須 |
| `created_at` | 監査。読み取りはするが表示未使用 | 保持 |

### meal_records（推定9列）

書き込みは `MealRecordRepository` の直接 insert と RPC `rpc_record_meal`、
読み取りは RPC `rpc_get_meal_calendar` / `rpc_get_meal_record_detail` 経由。
モデル `MealRecord`（Models.swift）の定義も含む。

| カラム | 用途 | 要否 |
|---|---|---|
| `id` | 主キー | 必須 |
| `user_id` | 所有者 | 必須 |
| `record_date` / `meal_slot` | 記録日と食事区分（朝／昼／夕等） | 必須 |
| `daily_plan_id` | 献立計画への参照。コード未参照（モデル定義のみ） | 保持（要確認） |
| `cooking_event_id` | 調理履歴への参照 | 必須 |
| `consumed_percent` | 食べた割合 | 必須 |
| `free_text` | 自由入力の食事名 | 必須 |
| `notes` | メモ。RPC 経由で表示 | 必須 |
| `created_at` / `updated_at` | 監査。コード未参照 | 保持 |

### meal_record_recipes（推定3列以上）

`MealRecordRepository` が insert のみ行う。読み取りは RPC 経由。

| カラム | 用途 | 要否 |
|---|---|---|
| `meal_record_id` / `recipe_id` | 食事記録とレシピの対応 | 必須 |
| `sort_order` | 並び順（現行は常に 0 を書く） | 必須 |

### leftover_stock（推定8列）

`LeftoverStockRepository` が読み書きする。

| カラム | 用途 | 要否 |
|---|---|---|
| `id` | 主キー | 必須 |
| `user_id` | 所有者。絞り込み | 必須 |
| `cooking_event_id` | 元の調理履歴。表示名の join 起点 | 必須 |
| `remaining_ratio` | 残量割合（0〜1）。表示・消費更新・絞り込み | 必須 |
| `best_before` | 食べ切り目安日。並び順・通知 | 必須 |
| `storage_location` | 保存場所の表示値（例: `冷蔵`） | 必須 |
| `notes` | メモ。表示名のフォールバック | 必須 |
| `created_at` | 「何日前に作ったか」表示 | 必須 |
| `updated_at` | 残量更新時に書く。読み取り未使用 | 保持 |

### daily_plans（推定4列以上）

`DailyPlanRepository` が読み書きする（select は `*`）。

| カラム | 用途 | 要否 |
|---|---|---|
| `id` | 主キー | 必須 |
| `user_id` / `plan_date` / `meal_slot` | 所有者・日付・食事区分。upsert の競合キー | 必須 |

レシピとの対応は `daily_plan_recipes` と RPC
（`rpc_add_recipe_to_today_dinner` 等）が担う想定で、カラムは未確認。


## ingredients の名前まわりとユーザー登録

- `name` は表示名。`normalized_name` は重複チェックと検索の照合キーで、現行は trim + lowercase（表記揺れの吸収は検索側の `ingredientMatchKey()` と `name_kana` / `name_kana_plain` が担う）
- `name_kana` はひらがな表記に統一する
- ユーザー個人登録（`insertUserIngredient`）は `scope=user` / `status=pending` / `owner_user_id` 付きで作成し、`category=その他` / `unit=個` / `base_unit=個` / `standard_amount=1` / `storage_type=fridge` をデフォルトで入れる。名前がかなのみなら `name_kana` にひらがな化して入れる（漢字の読みは推測しない）。同一ユーザーの `normalized_name` 一致は重複として既存行を返す
- 単位換算の経路は `sub_unit` →(`sub_unit_amount`) `unit` →(`standard_amount`) `base_unit`。全食材共通の換算（kg↔g、L↔ml、大さじ=15ml、小さじ=5ml）と、パック売り液体の `本`=1パックのエイリアスはコード側（`UnitConverter`）の定数

## 未実行マイグレーションと実行待ち

| SQL | 状態 |
|---|---|
| `20261226_add_my_recipe_steps.sql` | 実行済み（`my_recipes.steps` 実在） |
| `20261226_add_shopping_list_is_food.sql` | 不要（`is_food` 実在を2026-12-31確認） |
| `20261226_add_user_item_dictionary.sql` | 実行済み（テーブル実在を2026-12-31確認） |
| `20261230_ingredient_unit_basis.sql` | 実行済み（単位基盤・実機確認済み） |
| `20261230_name_kana_hiragana.sql` | 実行済み（全件ひらがな化をユーザー確認済み） |
| `20261230_fix_storage_and_milk_unit.sql` | storage_type 英語化はユーザー実施済み。本単位は実機確認済み |
| `20261231_shopping_needed_amount.sql` | 実行済み（2026-12-31。買い物リストに必要量の列を足す） |
| `20261231_purchase_units.sql` | 実行済み（2026-12-31。買う時の単位を食材マスタに入れる。72件更新） |
| `20261231_drop_unused_columns.sql` | 実行済み（2026-12-31。`default_shelf_life_days` 削除、`sort_order` 追加を確認） |
| `20261231_drop_travel_tables.sql` | 実行済み（2026-12-31。0行・コード参照なしの travel_trips / travel_pins を削除） |
| `20261231_add_ingredients_bulk.sql` | 実行済み（2026-12-31。master 150→221） |
| `20261231_add_recipes_bulk.sql` | 実行済み（2026-12-31。master 200→249。酒・油等の調味料材料はマスタ不在で落ちた） |
| `20261231_seasoning_existence_check.sql` | 実行済み（2026-12-31。ビュー/RPCを調味料存在判定に作り替え） |
| `20261231_add_seasonings.sql` | 実行済み（2026-12-31、master食材221→297、調味料カテゴリ113件、酒・油系の材料紐付け99行、材料0件レシピなし） |
| `20261231_add_ingredients_bulk2.sql` | 実行済み（2026-12-31、master食材297→342。しょうゆ・塩・砂糖等の基本調味料を含む45件） |
| `20261231_add_recipes_bulk2.sql` | 実行済み（2026-12-31、masterレシピ249→349。材料967行・手順388行、材料・手順の欠け0件） |
| `20261231_link_missing_seasonings.sql` | 実行済み（2026-12-31、既存244レシピに調味料等860行を紐付け、鶏手羽元・ソーセージの `sub_unit_amount` 修正、グリーンカレーペースト追加でmaster食材342→343） |
| `20261231_fix_units_and_main_ingredients.sql` | 実行済み（2026-12-31。換算できない単位の材料0件、12レシピに主材料13行補完、マスタ7件の基準修正、明太子追加でmaster食材343→344、不足判定ビューに単位換算を追加） |
| `20261231_scope_stock_to_current_user.sql` | 実行済み（2026-12-31。不足判定ビューの在庫集計を `auth.uid()` の本人分に限定） |
| `20261231_unify_today_dinner_shortage.sql` | 実行済み（2026-12-31。`rpc_today_dinner_recipes` の不足数を不足判定ビューから数えるよう変更） |
| `20261231_unspecified_seasoning_shortage.sql` | 実行済み（2026-12-31。「適量」の調味料も在庫に無ければ不足に数える） |
| `20261231_seasoning_tiers_and_basic_set.sql` | 実行済み（2026-12-31。`seasoning_role` 追加、食材がそろえば作れる判定に変更、基本調味料22件を全ユーザーに投入。不足判定ビュー・RPC 3本の最新定義） |
| `20261231_delete_owned_data_with_account.sql` | 実行済み（2026-12-31。`ingredients` / `recipes` の `owner_user_id` に auth.users への外部キー（ON DELETE CASCADE）を追加し、退会済みユーザーの食材4件を削除） |

## 検証クエリ

実カラムの再確認（推定テーブルの突き合わせ用）:

```sql
select table_name, column_name, data_type, is_nullable
from information_schema.columns
where table_schema = 'public'
order by table_name, ordinal_position;
```

保持（要確認）カラムの値の有無:

```sql
select count(*) filter (where merged_into_id is not null) as merged_rows,
       count(*) filter (where icon_emoji is not null) as icon_rows
from public.ingredients;
select count(*) filter (where description is not null) as desc_rows,
       count(*) filter (where difficulty is not null) as difficulty_rows
from public.recipes;
```

## DBに追加する時の条件・要件

マスタ食材・レシピ等をDBに追加する時は、以下を満たすこと（2026-12-31制定。既存データを確認せず触って壊した反省を含む）。

### 追加前の確認

- 既存データがどの値・分類・言語で管理されているか、実データで確認してから触る。NULLを埋める値で既存の語彙と混ぜない。category等の既存taxonomyを勝手に改名しない
- 追加候補が既にマスタにあるか `normalized_name` で照合する。表記ゆれ（料理酒／酒、揚げ油／サラダ油等）は既存名に寄せ、別建てにする場合は理由を候補ドキュメントに残す
- 参照ファイル（単位基盤マッピング等）に名前があることは、実マスタに存在する証明にならない。実データの件数・名前で確認する（2026-12-31: マッピング191件に対し実マスタは150件で、酒・サラダ油・ごま油・オリーブオイルが無くレシピ材料から落ちていた）

### 食材マスタ追加時の必須カラム

`name` / `normalized_name`（表示名と同値、trim+lowercase前提）/ `name_kana`・`name_kana_plain`（ひらがな統一）/ `category`（既存taxonomyから選ぶ）/ `unit`（メイン単位=表示・在庫）/ `base_unit`（換算の物差し g/ml/個）/ `standard_amount`（unit 1つあたりのbase量、約の値）/ `sub_unit`・`sub_unit_amount`（買い物単位がある場合のみ）/ `storage_type`（英語 `fridge`/`pantry`/`freezer`）/ `default_shelf_days`（標準日持ち）/ `scope='master'` / `status='active'`。NULLのまま入れない。

### カテゴリの付け方

- 既存taxonomy（野菜/肉類/調味料/魚介類/卵・乳製品/主食・粉類/加工食品/その他/果物/飲み物 等）から選ぶ。新カテゴリは作らない（作る場合はユーザー判断）
- **調味料は category='調味料' で判定する。名前判定はしない**（2026-12-31決定。酒・油等もカテゴリを調味料にして対応する）
- 調味料の方針: 残量管理せず、在庫にあるかだけを見る。無くても「作れる（○○なし）」とし、`seasoning_role='key'` の味の決め手だけ不足扱いにする。詳細は requirements.md 4.2

### SQLの書き方

- `supabase/migrations/YYYYMMDD_<内容>.sql` に置き、冪等にする（同名master・既存の組み合わせはスキップ、再実行可能）
- レシピ材料の `unit` は、その食材の `unit` / `base_unit` / `sub_unit` のいずれか（ml基準なら大さじ・小さじも可）にする。玉・片・cm・膳など換算できない単位は在庫から引けない（調味料は対象外）
- 材料を名前で引く insert は、マスタに無い材料が黙って落ちる。追加前に材料名が全てマスタにあるか確認し、落ちる分は先にマスタへ追加するか、紐付け直しSQLを用意する
- 実行したらSQL冒頭コメントと本書の状態表を実行済み・実件数に更新する

### 実行前後の確認クエリ

```sql
-- 実行前: 現在の件数
select scope, count(*) from public.ingredients group by scope;
select scope, count(*) from public.recipes group by scope;
-- 実行後: 件数の増分、材料・手順の欠け、カテゴリ・storage_typeの語彙混入
select r.name from public.recipes r left join public.recipe_ingredients ri on ri.recipe_id=r.id
where r.scope='master' group by r.name having count(ri.id)=0;
select category, count(*) from public.ingredients where scope='master' group by category order by 2 desc;
select storage_type, count(*) from public.ingredients group by storage_type;
select count(*) from public.ingredients where scope='master'
  and (unit is null or base_unit is null or standard_amount is null or storage_type is null or name_kana is null);
```

## 原則

- ユーザーデータのアクセス制御は RLS で行う
- ビューは所有者権限で動き RLS が効かない。ユーザーデータを読むビューには必ず `user_id = auth.uid()` を入れる
- マスタデータ（`scope=master` のレシピ・食材）はユーザー操作で直接書き換えない。ユーザー編集は `my_recipes` 等のユーザー側テーブルに保持する
- スキーマ変更は `supabase/migrations/` に SQL を追加して適用する。既存データの値の形式（`storage_type` の英語表記、category の taxonomy 等）を実データで確認してから触る。この文書と実データが食い違ったら実データが正
- カラムを落とす前に、コード参照・ビュー・RPC の依存と、値の移行要否を確認する
