# Claude Code 実行プロンプト: mealink Phase 1B v2 - 2塊モデルによるコア体験完成

このプロンプトはmealinkのコア体験を完成させ、リリース可能状態にする実装を扱う。
設計はv4設計ドキュメント(mealink_design_v4.md)に基づく。Phase 1Aは完了済み。

## 設計の前提: 2塊モデル

mealinkの操作のだるさは「入力ポイントが4つ(在庫追加・レシピ編集・食べた記録・食べた量)もある」ことに由来する。これを2つの独立した塊に分けて整理する:

```
塊1: [買い物] → [冷蔵庫しまう]
      = 在庫登録 (独立した動線、既存)

塊2: [料理選ぶ] → [作る] → [食べる] → [余りしまう]
      = 一連の流れ (このPhase 1Bで実装)
```

## 設計原則

1. **最小タップ完結** — 通常運用は2タップ以内
2. **在庫を曖昧にしない** — 正確な数量管理を維持
3. **全食材入力を強制しない** — レシピ起点で必要分だけ追加可能
4. **編集前提** — レシピは出発点、編集UI重視
5. **作る/食べるは分離 + 同時記録可能** — データ分離・UI統合

## 前提

- ターゲット: 一人暮らし若年層
- データベース: Supabase (project_id: magtuazhxjlcthhqkdsh)
- 言語/FW: SwiftUI + supabase-swift
- Phase 1A完了済み (お気に入り、ひらがな検索、シンプル在庫減算、タブバー、分類見直し、UI改善)
- **Phase 1Aで実装した「シンプル在庫減算」は、このPhase 1Bで置き換え**

## DB側の準備状況(完了済み)

| テーブル | 用途 | 状態 |
|---|---|---|
| `cooking_events` | 調理イベント(自動マイレシピ兼) | ✅ 作成済み |
| `leftover_stock` | 作り置き在庫 | ✅ 作成済み |
| `favorites` | お気に入り | ✅ 作成済み |
| `meal_records` | 食事記録(cooking_event_id、consumed_percent、free_text追加) | ✅ 拡張済み |

カラム詳細はSupabase上で確認すること。

---

## タスク1: 調理準備画面 (CookingPrepView)

### 概要

レシピ詳細から「作る」ボタンを押した時に開く新規画面。在庫確認・レシピ編集・必要に応じて在庫追加を1画面で行う。

### UI構成

```
[調理準備画面]
   ┌──────────────────────────────┐
   │ 肉じゃが 2人前で作る           │
   │                              │
   │ ━━━ 必要な食材 ━━━           │
   │ ✓ 豚バラ 100g     [量編集] [✗] │ ← 在庫あり
   │ ⚠ 玉ねぎ 1個      [量編集] [✗] │ ← 在庫0.5個(不足)
   │ ? じゃがいも 1.5個            │ ← 在庫情報なし
   │    [持ってる +在庫] [なし -レシピ削除] │
   │ ✗ にんじん 1本               │ ← 在庫0
   │    [持ってる +在庫] [なしで作る] │
   │                              │
   │ + 食材を追加                  │
   │                              │
   │ 🍱 冷蔵庫の使い切り候補       │
   │    タップで残り物を一括追加    │
   │                              │
   │ servings: [2] - +             │
   │                              │
   │ ━━━━━━━━━━━━━━━━━━━━━━━     │
   │      [調理を始める]           │
   └──────────────────────────────┘
```

### 食材ステータスの種類

| ステータス | 意味 | アイコン | アクション |
|---|---|---|---|
| sufficient | 在庫十分 | ✓緑 | 量編集、削除 |
| insufficient | 在庫不足 | ⚠黄 | 量編集、削除、(在庫追加) |
| unknown | 在庫情報なし | ?灰 | [持ってる] [なし] |
| missing | 在庫ゼロ | ✗赤 | [持ってる] [なしで作る] |
| user_added | ユーザー追加 | +青 | 量編集、削除 |

### 実装ポイント

1. **新規画面**: `CookingPrepView.swift`

2. **State管理**:
```swift
@State private var editedIngredients: [EditedIngredient]
@State private var editedServings: Double = 2.0

struct EditedIngredient: Identifiable {
    let id: UUID
    var ingredientId: UUID?
    var name: String
    var amount: Double
    var unit: String?
    var inStockAmount: Double?  // nilなら在庫情報なし
    var status: IngredientStatus
    var isFromRecipe: Bool  // 元レシピ由来か、ユーザー追加か
}
```

