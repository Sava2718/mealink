# Phase 18: 鮮度目安エンジンの実装（買った日 × 日持ち日数）

あなたは mealink（SwiftUI + Supabase の iOS アプリ）の実装担当です。
このドキュメントの指示に従って、Phase 18 を実装してください。

## 背景・目的

現状、使い切り候補・期限通知・提案の優先順位は `inventory.expires_at` の**手入力**に依存している。
しかしターゲット（20〜30代・一人暮らし）は期限を入力しないし、野菜には期限の印字すらない。
結果として在庫の大半が期限 null になり、コアバリュー「使い切り」のエンジンがほぼ動いていない。

そこで、**購入日（自動取得）× 食材マスタの標準日持ち日数**から「使い切り目安」を自動計算する方式に切り替える。
賞味期限の手入力は廃止せず、**任意の上書き**として残す（牛乳・肉など印字がある食材向け）。

## 設計原則（実装中に迷ったらここに戻る）

1. **入力ゼロがデフォルト**。ユーザーに新しい入力を一切要求しない。購入日は既存導線の副産物として自動記録する
2. **目安は推定なので、正確な日付では見せない**。UI は3〜4段階のあいまい表示（チップ）。例外: ユーザーが `expires_at` を上書き入力した食材だけは日付併記可
3. **`expires_at` がある場合はそちらを優先**。目安 = `COALESCE(expires_at, purchased_at + default_shelf_days)`
4. 日持ち日数の初期値は**保守的（短め）**に。外れるなら「早めに使い切りを促す」側に外す
5. 通知文言は既存の柔らかいコピー（「そろそろ使い切りどきです」）を維持する
6. マスタレシピ・食材マスタをユーザー操作で汚染しない。meal_records（食べた事実）/ cooking_events（作った事実）の分離を崩さない

## 進め方のルール

- ステップ番号順に実装する。**1ステップ完了ごとにビルド確認 → commit**。一度に複数ステップを混ぜない
- **DB 変更は SQL ファイルの作成まで**。Supabase への apply は Miki が行う。apply が前提のステップには「⛔ apply 待ち」と明記してあるので、そこで止まって Miki に依頼する
- 18-2 の日持ちドラフトは **Miki のレビュー OK が出るまで次に進まない**
- 着手前に DB.md / Models.swift / 該当 Repository を必ず読む。`inventory` の外部キーは `ingredients_id`（複数形）なので注意
- 詰まったら無理に進めず、状況を報告して停止する
- スコープ外のリファクタ（買い物リスト在庫反映の RPC 化、ContentView 分割等）は**やらない**。気づいた点はメモとして報告のみ

---

## 18-1. スキーマ変更 SQL の作成【最初】

`supabase/migrations/`（無ければ作成）に以下2ファイルを作る。

**(1) `20260714_add_default_shelf_days.sql`**

```sql
alter table public.ingredients
  add column if not exists default_shelf_days integer;

comment on column public.ingredients.default_shelf_days is
  '未開封・冷蔵想定の標準日持ち日数（保守的な値）。nullは目安計算の対象外';
```

**(2) `20260714_add_purchased_at.sql`**

```sql
alter table public.inventory
  add column if not exists purchased_at date not null default current_date;

-- 既存レコードは登録日を購入日とみなしてバックフィル
update public.inventory
  set purchased_at = created_at::date
  where purchased_at = current_date
    and created_at is not null;

comment on column public.inventory.purchased_at is
  '購入日。買い物リストのチェック→在庫反映、手動追加、オンボーディング時に自動設定';
```

- [ ] 2ファイル作成、DB.md の `ingredients` / `inventory` 定義に新カラムを追記
- [ ] commit

⛔ **apply 待ち**: ここで Miki に SQL の apply を依頼。18-4 以降の動作確認は apply 後に行う（コーディング自体は先行してよい）。

## 18-2. 日持ち日数マスタのドラフト作成【Miki レビュー必須】

- [ ] `ingredients` マスタの全件（約139件）を取得し、`docs/shelf_days_draft.md` を作成する
  - 列: 食材名 / カテゴリ / 提案する `default_shelf_days` / 根拠メモ（1行）
  - 値は未開封・冷蔵保存を想定し、**保守的（短め）**に設定する。目安レンジ:
    - もやし・カット野菜・刺身類: 2
    - 葉物野菜・きのこ・ひき肉・鶏肉: 3
    - 豚/牛肉（スライス・塊）・豆腐・油揚げ: 4
    - 牛乳・ヨーグルト・練り物: 6
    - 根菜（にんじん・大根）・キャベツ・ピーマン: 10
    - 卵: 14
    - 玉ねぎ・じゃがいも・調味料・乾物・缶詰・冷凍食品: 30以上 or null（目安計算不要なら null）
  - `scope=user` のユーザー固有食材は対象外（null のまま）
- [ ] ドラフトを提示して**停止**。Miki の OK / 修正指示を待つ
- [ ] OK 後、`supabase/migrations/20260714_seed_shelf_days.sql` として UPDATE 文を生成（食材名でなく id で更新すること）
- [ ] commit（⛔ apply 待ち）

## 18-3. FreshnessEstimator の実装とテスト

- [ ] `mealink/Shared/Utils/FreshnessEstimator.swift` を新規作成する

```swift
enum FreshnessLevel {
    case ok      // まだ大丈夫
    case soon    // そろそろ
    case today   // 今日使いたい（残り0〜1日）
    case check   // 要確認（目安超過）
    case unknown // 日持ち日数なし・購入日なし
}
```

