# Claude Code 実行プロンプト: mealink Phase 1A - リリース仕上げタスク

mealinkのリリースに向けた残タスクをまとめて実装する。コア進化(Phase 1B)の前段として、既存機能の穴を埋める作業。

## 前提

- ターゲット: 一人暮らしの若年層（大学生〜30歳前）
- データベース: Supabase (project_id: magtuazhxjlcthhqkdsh)
- 言語/FW: SwiftUI + supabase-swift
- 既存スキーマ・実装パターンを尊重し、新しい依存ライブラリは追加しない

## 最初にやること: 既存コードの調査

実装に入る前に必ず確認:

1. プロジェクト全体のディレクトリ構造
2. Supabaseクライアントの初期化箇所と呼び出しパターン
3. `Recipe`、`Ingredient`、`Inventory`の各モデル定義
4. 既存の検索画面の実装（特にレシピ検索、食材検索）
5. 既存の調理完了処理（あれば）
6. タブバー・ナビゲーションの実装パターン

既存の命名規則、ファイル分割、コーディングスタイルに合わせる。

---

## タスク1: お気に入り機能

### DB側
すでに`favorites`テーブル作成済み。スキーマ:

```sql
favorites
  - id (uuid)
  - user_id (uuid, auth.users参照)
  - source_recipe_id (uuid, recipes参照, NULL可)
  - cooking_event_id (uuid, cooking_events参照, NULL可)
  - favorited_at (timestamptz)
  - CHECK制約: source_recipe_id か cooking_event_id のどちらか一方が必ず設定される
  - UNIQUE制約: (user_id, source_recipe_id), (user_id, cooking_event_id)
```

RLS有効、`auth.uid() = user_id`のポリシーが既に設定されてる。

### 実装内容

**Phase 1Aではマスタレシピへのお気に入りのみ対応**（cooking_event_idは Phase 1Bで扱う）。

1. `Favorite`モデル作成（Decodable）
2. `FavoriteRepository`（仮）にAPIメソッド追加:
   - `addFavorite(recipeId: UUID)` - INSERT
   - `removeFavorite(recipeId: UUID)` - DELETE
   - `isFavorited(recipeId: UUID) -> Bool`
   - `listFavorites() -> [Recipe]` - お気に入りレシピ一覧
3. レシピ詳細画面に**ハートアイコン**を追加（タップでトグル）
4. レシピ一覧画面のレシピカードにも**小さいハートアイコン**を表示（タップでトグル）
5. **お気に入りタブ**を新規追加（既存タブバーに「お気に入り」or「マイレシピ」を追加）
   - お気に入りタブにはお気に入りレシピ一覧を表示
   - 空状態（まだお気に入りなし）の表示も用意

### UI設計のヒント
- ハートアイコンは標準SF Symbols (`heart` / `heart.fill`) を使用
- 色はmealinkのブランド色に合わせる（既存のColor extensionを使用）
- アニメーション: タップ時に軽くスケールアニメーション

---

## タスク2: ひらがな検索（料理名）

### 背景
ユーザーがレシピ名をひらがなで検索しても、漢字/カタカナのレシピが見つからない問題を解決。

### DB側

`recipes`テーブルには既に `name_kana` カラムがある。すべてのマスタレシピで設定済み。
pg_trgm拡張＆`recipes_name_kana_trgm_idx`インデックスも準備済み。

### 実装内容

1. 検索クエリを修正して、`name`と`name_kana`の両方で部分一致検索
   ```swift
   // Supabaseクエリの例
   .or("name.ilike.%\(query)%,name_kana.ilike.%\(query)%")
   ```

2. ひらがな⇔カタカナの正規化:
   - ユーザー入力を**ひらがなに統一して検索する**ヘルパー関数を実装
   - 例: `String.toHiragana()` extension で「カラアゲ」→「からあげ」変換
   - Foundation の `CFStringTransform` を使うと簡単:
     ```swift
     func toHiragana() -> String {
         let mutable = NSMutableString(string: self) as CFMutableString
         CFStringTransform(mutable, nil, "Hiragana" as CFString, false)
         return mutable as String
     }
     ```

3. `name_kana`はカタカナで格納されているはずなので、検索時にユーザー入力を**カタカナにも変換**して両方検索:
   ```swift
   let hiragana = query.toHiragana()
   let katakana = query.toKatakana()
   .or("name.ilike.%\(query)%,name_kana.ilike.%\(katakana)%")
   ```

4. **濁音・半濁音の正規化**（オプション）: 
   - DB側に既に`name_kana_plain`という濁点除去版があるので、これも使うとさらに柔軟に
   - 「はんはあく」→「ハンバーグ」もヒットさせたい場合

### 動作確認
- 「からあげ」で「鶏の唐揚げ」がヒット
- 「はんばーぐ」で「ハンバーグ」がヒット
- 「ぺぺろんちーの」で「ペペロンチーノ」がヒット
- 「肉」で「肉じゃが」「牛丼」「青椒肉絲」等がヒット（既存挙動）

---

## タスク3: 作った後の在庫減算（シンプル版）

### 背景
ユーザーがレシピを作った時、使った食材を冷蔵庫在庫から減らす。Phase 1Bでは「レシピ編集→減算」の高度なフローにするが、Phase 1Aではまずシンプルな実装を入れる。

