# Handoff: MEALINK Screen Designs

## Overview
MEALINK iOSアプリ (SwiftUI / Supabase) の全14画面 + 画面遷移の高精度デザインリファレンス。
要件定義書 (`requirements.md`) と既存実装 (`mealink/mealink/*.swift`) を踏まえて、
現状のUIを整理・統一しつつ、未実装画面 (作り方ステップ、食材詳細シート、設定画面 等) も含めて書き出しています。

このパッケージは、Claude Code で **既存の SwiftUI コードベース内で実装/置き換え** することを想定しています。

## About the Design Files

`screens/` 配下の HTML / JSX ファイルは **デザインリファレンス** です。プロダクションコードとしてそのままコピーするものではありません。

タスクは「これらの HTML デザインを、既存の MEALINK iOS コードベース (SwiftUI + MVVM + Repository パターン) で再現する」ことです。
すでに以下の仕組みが揃っているので、それを最大限再利用してください:

- `mealink/mealink/DesignSystem.swift` — Colors, Typography, Spacing, CornerRadius, ShadowStyle, ButtonStyles
- `mealink/mealink/Components.swift` — 再利用UIコンポーネント
- 各画面の既存 ViewModel (HomeViewModel, InventoryViewModel, RecipeDetailViewModel 等)
- `Features/` 配下のモジュール構造

## Fidelity

**High-fidelity (hifi)**。色・タイポ・スペーシング・コンポーネント形状は既存の `DesignSystem.swift` のトークンと一致しています。HTMLの値ではなく、必ず Swift 側の `Color.primary` / `Typography.pageTitle` / `Spacing.lg` 等を参照してください。

画像は全てストライプ柄のプレースホルダで、本実装時には `AsyncImage` (Supabase Storage / `photo_url`) と差し替えてください。

---

## Screens / Views

画面は6セクションに分類されます。番号付きで並んでいるものはユーザーフロー順です。

### ① 認証 (Auth)
既存実装: `mealink/AuthView.swift`, `mealink/AuthService.swift`

#### A. メール入力画面 (`AuthScreen` initial)
- **Purpose**: 初回起動時。Supabase Magic Link で認証開始
- **Layout**: 中央寄せの縦カラム。ロゴ(76x76, primary グラデーション) → アプリ名 "MEALINK" (28px bold, letter-spacing 2) → サブコピー → メール入力 → CTA
- **Components**:
  - ロゴ: 76x76, border-radius 22, 背景 `linear-gradient(135deg, #FF6B35, #E55A2B)`, shadow `0 12px 28px #FF6B3540`, 中身は🍳絵文字
  - サブコピー: "冷蔵庫から、今日の献立まで。\n食生活、最適化。"
  - メール入力: bg `#FFF`, border `#E8E8E8`, padding 14/16, radius 12, font 15px
  - CTA: "ログインリンクを送る", 背景 primary `#FF6B35`, 白文字, padding 15/0, radius 12, shadow `0 8px 20px #FF6B3550`
  - 注釈: "パスワード不要・Magic Link 認証"
- **Behavior**: タップ → Supabase `signInWithOtp(email:)` → 送信完了画面 (B)

#### B. 送信完了画面 (`AuthScreen sent`)
- 同じ画面の状態違い。緑✓アイコン (64x64) + "メールを確認してください" + "you@example.com にログインリンクを送りました。"
- バナー: "📬 リンクをタップでログイン" (背景 primaryLight `#FFE8DE`, 文字 primaryDark)
- メール内リンクタップ → `SessionGateView` 経由でホームへ

---

### ② ホームタブ
既存実装: `mealink/ContentView.swift` 内の `HomeView`

