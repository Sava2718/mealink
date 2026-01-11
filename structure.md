# Mealink iOS App - アーキテクチャドキュメント

## 概要

Mealink は、冷蔵庫の在庫管理と献立計画を支援する iOS アプリケーションです。
本ドキュメントでは、アプリの全体的なアーキテクチャ、ディレクトリ構造、レイヤー間の依存関係、および開発ガイドラインを説明します。

## アーキテクチャ図

```
┌─────────────────────────────────────────────────────────────┐
│                         View Layer                           │
│  (SwiftUI Views - ユーザーインタフェース)                    │
│                                                               │
│  Features/Home/Views/                                        │
│  Features/Recipes/Views/                                     │
│  Features/Inventory/Views/                                   │
│  Features/Auth/Views/                                        │
│  Features/MyPage/Views/                                      │
└────────────────────┬────────────────────────────────────────┘
                     │ @StateObject / @ObservedObject
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                      ViewModel Layer                          │
│  (状態管理とビジネスロジック)                                 │
│                                                               │
│  @MainActor + @Published                                     │
│  HomeViewModel, InventoryViewModel, etc.                     │
└────────────────────┬────────────────────────────────────────┘
                     │ Protocol-based DI
                     ▼
┌─────────────────────────────────────────────────────────────┐
│               Repository / Service Layer                      │
│  (データアクセスとビジネスルール)                             │
│                                                               │
│  DailyPlanRepository, InventoryRepository                    │
│  DataProvider, AuthService                                   │
└────────────────────┬────────────────────────────────────────┘
                     │ Supabase Client
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                     Data Source Layer                         │
│  (外部API・データベース)                                      │
│                                                               │
│  Supabase (PostgreSQL + RLS + RPC)                          │
└─────────────────────────────────────────────────────────────┘
```

## ディレクトリ構造

```
mealink/
├── App/
│   ├── mealinkApp.swift              # アプリエントリーポイント
│   └── SessionGateView.swift         # 認証状態管理
│
├── Features/                          # 機能別モジュール
│   ├── Home/
│   │   ├── Views/                    # 今日の献立UI
│   │   └── ViewModels/
│   │       └── HomeViewModel.swift
│   │
│   ├── Recipes/
│   │   ├── Views/                    # レシピ検索・詳細UI
│   │   └── ViewModels/
│   │       ├── TodayMenuViewModel.swift
│   │       └── RecipeDetailViewModel.swift
│   │
│   ├── Inventory/
│   │   ├── Views/                    # 在庫管理UI
│   │   └── ViewModels/
│   │       ├── InventoryViewModel.swift
│   │       ├── IngredientDetailViewModel.swift
│   │       └── AddInventoryViewModel.swift
│   │
│   ├── Auth/
│   │   ├── Views/                    # 認証UI
│   │   ├── ViewModels/
│   │   │   └── AuthViewModel.swift
│   │   └── Services/
│   │       └── AuthService.swift
│   │
│   └── MyPage/
│       ├── Views/                    # プロフィール・設定UI
│       └── ViewModels/
│           └── MyPageViewModel.swift
│
├── Domain/
│   └── Models/
│       └── Models.swift              # Domain Models (ビジネスロジック用)
│
├── Data/
│   ├── DataProviders/
│   │   └── DataProvider.swift       # DataProvider protocol & implementations
│   │
│   ├── Repositories/
│   │   ├── Protocols/
│   │   │   └── DailyPlanRepositoryProtocol.swift
│   │   └── Implementations/
│   │       ├── SupabaseInventoryRepository.swift
│   │       ├── MockInventoryRepository.swift
│   │       └── MockDailyPlanRepository.swift
│   │
│   └── Supabase/
│       ├── SupabaseClientProvider.swift
│       ├── SupabaseConfig.swift      # Config.xcconfig から読み込み
│       └── SupabaseSecrets.swift     # 非推奨：削除予定
│
├── Shared/
│   ├── Components/
│   │   └── Components.swift          # 再利用可能UIコンポーネント
│   │
│   ├── DesignSystem/
│   │   └── DesignSystem.swift        # 色、Typography、Spacing
│   │
│   └── Utils/
│       ├── DateFormatterUtil.swift
│       ├── ExpiryDateFormatter.swift
│       ├── UnitExtractor.swift
│       ├── QuantityFormatter.swift
│       ├── JSONDecoderUtil.swift
│       ├── Logger.swift
│       └── StringExtensions.swift
│
└── Resources/
    ├── Assets.xcassets
    ├── Config.xcconfig                # Supabase 設定（Git管理外）
    └── Config-Template.xcconfig       # 設定テンプレート
```