3. **「持ってる」ボタンの動作**:
   - その食材を在庫に追加する小さなモーダル/シート表示
   - デフォルト値はレシピが要求する量
   - 「保存」で `inventory` テーブルに INSERT
   - 即座にステータスを sufficient に更新

4. **「なしで作る」ボタンの動作**:
   - 食材をレシピから削除(ローカルStateのみ)
   - 元レシピは変更しない

5. **「食材を追加」ボタン**:
   - 食材マスタから検索・選択するシート
   - 既存の食材追加画面と同じUIを再利用

6. **servings変更時の連動**:
```swift
@State private var scaleIngredientsWithServings: Bool = true

// servings変更時、scaleがtrueなら全食材量を比例調整
```

### 注意

- マスタレシピ自体は変更しない(編集はローカルStateのみ)
- 「キャンセル」で編集破棄して戻れる
- 在庫追加時はトランザクションを意識(失敗時のロールバック)

---

## タスク2: 「冷蔵庫の使い切り候補」機能

### 概要

mealinkの差別化機能の核。賞味期限が近い食材や、残り少ない食材を、調理準備画面でレシピに一括追加できる。

### UI構成

```
[使い切り候補シート]
   ┌──────────────────────────────┐
   │ 冷蔵庫の使い切り候補           │
   │                              │
   │ ⚠⚠ もやし 半袋 (今日まで)      │
   │ ⚠  ピーマン 1個 (あと2日)     │
   │ ⚠  にんじん 0.5本 (あと3日)   │
   │    キャベツ 1/4個 (あと5日)   │
   │                              │
   │ [チェックしたものを追加]      │
   └──────────────────────────────┘
```

### 実装ロジック

1. **対象食材の抽出**:
```swift
func fetchLeftoverCandidates() async -> [InventoryItem] {
    // inventory から取得、賞味期限昇順
    let items = try await supabase.from("inventory")
        .select()
        .eq("user_id", currentUser.id)
        .order("best_before", ascending: true)
        .execute()
    
    // 条件: 賞味期限7日以内 OR 残量が少ない(0.5以下など)
    return items.filter { item in
        let daysUntilExpiry = ...
        return daysUntilExpiry <= 7 || item.quantity < 0.5
    }
}
```

2. **賞味期限のカラーリング**:
   - 今日まで or 過ぎてる: ⚠⚠赤
   - 1〜3日: ⚠黄
   - 4〜7日: 通常
   - 7日以上: 表示しない

3. **「チェックしたものを追加」**:
   - 選択された食材を `editedIngredients` に追加(ステータス `user_added`)
   - 食材ステータスを再計算して反映

### コピー(訴求文言)

ボタンや見出しに使う文言:
- 「冷蔵庫の使い切り」
- 「捨てちゃう前に使い切ろう」(フードロス削減訴求)
- 「あと○日で食べないと…」

これでmealinkらしさが出る。

---

## タスク3: 「作る」一連の処理

### 処理フロー

```swift
func completeCooking() async throws -> CookingResult {
    // 0. 編集状態を保存(マスタ vs 編集後の差分検出)
    let wasEdited = isModifiedFromOriginal()
    
    // 1. cooking_events に1レコード作成
    let event = CookingEvent(
        userId: currentUser.id,
        sourceRecipeId: recipe.id,
        title: recipe.name + (wasEdited ? " (アレンジ)" : ""),
        cookedAt: Date(),
        servingsMade: editedServings,
        usedIngredients: editedIngredients.toJSON(),
        wasEdited: wasEdited,
        notes: nil
    )
    let savedEvent = try await supabase.from("cooking_events")
        .insert(event)
        .select()
        .single()
        .execute()
    
    // 2. inventory から該当食材を減算
    var warnings: [String] = []
    for ing in editedIngredients {
        guard let ingredientId = ing.ingredientId else { continue }
        
        let inventoryItem = try await fetchInventoryItem(ingredientId)
        guard let item = inventoryItem else {
            warnings.append("\(ing.name)は在庫がありませんでした")
            continue
        }
        
        let newQuantity = max(0, item.quantity - ing.amount)
        if newQuantity == 0 {
            try await supabase.from("inventory").delete()
                .eq("id", item.id).execute()
        } else {
            try await supabase.from("inventory").update(["quantity": newQuantity])
                .eq("id", item.id).execute()
        }
    }
    
    // 3. このタイミングでは leftover_stock は作らない
    //    次の完了画面でユーザーが選択してから作成する
    
    return CookingResult(
        cookingEventId: savedEvent.id,
        warnings: warnings
    )
}
```

