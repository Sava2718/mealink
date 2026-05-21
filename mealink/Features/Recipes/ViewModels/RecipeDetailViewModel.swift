//
//  RecipeDetailViewModel.swift
//  mealink
//
//  ViewModel for recipe detail screen
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class RecipeDetailViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var recipe: RecipeDetail?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showSuccessToast = false
    @Published var showMealRecordedToast = false
    @Published var showFeatureComingSoon = false
    @Published var isRecordingMeal = false
    @Published var isFavorited = false
    @Published var showCookedConfirmation = false
    @Published var showCookedResultSheet = false
    @Published var cookedResult: InventoryDeductionResult?
    @Published var isFavoriteUpdating = false
    @Published var isCompletingCooking = false

    // MARK: - Dependencies

    private let dataProvider: DataProvider
    private var dailyPlanRepo: DailyPlanRepository?
    private var mealRecordRepo: MealRecordRepository?
    #if canImport(Supabase)
    private var favoriteRepo: FavoriteRepository?
    private var inventoryDeductionService: InventoryDeductionService?
    private var leftoverRepo: SupabaseLeftoverStockRepository?
    #endif

    // MARK: - Initialization

    init(dataProvider: DataProvider) {
        self.dataProvider = dataProvider
        #if canImport(Supabase)
        self.dailyPlanRepo = DailyPlanRepository()
        self.mealRecordRepo = MealRecordRepository()
        if SupabaseClients.shared.client != nil {
            self.favoriteRepo = FavoriteRepository()
            self.inventoryDeductionService = InventoryDeductionService()
            self.leftoverRepo = SupabaseLeftoverStockRepository()
        }
        #endif
    }

    convenience init() {
        guard let client = SupabaseClients.shared.client else {
            fatalError("Supabase client not initialized")
        }
        self.init(dataProvider: SupabaseDataProvider(client: client))
    }

    // MARK: - Public Methods

    /// Toggle favorite status for current recipe
    func toggleFavorite() async {
        guard !isFavoriteUpdating else { return }
        guard let recipe = recipe else { return }
        #if canImport(Supabase)
        guard let repo = favoriteRepo else { return }
        let wasOld = isFavorited
        isFavoriteUpdating = true
        isFavorited = !wasOld
        defer { isFavoriteUpdating = false }
        do {
            if wasOld {
                try await repo.removeFavorite(recipeId: recipe.id)
            } else {
                try await repo.addFavorite(recipeId: recipe.id)
            }
        } catch {
            isFavorited = wasOld
            print("❌ [RecipeDetailViewModel] Favorite toggle failed: \(error)")
        }
        #endif
    }

    /// Load recipe detail with ingredients and stock status
    func loadRecipeDetail(recipeId: UUID) async {
        print("🔍 [RecipeDetailViewModel] Loading recipe detail: \(recipeId)")
        isLoading = true
        errorMessage = nil

        do {
            // Fetch recipe summary to get basic info
            let allRecipes = try await dataProvider.fetchRecipeSummary()
            guard let summaryRow = allRecipes.first(where: { $0.recipe_id == recipeId }) else {
                throw RecipeDetailError.recipeNotFound
            }

            // Fetch ingredient requirements
            let requirementsRows = try await dataProvider.fetchRecipeRequirements(recipeId: recipeId)

            // Map to RecipeDetail model
            let ingredients = requirementsRows.map { row in
                RecipeIngredientDetail(
                    ingredientId: row.ingredientId,
                    name: row.ingredientName,
                    requiredAmount: row.requiredAmount != nil ? Double(row.requiredAmount!) : nil,
                    requiredUnit: row.requiredUnit,
                    inStockAmount: row.inStockAmount,
                    shortageAmount: row.shortageAmount
                )
            }

            recipe = RecipeDetail(
                id: summaryRow.recipe_id,
                name: summaryRow.recipe_name,
                cuisine: summaryRow.cuisine,
                cookTime: summaryRow.cook_time,
                servings: summaryRow.servings,
                photoUrl: summaryRow.photo_url,
                canCook: summaryRow.can_cook,
                shortageCount: summaryRow.shortage_items_count,
                ingredients: ingredients
            )

            print("✅ [RecipeDetailViewModel] Loaded recipe: \(summaryRow.recipe_name) with \(ingredients.count) ingredients")

            // Load favorite status
            #if canImport(Supabase)
            if let repo = favoriteRepo {
                let ids = try await repo.fetchFavoritedRecipeIds()
                isFavorited = ids.contains(recipeId)
            }
            #endif
            isLoading = false
        } catch {
            print("❌ [RecipeDetailViewModel] Error loading recipe: \(error.localizedDescription)")
            errorMessage = "レシピの読み込みに失敗しました。\n\(error.localizedDescription)"
            isLoading = false
        }
    }

    /// Add recipe to today's dinner plan
    func addToTodayDinner() async {
        guard let recipe = recipe else { return }
        print("📅 [RecipeDetailViewModel] Adding recipe to today's dinner: \(recipe.name)")

        do {
            try await dailyPlanRepo?.addRecipeToDinnerPlan(recipeId: recipe.id)
            print("✅ [RecipeDetailViewModel] Successfully added to today's dinner")

            // Show success toast
            showSuccessToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.showSuccessToast = false
            }
        } catch {
            print("❌ [RecipeDetailViewModel] Error adding to dinner: \(error.localizedDescription)")
            errorMessage = "献立への追加に失敗しました。\n\(error.localizedDescription)"
        }
    }

    /// Show coming soon alert
    func showComingSoonAlert() {
        showFeatureComingSoon = true
    }

    /// Deduct ingredients from inventory after cooking
    func deductInventoryAfterCooking() async {
        guard let recipe = recipe else { return }
        #if canImport(Supabase)
        guard let service = inventoryDeductionService else { return }
        do {
            let result = try await service.deduct(recipe: recipe)
            cookedResult = result
            showCookedResultSheet = true
        } catch {
            errorMessage = "在庫の更新に失敗しました: \(error.localizedDescription)"
        }
        #endif
    }

    /// Complete cooking from the final recipe step, then record eating and/or leftovers.
    func completeCooking(outcome: CookingCompletionOutcome, leftoverDefaultDays: Int) async {
        guard !isCompletingCooking else { return }
        guard let recipe else { return }

        isCompletingCooking = true
        defer { isCompletingCooking = false }

        #if canImport(Supabase)
        var cookingEventId: UUID?
        if let service = inventoryDeductionService {
            do {
                let result = try await service.deduct(recipe: recipe)
                cookingEventId = result.cookingEventId
                cookedResult = result
                showCookedResultSheet = true
            } catch {
                print("❌ [RecipeDetailViewModel] Error deducting inventory: \(error.localizedDescription)")
                errorMessage = "在庫の更新に失敗しました: \(error.localizedDescription)"
                return
            }
        }

        guard let cookingEventId else {
            errorMessage = "調理記録の作成に失敗しました"
            return
        }

        do {
            if outcome.consumedPercent > 0 {
                guard let mealRecordRepo else {
                    errorMessage = "記録機能が利用できません"
                    return
                }
                _ = try await mealRecordRepo.recordCookingEvent(
                    date: DateFormatterUtil.todayString(),
                    mealSlot: "dinner",
                    cookingEventId: cookingEventId,
                    recipeId: recipe.id,
                    consumedPercent: outcome.consumedPercent
                )
            }

            if outcome.leftoverPercent > 0 {
                guard let leftoverRepo else {
                    errorMessage = "作り置き機能が利用できません"
                    return
                }
                try await leftoverRepo.addStock(
                    cookingEventId: cookingEventId,
                    remainingPercent: outcome.leftoverPercent,
                    bestBefore: bestBeforeString(days: leftoverDefaultDays),
                    storageLocation: "冷蔵"
                )
            }

            showMealRecordedToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.showMealRecordedToast = false
            }
        } catch {
            print("❌ [RecipeDetailViewModel] Error recording cooking result: \(error.localizedDescription)")
            errorMessage = "調理後の記録に失敗しました: \(error.localizedDescription)"
        }
        #else
        await recordTodaysDinner()
        #endif
    }

    /// Record today's dinner after finishing the recipe steps.
    func recordTodaysDinner() async {
        guard !isRecordingMeal else { return }
        guard let recipe else { return }
        guard let repo = mealRecordRepo else {
            errorMessage = "記録機能が利用できません"
            return
        }

        isRecordingMeal = true
        defer { isRecordingMeal = false }

        do {
            let todayString = DateFormatterUtil.todayString()
            let recordId = try await repo.recordRecipe(date: todayString, mealSlot: "dinner", recipeId: recipe.id)
            print("✅ [RecipeDetailViewModel] Meal recorded: \(recordId)")

            showMealRecordedToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.showMealRecordedToast = false
            }
        } catch {
            print("❌ [RecipeDetailViewModel] Error recording meal: \(error.localizedDescription)")
            errorMessage = "記録に失敗しました: \(error.localizedDescription)"
        }
    }

    private func bestBeforeString(days: Int) -> String {
        let date = Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
        return DateFormatterUtil.toString(date)
    }
}

enum CookingCompletionOutcome {
    case ateAll
    case leftHalf
    case leftAll

    var consumedPercent: Double {
        switch self {
        case .ateAll:
            return 100
        case .leftHalf:
            return 50
        case .leftAll:
            return 0
        }
    }

    var leftoverPercent: Double {
        switch self {
        case .ateAll:
            return 0
        case .leftHalf:
            return 50
        case .leftAll:
            return 100
        }
    }
}

// MARK: - Errors

enum RecipeDetailError: LocalizedError {
    case recipeNotFound

    var errorDescription: String? {
        switch self {
        case .recipeNotFound:
            return "レシピが見つかりませんでした"
        }
    }
}
