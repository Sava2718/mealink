# Handoff: MEALINK Screens — v2 / Editorial Calm

## Overview
MEALINK iOSアプリ (SwiftUI / Supabase) の全14画面 + 画面遷移の高精度デザインリファレンス (リデザイン版)。
要件定義書 (`requirements.md`) と既存実装 (`mealink/mealink/*.swift`) を踏まえつつ、
全体トーンを **静かで編集的 (Editorial Calm)** に統一しています。

このパッケージは、Claude Code で **既存の SwiftUI コードベース内で実装/置き換え** することを想定しています。

## About the Design Files

`screens/` 配下の HTML / JSX ファイルは **デザインリファレンス** です。プロダクションコードとしてそのままコピーするものではありません。

タスクは「これらの HTML デザインを、既存の MEALINK iOS コードベース (SwiftUI + MVVM + Repository パターン) で再現する」こと。
まずは `mealink/mealink/DesignSystem.swift` を **下記の v2 トークンで上書き** することから始めるとスムーズです。

## Fidelity

**High-fidelity (hifi)**。色・タイポ・スペーシング・コンポーネント形状は意図して厳密に設計されています。
画像は全てニュートラルカラーのプレースホルダ。本実装時には `AsyncImage` (Supabase Storage / `photo_url`) と差し替えてください。

---

## Design Philosophy — Editorial Calm

レシピアプリは情報量が多く、すぐにごちゃつきます。MEALINK では下記の原則を守ります:

1. **静かさ最優先**。彩度の高い色・大きな影・派手なグラデーションは使わない
2. **タイポで構造を作る**。見出しは明朝(セリフ)で印象、本文はサンセリフで読みやすく、数値は欧文タビュラ
3. **ヘアラインで区切る**。`0.5px` の細線が主役。カードに影は使わない (`box-shadow` 禁止)
4. **絵文字は使わない**。アイコンはストロークの線画 SVG で統一
5. **日本語と英語を併置**。Eyebrow ラベル (10px 全角キャップス + letter-spacing) でセクションを規律化
6. **数字は控えめに、しかし美しく**。料理時間・人数・スコアなどはセリフフォントで大きく置く

---

## Design Tokens (v2)

### Colors
| 用途 | Hex | 用例 |
|---|---|---|
| **bg** | `#F5F1EA` | アイボリー、画面背景 |
| **surface** | `#FBF8F2` | カード/シート背景 |
| **surfaceSunken** | `#EFEAE0` | 一段下の沈み色 |
| **ink** | `#1F1A15` | 主要テキスト、Primaryボタン |
| **inkSoft** | `#3D352C` | 副テキスト強 |
| **sub** | `#7A6E60` | 副テキスト |
| **muted** | `#A39685` | 補助テキスト/プレースホルダ |
| **hairline** | `rgba(31,26,21,0.10)` | 区切り線 |
| **hairlineStrong** | `rgba(31,26,21,0.18)` | 強めの区切り線 |
| **accent** (terracotta) | `#B85433` | 強調 (使い所は限定) |
| **accentSoft** | `#E8D3C5` | accent の薄色 |
| **sage** | `#6F8159` | success / "作れる" |
| **ochre** | `#B8861F` | warning / 期限警告 |
| **clay** | `#A0413A` | danger / 削除 |

### Typography
- **Serif**: `"Noto Serif JP", "Hiragino Mincho ProN", "YuMincho", serif` — 見出し・料理名・本文の強調
- **Sans**: `"Hiragino Sans", "Hiragino Kaku Gothic ProN", -apple-system` — UI本文・ボタン・ラベル
- **Number**: `"SF Pro Display", -apple-system` — 時間・kcal・スコアなど

#### Type scale (推奨)
| Role | Size | Weight | Font |
|---|---|---|---|
| Display L | 28-34px | 500 | Serif |
| Display M | 22-26px | 500 | Serif |
| Heading | 18px | 500 | Serif |
| Body | 14-15px | 400 | Serif / Sans 用途で使い分け |
| Small | 12-13px | 400 | Sans |
| Eyebrow | 10-11px | 600 | Sans (letter-spacing 1.6px, UPPERCASE) |
| Number L | 32-96px | 500 | Serif (タビュラ) |
| Number S | 11-14px | 400-500 | Sans / NUM |

### Spacing
xs:4 / sm:8 / md:12 / lg:16 / xl:20 / xxl:24 / xxxl:28 / sect:32-40

### CornerRadius
基本 **4px**。最大 **8-12px** (シートヘッダの上端のみ)。20px超は禁止。