## レイヤーの責務

### 1. View Layer

**責務:**
- UI の表示とユーザーインタラクションの処理
- ViewModel の状態を監視し、UI に反映
- ユーザー入力を ViewModel に伝達

**ルール:**
- ビジネスロジックを含めない
- 直接 Repository や Service を呼び出さない
- @StateObject で ViewModel を保持

**例:**
```swift
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        // UI implementation
    }

    .task {
        await viewModel.loadData()
    }
}
```

### 2. ViewModel Layer

**責務:**
- 画面の状態管理 (@Published プロパティ)
- ビジネスロジックの実行
- Repository/Service の呼び出しとエラーハンドリング
- View への状態変更の通知

**ルール:**
- @MainActor で UI スレッド実行を保証
- ObservableObject に準拠
- UIKit や SwiftUI の型に依存しない（Color, Image 除く）
- 依存性注入で Repository/Service を受け取る

**例:**
```swift
@MainActor
class HomeViewModel: ObservableObject {
    @Published var plannedRecipes: [DBRecipeSummaryRow] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let dataProvider: DataProvider
    private let dailyPlanRepository: DailyPlanRepository

    init(dataProvider: DataProvider, dailyPlanRepository: DailyPlanRepository) {
        self.dataProvider = dataProvider
        self.dailyPlanRepository = dailyPlanRepository
    }

    func loadData() async {
        // ビジネスロジック実装
    }
}
```

### 3. Repository / Service Layer

**責務:**
- データアクセスの抽象化
- ビジネスルールの実装
- 外部 API (Supabase) とのやり取り
- データの変換 (DB Model → Domain Model)

**ルール:**
- Protocol で定義し、実装を分離
- async/await を使用
- エラーを throw で伝播
- Mock 実装を提供（テスト用）

**Protocol例:**
```swift
protocol DailyPlanRepositoryProtocol {
    func fetchTodayDinnerPlan() async throws -> DailyPlan?
    func addRecipeToDinnerPlan(recipeId: UUID) async throws
}
```

### 4. Data Source Layer

**責務:**
- 実際のデータソース (Supabase, CoreData, etc.) への接続
- SQL/RPC の実行
- 認証・認可の処理

**ルール:**
- Supabase Client は SupabaseClientProvider で管理
- 設定は Config.xcconfig から読み込み
- RLS (Row Level Security) でセキュリティを確保

## 依存の方向

```
View → ViewModel → Repository → DataSource
  ↓         ↓           ↓
Shared/Utils
Shared/Components
```

**重要な原則:**
- 上位レイヤーは下位レイヤーに依存できる
- 下位レイヤーは上位レイヤーに依存してはいけない
- Protocol を使用して依存を逆転（Dependency Inversion）

## 命名規則

### ファイル名

| 種類 | 命名規則 | 例 |
|------|---------|---|
| View | `[Feature]View.swift` | `HomeView.swift`, `RecipeDetailView.swift` |
| ViewModel | `[Feature]ViewModel.swift` | `HomeViewModel.swift` |
| Repository | `[Storage][Domain]Repository.swift` | `SupabaseInventoryRepository.swift` |
| Protocol | `[Domain]RepositoryProtocol.swift` | `DailyPlanRepositoryProtocol.swift` |
| Util | `[Purpose]Util.swift` | `DateFormatterUtil.swift` |
| Mock | `Mock[Original].swift` | `MockInventoryRepository.swift` |

### 変数・プロパティ

| 種類 | 命名規則 | 例 |
|------|---------|---|
| Published | camelCase | `isLoading`, `errorMessage` |
| Private | camelCase with `private` | `private let dataProvider` |
| Constant | camelCase | `let todayString` |
| DB Column | snake_case | `recipe_id`, `user_id` |

### CodingKeys の使用

DB のカラム名（snake_case）と Swift のプロパティ名（camelCase）を変換:

```swift
struct DBRecipeRow: Decodable {
    let recipeId: UUID
    let recipeName: String

    enum CodingKeys: String, CodingKey {
        case recipeId = "recipe_id"
        case recipeName = "recipe_name"
    }
}
```

## 共通ユーティリティ

### DateFormatterUtil

日付フォーマットの統一管理:

```swift
DateFormatterUtil.yyyyMMdd            // yyyy-MM-dd
DateFormatterUtil.jpMonthDayWeekday   // M月d日(E)
DateFormatterUtil.todayString()       // 今日の日付
DateFormatterUtil.toDate("2026-01-12") // String → Date
```

