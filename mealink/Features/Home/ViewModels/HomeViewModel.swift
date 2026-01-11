import Foundation
import SwiftUI
import Combine

/// HomeView の状態管理とビジネスロジックを担当する ViewModel
@MainActor
class HomeViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var plan: DailyPlan?
    @Published var plannedRecipes: [DBRecipeSummaryRow] = []
    @Published var suggestions: [DBRecipeSummaryRow] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedRecipe: DBRecipeSummaryRow?

    // MARK: - Dependencies

    private let dataProvider: DataProvider
    private let dailyPlanRepository: DailyPlanRepository

    // MARK: - Initialization

    init(
        dataProvider: DataProvider,
        dailyPlanRepository: DailyPlanRepository
    ) {
        self.dataProvider = dataProvider
        self.dailyPlanRepository = dailyPlanRepository
    }

    convenience init() {
        guard let client = SupabaseClients.shared.client else {
            fatalError("Supabase client not initialized")
        }
        guard let repo = DailyPlanRepository() else {
            fatalError("Failed to initialize DailyPlanRepository")
        }
        self.init(
            dataProvider: SupabaseDataProvider(client: client),
            dailyPlanRepository: repo
        )
    }

    // MARK: - Public Methods

    /// データの読み込み（献立と提案レシピ）
    func loadData() async {
        isLoading = true
        errorMessage = nil

        do {
            Logger.info(module: "HomeViewModel", "Loading today's dinner plan and suggestions")

            // 献立を取得（今日の夕食レシピを直接取得）
            plannedRecipes = try await dataProvider.fetchTodayDinnerRecipes()
            Logger.success(module: "HomeViewModel", "Loaded \(plannedRecipes.count) planned recipes")

            // 作れるレシピの提案を取得
            let allRecipes = try await dataProvider.fetchRecipeSummary()
            suggestions = allRecipes.filter { $0.can_cook }.prefix(5).map { $0 }
            Logger.success(module: "HomeViewModel", "Loaded \(suggestions.count) recipe suggestions")

            isLoading = false
        } catch {
            Logger.error(module: "HomeViewModel", "Failed to load data: \(error.localizedDescription)")
            errorMessage = "データの取得に失敗しました"
            isLoading = false
        }
    }

    /// 献立にレシピを追加
    func addRecipe(_ recipe: DBRecipeSummaryRow) async {
        do {
            Logger.info(module: "HomeViewModel", "Adding recipe: \(recipe.recipe_name)")
            try await dailyPlanRepository.addRecipeToDinnerPlan(recipeId: recipe.recipe_id)
            Logger.success(module: "HomeViewModel", "Recipe added successfully")

            // データを再読み込み
            await loadData()
        } catch {
            Logger.error(module: "HomeViewModel", "Failed to add recipe: \(error.localizedDescription)")
            errorMessage = "レシピの追加に失敗しました"
        }
    }

    /// 献立からレシピを削除
    func removeRecipe(at index: Int) async {
        guard index < plannedRecipes.count else { return }

        let recipe = plannedRecipes[index]
        do {
            Logger.info(module: "HomeViewModel", "Removing recipe: \(recipe.recipe_name)")
            try await dailyPlanRepository.removeRecipeFromDinnerPlan(recipeId: recipe.recipe_id)
            Logger.success(module: "HomeViewModel", "Recipe removed successfully")

            // データを再読み込み
            await loadData()
        } catch {
            Logger.error(module: "HomeViewModel", "Failed to remove recipe: \(error.localizedDescription)")
            errorMessage = "レシピの削除に失敗しました"
        }
    }

    /// 献立のレシピを変更
    func replaceRecipe(at index: Int, with newRecipe: DBRecipeSummaryRow) async {
        guard index < plannedRecipes.count else { return }

        let oldRecipe = plannedRecipes[index]
        do {
            Logger.info(module: "HomeViewModel", "Replacing recipe: \(oldRecipe.recipe_name) → \(newRecipe.recipe_name)")
            try await dailyPlanRepository.replaceRecipeInDinnerPlan(
                oldRecipeId: oldRecipe.recipe_id,
                newRecipeId: newRecipe.recipe_id
            )
            Logger.success(module: "HomeViewModel", "Recipe replaced successfully")

            // データを再読み込み
            await loadData()
        } catch {
            Logger.error(module: "HomeViewModel", "Failed to replace recipe: \(error.localizedDescription)")
            errorMessage = "レシピの変更に失敗しました"
        }
    }
}