### Shadow
**使用禁止**。深さは `surface` の濃淡 + `hairline` で表現。
唯一の例外: モーダル/シート presentation 時のシステムデフォルト dim。

### Buttons
- **Primary**: bg `ink`, text `bg`, radius 4, font Sans 13px ALL-CAPS letter-spacing 0.8px
- **Ghost**: transparent + `0.5px solid ink`, text `ink`, same radius/font
- **Danger**: ghost + border `clay` + text `clay`

### Iconography
ストロークアイコン (1.4-1.6px stroke, 22px viewbox)。
`tokens.jsx` の `<Icon>` 内に18種定義済み (home / inv / fridge / search / user / chev / back / close / clock / check / minus / trash / alert / flame / calendar / gear / snow / box / cam / edit / cloud / heart / plus)。

### Image placeholders
塗り無し or 単色 (warm / sage / rose / sky / sand / ink)。**縞模様は禁止**。
左下にモノスペース小文字でラベル可。

---

## Screens / Views

### ① 認証 (Auth) — `screens-home.jsx :: AuthScreen`
既存: `mealink/AuthView.swift`

#### A. メール入力
- 上: Eyebrow "Magic Link" + Display "MEALINK" (Noto Serif 44px) + 日本語サブコピー (Serif 12px line-height 1.8)
- 下: Eyebrow "Email address" + 下線つきメール入力 (border-bottom 0.5px ink) + Primary ボタン "ログインリンクを送る"
- ロゴアイコン無し、ワードマークのみ

#### B. 送信完了
- 同レイアウトで Eyebrow "Sent" + Display "メールを確認してください" + アウトラインのみのカード "↗ メール内のリンクをタップ"

### ② ホーム — `screens-home.jsx :: HomeEmpty / HomePlanned / AddRecipeScreen`
既存: `mealink/ContentView.swift :: HomeView`

#### ヘッダー
- 左: Eyebrow "5月16日 (金)" + Display "今日の\n夜ごはん。" (Serif 28px)
- 右: Serif 32px の日付数字 "16" (opacity 0.3)

#### A. 空状態
- 中央寄せ Eyebrow + Serif サブコピー "まだ決まっていません" + Primary "献立を探す"
- Hairline 区切り → セクション "From your fridge / 今ある食材で作れる" → リスト3行 (画像72px + 食材名 + メタ + + アイコン)
- 一番下: アウトラインの warning ボックス (ochre border)

#### B. レシピを選ぶ (sheet)
- ヘッダー: 左 close + 中央 Eyebrow "Browse · 12 recipes"
- Display "レシピを\n選ぶ。" + 下線つき検索 + テキストタブのカテゴリ (active は 1.5px ink 下線)
- 2列グリッド、画像 + Eyebrow + Serif 名前 + meta + "○ READY" or "− 2 ITEMS"

#### C. 献立確定
- Eyebrow "Main · 主菜" → 画像 (h200) → Display "鶏ももの\n照り焼き" → 数値メタ (25 min | 2 servings | ○ READY) → Primary "食べたことを記録する"
- Eyebrow "Side · 副菜" → 副菜カード (スワイプ削除状態を表示。背景に clay 全面 + 🗑+削除、前面カードが左に -80px)
- 破線で区切った "+ もう一品追加する"
- 栄養サマリー: Eyebrow "Nutrition" + Metric "72 / Score / 100" + バー4本 (1px ground line + 2px ink overlay)

#### Behavior
- メインカードタップ → ⑤B レシピ詳細
- 「記録する」 → `recordMeal()`
- 左スワイプ → 削除露出 → タップで `removeRecipeFromDinnerPlan`
- **変更ボタンは廃止**。再選択はホーム下部 "もっと見る" / "もう一品追加" で代替

### ③ 在庫 — `screens-inventory.jsx`
既存: `InventoryView.swift`, `IngredientDetailView.swift`

#### A. 一覧
- Eyebrow "Inventory · 在庫" + Display "冷蔵庫の\n中身。"
- メトリック行 (横並び 8 Items | 2 Expiring | 右に Eyebrow "2 alerts")
- カテゴリタブ (テキストのみ、active は下線)
- リスト: 各行 `01` 連番 (Serif muted 22px) + 食材名 (Serif 16) + 英名 Eyebrow + 数値 (NUM) + 期限 (alert時は ochre 太字)

#### B. シート
- 上端: ハンドル + Eyebrow "02 · Milk" + Display "牛乳"
- 数値 + Tag "2 days left" (ochre アウトライン)
- "Record" セクション + "Use it in / 作れるレシピ" 横スクロール + Primary "この食材を追加"

