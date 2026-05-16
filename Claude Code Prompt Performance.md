# Claude Code 実行プロンプト: 検索画面 & レシピ詳細のパフォーマンス改善

mealinkアプリの検索画面とレシピ詳細画面が重い問題を解消する。
3つの症状を直す:

1. **検索バー/検索画面をタップしてからキーボードが出るまでが極端に遅い**
2. **検索結果やカテゴリ一覧の表示時のスクロールが重い**
3. **レシピ詳細画面の画像読み込みが遅い**

## 前提情報

### DB側の対応は完了済み

すでに以下が完了しているので、これらは触らないでよい:

- `recipes`テーブルに以下のインデックスが追加されている
  - `recipes_category_idx` (category, scope='master')
  - `recipes_name_trgm_idx` (name, pg_trgm GIN)
  - `recipes_name_kana_trgm_idx` (name_kana, pg_trgm GIN)
  - `recipes_scope_category_idx` (scope, category)
- `recipes`テーブルに **`thumb_url`カラムが追加済み**（既存`photo_url`に加えて）
- Storageに2サイズの画像が用意されている
  - `recipe-photos/thumb/{name}.jpg` — 400px、平均33KB（一覧用）
  - `recipe-photos/full/{name}.jpg` — 800px、平均145KB（詳細用）
- 全30レシピで `photo_url`（full）と `thumb_url`（thumb）が設定済み

### カテゴリ値

`recipes.category`の取りうる値: `main` / `side` / `soup` / `rice` / `noodle` / `dessert`

## 最初にやること: 既存コードの調査

実装に入る前に、以下を必ず確認してから書き始める:

1. プロジェクトのディレクトリ構造を把握
2. Supabase接続方法を確認（`supabase-swift`使用か、独自実装か）
3. `Recipe`モデルの定義を確認 — `thumbUrl`または`thumb_url`を扱うプロパティが既にあるか
4. 検索画面のファイル名を特定（`SearchView.swift` 等）
5. レシピ詳細画面のファイル名を特定（`RecipeDetailView.swift` 等）
6. レシピ一覧/カテゴリ表示で画像を出している箇所のファイル名を特定
7. 画像読み込みに使っているコンポーネントを確認（`AsyncImage`か、サードパーティライブラリか）

既存パターンを尊重し、新しいライブラリは勝手に追加しない（後述のNuke/Kingfisher導入は提案として明示する範囲のみ）。

## 修正内容

### 1. Recipeモデルに thumb_url を追加

`Recipe`構造体に`thumbUrl: String?`プロパティを追加する。
Decodable実装で`thumb_url` ⇔ `thumbUrl`のマッピングを忘れずに。

```swift
struct Recipe: Identifiable, Decodable {
    // 既存のプロパティ群はそのまま
    let photoUrl: String?
    let thumbUrl: String?  // 追加

    enum CodingKeys: String, CodingKey {
        // 既存のマッピングはそのまま
        case photoUrl = "photo_url"
        case thumbUrl = "thumb_url"  // 追加
    }
}
```

### 2. 一覧表示で thumb_url を使う

検索結果、カテゴリ一覧、レシピ一覧など **複数レシピをスクロール表示する全画面** で、画像URLを`photoUrl`から`thumbUrl`に変更する。
fallback: `thumbUrl ?? photoUrl ?? nil`。thumb_urlがnilのレシピが将来出てもクラッシュしない。

レシピ詳細画面だけは引き続き`photoUrl`を使う（メイン画像）。

### 3. 検索画面の「キーボードが出るまで遅い」問題の修正

**最も重要なポイント。原因は以下のいずれか or 複数:**

#### 原因A: 画面の`onAppear`または`init`で重い処理を同期実行している

- 検索画面を開いた瞬間に全レシピをfetchしている
- メインスレッドでDBクエリを呼んでいる
- 大量のViewを一度に構築している

→ 対策:
- `onAppear`内の処理を`Task { ... }`で非同期化、`await`でDB呼び出し
- 検索画面の初期表示は「カテゴリボタンと検索バーだけ」の軽量な構造にする
- 全レシピのプリフェッチは不要。検索文字列が入るかカテゴリが押されてから初めてfetchする

#### 原因B: 検索バーが`@FocusState`や`TextField`の処理で重くなっている

- `TextField`に重いmodifier（背景画像、複雑なshape、heavy customization）がついている
- `.searchable()`使用時に`searchResults`計算プロパティが重い処理を毎フレーム実行している

