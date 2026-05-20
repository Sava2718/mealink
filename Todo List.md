# mealink Development TODO（v0.3 / 使い切りピボット版）

更新日: 2026-05-21
方針: コアバリュー「冷蔵庫の "使い切らなきゃ" を考えずに済ませる」に全タスクを寄せる。
最優先は 初期導線（在庫入力のだるさ解消）と継続導線（毎日開く理由）。

---

## 🔥 最優先：初期導線（コアバリュー成立に必須）

実装は上から順に。前のタスクが次の前提になっている。

### 1. 初回オンボーディング：ざっくり在庫登録（FR-0-3）
- [ ] **ログイン直後に「今の冷蔵庫の在庫をざっくり教えてね」画面を表示**
  - 主要食材のカードをグリッド表示（卵・牛乳・米・玉ねぎ・にんじん・キャベツ・豚肉・鶏肉・豆腐・もやし・白菜・きのこ 等）
  - カードをタップするたびに数量が +1 される（再タップで増加、長押し/−で減少）
  - 数量・単位・賞味期限の厳密入力は不要（ざっくり在庫）
  - 「OK」ボタン → タップした食材を在庫（inventory）に一括INSERT
  - 完了後はタブUI（ホーム）へ遷移
  - 初回フラグを UserDefaults or profiles テーブルで管理し、2回目以降はスキップ
  - 新規ファイル: `OnboardingInventoryView.swift`
  - 遷移制御: `SessionGateView.swift`（認証済 & 未オンボーディング → オンボーディング）
  - 既存活用: `SupabaseInventoryRepository.insertInventory()` / クイック食材リスト（RecordInputView の quickIngredients）

### 2. ざっくり在庫モード（数量任意の軽量登録）（FR-1-14）
- [ ] **数量・単位・賞味期限を任意化した軽量登録フローを用意**
  - 現状の `ManualInputView` は quantity 必須で脱落ポイント
  - InventoryInsertRequest の quantity をデフォルト1・期限nilで通せるようにする
  - オンボーディングと内部ロジックを共用
  - ファイル: `SupabaseInventoryRepository.swift`, `ManualInputView.swift`（任意化）

### 3. 買い物リスト → 在庫の自動連動（FR-1-15 / FR-5-4）
- [ ] **買い物リストでチェックした食材を、自動で在庫に反映する**
  - 現状の問題: `ShoppingListView` のチェックは `ShoppingListRow` のローカルStateで消える（永続化されない）。買い物リストと inventory テーブルが完全分断
  - 修正:
    - チェック状態を親（HomeView or 専用ViewModel）に持ち上げる
    - 「在庫に追加」ボタンを設置 → チェック済み食材を inventory に一括INSERT（ざっくり在庫として）
    - 追加済みはリストから除く or 完了マーク
  - 既存活用: buildShoppingItems で不足食材は算出済み。ShoppingListItem に ingredientId を持たせる必要あり（現状 name と unit のみ → ingredientId を追加）
  - ファイル: `ContentView.swift`（ShoppingListView / ShoppingListRow / ShoppingListItem）, `SupabaseInventoryRepository.swift`

### 4. オンボーディング直後の初回提案（FR-2-13）
- [ ] **ホームに「早速作ってみよう」メッセージ + 「今の在庫だけで作れるの、これですよ」提案**
  - オンボーディングで入れた在庫だけで作れるレシピを `fetchRecipeSummary().filter { can_cook }` で表示
  - 初回はウェルカム的なメッセージを添える
  - ファイル: `ContentView.swift`（HomeView）

---

## 🟠 高：価値の可視化 & 継続導線

### 5. ホーム画面の主役を「使い切り候補」に入れ替え（FR-2-10）
- [ ] **「もうすぐ期限切れ → これ作れる」をホームのトップに**
  - 現状: `expiringItems` は画面最下部のアラート扱い。主役は「今日の夜ごはん」
  - 変更: 期限が近い食材をトップに大きく出し、その食材で作れるレシピを直下に並べる
  - 「今日の夜ごはん」「今ある食材で作れる」はその下に移す
  - ファイル: `ContentView.swift`（HomeView のセクション順）