#### A. 空状態 (`HomeEmpty`)
- **Purpose**: 今日の献立未設定
- **Header**: 左: "おはよう 👋" (13px, textLight) + "今日の夜ごはん" (24px bold) / 右: 日付チップ (primaryLight 背景, primary 文字, padding 6/12, radius 999)
- **Empty Card**: 中央寄せ。🍽️ 56px → "今日の献立がまだ決まっていません" (textLight) → CTA "献立を探す" (primary)
- **Suggestion Section**: タイトル "今ある食材で作れる" + "もっと見る ›" (primary). 横並びの提案カード3つ、各カード: サムネ 64x64 + 名前 + ⏱時間 + ✓作れるバッジ + 右端 + ボタン (primary, 28x28 円)
- **Alert Card**: 賞味期限近い食材の警告 (背景 `#FFF7E6`, ⚠️アイコン, "確認"ボタン)
- **Behavior**:
  - 「献立を探す」/「もっと見る」→ ② B
  - + ボタン → そのレシピを直接 `addRecipeToDinnerPlan`
  - "確認" → ③ 在庫一覧

#### B. レシピを選ぶ (`AddRecipeScreen`)
- ナビゲーション: シート風の `navigationDestination`。タイトル "レシピを選ぶ"
- 検索バー (radius 12) → カテゴリチップ (すべて/主菜/副菜/汁物/ごはん/麺類, 選択時 primary 背景) → "○件" + "作れるものだけ" トグル
- 2列グリッド: カード = サムネ(高さ100) + 名前(13px) + ⏱時間 + ✓/不足バッジ
- **Behavior**: タップで `addRecipe()` 実行 → ② C に戻る

#### C. 献立確定 (`HomePlanned`)
- メインメニューカード: サムネ(高さ150) + 名前(18px bold) + ⏱/👥/✓作れる + 「✓ 記録する」ボタン (緑系)
- 下に「変更 / 削除」2ボタン
- 副菜の小型カード (横並び 70x70 サムネ + 名前 + メタ)
- "+ もう一品追加する" (破線ボーダー)
- "この献立の栄養" カード: 推定スコア + 栄養バー4本
- **Behavior**:
  - メインカードタップ → ⑤B レシピ詳細
  - "記録する" → `recordMeal()` → トースト → 空状態に戻る
  - "変更" → ②B (置換モード, `replacingIndex` を設定)
  - "削除" → `removeRecipeFromDinnerPlan`

---

### ③ 在庫タブ
既存実装: `mealink/InventoryView.swift`, `mealink/IngredientDetailView.swift`

#### A. 在庫一覧 (`InventoryScreen`)
- タイトル "冷蔵庫の中身" (24px bold)
- 保管場所フィルタチップ: 🦴すべて / ❄️冷蔵 / 🧊冷凍 / 🏠常温
- サマリーカード: "Nアイテム" + 縦区切り線 + "N件 期限間近" (warning 色)
- リスト: 各カード = 絵文字アイコン(50x50, bg `#FAFAF8`) + 名前 + (2箇所バッジ) + (⚠️) + 数量 + 期限 + ›

#### B. 食材詳細シート (`IngredientDetailScreen`)
- iOS Sheet (`.sheet(item:)`) で下から出現。背景 dimmed
- ハンドル → 食材ヘッダー (絵文字 + 名前 + 合計 + 期限バッジ)
- "記録" セクション: 各記録ごとのカード (数量 + 場所 + 期限 + 編集/削除)
- "これを使うレシピ" 横スクロール (サムネ + 名前 + ✓作れる)
- 底部 CTA "+ この食材を追加" (primary)

---

### ④ 記録タブ
既存実装: `mealink/RecordInputView.swift`, `mealink/ManualInputView.swift`