### ④ 記録 — `screens-record.jsx`
既存: `RecordInputView.swift`, `ManualInputView.swift`

#### A. トップ
- Eyebrow + Display "食材を\n追加する。"
- "Quick add / よく使う食材" — 4x2 グリッド、**全カード境界 0.5px ヘアライン**で枠を切る。各セル `Serif 食材名 + Eyebrow 英名` のみ (絵文字無し)
- "Methods / その他の追加方法" — 行リスト (line アイコン + タイトル + 説明 + Soonバッジ + chev)

#### B. 手入力
- 下線つきフィールド (Material風)。`下線 0.5px + Serif 22px の値`
- 数量 + 単位は横並び
- 保管場所: 3択タブ、active は ink 塗り + bg 文字
- Primary "在庫に追加する"

### ⑤ 検索 — `screens-search.jsx`
既存: `TodayMenuView.swift`, `RecipeDetailView.swift`, `RecipeStepsView.swift` (未実装)

#### A. 一覧
- Display "レシピを\n探す。" + 検索 + テキストタブ + 2列グリッド (フォーマットは ②B と同じ)

#### B. 詳細
- フルブリードのヒーロー画像 (h360) + 上に back/heart 円ボタン (rgba(31,26,21,0.55) backdrop-blur)
- 下に Eyebrow "Main · 主菜 · 02" + Display "鶏ももの\n照り焼き。"
- 横3分割のメトリック (Minutes / Servings / kcal — `<Metric>` を使用)
- ステータスドット ● + Eyebrow "○ 今すぐ作れる · Ready to cook"
- 材料リスト: 食材名 + Eyebrow英名 + 数量 (NUM) + ステータスラベル (sage/clay/muted)
- 不足アラート (ochre 0.5px アウトライン)
- 底部: Primary "今日作る · Add to tonight" + Ghost "作り方を見る ↓"

#### C. 作り方
- ヘッダー: back / Eyebrow "Step 2 of 4" / close
- 4分割の極細プログレスバー
- 巨大な番号 `02` (Serif 64px) + Display "Sear the\nchicken."
- 画像 → Serif本文 → 引用風 Tip ブロック (左 2px ink ボーダー)
- "Coming up" 残り手順を控えめにリスト
- 底部固定: Ghost "戻る" + Primary "次のステップ →"

### ⑥ マイページ — `screens-mypage.jsx`
既存: `MyPageView.swift`, `HealthLogView.swift`

#### A. ヘルスログ
- ヘッダー右に歯車ボタン (0.5px ヘアライン四角)
- 巨大スコア `78` (Serif 96px) + "/ 100" + "↑ +6 from yesterday"
- 引用風ヒント
- "Nutrition / 栄養バランス" — 1px hairline ground + 2px ink overlay バー5本
- "Today's meals / 今日の食事" — 左カラム Eyebrow (時間帯) / 右カラム Serif メニュー名
- カレンダー導線 — アイコン + Eyebrow + Serif

#### B. 設定
- iOS の Insetグループドリスト感は捨て、ヘアライン区切りの素直なリストに

#### C. カレンダー
- ヘッダー: close + Eyebrow + RECORDED日数 (NUM)
- "2026 · May" Eyebrow + Display "5月。" (Serif 34)
- 曜日: Sun/Mon... を Eyebrow キャップス
- 日付セル: 罫線で罫紙のように区切る。今日は ink 塗り、記録ありは小ドット
- 下: 選択日 + スコア + 横並びサムネ

---

## Interactions & Behavior (変更なし)

```
[起動] → SessionGateView判定
  未認証 → ① Auth → 送信 → リンク → ② Home(Empty)
  認証済 → ② Home

[タブ] 下部TabView (5タブ)
  ホーム ↔ 在庫 ↔ 記録 ↔ 検索 ↔ マイページ

[ドリルダウン]
  ②A → ②B → ②C
  ②C → ⑤B (タップ)
  ②C ←swipe→ 削除
  ③A → ③B (.sheet)
  ④A → ④B → ③A (反映)
  ⑤A → ⑤B → ⑤C
  ⑤B → ②C (今日作る)
  ⑥A → ⑥B → ① (ログアウト)
  ⑥A → ⑥C (.sheet)
```

アニメーション:
- 画面遷移は iOS デフォルト
- スワイプ削除は `.swipeActions(edge: .trailing, allowsFullSwipe: true)` 1行で実装
- 押下フィードバックは `scaleEffect(0.97)` 程度の控えめなものに

---

## DesignSystem.swift 書き換え方針

既存 `mealink/mealink/DesignSystem.swift` を **以下の方向に書き換え** ます:

