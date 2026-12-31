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
    @Published var showIngredientEditor = false
    @Published var editableIngredients: [EditableRecipeIngredient] = []
    @Published var showStepEditor = false
    @Published var editableSteps: [EditableRecipeStep] = []
    /// マイレシピに保存済みの編集済み手順（nil ならマスタ手順を表示）
    @Published var editedSteps: [SavedMyRecipeStep]?
    @Published var personalNote = ""
    @Published var isSavingMyRecipe = false
    @Published var myRecipeSavedToast = false

    // MARK: - Dependencies

    private let dataProvider: DataProvider
    private var dailyPlanRepo: DailyPlanRepository?
    private var mealRecordRepo: MealRecordRepository?
    #if canImport(Supabase)
    private var favoriteRepo: FavoriteRepository?
    private var inventoryDeductionService: InventoryDeductionService?
    private var leftoverRepo: SupabaseLeftoverStockRepository?
    private var myRecipeRepo: MyRecipeRepository?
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
            self.myRecipeRepo = MyRecipeRepository()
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
    func loadRecipeDetail(recipeId: UUID, savedRecipe: SavedMyRecipeItem? = nil) async {
        print("🔍 [RecipeDetailViewModel] Loading recipe detail: \(recipeId)")
        isLoading = true
        errorMessage = nil

        // マイレシピ一覧以外（通常のレシピ一覧・ホーム）から開いた場合も、
        // 保存済みの自分用メモ・編集済み材料を復元する
        var savedRecipe = savedRecipe
        #if canImport(Supabase)
        if savedRecipe == nil, let myRecipeRepo {
            savedRecipe = try? await myRecipeRepo.fetchSavedRecipe(sourceRecipeId: recipeId)
        }
        #endif
        personalNote = savedRecipe?.notes ?? ""
        editedSteps = savedRecipe?.steps
        // 旧バージョンが空メモ保存時に書き込んだデフォルト文言はメモとして表示しない
        if personalNote == "材料を編集して保存" {
            personalNote = ""
        }

        do {
            // Fetch recipe summary to get basic info
            let allRecipes = try await dataProvider.fetchRecipeSummary()
            guard let summaryRow = allRecipes.first(where: { $0.recipe_id == recipeId }) else {
                throw RecipeDetailError.recipeNotFound
            }

            // Fetch ingredient requirements
            let requirementsRows = try await dataProvider.fetchRecipeRequirements(recipeId: recipeId)

            // 調味料の存在判定・カテゴリ補完のため在庫も取得する（失敗時はRPCの値のみで判定）
            let inventory = (try? await dataProvider.fetchAggregatedInventory()) ?? []
            let inventoryById = Dictionary(inventory.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            let inventoryByName = Dictionary(inventory.map { ($0.name.ingredientMatchKey(), $0) }, uniquingKeysWith: { first, _ in first })
            func stockInfo(ingredientId: UUID?, name: String) -> AggregatedInventoryItem? {
                if let ingredientId, let item = inventoryById[ingredientId] { return item }
                return inventoryByName[name.ingredientMatchKey()]
            }

            let ingredients: [RecipeIngredientDetail]
            if let savedRecipe {
                // 編集済み材料でも在庫状況を確認できるよう、マスタ材料の在庫量を突き合わせる
                ingredients = savedRecipe.ingredients.map { ingredient in
                    let unit = ingredient.unit ?? ""
                    let stockRow = requirementsRows.first { row in
                        let sameIngredient = ingredient.ingredientId != nil && row.ingredientId == ingredient.ingredientId
                            || row.ingredientName.ingredientMatchKey() == ingredient.name.ingredientMatchKey()
                        let sameUnit = unit.isEmpty || row.requiredUnit.isEmpty || row.requiredUnit == unit
                        return sameIngredient && sameUnit
                    }
                    let inStock = stockRow?.inStockAmount
                    let shortage: Double?
                    if let required = ingredient.amount, let inStock {
                        shortage = max(required - inStock, 0)
                    } else {
                        shortage = nil
                    }
                    let stock = stockInfo(ingredientId: ingredient.ingredientId, name: ingredient.name)
                    return RecipeIngredientDetail(
                        ingredientId: ingredient.ingredientId,
                        name: ingredient.name,
                        requiredAmount: ingredient.amount,
                        requiredUnit: unit,
                        inStockAmount: inStock,
                        shortageAmount: shortage,
                        category: stockRow?.ingredientCategory ?? stock?.category,
                        existsInStock: stock != nil,
                        // 単位を編集していても決め手かどうかは変わらないので、食材だけで突き合わせる
                        isKeySeasoning: requirementsRows.contains {
                            $0.isKeySeasoning && $0.ingredientName.ingredientMatchKey() == ingredient.name.ingredientMatchKey()
                        }
                    )
                }
            } else {
                ingredients = requirementsRows.map { row in
                    let stock = stockInfo(ingredientId: row.ingredientId, name: row.ingredientName)
                    return RecipeIngredientDetail(
                        ingredientId: row.ingredientId,
                        name: row.ingredientName,
                        requiredAmount: row.requiredAmount,
                        requiredUnit: row.requiredUnit,
                        inStockAmount: row.inStockAmount,
                        shortageAmount: row.shortageAmount,
                        category: row.ingredientCategory ?? stock?.category,
                        existsInStock: stock != nil,
                        isKeySeasoning: row.isKeySeasoning
                    )
                }
            }

            recipe = RecipeDetail(
                id: summaryRow.recipe_id,
                name: savedRecipe?.title ?? summaryRow.recipe_name,
                cuisine: summaryRow.cuisine,
                cookTime: summaryRow.cook_time,
                servings: savedRecipe.map { Int($0.servings) } ?? summaryRow.servings,
                photoUrl: summaryRow.photo_url,
                // 調味料の存在判定を反映するため、詳細では材料ごとの判定から数え直す
                // （一覧側の can_cook / shortage_items_count はサーバーRPCのSQL適用で揃う）
                canCook: ingredients.isEmpty ? summaryRow.can_cook : !ingredients.contains { $0.status == .missing },
                shortageCount: ingredients.isEmpty ? summaryRow.shortage_items_count : ingredients.filter { $0.status == .missing }.count,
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

    func openIngredientEditor() {
        guard let recipe else { return }
        editableIngredients = recipe.ingredients.map {
            EditableRecipeIngredient(
                ingredientId: $0.ingredientId,
                name: $0.name,
                amountText: $0.requiredAmount.map { QuantityFormatter.format($0) } ?? "",
                unit: $0.requiredUnit
            )
        }
        showIngredientEditor = true
    }

    func addEditableIngredient() {
        editableIngredients.append(
            EditableRecipeIngredient(
                ingredientId: nil,
                name: "",
                amountText: "1",
                unit: "個"
            )
        )
    }

    func removeEditableIngredient(id: UUID) {
        editableIngredients.removeAll { $0.id == id }
    }

    func saveEditedRecipeToMyRecipes() async {
        guard let recipe else { return }
        guard !isSavingMyRecipe else { return }
        let cleaned = editableIngredients.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        guard !cleaned.isEmpty else {
            errorMessage = "材料を1つ以上入力してください"
            return
        }

        #if canImport(Supabase)
        guard let myRecipeRepo else {
            errorMessage = "マイレシピ機能が利用できません"
            return
        }
        isSavingMyRecipe = true
        defer { isSavingMyRecipe = false }
        do {
            _ = try await myRecipeRepo.saveEditedRecipe(recipe: recipe, ingredients: cleaned, notes: personalNote, steps: editedStepsAsEditable)
            showIngredientEditor = false
            myRecipeSavedToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.myRecipeSavedToast = false
            }
        } catch {
            errorMessage = "マイレシピへの保存に失敗しました: \(error.localizedDescription)"
        }
        #else
        errorMessage = "マイレシピ機能が利用できません"
        #endif
    }

    private var editedStepsAsEditable: [EditableRecipeStep]? {
        editedSteps?.map { EditableRecipeStep(title: $0.title, description: $0.description, tips: $0.tips ?? "") }
    }

    func openStepEditor() async {
        guard let recipe else { return }
        if let editedSteps {
            editableSteps = editedSteps.map {
                EditableRecipeStep(title: $0.title, description: $0.description, tips: $0.tips ?? "")
            }
        } else {
            #if canImport(Supabase)
            let masterSteps = (try? await RecipeStepRepository()?.fetchRecipeSteps(recipeId: recipe.id)) ?? []
            editableSteps = masterSteps.map {
                EditableRecipeStep(title: $0.title, description: $0.description, tips: $0.tips ?? "")
            }
            #else
            editableSteps = []
            #endif
        }
        if editableSteps.isEmpty {
            editableSteps = [EditableRecipeStep(title: "", description: "")]
        }
        showStepEditor = true
    }

    func addEditableStep() {
        editableSteps.append(EditableRecipeStep(title: "", description: ""))
    }

    func removeEditableStep(id: UUID) {
        editableSteps.removeAll { $0.id == id }
    }

    func moveEditableStep(id: UUID, offset: Int) {
        guard let index = editableSteps.firstIndex(where: { $0.id == id }) else { return }
        let target = index + offset
        guard editableSteps.indices.contains(target) else { return }
        editableSteps.swapAt(index, target)
    }

    func saveStepsToMyRecipes() async {
        guard let recipe else { return }
        guard !isSavingMyRecipe else { return }
        let cleaned = editableSteps.filter {
            !$0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || !$0.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        guard !cleaned.isEmpty else {
            errorMessage = "手順を1つ以上入力してください"
            return
        }
        let ingredients = recipe.ingredients.map {
            EditableRecipeIngredient(
                ingredientId: $0.ingredientId,
                name: $0.name,
                amountText: $0.requiredAmount.map { QuantityFormatter.format($0) } ?? "",
                unit: $0.requiredUnit
            )
        }

        #if canImport(Supabase)
        guard let myRecipeRepo else {
            errorMessage = "マイレシピ機能が利用できません"
            return
        }
        isSavingMyRecipe = true
        defer { isSavingMyRecipe = false }
        do {
            _ = try await myRecipeRepo.saveEditedRecipe(recipe: recipe, ingredients: ingredients, notes: personalNote, steps: cleaned)
            editedSteps = cleaned.map {
                SavedMyRecipeStep(
                    title: $0.title.trimmingCharacters(in: .whitespacesAndNewlines),
                    description: $0.description.trimmingCharacters(in: .whitespacesAndNewlines),
                    tips: $0.tips.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : $0.tips.trimmingCharacters(in: .whitespacesAndNewlines)
                )
            }
            showStepEditor = false
            myRecipeSavedToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.myRecipeSavedToast = false
            }
        } catch {
            errorMessage = "手順の保存に失敗しました: \(error.localizedDescription)"
        }
        #else
        errorMessage = "マイレシピ機能が利用できません"
        #endif
    }

    func savePersonalNoteToMyRecipes() async {
        guard let recipe else { return }
        guard !isSavingMyRecipe else { return }
        let ingredients = recipe.ingredients.map {
            EditableRecipeIngredient(
                ingredientId: $0.ingredientId,
                name: $0.name,
                amountText: $0.requiredAmount.map { QuantityFormatter.format($0) } ?? "",
                unit: $0.requiredUnit
            )
        }

        #if canImport(Supabase)
        guard let myRecipeRepo else {
            errorMessage = "マイレシピ機能が利用できません"
            return
        }
        isSavingMyRecipe = true
        defer { isSavingMyRecipe = false }
        do {
            _ = try await myRecipeRepo.saveEditedRecipe(recipe: recipe, ingredients: ingredients, notes: personalNote, steps: editedStepsAsEditable)
            myRecipeSavedToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.myRecipeSavedToast = false
            }
        } catch {
            errorMessage = "メモの保存に失敗しました: \(error.localizedDescription)"
        }
        #else
        errorMessage = "マイレシピ機能が利用できません"
        #endif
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

    /// Complete cooking from the final recipe step, then store the cooked meal as leftover stock.
    func completeCooking(leftoverDefaultDays: Int) async {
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
            guard let leftoverRepo else {
                errorMessage = "作り置き機能が利用できません"
                return
            }
            try await leftoverRepo.addStock(
                cookingEventId: cookingEventId,
                remainingRatio: 1,
                bestBefore: bestBeforeString(days: leftoverDefaultDays),
                storageLocation: "冷蔵"
            )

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
