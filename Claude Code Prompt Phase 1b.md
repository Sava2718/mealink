# Claude Code 実行プロンプト: mealink Phase 1B - コア体験進化

mealinkのコアコンセプトを「冷蔵庫×レシピ提案」から「**自炊全体管理**」に進化させる実装。
Phase 1A完了後に着手すること。

## このフェーズで実装する大きな変化

```
Before: レシピ選ぶ → 作る → 食材減算 → 終わり
After:  レシピ選ぶ → 在庫チェック → 編集（任意） → 調理記録 → 食材減算 → 作り置き在庫作成
                                                                 ↓
                                                          食事記録（食べた%）
                                                                 ↓
                                                          作り置き在庫減算
```

## 前提

- ターゲット: 一人暮らしの若年層
- データベース: Supabase (project_id: magtuazhxjlcthhqkdsh)
- 言語/FW: SwiftUI + supabase-swift
- Phase 1Aで実装済みの機能（お気に入り、ひらがな検索、シンプル在庫減算）を**置き換える**ことになる箇所がある（特にタスク3の在庫減算）

## DB側の準備状況（既に完了）

以下のテーブルが migration として適用済み:

### `cooking_events` - 調理イベント（自動マイレシピ）

```
id              uuid PK
user_id         uuid FK → auth.users
source_recipe_id uuid FK → recipes (元のレシピ、NULL可)
title           text  (表示名、編集時は変更可)
cooked_at       timestamptz
servings_made   numeric DEFAULT 2
used_ingredients jsonb  ← 実際に使った食材スナップショット
                       [{ingredient_id, name, amount, unit, note}]
was_edited      boolean
notes           text
```

### `leftover_stock` - 作り置き在庫

```
id              uuid PK
user_id         uuid FK
cooking_event_id uuid FK → cooking_events
remaining_percent numeric CHECK (0-100)
best_before     date
storage_location text DEFAULT '冷蔵'
notes           text
```

### `meal_records`（既存、拡張済み）

新カラム:
```
cooking_event_id uuid FK → cooking_events (NULL可)
consumed_percent numeric CHECK (0-100)  
free_text        text  ← 外食/コンビニ等の自由記述
```

### `favorites`（Phase 1Aで対応済み）

`cooking_event_id`も指定可能。Phase 1Bでマイレシピのお気に入り機能を追加する。

---

## タスク1: レシピ編集モード（調理開始時）

### 概要
ユーザーがレシピを作る時、調理開始前に食材を編集できるようにする。これは一人暮らしの現実（食材が足りない・余ってる・代替えしたい）に対応するためのコア機能。

### UIフロー

```
[レシピ詳細画面]
    ↓ 「作る」ボタン
[調理準備画面] ← 新規画面
   ┌──────────────────────────┐
   │ 肉じゃが 2人前で作る       │
   │                          │
   │ 必要な食材                 │
   │ ✓ 豚バラ 100g            │
   │ ⚠ 玉ねぎ 0.5個 (在庫1個)  │
   │ ✗ じゃがいも 1.5個 (在庫0) │
   │   [+追加] [量を変更] [削除]│
   │                          │
   │ + 食材を追加              │
   │                          │
   │ servings: [2] - +         │
   └──────────────────────────┘
    ↓ 「調理を始める」ボタン
[調理手順画面] (既存)
    ↓ 完了
[完了処理] (タスク2へ)
```

### 実装ポイント

1. **新規画面**: `CookingPrepView.swift`（仮名）
2. **編集状態をローカルState**で持つ:
   ```swift
   @State private var editedIngredients: [EditedIngredient]
   @State private var editedServings: Double = 2.0
   
   struct EditedIngredient: Identifiable {
       let id: UUID
       var ingredientId: UUID?
       var name: String
       var amount: Double
       var unit: String?
       var inStockAmount: Double?  // 在庫量
       var status: Status  // .sufficient / .insufficient / .missing / .added
   }
   ```

3. **在庫照合**: レシピの食材ごとに`inventory`をチェックし、状態を表示
   - ✓ 十分（緑）
   - ⚠ 足りない（黄）
   - ✗ ない（赤）
   - ＋ ユーザーが追加（青）

4. **編集アクション**:
   - 量を変更: ステッパー or テキスト入力
   - 削除: スワイプ削除 or ✗ボタン
   - 追加: 食材マスタから選択

5. **servings変更時の連動**: servingsを変えたら各食材量を比例調整するか、しないか選べる
   - シンプル実装: 「2人前のレシピを1人前で作る」時に「材料も半分にする？」のトグル

