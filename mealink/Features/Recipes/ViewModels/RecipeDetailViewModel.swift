import Foundation
import Combine
import SwiftUI

/// RecipeDetailView の状態管理とビジネスロジックを担当する ViewModel
@MainActor
class RecipeDetailViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var recipe: DBRecipeSummaryRow?
    @Published var requirements: [DBRecipeRequirementRow] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let dataProvider: DataProvider
    private let recipeId: UUID

    // MARK: - Initialization

    init(
        recipeId: UUID,
        dataProvider: DataProvider
    ) {
        self.recipeId = recipeId
        self.dataProvider = dataProvider
    }

    convenience init(recipeId: UUID) {
        guard let client = SupabaseClients.shared.client else {
            fatalError("Supabase client not initialized")
        }
        self.init(recipeId: recipeId, dataProvider: SupabaseDataProvider(client: client))
    }

    // MARK: - Public Methods

    /// レシピ詳細を読み込み
    func loadRecipeDetail() async {
        isLoading = true
        errorMessage = nil

        do {
            Logger.info(module: "RecipeDetailViewModel", "Fetching recipe detail for ID: \(recipeId)")

            // レシピの基本情報を取得
            let allRecipes = try await dataProvider.fetchRecipeSummary()
            recipe = allRecipes.first { $0.recipe_id == recipeId }

            // 必要な食材を取得
            requirements = try await dataProvider.fetchRecipeRequirements(recipeId: recipeId)

            Logger.success(module: "RecipeDetailViewModel", "Loaded recipe with \(requirements.count) ingredients")
            isLoading = false
        } catch {
            Logger.error(module: "RecipeDetailViewModel", "Failed to load recipe detail: \(error.localizedDescription)")
            errorMessage = "レシピの取得に失敗しました"
            isLoading = false
        }
    }

    /// 在庫状況の色を取得
    func statusColor(for requirement: DBRecipeRequirementRow) -> Color {
        // shortageAmount が nil または 0 以下なら在庫あり
        if let shortage = requirement.shortageAmount, shortage > 0 {
            return .red // 不足あり
        } else {
            return .green // 在庫あり
        }
    }

    /// 在庫状況のアイコンを取得
    func statusIcon(for requirement: DBRecipeRequirementRow) -> String {
        // shortageAmount が nil または 0 以下なら在庫あり
        if let shortage = requirement.shortageAmount, shortage > 0 {
            return "xmark.circle.fill" // 不足あり
        } else {
            return "checkmark.circle.fill" // 在庫あり
        }
    }
}