### 6. 賞味期限プッシュ通知（FR-6-1）
- [ ] **「もやし、今日まで。これで作れるよ → [レシピ]」通知**
  - UNUserNotificationCenter でローカル通知をスケジュール
  - データは inventory.expires_at / leftover_stock.best_before から取得済み
  - 通知タップ → 該当食材 or レシピ提案へディープリンク
  - 設定画面の通知トグルと連動（Release Prep で器は設計済み）
  - 新規ファイル: `NotificationManager.swift`
  - 注意: 通知許可リクエストのタイミング（オンボーディング後 or 設定ON時）

### 7. 食事記録の動線整備（FR-4-10）
- [ ] **「作り置きから食べた / 今日作った / 外食」を選んで記録する導線**
  - 現状: 食事記録は RecipeDetailView の「記録する」と meal_records 経由でバラバラ
  - 整備:
    - 「食事を記録」エントリポイントを明確化（ホーム or 記録タブ or マイページ）
    - 何を食べた? → 作り置きから / 今日作った / 外食（自由入力）を選択
    - 作り置きから → leftover_stock の残量を減算（Phase 1B の recordMeal フロー）
    - 冷蔵庫に残ってるご飯（作り置き）の記録・表示も整備
  - ファイル: 新規 `MealRecordEntryView.swift`, `MealRecordRepository.swift`, leftover_stock 関連

---

## 🟡 中：価値を深める（フェーズ2）

### 8. 期限起点のレシピ逆引き（FR-2-12）
- [ ] 期限が近い食材を含むレシピを上位表示するソート/フィルタ

### 9. フードロス可視化（ポジティブ方向）
- [ ] **「今月◯円分の食材を救った」を達成感として見せる**
  - 罪悪感ではなく達成感がトリガー（ペルソナの「罪悪感で腰が動かない」を逆手に取る）
  - 使い切った食材 / 期限内に消費した食材をカウント

### 10. 半端な分量への対応
- [ ] 「白菜1/4だけ使う」「もやし1袋使い切り」レシピのタグ付け・絞り込み

---

## 🔵 低：将来（フェーズ3）

- [ ] レシート撮影OCR（FR-1-11）
- [ ] ネットスーパー連携（FR-1-12）
- [ ] 栄養計算ロジック（UIは準備済み、コアバリューに寄せないため後回し）

---

## 既存タスクの引き継ぎ（v0.2 todo から）

優先度を使い切り方針で見直した結果、以下は格下げ/保留:

- 在庫のカテゴリ別表示 → 中（使い切りには直結しないが在庫が増えたら有用）
- 検索画面の cuisine ソート → 低（コアバリューと無関係）
- 数量の小数点表示修正 → 高（バグなので残す。QuantityFormatter / InventoryView）
- 賞味期限3日前アラートの自動設定 → ✅ 実装済み（ExpiryDateFormatter.isExpiringSoon）

---

## 進め方の指針（手戻り防止）

1. **依存順を厳守**: オンボーディング → ざっくり在庫 → 買い物連動 → 初回提案 → ホーム入れ替え → 通知 → 食事記録動線
2. **既存コードを尊重**: MVVM + Repository パターン、命名規則、DesignSystem v2 に合わせる
3. **1タスクごとに動作確認 + git commit**
4. **詰まったら止まって相談**（一気に進めない）

---

## 設計上の注意メモ

- **ShoppingListItem に ingredientId がない**: 現状 name + unit のみ。在庫連動には ingredients_id が必須。
  buildShoppingItems で requirement.ingredientId（DBRecipeRequirementRow にあり）を保持するよう改修。
- **オンボーディングのスキップ判定**: profiles テーブルがなければ UserDefaults で onboarded フラグ管理。
  ただしデバイス変更で再表示されるので、将来は profiles テーブルに持たせるのが理想。
- **ざっくり在庫の期限**: 期限nilの食材は使い切り候補・通知の対象外になる。
  オンボーディングで入れた食材は「期限不明」として扱い、ユーザーが後から期限を足せる導線を残す。
- **ユーザー固有食材（ポルケッタ等）**: insertUserIngredient（scope=user）で既に対応済み。
  レシピ編集（調理準備 Phase 1B）で使った分を消費反映する流れに自然に乗る。
