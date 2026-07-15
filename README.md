# mealink

冷蔵庫の「使い切らなきゃ」を、考えずに済ませる iOS アプリ。

期限が近い食材を教えて、それで作れる料理まで一気に出すことで、「買ったのに腐らせた」をなくす。ターゲットは 20〜30 代・一人暮らし・自炊する人。

## 主な機能

- **在庫管理** — 冷蔵庫の食材をざっくり登録。購入日 × 標準日持ち日数（Freshness Engine）で鮮度を自動推定
- **使い切り候補の提案** — 期限が近い食材から、今ある材料で作れるレシピを提案
- **買い物リスト** — 自由編集できる TODO 形式。チェックした食材だけが在庫に自動反映
- **調理・食事記録** — 調理履歴・作り置き管理・食べたカレンダー
- **レシピ** — 検索・詳細表示・材料/本文の編集
- **認証** — メール / Apple ID サインイン（Supabase Auth）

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
├── mealink/                  # アプリ本体
│   ├── App/                  # エントリーポイント・認証状態管理
│   ├── Features/             # 機能別モジュール（Home / Recipes / Inventory / Auth / Calendar / MyPage）
│   ├── Domain/               # ドメインモデル
│   ├── Data/                 # Repository・DataProvider・Supabase クライアント
│   └── Shared/               # 共通コンポーネント・デザインシステム・ユーティリティ
├── mealinkTests/             # ユニットテスト
├── mealinkUITests/           # UI テスト
├── supabase/
│   ├── migrations/           # DB マイグレーション
│   └── functions/            # Edge Functions（delete-user 等）
├── docs/                     # 要件定義・DB スキーマ・アーキテクチャ・TODO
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

詳細は [docs/structure.md](docs/structure.md) を参照。

## セットアップ

1. リポジトリをクローンし、Xcode で `mealink.xcodeproj` を開く
2. `Config-Template.xcconfig` を `Config.xcconfig` にコピー
3. `SUPABASE_URL` と `SUPABASE_ANON_KEY` を実際の値に置き換える（`Config.xcconfig` は `.gitignore` 済み。コミットしないこと）
4. ビルドして実行

### DB マイグレーション

`supabase/migrations/` の SQL を Supabase プロジェクトに適用する。スキーマの詳細は [docs/DB.md](docs/DB.md) を参照。

## ドキュメント

| ファイル | 内容 |
|---|---|
| [docs/requirements.md](docs/requirements.md) | 要件定義書 |
| [docs/Mealink Strategy.md](docs/Mealink%20Strategy.md) | プロダクト方針（ペルソナ・コアバリュー） |
| [docs/structure.md](docs/structure.md) | アーキテクチャドキュメント |
| [docs/DB.md](docs/DB.md) | DB スキーマ |
| [docs/todo.md](docs/todo.md) | 開発 TODO・フェーズ管理 |

## 開発状況

Phase 0〜12 および Phase 18（Freshness Engine）まで実装完了。現在は実機テストのフィードバック反映フェーズ（認証の完成、買い物リストの TODO 化、レシピ本文編集、レシピ拡充、マイページ充実）。詳細は [docs/todo.md](docs/todo.md) を参照。
