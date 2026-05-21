# mealink Development TODO（v0.4 / 使い切り導線確定版）

更新日: 2026-05-21  
方針: mealink のコアバリューを「冷蔵庫の使い切らなきゃを、考えずに済ませる」に固定する。  
この TODO は Claude Code に渡す実装順メモとして使う。

---

## 実装前提

今回の設計判断は以下。

1. 初回入力はなるべく軽くする
   - 賞味期限は聞かない
   - 数量も厳密にしない
   - 食材カードをタップして「今あるもの」をざっくり登録する

2. 初回ホームは「期限切れ注意」ではなく「この食材を使うおすすめレシピ」から始める
   - 初回在庫は `expires_at = nil` でよい
   - 期限nilの食材は通知・使い切り候補の対象外でよい

3. 1回作ってもらうことを最初のゴールにする
   - 作ると在庫が減る
   - 食事記録・作り置き記録につながる
   - 次の買い物リスト提案につながる

4. 買い物リストは在庫入力の代替にする
   - 買い物リストに追加
   - スーパーでチェック
   - チェック済みを在庫へ反映

5. 「あと一品あれば作れる」提案を買い物導線に接続する
   - 在庫だけで作れるものがない場合の詰まりを防ぐ
   - 足りない食材を買い物リストへ追加させる

6. オンボーディング状態は Supabase の `profiles` テーブルで管理する
   - UserDefaults は補助キャッシュなら可
   - 正は DB に置く

---

## Phase 0: DB 整備

### 0-1. profiles テーブル追加

- [ ] Supabase SQL Editor で `profiles` テーブルを作成する
- [ ] RLS を有効化する
- [ ] select / insert / update は `auth.uid() = id` のユーザー本人のみ許可する
- [ ] 新規ログイン時に profile がなければ作成する処理を追加する
- [ ] `onboarded_at` が null かどうかでオンボーディング表示を判定する

推奨 SQL:

```sql
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  onboarded_at timestamptz,
  onboarding_version text
);

alter table public.profiles enable row level security;

create policy "profiles_select_own"
on public.profiles for select
to authenticated
using (auth.uid() = id);

create policy "profiles_insert_own"
on public.profiles for insert
to authenticated
with check (auth.uid() = id);

create policy "profiles_update_own"
on public.profiles for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);
```

### 0-2. shopping_list_items テーブル追加または既存構造確認

- [ ] 既存の買い物リストが DB 永続化されているか確認する
- [ ] 永続化されていない場合、`shopping_list_items` を追加する
- [ ] `ingredient_id` を保持できる設計にする
- [ ] `checked_at` と `added_to_inventory_at` を持たせる

推奨 SQL:

```sql
create table if not exists public.shopping_list_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  ingredient_id uuid references public.ingredients(id),
  name text not null,
  quantity numeric default 1,
  unit text,
  source text not null default 'manual',
  source_recipe_id uuid references public.recipes(id),
  checked_at timestamptz,
  added_to_inventory_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.shopping_list_items enable row level security;

create policy "shopping_list_select_own"
on public.shopping_list_items for select
to authenticated
using (auth.uid() = user_id);

create policy "shopping_list_insert_own"
on public.shopping_list_items for insert
to authenticated
with check (auth.uid() = user_id);

create policy "shopping_list_update_own"
on public.shopping_list_items for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "shopping_list_delete_own"
on public.shopping_list_items for delete
to authenticated
using (auth.uid() = user_id);
```

---

## Phase 1: 初回オンボーディング

### 1-1. ProfileRepository を作成

- [ ] `ProfileRepository.swift` を作成する
- [ ] `fetchProfile(userId:)` を実装する
- [ ] `ensureProfile(userId:)` を実装する
- [ ] `markOnboarded(userId:version:)` を実装する
- [ ] `onboarded_at` を更新できるようにする

想定モデル:

```swift
struct UserProfile: Codable, Identifiable {
    let id: UUID
    let createdAt: Date?
    let updatedAt: Date?
    let onboardedAt: Date?
    let onboardingVersion: String?
}
```

### 1-2. SessionGateView の分岐を変更

- [ ] 認証済みユーザーに対して `ensureProfile` を呼ぶ
- [ ] `onboarded_at == nil` の場合は `OnboardingInventoryView` を表示する
- [ ] `onboarded_at != nil` の場合は既存のメインタブを表示する
- [ ] オンボーディング完了後に `markOnboarded` を呼ぶ

注意:

- UserDefaults のみで判定しない
- ローディング中は既存のスプラッシュ/ローディング表示を使う
- エラー時は再試行導線を出す

### 1-3. OnboardingInventoryView を作成