### 注意
- マスタレシピ自体は変更しない（編集はこの画面のローカル状態のみ）
- 「キャンセル」で編集を破棄して戻れる

---

## タスク2: 調理イベント記録 + 在庫減算 + 作り置き作成

### 概要
タスク1の「調理を始める」or 調理手順完了後の「作った！」ボタンで、以下を一括処理する。

### 処理フロー

```swift
func completeCooking(...) async throws {
    // 1. cooking_events に1レコード作成
    let event = CookingEvent(
        userId: currentUser.id,
        sourceRecipeId: recipe.id,
        title: editedTitle ?? recipe.name,
        cookedAt: Date(),
        servingsMade: editedServings,
        usedIngredients: editedIngredients.map { ... },  // JSON化
        wasEdited: hasEdits,
        notes: nil
    )
    let savedEvent = try await supabase.from("cooking_events").insert(event).select().single()
    
    // 2. inventory から該当食材を減算
    for ing in editedIngredients {
        guard let ingredientId = ing.ingredientId else { continue }
        guard let inventoryItem = try await fetchInventoryItem(ingredientId) else {
            // 在庫なし → スキップ（警告は別途）
            continue
        }
        let newQuantity = max(0, inventoryItem.quantity - ing.amount)
        if newQuantity == 0 {
            try await supabase.from("inventory").delete().eq("id", inventoryItem.id).execute()
        } else {
            try await supabase.from("inventory").update(["quantity": newQuantity]).eq("id", inventoryItem.id).execute()
        }
    }
    
    // 3. leftover_stock に作り置きレコード作成
    let bestBefore = Calendar.current.date(byAdding: .day, value: 3, to: Date())!  // デフォルト3日
    let leftover = LeftoverStock(
        cookingEventId: savedEvent.id,
        userId: currentUser.id,
        remainingPercent: 100,
        bestBefore: bestBefore,
        storageLocation: "冷蔵",
        notes: nil
    )
    try await supabase.from("leftover_stock").insert(leftover).execute()
}
```

### トランザクション

理想は全部1トランザクションだが、Supabase経由だと難しいので:
- Edge Function を作って RPC で一括処理するか
- アプリ側で順次実行 + 失敗時のロールバック処理

**Phase 1B では順次実行で良い**（エラーハンドリングだけしっかり）。

### 完了画面

```
┌──────────────────────────┐
│  🎉 肉じゃが、できました   │
│                          │
│ 使った食材               │
│  - 豚バラ 100g           │
│  - 玉ねぎ 0.5個          │
│  ...                     │
│                          │
│ 冷蔵庫の残り             │
│  - 玉ねぎ 0.5個          │
│  - にんじん 1本          │
│                          │
│ 作り置きは3日以内に       │
│ 食べてくださいね          │
│                          │
│  [カレンダーで見る]       │
└──────────────────────────┘
```

---

## タスク3: 作り置き在庫の表示・編集UI

### 概要
ホーム画面 or 専用タブで、現在の作り置き在庫を一覧表示する。

### 画面構成

```
[作り置き] タブ
   ┌──────────────────────────┐
   │ 冷蔵庫に保存中             │
   │                          │
   │ 🍲 肉じゃが 80%残り        │
   │    あと2日                │
   │    [食べた] [編集]        │
   │                          │
   │ 🍝 ナポリタン 50%残り      │
   │    あと1日 ⚠              │
   │    [食べた] [編集]        │
   │                          │
   │ 🍳 だし巻き卵 30%残り     │
   │    今日まで ⚠⚠            │
   │    [食べた] [編集]        │
   └──────────────────────────┘
```

### 機能

1. **一覧表示**: `leftover_stock` から `remaining_percent > 0` のレコードを `best_before` 昇順で取得
2. **賞味期限のカラーリング**: 1日以内=赤、2日以内=黄、それ以上=通常
3. **「食べた」ボタン**: タスク4の食事記録フローに繋ぐ
4. **「編集」ボタン**: 
   - 残量を手動調整（100/75/50/25/0%）
   - 賞味期限を変更
   - メモを編集
   - 「廃棄」ボタン（remaining=0で消す）

### Repository

```swift
struct LeftoverStockRepository {
    func listActive() async throws -> [LeftoverStockWithEvent]  // JOIN cooking_events
    func updateRemaining(id: UUID, percent: Double) async throws
    func updateBestBefore(id: UUID, date: Date) async throws
    func discard(id: UUID) async throws  // remaining=0にして消す
}
```

---

## タスク4: 食事記録の拡張

### 概要
既存の食事記録（meal_records）を、cooking_eventとleftover_stockに連動させる。