### 実装内容

1. レシピ詳細画面に**「作った！」ボタン**を追加（or 既存「今日作る」フローの完了時）

2. ボタンタップ時の処理:
   - 確認ダイアログ「このレシピを作りましたか？」
   - OKなら以下を実行:
     ```
     for ri in recipe_ingredients:
         inventory_item = inventory.find(user_id, ri.ingredient_id)
         if inventory_item:
             inventory_item.quantity -= ri.amount
             if inventory_item.quantity <= 0:
                 delete inventory_item  // or quantity = 0 で残す
             else:
                 update inventory_item.quantity
     ```

3. 減算結果のフィードバック:
   - 「玉ねぎを1個使いました」
   - 「ベーコンが残り少なくなりました」
   - 「○○が足りませんでした」（在庫がなかった食材）

4. **Phase 1Aの段階では、`cooking_events`への記録はまだしない**。Phase 1Bで本格対応する。

### 注意
- 在庫が足りない場合の挙動: マイナスにしない、警告を出すだけで処理は続行
- 単位の不一致は今は無視（recipe_ingredients.unit と inventory.unit が違うケースは Phase 1Bで対応）
- トランザクションで囲む（途中で失敗したら全部ロールバック）

---

## タスク4: 画面遷移時のタブバー挙動修正

### 問題
食材追加画面とマイページ画面で画面遷移している時、タブバーを押すと**画面遷移が戻る**動作にしたい。
現状は何が起きてる？要調査（前画面に戻らない or タブ切り替えしないなど）。

### 想定される修正
- `NavigationStack`の中で、選択中のタブを再タップした時に`NavigationPath`をクリアしてルートに戻す
- 別タブをタップした時は、各タブの`NavigationStack`は維持

### 実装例
```swift
@State private var selectedTab: Tab = .home
@State private var homePath = NavigationPath()
@State private var addIngredientPath = NavigationPath()
@State private var myPagePath = NavigationPath()

TabView(selection: tabBinding) { ... }

var tabBinding: Binding<Tab> {
    Binding(
        get: { selectedTab },
        set: { newTab in
            if newTab == selectedTab {
                // 同じタブを再タップ → ルートに戻る
                switch newTab {
                case .home: homePath = NavigationPath()
                case .addIngredient: addIngredientPath = NavigationPath()
                case .myPage: myPagePath = NavigationPath()
                }
            }
            selectedTab = newTab
        }
    )
}
```

既存実装に合わせて適用すること。

---

## タスク5: 主菜・副菜の分類見直し

### 問題
レシピの主菜/副菜の分類におかしい部分があるとのフィードバック。具体的にどれがおかしいか、まずは現状確認が必要。

### 実装内容

1. **まずは現状の分類を一覧表示する** — どのレシピがどのカテゴリかをdebug用に出力 or 画面に表示
2. その情報をユーザー（Miki）に渡して、修正対象を特定する
3. DB側でカテゴリ更新が必要なら、SQLを生成（私が後で実行）

Claude Codeはここでは「現状把握」だけ進めて、具体的な修正はMiki + 私（このセッション）で決めてからDB更新する。

参考: 現状のカテゴリ分布
- 主菜(main): 11
- 副菜(side): 4
- 汁物(soup): 4
- ご飯(rice): 6
- 麺類(noodle): 5
- デザート(dessert): 0

---

## タスク6: その他の細かい改善

1. **スワイプした時にタイトルが上に来る**
   - レシピ詳細画面で、スクロール時にナビゲーションバーのタイトルが現れる挙動
   - `.toolbar`と`.navigationTitle`の組み合わせで実装
   - `.toolbarTitleDisplayMode(.inline)`または`.large→.inline`の自動切り替え

2. **食材追加画面の履歴**
   - 過去に追加した食材を「最近追加した」セクションに表示
   - `inventory`テーブルの`updated_at`または`created_at`でソート
   - もしくは、削除済みも含めた追加履歴を別テーブルで管理（今はやらない、シンプル実装で）
   - 既に「よく使う食材」機能があれば、それと統合 or 並列表示

---

## 動作確認

実装完了後、以下を確認:

- [ ] レシピ詳細でハートをタップ → お気に入り登録される、UI反映される
- [ ] お気に入りタブにレシピが表示される
- [ ] お気に入り解除も動く
- [ ] 「からあげ」検索で「鶏の唐揚げ」がヒット
- [ ] 「はんばーぐ」検索で「ハンバーグ」がヒット
- [ ] 「作った！」ボタンを押すと、在庫が減る
- [ ] 在庫不足の食材があっても、エラーにならず警告だけ出る
- [ ] タブバーを再タップするとルートに戻る
- [ ] 別タブをタップしても各タブのナビ状態は維持される

## 進め方の推奨

1. 最初に既存コードを調査
2. タスク2（ひらがな検索）→ タスク1（お気に入り）→ タスク3（在庫減算）→ タスク4（タブバー）→ タスク5（分類調査）→ タスク6（細かい改善）の順で進める
3. 各タスク完了ごとにgit commitを推奨
4. 詰まったら止まって質問する（無理に進めない）