#### A. 追加トップ (`RecordScreen`)
- タイトル "食材を追加"
- "よく使う食材" 4列グリッド: 🥚卵 / 🥛牛乳 / 🍚米 / 🍗鶏肉 / 🥩豚肉 / 🧅玉ねぎ / 🥕にんじん / 🥬キャベツ (各カード bg white, radius 12)
- アクションカード3つ: レシートを撮影(#56ACC7) / 食材を手入力(#68C29E) / ネットスーパー履歴(#F3A16E). アイコン48x48 円 + タイトル + 説明 + CTAボタン
- **Behavior**: クイック食材タップ → B (定数prefill)

#### B. 手入力フォーム (`ManualInputScreen`)
- 同じ画面のフォーム展開状態
- 食材名(text) + 数量(decimal) + 単位(個/g/ml/本/枚/パック menu) + 保管場所(3択タブ ❄️冷蔵/🧊冷凍/🏠常温) + 賞味期限(YYYY-MM-DD)
- "追加する" (primary, full-width) → `searchIngredients` → 既存なし時 `insertUserIngredient` → `insertInventory`

---

### ⑤ 検索タブ
既存実装: `mealink/TodayMenuView.swift`, `mealink/RecipeDetailView.swift`, `mealink/RecipeStepsView.swift`

#### A. 検索一覧 (`SearchScreen`)
- 検索バー → カテゴリチップ → "件数" + "作れるものだけ" トグル(オン状態)
- 2列グリッド (ホームB と同レイアウト、ただし NavigationLink で詳細へ)

#### B. レシピ詳細 (`RecipeDetailScreen`)
- Hero (高さ280) 上部に戻る○ボタン (rgba(0,0,0,.35)) + ステータスバッジ ("✓ 今すぐ作れる" success / "⚠️ 不足N品" warning)
- ヘッダーカード (heroに-20px overlap, radius 24 上のみ):
  - タイトル(22px bold, 2行) + ハート♡
  - メタタグ: ⏱25分 / 👥2人分 / 🔥450kcal / 🍚主菜 (background `#F5F5F5`)
  - CTA 2つ: 「🍳今日作る」(success 背景, 白文字) / 「📅献立に追加」(白背景, success ボーダー)
- 材料セクションカード: 材料行 (絵文字38x38 + 名前 + 量 + ステータスバッジ). ステータス色:
  - 在庫: bg `#E8F5E9`, border `#C8E6C9`, text `#7CB342`, label "✓ 在庫"
  - 不足: bg `#FFEBEE`, border `#FFCDD2`, text `#EF5350`, label "✗ 不足"
  - 調味料: bg `#F5F5F5`, border `#E0E0E0`, text `#9E9E9E`, label "調味料"
- 不足アラート (bg `#FFE0B2`): "N品の材料が不足しています" + 「🛒リスト」
- 底部 "作り方を見る →" (primary)
- **Behavior**: 「今日作る」→ `addRecipeToDinnerPlan` → トースト → ②C

#### C. 作り方 (`RecipeStepsScreen`) ← 未実装、要新規作成
- ヘッダー "‹ 作り方"
- Progress カード: "ステップ N/M" + "残り 約X分" + プログレスバー
- アクティブステップカード (border 2px primary): "N" 円 + "進行中" + 画像 + 本文 + 💡ヒント (primaryLight)
- "このあと" + 後続ステップ簡略カード
- 固定底部: "‹ 戻る" + "次のステップ →" (primary)

---

### ⑥ マイページタブ
既存実装: `mealink/MyPageView.swift`, `mealink/HealthLogView.swift`

#### A. ヘルスログ (`MyPageScreen`)
- 背景色 `#F0F7F7` (HealthLogView と同じ)
- 右上 "⚙ 設定" ピル (上に重ねた絶対配置)
- スコアカード: 中央 ScoreRing (120x120, 50radius 円, success 色, 78/100) + "今日の健康スコア" + ヒントピル "💡 あと野菜を一品..."
- 栄養バランスカード: 5項目バー (タンパク質/脂質/炭水化物/食物繊維/ビタミン). 色は >=0.7 success / >=0.5 warning / <0.5 danger
- 今日の食事カード: 朝/昼/夜 各行 (アイコン36x36 + 時間ラベル + メニュー名 + ›)
- 食事カレンダーカード: タイトル + "開く ›" + 📅 + 説明
- **Behavior**: ⚙設定 → B / カレンダー → C

#### B. 設定 (`SettingsScreen`)
- iOS設定アプリ風 (グループ化リスト, bg `#EFEFF4`)
- プロフィールカード: 👤円 + email + "ログイン中"
- 環境設定: 通知設定 / プライバシー設定 / 食の目標 / 人数設定
- アカウント: 「ログアウト」(danger 色)
- **Behavior**: ログアウト → `authService.logout()` → ① 認証

#### C. 食事カレンダー (`CalendarScreen`)
- ヘッダー "× 食事カレンダー"
- 月ナビ "‹ 2026年 5月 ›"
- 日曜~土曜ヘッダー (日: danger / 土: blue)
- 7x5 グリッド: セル= aspect-ratio 1, 日付 + 記録ありはストライプの帯。今日は primaryLight背景 + primary 2px ボーダー
- 選択日の詳細カード: 日付 + "記録済み·N品" + スコアバッジ + 横並びサムネ

---

## Interactions & Behavior

### 主要な画面遷移
```
[起動] → SessionGateView判定
  未認証 → ① Auth → メール送信 → リンクタップ → ② Home(Empty)
  認証済 → ② Home

[タブ] 下部TabView (5タブ)
  ホーム ↔ 在庫 ↔ 記録 ↔ 検索 ↔ マイページ

[各タブ内ドリルダウン]
  ②A → ②B (NavigationStack/sheet) → ②C (戻る)
  ②C → ⑤B (レシピ詳細)
  ②C → ②B (変更)
  ③A → ③B (.sheet)
  ④A → ④B (展開) → ③A (在庫反映)
  ⑤A → ⑤B → ⑤C
  ⑤B → ②C (今日作る)
  ⑥A → ⑥B → ① (ログアウト)
  ⑥A → ⑥C (.sheet)
```

### アニメーション
- 全ての遷移は iOS デフォルト (NavigationStack push / sheet present)
- ボタン押下: scale 0.97 (DesignSystem の各 ButtonStyle で実装済)
- トースト: `.transition(.move(edge: .top).combined(with: .opacity))` 2秒で消える

### 状態管理
既存の MVVM + Repository を継続利用:
- `HomeViewModel` → `DailyPlanRepository` / `MealRecordRepository`
- `InventoryViewModel` → `InventoryRepository`
- `RecipeDetailViewModel` → `DataProvider`
- `MyPageViewModel` → `AuthService` + Supabase session

---

## Design Tokens

すべて `mealink/mealink/DesignSystem.swift` で既に定義済み。**Swift 側のトークン名を使うこと。**

### Colors
| 用途 | Hex | Swift |
|---|---|---|
| Primary | `#FF6B35` | `Color.primary` |
| PrimaryLight | `#FFE8DE` | `Color.primaryLight` |
| PrimaryDark | `#E55A2B` | `Color.primaryDark` |
| Secondary | `#2D3A3A` | `Color.secondary` |
| Accent | `#4ECDC4` | `Color.accent` |
| Success | `#7CB342` | `Color.success` |
| Warning | `#FFB300` | `Color.warning` |
| Danger | `#EF5350` | `Color.danger` |
| BG | `#FAFAF8` | `Color.bg` |
| Card | `#FFFFFF` | `Color.card` |
| Text | `#2D3A3A` | `Color.textColor` |
| TextLight | `#6B7280` | `Color.textLight` |
| Border | `#E8E8E8` | `Color.border` |

### Typography (Swift)
- `Typography.pageTitle` (24, bold)
- `Typography.sectionTitle` (16, bold)
- `Typography.heading` (20, bold) / `Typography.subheading` (18, bold)
- `Typography.body` (15, regular) / `Typography.bodyMedium` (14, medium) / `Typography.bodySemibold` (14, semibold)
- `Typography.small/smallMedium/smallSemibold` (13)
- `Typography.caption/captionMedium/captionSemibold` (12)
- `Typography.tiny/tinyRegular` (11)
- `Typography.scoreNumber` (42, bold) / `Typography.summaryNumber` (28, bold)

### Spacing
xs:4 / sm:8 / md:12 / lg:16 / xl:20 / xxl:24 / xxxl:28

### CornerRadius
xs:8 / sm:10 / md:12 / lg:14 / xl:16 / xxl:18 / xxxl:20 / card:24

### Shadow
- `ShadowStyle.standard` — black 0.06, radius 4, y 2
- `ShadowStyle.elevated` — black 0.06, radius 8, y 4
- `ShadowStyle.fab` — primary 0.4, radius 12, y 4

### Button Styles
`PrimaryButtonStyle` / `SecondaryButtonStyle` / `DangerButtonStyle` / `LinkButtonStyle` — 既存利用。

---

## Assets

- 食材絵文字 (🥚🥛🍚🍗🥩🧅🥕🥬 etc.) — Unicode絵文字、追加アセット不要
- レシピ画像 — Supabase Storage の `photo_url` を `AsyncImage` で表示
- アプリロゴ — 既存 `Assets.xcassets` を確認 / なければ別途用意

---

## Implementation Priority

要件書 (requirements.md) のフェーズ分けに従って:

### Phase 1.5 (新規実装が必要な画面)
1. ⑤C **作り方ステップ** (`RecipeStepsView` — 既存ファイルあるが未実装)
2. ⑥A **健康スコア計算ロジック** (UIは実装済み、計算ロジック未)
3. ① **オンボーディング/チュートリアル** (※今回のデザインには未含, 別途検討)

### 改善対象 (デザイン差分があるかも)
- ② ホーム — 「この献立の栄養」プレビューは今回新規提案
- ③ 食材詳細シート — レシピ提案セクションの拡充
- ⑥ 設定 — 「食の目標」「人数設定」項目を追加

実装前に各画面の SwiftUI コードと HTML デザインを並べて diff を取ってください。

---

## Files

このフォルダ内:
- `README.md` — このドキュメント
- `screens/MEALINK Screen Map.html` — 全画面の単一HTMLマップ (ブラウザで開いて確認)
- `screens/tokens.jsx` — デザイントークン (Swift トークンの DesignSystem.swift と対応)
- `screens/screens-home.jsx` — Auth + Home画面
- `screens/screens-inventory.jsx` — 在庫画面
- `screens/screens-record.jsx` — 記録画面
- `screens/screens-search.jsx` — 検索/レシピ詳細/作り方
- `screens/screens-mypage.jsx` — マイページ/設定/カレンダー

既存 Swift 実装の参照先:
- `mealink/mealink/ContentView.swift` (Home + TabView)
- `mealink/mealink/InventoryView.swift`
- `mealink/mealink/IngredientDetailView.swift`
- `mealink/mealink/RecordInputView.swift`
- `mealink/mealink/ManualInputView.swift`
- `mealink/mealink/TodayMenuView.swift`
- `mealink/mealink/RecipeDetailView.swift`
- `mealink/mealink/RecipeStepsView.swift` ← 未実装
- `mealink/mealink/MyPageView.swift`
- `mealink/mealink/HealthLogView.swift`
- `mealink/mealink/AuthView.swift`
- `mealink/mealink/DesignSystem.swift`
- `mealink/mealink/Components.swift`

---

## How to use this handoff in Claude Code

```bash
# 1. このフォルダを mealink リポジトリ直下に配置
cp -r design_handoff_mealink_screens /path/to/mealink/

# 2. Claude Code を mealink リポジトリで起動
cd /path/to/mealink
claude

# 3. 以下のようにプロンプト
```

例プロンプト:
```
design_handoff_mealink_screens/README.md を読んで、未実装の RecipeStepsView を
HTML デザイン (screens/screens-search.jsx 内の RecipeStepsScreen) を元に、
既存の DesignSystem.swift のトークンと MVVM + Repository パターンに従って実装してください。
```

```
HomeView の「この献立の栄養」プレビューカード (HomePlanned デザイン参照) を
HomeViewModel に追加して実装してください。
```

ファイル単位で順に進めるとレビューしやすいです。