- [ ] 新規ファイル `OnboardingInventoryView.swift`
- [ ] タイトル: 「今の冷蔵庫の在庫をざっくり教えてね」
- [ ] サブコピー: 「正確じゃなくて大丈夫。ある食材をタップするだけで始められます。」
- [ ] 主要食材カードをグリッド表示する
- [ ] タップで数量 +1
- [ ] `-` ボタンまたは長押しで数量 -1
- [ ] 数量 0 の食材は送信しない
- [ ] OK ボタンで在庫に一括 INSERT
- [ ] INSERT 後に `profiles.onboarded_at` を更新する
- [ ] ホームへ遷移する

主要食材案:

- 卵
- 牛乳
- 米
- 玉ねぎ
- にんじん
- じゃがいも
- キャベツ
- 白菜
- もやし
- 豆腐
- 豚肉
- 鶏肉
- ひき肉
- 鮭
- きのこ
- トマト

登録仕様:

- quantity: タップ数（デフォルト1）
- unit: 既存マスタの unit があればそれを使用。なければ `個` または null
- expires_at: null
- location: 既定値は `冷蔵`。米など常温が自然なものは `常温` でもよい

### 1-4. ざっくり在庫 INSERT 共通処理

- [ ] `SupabaseInventoryRepository` に複数食材の一括追加メソッドを追加する
- [ ] `ingredient_id` を使って `inventory` に追加する
- [ ] 既に同じ食材の在庫がある場合は、既存数量に加算するか、新規行追加するかを既存設計に合わせる
- [ ] 失敗時はユーザーにエラー表示する

---

## Phase 2: 初回ホーム提案

### 2-1. オンボーディング直後フラグ

- [ ] オンボーディング直後の初回ホームだけ、ウェルカムメッセージを出す
- [ ] DB だけで判定しづらい場合は、画面遷移時の一時Stateでよい
- [ ] メッセージ例: 「早速作ってみよう。今ある食材で作れそうな料理を出してみました。」

### 2-2. 在庫起点レシピ提案

- [ ] 現在の在庫を使うレシピを表示する
- [ ] 初回在庫は期限nilなので、期限ではなく「登録した食材を含む」ことを優先する
- [ ] `can_cook == true` のレシピを上位表示する
- [ ] 完全に作れるものが少ない場合は、次の「あと一品レシピ」を表示する

### 2-3. あと一品レシピ提案

- [ ] 不足食材数が1つのレシピを抽出する
- [ ] 表示コピー: 「あと〇〇があれば作れます」
- [ ] 不足食材を買い物リストに追加するボタンを置く
- [ ] 追加時は `ingredient_id` を持った shopping_list_items として保存する

実装の考え方:

- `v_recipe_summary` または既存 `RecipeSummary` に shortage count があれば利用する
- 不足食材の詳細は `v_recipe_requirements_with_stock` 等から取得する
- shortage count = 1 のものを「あと一品」として扱う

---

## Phase 3: 買い物リスト → 在庫連動

### 3-1. ShoppingListItem に ingredientId を持たせる

- [ ] 既存 `ShoppingListItem` を確認する
- [ ] `ingredientId: UUID?` を追加する
- [ ] レシピ不足食材から生成する場合、`DBRecipeRequirementRow.ingredientId` を捨てずに保持する
- [ ] `name` と `unit` だけの構造から脱却する

### 3-2. 食材検索式の買い物リスト追加UI

- [ ] 既存の食材追加検索UIを再利用する
- [ ] マスタ食材を検索して買い物リストに追加できるようにする
- [ ] マスタにない場合は `insertUserIngredient` で `scope=user` の食材を作る
- [ ] 作成された `ingredient_id` を持って買い物リストに追加する

方針:

- Miki案の「食材追加に似た場所を作る」を採用
- フリーテキストだけの買い物メモは許してもよいが、在庫連動対象外にする
- 在庫連動する項目は必ず `ingredient_id` を持つ

### 3-3. チェック状態の永続化

- [ ] `ShoppingListRow` のローカルStateだけでチェックを持たない
- [ ] DB の `checked_at` を更新する
- [ ] チェック済み・未チェックを再読み込みしても維持する

### 3-4. チェック済み → 在庫に追加

- [ ] 「在庫に追加」ボタンを設置する
- [ ] `checked_at is not null` かつ `added_to_inventory_at is null` の項目を対象にする
- [ ] `ingredient_id` がある項目だけ `inventory` に INSERT する
- [ ] 追加後 `added_to_inventory_at` を更新する
- [ ] 追加済み項目はリストから除くか、完了表示にする

登録仕様:

- quantity: shopping_list_items.quantity。なければ1
- unit: shopping_list_items.unit
- expires_at: null
- location: デフォルトは `冷蔵`。将来改善で食材カテゴリから推定

---

## Phase 4: 調理・食事記録・作り置き導線

### 4-1. 調理準備画面の方針確認

- [x] 既存 Phase 1B の `CookingPrepView` 実装状況を確認する
- [ ] ユーザー固有食材も食材編集に追加できるようにする
- [x] 作った時に、実際に使った分だけ在庫を減らす