### UIフロー

```
[食事記録ボタン]
    ↓
[何食べた？]
   ┌──────────────────────────┐
   │ ○ 今日作った料理          │
   │   - 肉じゃが              │
   │   - 鮭の塩焼き            │
   │                          │
   │ ○ 作り置きから             │
   │   - 肉じゃが (80%残)       │
   │   - ナポリタン (50%残)    │
   │                          │
   │ ○ その他                  │
   │   [自由入力: 外食、コンビニ等] │
   └──────────────────────────┘
    ↓
[どれくらい食べた？]
   ┌──────────────────────────┐
   │  ○ 全部食べた (100%)     │
   │  ○ ほとんど食べた (75%)  │
   │  ○ 半分くらい (50%)      │
   │  ○ ちょっとだけ (25%)    │
   │  ○ カスタム入力           │
   └──────────────────────────┘
    ↓
[保存処理]
  meal_records に追加 (cooking_event_id, consumed_percent)
  作り置きの場合、leftover_stock.remaining_percent から減算
```

### 重要な処理

```swift
func recordMeal(
    mealSlot: MealSlot,
    cookingEventId: UUID?,
    consumedPercent: Double?,
    freeText: String?,
    leftoverStockId: UUID? = nil
) async throws {
    // 1. meal_records に記録
    try await supabase.from("meal_records").insert([...]).execute()
    
    // 2. 作り置き在庫から食べた場合、leftover_stock を減算
    if let stockId = leftoverStockId, let percent = consumedPercent {
        let current = try await fetchLeftoverStock(stockId)
        let newPercent = max(0, current.remainingPercent - percent)
        try await supabase
            .from("leftover_stock")
            .update(["remaining_percent": newPercent])
            .eq("id", stockId)
            .execute()
    }
}
```

### Phase 1Aで実装した「食べた記録(シンプル版)」との関係

既存実装を活かしつつ、`cooking_event_id`と`consumed_percent`を入れる選択肢を追加する。自由入力（外食等）も残す。

---

## タスク5: カレンダーから振り返り

### 概要
既存のカレンダー画面（食べた記録のシンプル版）を拡張し、その日の調理イベントもタップで見られるようにする。

### 画面構成

```
[カレンダー画面]
   日付タップ
    ↓
[その日の食事一覧]
   ┌──────────────────────────┐
   │ 5/15 (水)                 │
   │                          │
   │ 🍳 朝食 だし巻き卵         │
   │    100%食べた             │
   │                          │
   │ 🍱 昼食 (作り置きの肉じゃが)│
   │    50%食べた              │
   │                          │
   │ 🍝 夜食 ナポリタン (新規)  │
   │    50%食べた、残りは作り置き│
   │                          │
   │ ────────────────         │
   │                          │
   │ この日に作った料理         │
   │ 🍝 ナポリタン (編集あり)   │
   │    タップで詳細           │
   └──────────────────────────┘
    ↓ 調理イベントをタップ
[マイレシピ詳細画面] ← タスク6へ
```

### 実装

```swift
struct DayDetailView: View {
    let date: Date
    
    @State private var meals: [MealRecord]
    @State private var cookingEvents: [CookingEvent]
    
    func load() async {
        meals = await fetchMealRecords(date: date)
        cookingEvents = await fetchCookingEvents(date: date)
    }
}
```

---

## タスク6: マイレシピ詳細画面

### 概要
`cooking_events` の1レコードを「マイレシピ」として表示・再活用する画面。
カレンダーや、後述のマイレシピタブからアクセスする。

### 画面構成

```
[マイレシピ詳細画面]
   ┌──────────────────────────┐
   │ 🍝 ナポリタン (アレンジ版) │
   │    2026/5/15 18:30作成    │
   │    元レシピ: ナポリタン    │
   │                          │
   │ ❤️ お気に入り             │
   │                          │
   │ 使った食材                │
   │  - スパゲッティ 100g      │
   │  - ピーマン 0.5個         │
   │  - ベーコン 40g           │
   │  - 玉ねぎ 0.5個           │
   │  - ケチャップ 大さじ4     │
   │  ※ ウインナーの代わりに   │
   │    ベーコンを使用         │
   │                          │
   │ メモ                      │
   │ [編集可能なテキスト]      │
   │                          │
   │ [もう一度作る] ★          │
   └──────────────────────────┘
```

### 機能