- 判定ロジック（決定済み。変更しない）:
  - 目安日 `useByDate` = `expires_at` があればその日付、なければ `purchased_at + default_shelf_days`。どちらも計算不能なら `.unknown`
  - `remainingDays` = 目安日 − 今日（日単位、当日=0）
  - `remainingDays < 0` → `.check`
  - `remainingDays <= 1` → `.today`
  - `.soon` の閾値: `expires_at` 上書き時は固定2日。目安計算時は `max(2, Int(ceil(Double(shelfDays) * 0.34)))` 日以内
  - それ以外 → `.ok`
- [ ] 既存の `ExpiryDateFormatter` の日付パースを流用し、ロジックの重複を作らない
- [ ] `mealinkTests/FreshnessEstimatorTests.swift` を作成（Swift Testing / `#expect`）。最低限: 各レベルの境界値、expires_at 優先、unknown 3パターン（購入日なし/日持ちなし/両方なし）、shelfDays=2 の短命食材で `.soon` 閾値が2日になること
- [ ] ビルド + テスト実行 → commit

## 18-4. 購入日の自動取得点を実装

- [ ] `Models.swift`: `InventoryItem` / `AggregatedInventoryItem` に `purchasedAt` と `defaultShelfDays` を追加（decode は `decodeIfPresent`。**カラム未 apply の DB でも落ちないこと**）
- [ ] `SupabaseInventoryRepository`: 在庫 fetch の select に `purchased_at` と ingredients join 経由の `default_shelf_days` を追加。手動追加の INSERT payload に `purchased_at`（当日）を追加
- [ ] `ShoppingListRepository.swift`: `ShoppingInventoryInsertPayload` に `purchased_at` を追加し、`addCheckedItemsToInventory` で**チェック日（当日）**を設定
- [ ] `OnboardingInventoryView` 経由の一括 INSERT にも `purchased_at`（当日）を設定（登録日=購入日とみなす方針、確定済み）
- [ ] 既存の期限入力 UI は変更せず残す（任意の上書きとして機能する）
- [ ] ビルド確認 → commit

## 18-5. 表示を鮮度チップに置き換え

- [ ] 共通の鮮度チップコンポーネントを `Components.swift` に追加（`FreshnessLevel` → ラベル/色）。文言: 「まだ大丈夫」「そろそろ」「今日使いたい」「要確認」。`.unknown` は非表示
- [ ] `InventoryView` / `IngredientDetailView`: 期限日付の生表示を鮮度チップに置き換える。ただし `expires_at` が入っている食材は日付を併記してよい
- [ ] ホーム（`ContentView`）の期限アラートセクション: `ExpiryDateFormatter.isExpiringSoon(earliestExpiry)` 依存をやめ、`FreshnessEstimator` の `.soon` 以下で判定する（これで期限未入力の在庫もアラート対象になる）
- [ ] 在庫詳細の期限欄のラベルを「賞味期限（任意・上書き）」の意味合いに変更し、必須感を消す
- [ ] ビルド確認 → commit

## 18-6. 提案順と通知に鮮度を反映（FR-2-2 の完成）

- [ ] ホームのレシピ提案（`suggestions`）の並び順を変更: `can_cook` なレシピのうち、**鮮度レベルが悪い在庫食材を使うレシピを上位**にする。実装はクライアント側で可（レシピの使用食材と在庫の FreshnessLevel を突き合わせ、`check > today > soon > ok` の重み付きスコアで降順ソート。同点は既存順）
  - 注意: `rpc_recipe_summary` の返り値に使用食材一覧が無い場合は、`fetchRecipeRequirements` の追加呼び出しを**上位8件程度に限定**し、N+1 を悪化させないこと
- [ ] `NotificationScheduler`: 通知対象の選定を `FreshnessEstimator` ベースに変更（`.today` / `.check` を優先、次に `.soon`）。文言は既存のまま
- [ ] ビルド確認 → commit

## 18-7. ドキュメント同期

- [ ] DB.md: 今回の変更に加えて、**未記載だったテーブル（`profiles` / `shopping_list_items` / `my_recipes` / `cooking_events` / `leftover_stock`）の定義を実装コードから逆引きして追記**する
- [ ] requirements.md: FR-4 に「FR-4-6 鮮度目安の自動計算（購入日×日持ち日数、期限は任意上書き）」を追記、FR-2-2 / FR-6-1 の記述を目安ベースに更新
- [ ] todo.md: Phase 18 として本実装の完了状況を記録
- [ ] commit

## スコープ外（実装しない）

- 冷凍時の日持ち係数（`location='冷凍'` の扱い）→ v2
- 開封済み判定、レシートOCR、正確な残日数の日付表示
- 買い物リスト在庫反映の RPC 化・トランザクション化（別フェーズ）
- Phase 19（ホーム「今日はこれ」最上位化、RecordInputView の記録動線整理）→ 本フェーズ完了後に別途指示

## 完了条件（exit gate）

1. 期限を1件も手入力していない状態で、買い物リストのチェック→在庫反映した食材に数日後「そろそろ」チップが付く
2. その食材を使うレシピがホーム提案の上位に来る
3. 通知が目安ベースで発火する（期限 null の在庫でも対象になる）
4. FreshnessEstimatorTests が全件パス
5. DB.md が実スキーマと一致している