補足: 現行コードに `CookingPrepView` は存在しないため、今回の範囲では既存のレシピ完了フロー（在庫減算 + 食事記録）を維持する。

### 4-2. 食事記録の入口整理

- [x] ホームまたは記録タブに「食事を記録」入口を明確に置く
- [x] 選択肢を以下に整理する
  - 作り置きから食べた
  - 今日作った料理を食べた
  - 外食・コンビニ・自由入力

### 4-3. 作り置き管理

- [x] `leftover_stock` の一覧を表示する
- [x] 「食べた」で残量を減らす
- [x] 「全部食べた」で残量0または削除扱いにする
- [x] 冷蔵庫に残っているご飯がホームまたは記録画面から見えるようにする

---

## Phase 5: 使い切り候補・通知

### 5-1. 期限あり在庫の使い切り候補

- [x] `expires_at` がある在庫だけを対象にする
- [x] 期限が近い順にホームへ表示する
- [x] 初回ざっくり在庫は期限nilなので対象外でよい

### 5-2. 作り置きの使い切り候補

- [x] `leftover_stock.best_before` を対象にする
- [x] 「冷蔵庫に残っているご飯」として表示する
- [x] 期限が近い作り置きをホームで強調する

### 5-3. ローカル通知

- [x] `UNUserNotificationCenter` を使う
- [x] 通知対象は期限あり在庫 + 作り置き
- [x] 通知許可はオンボーディング直後ではなく、初回価値体験後または設定ON時に聞く
- [x] 通知文言は罪悪感を煽りすぎず、行動提案にする

通知例:

- 「もやし、そろそろ使い切りどきです。これで作れる料理があります。」
- 「昨日の肉じゃが、今日食べるとちょうどよさそうです。」

---

## Phase 6: 既存タスクの扱い

### 継続するバグ修正

- [ ] 在庫数量の小数点表示修正
  - `QuantityFormatter`
  - `InventoryView`

### 優先度を下げるもの

- [ ] 在庫カテゴリ別表示
- [ ] cuisine ソート
- [ ] 栄養スコア本格実装
- [ ] レシートOCR
- [ ] ネットスーパー連携

---

## Claude Code への進め方指示

Claude Code で実装する場合は、以下の順で進める。

1. まず既存ファイルとDB構造を調査する
2. Phase 0 の DB 変更SQLを提示し、必要なら Supabase SQL Editor で実行する
3. Phase 1 のオンボーディングだけを実装する
4. ビルド確認する
5. コミットする
6. Phase 2 へ進む

一度に Phase 5 まで実装しない。手戻り防止のため、依存順に小さく進める。

---

## 最初に Claude Code へ渡すプロンプト案

```md
# Claude Code 実装依頼: mealink Phase 1.5 Step 1 — profiles + 初回ざっくり在庫オンボーディング

## 目的
mealink の初期導線を改善する。ログイン後、未オンボーディングユーザーに「今の冷蔵庫の在庫をざっくり教えてね」画面を表示し、主要食材をタップするだけで在庫登録できるようにする。

## 前提
- ターゲットは20〜30代・一人暮らし・自炊する人
- コアバリューは「冷蔵庫の使い切らなきゃを、考えずに済ませる」
- 初回は軽さを優先するため、賞味期限は聞かない
- 初回在庫は `expires_at = nil` でよい
- オンボーディング状態は Supabase の `profiles.onboarded_at` で管理する

## 最初にやること
1. `SessionGateView.swift`, `AuthService.swift`, `ContentView.swift`, inventory repository 周辺を調査
2. `profiles` テーブルが存在するか確認する。なければ SQL を提示する
3. `ProfileRepository.swift` を追加
4. `OnboardingInventoryView.swift` を追加
5. 未オンボーディング時だけ OnboardingInventoryView を表示
6. OKで在庫を一括INSERTし、`profiles.onboarded_at` を更新
7. オンボーディング直後にホームへ遷移

## UI要件
- タイトル: 今の冷蔵庫の在庫をざっくり教えてね
- サブコピー: 正確じゃなくて大丈夫。ある食材をタップするだけで始められます。
- 食材カードをグリッド表示
- タップで数量+1
- 減らす操作も用意
- OKボタンは1つ以上選択されたら有効

## 注意
- UserDefaultsだけでオンボーディング判定しない
- 既存のMVVM/Repository/DesignSystemに合わせる
- 一気に買い物リスト連動までは実装しない
- ビルドエラーが出ないところまで確認する
```

---

## メモ

今回の設計の重要点は、最初から完璧な在庫管理を目指さないこと。初回は「この食材を使うおすすめレシピ」を見せて1回作ってもらう。利用が回り始めた後に、買い物リスト・期限・作り置き・通知が効いてくる。