```swift
// Color extension
static let bg = Color(hex: "#F5F1EA")
static let surface = Color(hex: "#FBF8F2")
static let ink = Color(hex: "#1F1A15")
static let sub = Color(hex: "#7A6E60")
static let muted = Color(hex: "#A39685")
static let hairline = Color(hex: "#1F1A15").opacity(0.10)
static let accent = Color(hex: "#B85433")
static let sage = Color(hex: "#6F8159")
static let ochre = Color(hex: "#B8861F")
static let clay = Color(hex: "#A0413A")

// Typography
struct Typography {
  static let display = Font.custom("NotoSerifJP-Medium", size: 28)
  static let displayLarge = Font.custom("NotoSerifJP-Medium", size: 34)
  static let heading = Font.custom("NotoSerifJP-Medium", size: 18)
  static let bodySerif = Font.custom("NotoSerifJP-Regular", size: 15)
  static let body = Font.system(size: 14, weight: .regular)
  static let small = Font.system(size: 12, weight: .regular)
  static let eyebrow = Font.system(size: 10, weight: .semibold)  // .tracking(1.6)
  static let numberLarge = Font.custom("NotoSerifJP-Medium", size: 32)
  static let numberHuge = Font.custom("NotoSerifJP-Medium", size: 96)
}

// Primary button
struct PrimaryButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(.system(size: 13, weight: .semibold))
      .tracking(0.8)
      .textCase(.uppercase)
      .foregroundColor(.bg)
      .frame(maxWidth: .infinity)
      .padding(.vertical, 14)
      .background(Color.ink)
      .cornerRadius(4)
      .scaleEffect(configuration.isPressed ? 0.98 : 1)
  }
}
```

Noto Serif JP は Google Fonts から `.ttf` をダウンロード → `Resources/Fonts/` に追加 → `Info.plist > UIAppFonts` に登録。

---

## Files in this bundle

- `README.md` — このドキュメント
- `screens/MEALINK Screen Map.html` — 全画面の単一HTMLマップ (ブラウザで開いて確認)
- `screens/tokens.jsx` — デザイントークン + 共通コンポーネント定義
- `screens/screens-home.jsx` — 認証 + ホーム + レシピ選択
- `screens/screens-inventory.jsx` — 在庫一覧 + 詳細シート
- `screens/screens-record.jsx` — 記録トップ + 手入力
- `screens/screens-search.jsx` — 検索 + レシピ詳細 + 作り方
- `screens/screens-mypage.jsx` — マイページ + 設定 + カレンダー

既存 Swift 実装の対応先:
- `mealink/mealink/ContentView.swift`
- `mealink/mealink/AuthView.swift`
- `mealink/mealink/InventoryView.swift`
- `mealink/mealink/IngredientDetailView.swift`
- `mealink/mealink/RecordInputView.swift`
- `mealink/mealink/ManualInputView.swift`
- `mealink/mealink/TodayMenuView.swift`
- `mealink/mealink/RecipeDetailView.swift`
- `mealink/mealink/RecipeStepsView.swift` ← 未実装
- `mealink/mealink/MyPageView.swift`
- `mealink/mealink/HealthLogView.swift`
- `mealink/mealink/DesignSystem.swift` ← 大幅書き換え

---

## How to use this handoff in Claude Code

```bash
cp -r design_handoff_mealink_screens /path/to/mealink/
cd /path/to/mealink
claude
```

おすすめのプロンプト順:

**Step 1 — トークンを置換**
```
design_handoff_mealink_screens/README.md の "DesignSystem.swift 書き換え方針" を読んで、
mealink/mealink/DesignSystem.swift を v2 トークンで書き換えてください。
Noto Serif JP のフォント登録手順も Info.plist に反映してください。
```

**Step 2 — 画面を一つずつ移植**
```
HomeView (ContentView.swift 内) を、design_handoff_mealink_screens/screens/screens-home.jsx の
HomeEmpty / HomePlanned デザインに合わせて書き換えてください。
副菜カードは .swipeActions で削除のみ。変更ボタンは廃止します。
```

```
RecipeDetailView を screens-search.jsx の RecipeDetailScreen に合わせて書き換え。
ヒーロー画像はフルブリード、メトリックは 3 分割。
```

**Step 3 — 未実装画面の新規作成**
```
RecipeStepsView.swift を screens-search.jsx の RecipeStepsScreen を元に新規実装してください。
RecipeStepsViewModel を作り、ステップの進行状態を管理します。
```

画面ごとに 1 プロンプトずつ進めるとレビューが楽です。
