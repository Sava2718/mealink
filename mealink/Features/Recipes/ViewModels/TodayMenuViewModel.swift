import Foundation
import Combine
import SwiftUI

/// TodayMenuView の状態管理とビジネスロジックを担当する ViewModel
@MainActor
class TodayMenuViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var recipes: [DBRecipeSummaryRow] = []
    @Published var searchText = ""
    @Published var selectedCuisine = "すべて"
    @Published var showCanMakeOnly = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let dataProvider: DataProvider

    // MARK: - Initialization

    init(dataProvider: DataProvider) {
        self.dataProvider = dataProvider
    }

    convenience init() {
        guard let client = SupabaseClients.shared.client else {
            fatalError("Supabase client not initialized")
        }
        self.init(dataProvider: SupabaseDataProvider(client: client))
    }

    // MARK: - Public Methods

    /// レシピを読み込み
    func loadRecipes() async {
        isLoading = true
        errorMessage = nil

        do {
            Logger.info(module: "TodayMenuViewModel", "Fetching recipe summary...")
            recipes = try await dataProvider.fetchRecipeSummary()
            Logger.success(module: "TodayMenuViewModel", "Successfully loaded \(recipes.count) recipes")
            isLoading = false
        } catch {
            Logger.error(module: "TodayMenuViewModel", "Failed to fetch recipes: \(error.localizedDescription)")
            errorMessage = "レシピの取得に失敗しました"
            isLoading = false
        }
    }

    /// フィルタを適用
    func applyFilters() {
        Logger.debug(module: "TodayMenuViewModel", "Applying filters - search: '\(searchText)', category: '\(selectedCuisine)', canMake: \(showCanMakeOnly)")
    }

    /// フィルタリングされたレシピを取得
    var filteredRecipes: [DBRecipeSummaryRow] {
        // Search filter
        let searchFiltered: [DBRecipeSummaryRow]
        if searchText.isEmpty {
            searchFiltered = recipes
        } else {
            searchFiltered = recipes.filter { recipe in
                recipe.recipe_name.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Category filter
        let categoryFiltered: [DBRecipeSummaryRow]
        if selectedCuisine == "すべて" {
            categoryFiltered = searchFiltered
        } else {
            categoryFiltered = searchFiltered.filter {
                String.categoryLabel($0.category) == selectedCuisine
            }
        }

        // Can make filter
        if showCanMakeOnly {
            return categoryFiltered.filter { $0.can_cook }
        } else {
            return categoryFiltered
        }
    }

    /// 利用可能な料理カテゴリを取得
    var availableCuisines: [String] {
        let categories = Set(recipes.map { String.categoryLabel($0.category) })
        return ["すべて"] + categories.sorted()
    }
}
