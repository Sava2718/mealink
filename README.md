# mealink

冷蔵庫の「使い切らなきゃ」を、考えずに済ませる iOS アプリ。

期限が近い食材を教えて、それで作れる料理まで一気に出すことで、「買ったのに腐らせた」をなくす。ターゲットは 20〜30 代・一人暮らし・自炊する人。

仕様の詳細は [docs/requirements.md](docs/requirements.md) を参照。

## 技術スタック

| 領域 | 技術 |
|---|---|
| UI | SwiftUI |
| アーキテクチャ | MVVM + Repository パターン |
| バックエンド | Supabase（PostgreSQL + RLS + RPC + Edge Functions） |
| 認証 | Supabase Auth（メール / Sign in with Apple） |

## ディレクトリ構成

```
mealink/
├── mealink/                  # アプリ本体（View / ViewModel / Repository の大半は直下）
│   ├── Features/             # 機能別モジュール（Calendar / Home / Inventory / Recipes）
│   ├── Data/                 # Repository・Supabase まわり
│   ├── Shared/               # 共通ユーティリティ
│   ├── DesignSystem.swift    # 色・タイポグラフィ等のデザイントークン
│   ├── privacy_policy.md     # プライバシーポリシー（正）
│   └── terms_of_service.md   # 利用規約（正）
├── mealinkTests/             # ユニットテスト
├── mealinkUITests/           # UI テスト
├── supabase/
│   ├── migrations/           # DB マイグレーション（スキーマの正）
│   └── functions/            # Edge Functions（delete-user 等）
├── docs/                     # 現行仕様・DB・TODO（archive/ は過去資料）
└── design_handoff_mealink_screens/  # デザインハンドオフ
```

### アーキテクチャ

```
View (SwiftUI)
  ↓ @StateObject / @ObservedObject
ViewModel (@MainActor + @Published)
  ↓ Protocol-based DI
Repository / Service
  ↓ Supabase Client
Supabase (PostgreSQL + RLS + RPC)
```

- View はビジネスロジックを持たず、ViewModel の状態を表示する
- ViewModel は `@MainActor` + `ObservableObject`。Repository / Service を呼んで状態を更新する
- Repository はデータアクセスを抽象化し、Supabase とのやり取りと DB モデル変換を担う
- 依存の方向は View → ViewModel → Repository → DataSource。下位レイヤーは上位に依存しない
- 命名: View は `[Feature]View.swift`、ViewModel は `[Feature]ViewModel.swift`、Repository は `[Storage][Domain]Repository.swift`
- DB カラム（snake_case）と Swift プロパティ（camelCase）の変換は `CodingKeys` で行う

## セットアップ

1. リポジトリをクローンし、Xcode で `mealink.xcodeproj` を開く
2. `Config-Template.xcconfig` を `Config.xcconfig` にコピー
3. `SUPABASE_URL` と `SUPABASE_ANON_KEY` を実際の値に置き換える（`Config.xcconfig` は `.gitignore` 済み。コミットしないこと）
4. ビルドして実行

### DB マイグレーション

`supabase/migrations/` の SQL を Supabase プロジェクトに適用する。テーブル構成の概要は [docs/DB.md](docs/DB.md) を参照（正確な定義は migrations が正）。

## ドキュメント

| ファイル | 内容 |
|---|---|
| [docs/requirements.md](docs/requirements.md) | 現行仕様（今どうなっているか） |
| [docs/DB.md](docs/DB.md) | DB テーブル構成の概要 |
| [docs/todo.md](docs/todo.md) | 未完了の TODO だけ |
| [mealink/privacy_policy.md](mealink/privacy_policy.md) | プライバシーポリシー（アプリ内蔵版が正） |
| [mealink/terms_of_service.md](mealink/terms_of_service.md) | 利用規約（アプリ内蔵版が正） |
| [docs/archive/](docs/archive/) | 過去資料（方針メモ・実装指示書・投入済み SQL 等） |

### ドキュメント運用ルール

1. todo は「未完了だけ」。完了したらチェックではなく行を消す（履歴は git log が持つ）
2. 仕様を変えたら、同じ commit で requirements の該当箇所を直す
3. 新しいドキュメントを作る前に、既存のどれに書くか決める。フェーズ単位の指示書は `docs/archive/` 行き前提で作る
4. 機能追加・デザイン追加をしたら、Figma「mealink 全画面」（https://www.figma.com/design/RzjxssgfxeJB2aPz1g2mZR）にも反映させる。画面が増えたらフレームを追加し、既存画面が変わったら該当フレームを更新する