### Phase 1Aで実装した「シンプル在庫減算」を置き換える

既存の「作った」ボタンのロジック(在庫減算のみ)を、上記の処理に置き換える。
- `meal_records` への記録はこの段階では**しない** (タスク4の完了画面で決める)
- `cooking_events` への記録は必ず実行

---

## タスク4: 完了画面 (4択クイックモード)

### 概要

「作った」処理完了後、ユーザーが「これからどうする」を1タップで選べる完了画面。

### UI構成

```
[完了画面]
   ┌──────────────────────────────┐
   │  🎉 肉じゃが、できました!      │
   │                              │
   │ 使った食材を在庫から減らしました │
   │                              │
   │ これからどうする?             │
   │                              │
   │  ┌────────────────────────┐ │
   │  │ 🍽️  全部食べた          │ │
   │  └────────────────────────┘ │
   │  ┌────────────────────────┐ │
   │  │ 🍱  半分残す (明日食べる) │ │
   │  └────────────────────────┘ │
   │  ┌────────────────────────┐ │
   │  │ ❄️  全部残す (作り置き)   │ │
   │  └────────────────────────┘ │
   │                              │
   │  詳しく記録する...           │
   └──────────────────────────────┘
```

### 各選択肢の処理

#### 「全部食べた」 (100%食べる)

```swift
// meal_records に追加 (consumed_percent = 100)
try await supabase.from("meal_records").insert([
    "user_id": currentUser.id,
    "cooking_event_id": cookingEventId,
    "consumed_percent": 100,
    "eaten_at": Date(),
    "meal_type": currentMealType()  // 時刻から推測 or 選択
]).execute()

// leftover_stock は作らない (全部食べたので)
```

#### 「半分残す」 (50%食べる + 50%作り置き)

```swift
// meal_records に追加 (consumed_percent = 50)
try await supabase.from("meal_records").insert([
    "user_id": currentUser.id,
    "cooking_event_id": cookingEventId,
    "consumed_percent": 50,
    "eaten_at": Date(),
    "meal_type": currentMealType()
]).execute()

// leftover_stock に作成 (remaining = 50)
let bestBefore = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
try await supabase.from("leftover_stock").insert([
    "user_id": currentUser.id,
    "cooking_event_id": cookingEventId,
    "remaining_percent": 50,
    "best_before": bestBefore,
    "storage_location": "冷蔵"
]).execute()
```

#### 「全部残す」 (作り置き100%)

```swift
// meal_records には追加しない (食べてないので)

// leftover_stock に作成 (remaining = 100)
let bestBefore = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
try await supabase.from("leftover_stock").insert([
    "user_id": currentUser.id,
    "cooking_event_id": cookingEventId,
    "remaining_percent": 100,
    "best_before": bestBefore,
    "storage_location": "冷蔵"
]).execute()
```

#### 「詳しく記録する」

詳細設定画面に遷移:
- 食べた%をスライダーで設定(0〜100)
- meal_typeを選択(朝/昼/夜/弁当/間食)
- メモを書ける

### 注意

- 通常運用では3つのボタンのどれか1つを選ぶだけで完結
- `meal_type` は時刻から自動推測 (6-10時:朝食、11-15時:昼食、17-22時:夕食、その他は間食)

---

## タスク5: 作り置き在庫の表示・編集UI

### 画面構成

```
[作り置きタブ or ホーム画面のセクション]
   ┌──────────────────────────────┐
   │ 冷蔵庫に保存中                 │
   │                              │
   │ 🍲 肉じゃが      80%残り      │
   │    あと2日                    │
   │    [食べた] [編集]            │
   │                              │
   │ 🍝 ナポリタン    50%残り      │
   │    あと1日 ⚠                  │
   │    [食べた] [編集]            │
   │                              │
   │ 🍳 だし巻き卵    30%残り      │
   │    今日まで ⚠⚠                │
   │    [食べた] [編集]            │
   └──────────────────────────────┘
```

### 機能