### Logger

統一ログ出力:

```swift
Logger.info(module: "HomeViewModel", "Loading data...")
Logger.success(module: "HomeViewModel", "Data loaded")
Logger.error(module: "HomeViewModel", "Failed: \(error)")
```

### ExpiryDateFormatter

賞味期限の表示:

```swift
ExpiryDateFormatter.formatExpiry("2026-01-15") // "あと3日"
ExpiryDateFormatter.isExpiringSoon("2026-01-15") // true
```

### UnitExtractor

単位の抽出:

```swift
UnitExtractor.extract(from: "2.5kg") // "kg"
```

### QuantityFormatter

数量のフォーマット:

```swift
QuantityFormatter.format(2.0) // "2"
QuantityFormatter.format(2.5) // "2.5"
QuantityFormatter.formatWithUnit(2.5, unit: "kg") // "2.5kg"
```

## テスト戦略

### Unit Tests

**対象:**
- ViewModels
- Repositories
- Utils

**アプローチ:**
- Mock Repository を使用
- async/await のテスト
- XCTest framework

**例:**
```swift
func testHomeViewModelLoadData() async throws {
    let mockDataProvider = MockDataProvider()
    let mockRepo = MockDailyPlanRepository()
    let viewModel = HomeViewModel(
        dataProvider: mockDataProvider,
        dailyPlanRepository: mockRepo
    )

    await viewModel.loadData()

    XCTAssertFalse(viewModel.isLoading)
    XCTAssertNil(viewModel.errorMessage)
}
```

### UI Tests

**対象:**
- 画面遷移
- ユーザーインタラクション
- エラー表示

## Secrets 管理

### Config.xcconfig の使用

1. `Config-Template.xcconfig` を `Config.xcconfig` にコピー
2. 実際の Supabase URL と Anon Key を設定
3. `.gitignore` に `Config.xcconfig` を追加（既に追加済み）

```xcconfig
// Config.xcconfig (Git管理外)
SUPABASE_URL = https://xxxxx.supabase.co
SUPABASE_ANON_KEY = your_actual_anon_key
```

4. Xcode Project Settings で Config.xcconfig を設定
5. Info.plist に環境変数を追加:
   - `SUPABASE_URL`: `$(SUPABASE_URL)`
   - `SUPABASE_ANON_KEY`: `$(SUPABASE_ANON_KEY)`

6. Swift コードから読み込み:
```swift
let url = SupabaseConfig.url
let key = SupabaseConfig.anonKey
```

## Git ワークフロー

### ブランチ戦略

- `main`: 本番環境
- `develop`: 開発環境
- `feature/*`: 機能開発
- `bugfix/*`: バグ修正

### コミットメッセージ

```
[Type] Subject

Body

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**Type:**
- `feat`: 新機能
- `fix`: バグ修正
- `refactor`: リファクタリング
- `docs`: ドキュメント
- `test`: テスト追加
- `chore`: その他

## 今後の改善提案

### 短期（1-2週間）

1. **View から ViewModel への移行**
   - ContentView 内の HomeView を独立ファイルに分離
   - すべての @State を ViewModel に移行

2. **Environment による DI**
   - Repository を Environment で注入
   - ViewModel の初期化を簡素化

3. **Unit Tests の追加**
   - ViewModel のテストを優先
   - カバレッジ目標: 70%

### 中期（1-2ヶ月）

1. **SwiftUI Observation Framework への移行**
   - iOS 17+ で @Observable を使用
   - @Published の削除

2. **オフライン対応**
   - CoreData でローカルキャッシュ
   - 同期メカニズムの実装

3. **CI/CD パイプライン**
   - GitHub Actions でテスト自動化
   - TestFlight 自動デプロイ

### 長期（3-6ヶ月）

1. **マルチモジュール化**
   - Swift Package Manager で分割
   - Feature モジュールの独立

2. **パフォーマンス最適化**
   - Instruments でプロファイリング
   - メモリリーク対策

3. **アクセシビリティ向上**
   - VoiceOver 対応
   - Dynamic Type 対応

## 参考リソース

- [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- [SwiftUI Best Practices](https://developer.apple.com/documentation/swiftui)
- [Supabase Documentation](https://supabase.com/docs)
- [MVVM Pattern in SwiftUI](https://www.avanderlee.com/swiftui/mvvm-pattern-in-swiftui/)

---

最終更新: 2026-01-12