→ 対策:
- 検索バーは標準的な`TextField` + `.focused($isSearchFocused)`のシンプルな構成に
- `searchResults`を計算プロパティではなく`@State var searchResults: [Recipe] = []`にして、検索実行時のみ更新する

#### 原因C: 検索画面の上位に重い親Viewがある

- TabViewやNavigationStackでメモリ食ってる場合がある

→ 対策:
- 検索画面のbodyに`print("SearchView body rendered")`を一時的に入れて、何度再描画されてるか確認
- `@State`や`@ObservedObject`の更新が画面遷移時に大量に発生してないかチェック

### 4. 検索のdebounce実装

ユーザーが文字を打つたびにDB問い合わせするとカクつくので、入力停止から300ms待ってから検索する。

```swift
@State private var searchText: String = ""
@State private var debouncedText: String = ""

.onChange(of: searchText) { _, newValue in
    Task {
        try? await Task.sleep(for: .milliseconds(300))
        if newValue == searchText {  // 最新の入力と一致したら検索実行
            debouncedText = newValue
            await performSearch(query: newValue)
        }
    }
}
```

### 5. レシピ詳細画面の画像読み込み高速化

#### 現状確認
- `AsyncImage`を使っているか確認
- 使っている場合、`AsyncImage`はキャッシュが弱く、画面再表示のたびにダウンロードする

#### 対策（軽い順）

**Aプラン: AsyncImage + URLCache（追加ライブラリなし、推奨）**

アプリの起動時にURLCacheを設定する。`@main`の`App`構造体の`init()`で:

```swift
init() {
    let cache = URLCache(
        memoryCapacity: 50 * 1024 * 1024,   // 50MB メモリ
        diskCapacity: 200 * 1024 * 1024,    // 200MB ディスク
        diskPath: "image_cache"
    )
    URLCache.shared = cache
}
```

これだけでiOSの標準HTTPキャッシュが効くようになり、`AsyncImage`の2回目以降の読み込みが大幅に早くなる。
**追加ライブラリ不要、最も低リスクなのでこれを採用する。**

**Bプラン（参考、今回は採用しない）**: Nuke or Kingfisher を導入する案もあるが、依存追加になるため今回は見送る。Aプランで効果不足の場合に再検討する。

#### プレースホルダー表示

`AsyncImage`はロード中の表示が貧弱なので、`phase`で分岐:

```swift
AsyncImage(url: URL(string: recipe.photoUrl ?? "")) { phase in
    switch phase {
    case .empty:
        Rectangle()
            .fill(Color.gray.opacity(0.1))
            .overlay(ProgressView())
    case .success(let image):
        image.resizable().aspectRatio(contentMode: .fill)
    case .failure:
        Rectangle()
            .fill(Color.gray.opacity(0.1))
            .overlay(Image(systemName: "photo"))
    @unknown default:
        EmptyView()
    }
}
```

一覧側も同じパターン（ただしURLは`thumbUrl`）。

### 6. 検索クエリ自体の最適化

Supabaseへの検索クエリで、以下を確認:

- `select('*')`ではなく必要なカラムだけ取得（特に一覧画面では`description`等の重いカラムは省く）
  - 一覧で必要: `id, name, category, cuisine, cook_time, servings, thumb_url`
  - 詳細で必要: 全カラム
- カテゴリ絞り込みは `.eq('category', categoryValue).eq('scope', 'master')` の順で（既存インデックス活用）
- 名前検索は `.ilike('name', '%\(query)%')` または `.textSearch()` を使う
- `limit(50)`等で取得件数を制限（30レシピしかないが、将来増えた時のため）

## 動作確認

実装完了後、以下を確認:

1. ビルドエラーなし
2. 検索画面を開いてから検索バーをタップ → 1秒以内にキーボード出現
3. 検索文字を入力 → カクつきなく追従、結果は0.3秒待ってから表示
4. カテゴリボタン（主菜・副菜・汁物・ご飯・麺類・デザート）押下 → 各カテゴリのレシピが瞬時に表示
5. レシピ詳細画面を開く → 画像が初回1〜2秒、2回目以降は即座に表示
6. デザートカテゴリは「該当なし」が表示される（データ0件）
7. 検索画面の一覧画像はサムネ（小さい・軽い）、詳細画面の画像はフルサイズ（鮮明）

## 補足事項

- 既存のColor extension、共通コンポーネント、コーディングスタイルを尊重する
- アクセシビリティラベルは入れなくてもよい（後で対応）
- 上記の修正の途中で、もし「これは既存実装と大きく違うので確認したい」という箇所が出たら、実装を止めて質問する
- 修正前にgitで現在の状態をcommitしておくこと推奨