1. **一覧表示**:
```sql
SELECT 
    ls.*,
    ce.title,
    ce.source_recipe_id,
    r.photo_url
FROM leftover_stock ls
JOIN cooking_events ce ON ce.id = ls.cooking_event_id
LEFT JOIN recipes r ON r.id = ce.source_recipe_id
WHERE ls.user_id = $1
  AND ls.remaining_percent > 0
ORDER BY ls.best_before ASC NULLS LAST;
```

2. **賞味期限カラーリング**:
   - 今日 or 過ぎてる: 赤背景
   - 1日以内: 黄背景  
   - 3日以内: 薄黄
   - それ以上: 通常

3. **「食べた」ボタン**:
   - 量選択シート(100%/75%/50%/25%/カスタム)
   - `meal_records` に追加(`cooking_event_id` + `consumed_percent`)
   - `leftover_stock.remaining_percent` を減算
   - 0%以下になったら自動削除

4. **「編集」ボタン**:
   - 残量を手動調整
   - 賞味期限を変更
   - メモを編集
   - 「廃棄」ボタン(remaining=0 で消す、フードロス記録として残すなら別途検討)

### Repository

```swift
struct LeftoverStockRepository {
    func listActive() async throws -> [LeftoverStockWithEvent]
    func consume(id: UUID, percent: Double) async throws
    func updateRemaining(id: UUID, percent: Double) async throws
    func updateBestBefore(id: UUID, date: Date) async throws
    func discard(id: UUID) async throws
}
```

---

## タスク6: 食事記録の拡張 (作り置きから食べる)

### 概要

タスク5の「食べた」ボタンとは別に、専用の食事記録画面も用意する。
朝起きてすぐ「昨日の作り置き食べた」を記録するケースなどに対応。

### UIフロー

```
[食事を記録]ボタン
    ↓
[何食べた?]
   ○ 作り置きから
     - 肉じゃが (80%残)
     - ナポリタン (50%残)
   ○ 今日作った料理
     - (今日の cooking_events)
   ○ その他 (外食/コンビニ/作ってない)
     [自由入力]
    ↓
[どれくらい食べた?]  ← 作り置き or 今日作った料理の場合
   ○ 全部食べた (100%)
   ○ ほとんど食べた (75%)
   ○ 半分くらい (50%)
   ○ ちょっとだけ (25%)
   ○ カスタム入力
    ↓
[いつ食べた?]
   ○ 今 / 朝 / 昼 / 夜 / 弁当 / 間食
    ↓
[保存]
```

### 実装

```swift
func recordMeal(
    mealType: MealType,
    eatenAt: Date,
    cookingEventId: UUID?,
    leftoverStockId: UUID?,
    consumedPercent: Double?,
    freeText: String?
) async throws {
    // meal_records に記録
    try await supabase.from("meal_records").insert([
        "user_id": currentUser.id,
        "cooking_event_id": cookingEventId,
        "consumed_percent": consumedPercent,
        "free_text": freeText,
        "eaten_at": eatenAt,
        "meal_type": mealType.rawValue
    ]).execute()
    
    // 作り置きから食べた場合、leftover_stock を減算
    if let stockId = leftoverStockId,
       let percent = consumedPercent {
        let current = try await fetchLeftoverStock(stockId)
        let newPercent = max(0, current.remainingPercent - percent)
        
        if newPercent == 0 {
            try await supabase.from("leftover_stock").delete()
                .eq("id", stockId).execute()
        } else {
            try await supabase.from("leftover_stock")
                .update(["remaining_percent": newPercent])
                .eq("id", stockId).execute()
        }
    }
}
```

---

## タスク7: カレンダー画面の拡張 (作った/食べた両方表示)

### 概要

既存のカレンダー画面を改修し、作った記録と食べた記録の両方を表示する。

### UI構成

```
[カレンダー画面]
   月表示。日付に小さなアイコン:
   - 🍳 作った日
   - 🍴 食べた日 (記録された)
   - 両方ある日は両方表示

[日付タップ]
   ↓
[その日の詳細]
   ┌──────────────────────────────┐
   │ 5/15 (木)                     │
   │                              │
   │ 🍳 作った                     │
   │  - 肉じゃが (2人前)            │
   │    タップで詳細→マイレシピへ   │
   │                              │
   │ 🍴 食べた                     │
   │  - 朝食: だし巻き卵 100%       │
   │  - 昼食: 肉じゃが 50% (作りたて)│
   │  - 夜食: 外食 (ラーメン)       │
   └──────────────────────────────┘
```

