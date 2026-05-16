# Mealink Development TODO List

## ホーム画面 (Home Screen)

### 今ある食材で作れる料理の機能改善
- [ ] **「今ある食材で作れる」の+ボタン → 今日の夜ご飯に追加**
  - 現状: +ボタンを押しても何も起きない
  - 修正: `addRecipe()`を呼び出して`rpc_add_recipe_to_today_dinner`で今日の献立に追加
  - ファイル: `ContentView.swift` (HomeView内)

### 賞味期限が近い食材の確認機能
- [ ] **賞味期限が近い食材の確認ボタンの遷移先開発**
  - 現状: ボタンはあるが遷移先がない
  - 実装内容:
    - 新しいView作成: `ExpiringIngredientsView.swift`
    - 3日以内に期限が切れる食材をリスト表示
    - 各食材の詳細（名前、賞味期限、在庫場所、数量）
    - タップで`IngredientDetailView`に遷移
  - ファイル: 新規作成 + `ContentView.swift`で遷移設定


  変更、削除ボタンをレシピカード右上の3点リーダーボタン内に格納する

  記録するボタンはホーム画面のレシピカードを開いたとき、レシピカード画面のレシピの写真の下くらいにボタン配置する
  

---

## 在庫画面 (Inventory Screen)

### 数量表示の修正
- [ ] **数量の表示が小数点なくなっていておかしいから変更**
  - 現状: 数量が整数表示になっている（例: "1本" → "1"）
  - 原因調査: `QuantityFormatter.format()`または表示ロジック
  - 修正: 小数点付き表示に戻す（例: "1.5kg"）
  - ファイル: `InventoryView.swift`, `QuantityFormatter.swift`

### カテゴリ別表示
- [ ] **野菜、果物、調味料など食材のカテゴリ別に表示**
  - 現状: 全食材が一覧表示
  - 実装内容:
    - `ingredients`テーブルから`category`カラムを取得（既に存在）
    - カテゴリでグルーピング
    - セクション分けして表示（SwiftUI `Section`または`ForEach`）
  - データ確認: `ingredients.category`が使用可能か確認
  - ファイル: `InventoryView.swift`, `DataProvider.swift`

### 賞味期限アラート
- [ ] **賞味期限の3日前になったら期限間近になった食材に追加**
  - 現状: `alert`フラグは手動設定？
  - 実装内容:
    - `ExpiryDateFormatter.isExpiringSoon()`を使用（既に3日判定ロジックあり）
    - 在庫取得時に自動で`alert: true`を設定
    - または、Viewで動的に判定して表示
  - ファイル: `DataProvider.swift`, `InventoryView.swift`

---

## 記録画面 (Record Screen / Add Inventory)

### よく使う食材の追加機能
- [ ] **よく使う食材からDBに追加できるように変更**
  - 現状: 検索して追加する必要がある
  - 実装内容:
    - よく使う食材のリストを作成（例: にんじん、じゃがいも、玉ねぎ、etc.）
    - タップで直接`IngredientSuggestion`として選択
    - 既存の追加フローに統合
  - ファイル: `AddInventoryView.swift`（該当ファイル名確認必要）

### カテゴリから食材選択
- [ ] **カテゴリから食材を選択できるような機能追加**
  - 実装内容:
    - カテゴリ一覧を表示（野菜、果物、肉、魚、調味料、etc.）
    - カテゴリ選択 → そのカテゴリの食材一覧表示
    - 食材選択 → 数量・場所・賞味期限入力
  - データソース: `ingredients`テーブルの`category`カラム
  - ファイル: `AddInventoryView.swift`（新規Viewまたは既存に追加）

---

## 検索画面 (Recipe Search Screen)

### ソート機能の追加
- [ ] **現状のソート部分の直下に、`cuisine`でのソートも追加**
  - 現状: 作れる/作れない、不足食材数、調理時間でソート
  - 追加内容:
    - ピッカーまたはボタンで「料理ジャンル」を選択
    - `cuisine`カラムでフィルタリング（和食、洋食、中華、etc.）
    - `rpc_recipe_summary`の結果を`cuisine`でフィルタ
  - ファイル: `TodayMenuView.swift`, `TodayMenuViewModel.swift`

---

## マイページ (My Page)

- [ ] **機能の追加・変更があれば記載**
  - 現状: ログアウトなど基本機能のみ？
  - 要件未定

---

## 共通タスク

- [ ] **全画面でのエラーハンドリング改善**
  - エラーメッセージの統一
  - ユーザーフレンドリーな表示

- [ ] **ローディング表示の改善**
  - 全API呼び出し時に統一されたローディングインジケータ

- [ ] **テストの追加**
  - 各機能のユニットテスト
  - UI テスト

---

## 優先順位（推奨）

### High Priority
1. 在庫画面の数量表示修正（バグ）
2. ホーム画面の+ボタン機能実装（UX重要）
3. 賞味期限アラートの自動設定

### Medium Priority
4. 在庫画面のカテゴリ別表示
5. 検索画面の料理ジャンルソート
6. 賞味期限が近い食材の確認画面

### Low Priority
7. 記録画面のよく使う食材機能
8. 記録画面のカテゴリ選択機能

---

## メモ

- 各タスクは独立して実装可能
- データベーススキーマの確認が必要な項目あり（`ingredients.category`）
- RPC関数の追加が必要な場合はSupabase SQL Editorで実行


買い物リスト追加
全体のデザイン
料理写真追加
食材追加
レシピ追加