1. **使った食材の表示**: `used_ingredients` JSONを展開して表示
2. **元レシピへのリンク**: `source_recipe_id`があればタップで元レシピへ
3. **お気に入り登録**: `favorites`に `cooking_event_id` で登録
4. **メモ編集**: `notes`カラムを編集可能
5. **「もう一度作る」ボタン**: 
   - このマイレシピの食材構成で**新たな`cooking_events`を作成**
   - 在庫減算 → 作り置き在庫作成（タスク2と同じフロー）

### お気に入り機能のPhase 1Bでの拡張

Phase 1Aではマスタレシピのみだったお気に入りを、`cooking_events`にも対応:
- `favorites.cooking_event_id`に登録できるようにする
- お気に入りタブで「マスタレシピのお気に入り」「マイレシピのお気に入り」を統合表示

---

## タスク7: マイレシピタブ

### 概要
過去の調理イベントを一覧表示する専用タブ。

### 画面構成

```
[マイレシピ] タブ
   ┌──────────────────────────┐
   │ フィルター: [全て] [編集あり] [お気に入り]│
   │                          │
   │ 🍝 ナポリタン (アレンジ版) │
   │    5/15 18:30  ❤️         │
   │                          │
   │ 🍲 肉じゃが                │
   │    5/14 19:00            │
   │                          │
   │ 🍳 だし巻き卵 (編集あり)  │
   │    5/13 7:30  ❤️          │
   │                          │
   │ ...                      │
   └──────────────────────────┘
```

### 機能

1. 一覧: `cooking_events` を `cooked_at` 降順で取得
2. フィルター: 編集あり、お気に入りのみ
3. 検索: タイトルでのフィルタリング
4. タップでマイレシピ詳細画面（タスク6）

---

## タスク8: ホーム画面の改修

### 概要
ホーム画面に作り置き在庫のカードを追加する（リマインダー的役割）。

### 構成例

```
[ホーム画面]
   ┌──────────────────────────┐
   │ こんにちは、Mikiさん      │
   │                          │
   │ ━━━ 今日作る予定 ━━━     │
   │ (既存の今日作る画面)      │
   │                          │
   │ ━━━ 冷蔵庫にある作り置き ━━━│
   │  🍲 肉じゃが 80%残       │
   │  🍝 ナポリタン 50%残 ⚠   │
   │  [作り置きをすべて見る]   │
   │                          │
   │ ━━━ 食材残量 ━━━         │
   │ (既存の食材一覧)          │
   └──────────────────────────┘
```

### 賞味期限が近い時の通知（Phase 2への伏線）

Phase 1Bでは画面表示のみ。プッシュ通知はPhase 2で実装する。

---

## 動作確認

実装完了後、以下を確認:

- [ ] レシピ詳細→「作る」→調理準備画面が開く
- [ ] 在庫不足の食材が警告表示される
- [ ] 食材の量を編集できる、追加・削除できる
- [ ] 「調理を始める」→ 調理手順画面 → 完了
- [ ] 完了後、`cooking_events`に記録、`inventory`が減算、`leftover_stock`に作り置き作成、を確認
- [ ] 作り置きタブで一覧表示される
- [ ] 「食べた」ボタンから食事記録フローに行ける
- [ ] 食事記録時に作り置きから選択できる、量(%)を指定できる
- [ ] 作り置きの残量が正しく減る
- [ ] 100%食べたら作り置きが消える
- [ ] カレンダーで日付タップ→その日の食事と調理イベント表示
- [ ] 調理イベントタップ→マイレシピ詳細画面
- [ ] マイレシピをお気に入り登録できる
- [ ] 「もう一度作る」でフローが再実行できる
- [ ] マイレシピタブで一覧表示・フィルター・検索ができる
- [ ] ホーム画面に作り置きセクションが表示される

## 進め方の推奨

1. Phase 1Aを完全に完了してから着手
2. タスク2（DB処理ロジック）を**先にRepository層で実装してテスト**
3. 次にタスク1の編集UI、タスク2の完了処理を統合
4. タスク3〜5（在庫表示、食事記録、カレンダー）は並行可
5. タスク6〜7（マイレシピ詳細・タブ）は最後
6. タスク8（ホーム改修）は全体完了後

### 重要な設計指針

- **Repository層を意識して分離**: `CookingEventRepository`、`LeftoverStockRepository`、`FavoriteRepository` などを作る
- **Stateの管理は最小限**: 各画面のStateと、共有が必要なものはObservableObjectで
- **既存実装を尊重**: 既存のSupabase接続パターン、命名規則に合わせる
- **エラーハンドリング**: ユーザーに分かりやすいエラー表示。Toastや軽いアラートで
- **詰まったら止まって質問**: 一気に進めるより、ブロッカーが出たら相談する