### 実装

```swift
struct DayDetailView: View {
    let date: Date
    
    @State private var cookingEvents: [CookingEvent] = []
    @State private var mealRecords: [MealRecord] = []
    
    func load() async {
        // その日に作った料理
        cookingEvents = await fetchCookingEvents(
            userId: currentUser.id,
            dateRange: (date.startOfDay, date.endOfDay)
        )
        
        // その日に食べた料理
        mealRecords = await fetchMealRecords(
            userId: currentUser.id,
            dateRange: (date.startOfDay, date.endOfDay)
        )
    }
}
```

### カレンダー本体のアイコン表示

各日付セルに、その日の `cooking_events.count > 0` と `meal_records.count > 0` を集計して、対応するアイコンを表示する。

---

## タスク8: マイレシピ詳細画面

### 概要

`cooking_events` の1レコードを「マイレシピ」として表示・再活用する画面。
カレンダーから、またはマイレシピタブからアクセスする。

### UI構成

```
[マイレシピ詳細]
   ┌──────────────────────────────┐
   │ 🍝 ナポリタン (アレンジ)      │
   │    2026/5/15 18:30作成        │
   │    元レシピ: ナポリタン        │
   │    [元レシピを見る]            │
   │                              │
   │ ❤️ お気に入り                 │
   │                              │
   │ 使った食材 (2人前)             │
   │  - スパゲッティ 100g          │
   │  - ピーマン 0.5個             │
   │  - ベーコン 40g               │
   │  - 玉ねぎ 0.5個               │
   │  - ケチャップ 大さじ4         │
   │  ※ ウインナーの代わりに       │
   │    ベーコンを使用             │
   │                              │
   │ メモ                          │
   │ [編集可能なテキストエリア]    │
   │                              │
   │ ━━━━━━━━━━━━━━━━━━━━━━━     │
   │      [もう一度作る]           │
   └──────────────────────────────┘
```

### 機能

1. **使った食材の表示**: `used_ingredients` JSONを展開して表示
2. **元レシピへのリンク**: `source_recipe_id`があればタップで元レシピへ
3. **お気に入り登録**: `favorites`に `cooking_event_id` で登録
   - Phase 1Aで実装したお気に入り機能を、cooking_event対応に拡張
4. **メモ編集**: `notes`カラムをインライン編集
5. **「もう一度作る」**: 
   - このマイレシピの食材構成で **タスク1の調理準備画面に遷移**
   - 編集後の食材リストをロード済み状態でスタート
   - そのまま作れば新たな `cooking_events` が作成される

---

## タスク9: マイレシピタブ

### 概要

過去の調理イベントを一覧表示する専用タブ。

### UI構成

```
[マイレシピ] タブ
   ┌──────────────────────────────┐
   │ [全て] [編集あり] [お気に入り] │ ← フィルター
   │ [🔍 検索]                     │
   │                              │
   │ 🍝 ナポリタン (アレンジ) ❤️    │
   │    5/15 18:30                │
   │                              │
   │ 🍲 肉じゃが                   │
   │    5/14 19:00                │
   │                              │
   │ 🍳 だし巻き卵 (編集あり) ❤️    │
   │    5/13 7:30                 │
   │                              │
   │ ...                          │
   └──────────────────────────────┘
```

### 機能

1. 一覧: `cooking_events` を `cooked_at` 降順
2. フィルター:
   - 全て / 編集あり (`was_edited = true`) / お気に入り (`favorites`にあり)
3. 検索: `title` の部分一致 + Phase 1Aのひらがな検索機能を流用
4. タップでマイレシピ詳細画面(タスク8)

---

## タスク10: ホーム画面の改修

### 概要

ホーム画面に作り置きセクションを追加し、賞味期限が近い作り置きを目立たせる。

### UI構成

```
[ホーム画面]
   ┌──────────────────────────────┐
   │ こんにちは、Mikiさん          │
   │                              │
   │ ━━━ 今日作る予定 ━━━         │
   │ (既存の今日作る画面)          │
   │                              │
   │ ━━━ 冷蔵庫にある作り置き ━━━ │
   │  ⚠⚠ だし巻き卵 30% (今日まで)  │
   │  ⚠  ナポリタン 50% (あと1日)  │
   │      肉じゃが 80% (あと2日)   │
   │  [作り置きをすべて見る]       │
   │                              │
   │ ━━━ 食材残量 ━━━             │
   │ (既存の食材一覧)              │
   └──────────────────────────────┘
```

### 重要

- 賞味期限が近い作り置きを強調表示することで、フードロス削減の意識付け
- タップで作り置きタブに遷移、または食事記録フローへ

---

## 動作確認

実装完了後、以下のフローを確認:

### コアフロー
- [ ] レシピ詳細→「作る」→調理準備画面が開く
- [ ] 在庫不足の食材が黄色警告で表示される
- [ ] 在庫情報なしの食材は「持ってる/なし」ボタンが出る
- [ ] 「持ってる」を押すと在庫が追加され、ステータスが更新される
- [ ] 食材を編集・追加・削除できる
- [ ] 「使い切り候補」ボタンから残り野菜を一括追加できる
- [ ] 「調理を始める」→ 調理手順画面 → 完了
- [ ] 完了画面の3択(全部食べた/半分残す/全部残す)が機能する
- [ ] 各選択肢で `meal_records` と `leftover_stock` が正しく作成される

### 作り置き管理
- [ ] 作り置きタブで一覧表示される
- [ ] 賞味期限カラーリングが正しい
- [ ] 「食べた」ボタンから量選択→ meal_records追加+leftover_stock減算
- [ ] 100%食べたら作り置きが消える
- [ ] 「編集」ボタンで残量・賞味期限・メモ編集可能

### 食事記録
- [ ] 食事記録ボタンから作り置き/今日作った/その他を選べる
- [ ] 量と時間帯を選んで保存できる
- [ ] 外食/コンビニも自由入力で記録できる

### カレンダー
- [ ] カレンダーで作った日と食べた日にアイコンが出る
- [ ] 日付タップで両方の記録が表示される
- [ ] 調理イベントタップ→マイレシピ詳細画面

### マイレシピ
- [ ] マイレシピタブで一覧表示・フィルター・検索が動く
- [ ] マイレシピ詳細画面が正しく表示される
- [ ] お気に入り登録(cooking_event_idで)できる
- [ ] 「もう一度作る」でフローが再実行できる

### ホーム
- [ ] ホーム画面に作り置きセクションが表示される
- [ ] 賞味期限近いものが上に来る

## 進め方の推奨

### Phase順序

1. **タスク3の処理ロジック(Repository層)を先に実装してテスト**
   - `CookingEventRepository`、`LeftoverStockRepository`、`MealRecordRepository`
   - 単体で動くことを確認してからUIに繋ぐ

2. **タスク1の調理準備画面**
   - これがコア体験の入り口

3. **タスク2の使い切り候補**
   - タスク1にボタン1つ追加するだけなので軽い

4. **タスク4の完了画面**
   - タスク1→3→4が繋がってコア体験が動く

5. **タスク5の作り置き管理画面**
   - これでサイクル全体が回る

6. **タスク6の食事記録拡張**
   - 既存実装を活用しつつ拡張

7. **タスク7のカレンダー、タスク8〜10のマイレシピとホーム改修**
   - 並列実装可能、最後に統合

### 設計指針

- **Repository層を意識して分離**: テストしやすく、後で変更しやすい
- **State管理は最小限**: 各画面のStateと、共有が必要なものはObservableObjectで
- **既存実装を尊重**: 既存のSupabase接続パターン、命名規則に合わせる
- **エラーハンドリング**: Toastや軽いアラートで分かりやすく
- **詰まったら止まって質問**: 一気に進めるより、ブロッカーが出たら相談する

### 並列実装可能なタスク
- タスク5(作り置き) と タスク7(カレンダー) と タスク9(マイレシピタブ) は独立
- タスク10(ホーム改修)は全体完了後

### 著者ヒント
- 既存の `meal_records` テーブルとPhase 1Aで実装した食事記録UIを大事にする。新規実装ではなく拡張で対応
- `cooking_events.title` には元レシピ名 + アレンジマークを入れる(例: "肉じゃが (アレンジ)")
- `was_edited` フラグは「元レシピと食材構成が異なる」場合にtrue
- `meal_type` の自動推測は時刻ベース、ユーザーが手動で変えられるようにする
