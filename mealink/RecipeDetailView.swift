import SwiftUI

// MARK: - Recipe Detail View

struct RecipeDetailView: View, Hashable {
    let recipeId: UUID
    let savedRecipe: SavedMyRecipeItem?

    @StateObject private var viewModel = RecipeDetailViewModel()
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppSettings.leftoverDefaultDaysKey) private var leftoverDefaultDays = AppSettings.defaultLeftoverDays
    @State private var shoppingListMessage: String?
    @State private var isAddingMissingToShoppingList = false
    private let shoppingListRepository = SupabaseShoppingListRepository()

    init(recipeId: UUID, savedRecipe: SavedMyRecipeItem? = nil) {
        self.recipeId = recipeId
        self.savedRecipe = savedRecipe
    }

    var body: some View {
        ZStack {
            Color.bg.ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let message = viewModel.errorMessage {
                VStack(spacing: 20) {
                    Text(message)
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.clay)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    Button("再試行") {
                        Task { await viewModel.loadRecipeDetail(recipeId: recipeId) }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 60)
                }
            } else if let recipe = viewModel.recipe {
                ScrollView {
                    VStack(spacing: 0) {
                        HeroSection(
                            recipe: recipe,
                            isFavorited: viewModel.isFavorited,
                            onBack: { dismiss() },
                            onFavoriteToggle: { Task { await viewModel.toggleFavorite() } }
                        )
                        TitleSection(recipe: recipe)
                        IngredientsSection(
                            recipe: recipe,
                            onEditIngredients: { viewModel.openIngredientEditor() },
                            onAddMissingToShoppingList: { addMissingIngredientsToShoppingList(recipe) }
                        )
                        PersonalRecipeNoteSection(viewModel: viewModel)
                        CTASection(viewModel: viewModel)
                        RecipeStepsView(
                            recipeId: recipe.id,
                            customSteps: viewModel.editedSteps,
                            onEditSteps: { Task { await viewModel.openStepEditor() } },
                            onComplete: {
                                viewModel.showCookedConfirmation = true
                            }
                        )
                            .padding(.bottom, 80)
                    }
                }
                .background(Color.bg)
                .ignoresSafeArea(edges: .top)
            }

            // Toast
            if viewModel.showSuccessToast || viewModel.showMealRecordedToast || viewModel.myRecipeSavedToast || shoppingListMessage != nil {
                VStack {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 14))
                        Text(toastMessage)
                            .font(.system(size: 13, weight: .semibold))
                            .tracking(0.5)
                    }
                    .foregroundStyle(Color.bg)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.ink)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                    .padding(.top, 60)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showSuccessToast)
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showMealRecordedToast)
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.myRecipeSavedToast)
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: shoppingListMessage)
            }

            if viewModel.showCookedConfirmation {
                CookedConfirmationOverlay(
                    isProcessing: viewModel.isCompletingCooking,
                    onConfirm: {
                        viewModel.showCookedConfirmation = false
                        Task { await viewModel.completeCooking(leftoverDefaultDays: leftoverDefaultDays) }
                    },
                    onCancel: {
                        viewModel.showCookedConfirmation = false
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
                .zIndex(10)
            }
        }
        .navigationBarHidden(true)
        .animation(.easeInOut(duration: 0.18), value: viewModel.showCookedConfirmation)
        .sheet(isPresented: $viewModel.showCookedResultSheet) {
            if let result = viewModel.cookedResult {
                CookedResultSheet(result: result)
            }
        }
        .sheet(isPresented: $viewModel.showIngredientEditor) {
            IngredientEditorSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showStepEditor) {
            StepEditorSheet(viewModel: viewModel)
        }
        .task { await viewModel.loadRecipeDetail(recipeId: recipeId, savedRecipe: savedRecipe) }
    }

    static func == (lhs: RecipeDetailView, rhs: RecipeDetailView) -> Bool {
        lhs.recipeId == rhs.recipeId && lhs.savedRecipe?.id == rhs.savedRecipe?.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(recipeId)
        hasher.combine(savedRecipe?.id)
    }

    private var toastMessage: String {
        if let shoppingListMessage {
            return shoppingListMessage
        }
        if viewModel.myRecipeSavedToast {
            return "マイレシピに保存しました"
        }
        return viewModel.showMealRecordedToast ? "作り置きに追加しました" : "今日の献立に追加しました"
    }

    private func addMissingIngredientsToShoppingList(_ recipe: RecipeDetail) {
        Task {
            guard !isAddingMissingToShoppingList, let shoppingListRepository else { return }
            let missingIngredients = recipe.ingredients.filter { ($0.status == .missing || $0.status == .missingSeasoning) && $0.ingredientId != nil }
            guard !missingIngredients.isEmpty else { return }

            isAddingMissingToShoppingList = true
            defer { isAddingMissingToShoppingList = false }

            do {
                for ingredient in missingIngredients {
                    guard let ingredientId = ingredient.ingredientId else { continue }
                    try await shoppingListRepository.addItem(
                        ShoppingListInsertRequest(
                            ingredientId: ingredientId,
                            name: ingredient.name,
                            quantity: ingredient.shortageAmount ?? Double(ingredient.requiredAmount ?? 1),
                            unit: ingredient.requiredUnit,
                            source: "recipe_shortage",
                            sourceRecipeId: recipe.id
                        )
                    )
                }
                shoppingListMessage = "不足食材を買い物リストに追加しました"
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                shoppingListMessage = nil
            } catch {
                shoppingListMessage = "買い物リストへの追加に失敗しました"
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                shoppingListMessage = nil
            }
        }
    }
}

// MARK: - Cooked Confirmation Overlay

private struct CookedConfirmationOverlay: View {
    let isProcessing: Bool
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.ink.opacity(0.34)
                .ignoresSafeArea()
                .onTapGesture {
                    if !isProcessing { onCancel() }
                }

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 14) {
                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                        .fill(Color.surfaceSunken)
                        .frame(width: 42, height: 42)
                        .overlay(
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 20, weight: .light))
                                .foregroundStyle(Color.sage)
                        )

                    VStack(alignment: .leading, spacing: 5) {
                        EyebrowText(text: "Complete")
                        Text("作りましたか？")
                            .font(.custom("HiraMinProN-W6", size: 22))
                            .foregroundStyle(Color.ink)
                    }
                }

                Text("使った食材を在庫から減らして、作った料理を残量100%の作り置きとして保存します。食べた記録はあとから記録タブで残せます。")
                    .font(.custom("HiraMinProN-W3", size: 14))
                    .foregroundStyle(Color.sub)
                    .lineSpacing(5)
                    .padding(.top, 18)

                HairlineView()
                    .padding(.vertical, 22)

                HStack(spacing: 10) {
                    Button("キャンセル") {
                        onCancel()
                    }
                    .buttonStyle(GhostButtonStyle())
                    .disabled(isProcessing)

                    Button {
                        onConfirm()
                    } label: {
                        if isProcessing {
                            ProgressView()
                                .tint(Color.bg)
                        } else {
                            Text("作った")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(isProcessing)
                }
            }
            .padding(22)
            .background(Color.bg)
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.sheet)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.sheet))
            .padding(.horizontal, 22)
        }
    }
}

// MARK: - Hero Section

private struct HeroSection: View {
    let recipe: RecipeDetail
    let isFavorited: Bool
    let onBack: () -> Void
    let onFavoriteToggle: () -> Void

    @State private var heartScale: CGFloat = 1.0

    var body: some View {
        ZStack(alignment: .top) {
            // Image
            Group {
                if let urlStr = recipe.photoUrl, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().aspectRatio(contentMode: .fill)
                        default:
                            Color.surfaceSunken
                                .overlay(
                                    Image(systemName: "fork.knife")
                                        .font(.system(size: 48))
                                        .foregroundStyle(Color.muted)
                                )
                        }
                    }
                } else {
                    Color.surfaceSunken
                        .overlay(
                            Image(systemName: "fork.knife")
                                .font(.system(size: 48))
                                .foregroundStyle(Color.muted)
                        )
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 360)
            .clipped()

            // Nav buttons
            HStack {
                Button { onBack() } label: {
                    Circle()
                        .fill(Color.ink.opacity(0.55))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .light))
                                .foregroundStyle(Color.bg)
                        )
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                        heartScale = 1.35
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                            heartScale = 1.0
                        }
                    }
                    onFavoriteToggle()
                } label: {
                    Circle()
                        .fill(Color.ink.opacity(0.55))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: isFavorited ? "heart.fill" : "heart")
                                .font(.system(size: 16, weight: .light))
                                .foregroundStyle(isFavorited ? Color.clay : Color.bg)
                                .scaleEffect(heartScale)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.top, 56)
        }
    }
}

// MARK: - Title Section

private struct TitleSection: View {
    let recipe: RecipeDetail

    private var categoryEyebrow: String {
        let jp = String.categoryLabel(recipe.cuisine)
        let en = categoryEnglish(jp)
        return "\(en) · \(jp)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Eyebrow + Title
            EyebrowText(text: categoryEyebrow)
                .padding(.top, 24)

            Text(recipe.name)
                .font(.custom("HiraMinProN-W6", size: 32))
                .foregroundStyle(Color.ink)
                .lineSpacing(4)
                .kerning(-0.5)
                .padding(.top, 10)

            // Metrics row
            HStack(spacing: 0) {
                RecipeMetric(value: "\(recipe.cookTime ?? 0)", label: "Minutes")
                Rectangle().fill(Color.hairline).frame(width: 0.5)
                RecipeMetric(value: "\(recipe.servings ?? 0)", label: "Servings")
                Rectangle().fill(Color.hairline).frame(width: 0.5)
                RecipeMetric(value: "—", label: "kcal")
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
            .overlay(alignment: .top) { HairlineView() }
            .overlay(alignment: .bottom) { HairlineView() }

            // Status
            HStack(spacing: 10) {
                Circle()
                    .fill(recipe.canCook ? Color.sage : Color.ochre)
                    .frame(width: 8, height: 8)
                EyebrowText(
                    text: recipe.canCook
                        ? recipe.missingSeasoningNote.map { "○ 今すぐ作れる（\($0)）" } ?? "○ 今すぐ作れる · Ready to cook"
                        : "− \(recipe.shortageCount) items missing",
                    color: recipe.canCook ? .sage : .ochre
                )
            }
            .padding(.top, 20)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 0)
    }

    private func categoryEnglish(_ jp: String) -> String {
        switch jp {
        case "主菜": return "Main"
        case "副菜": return "Side"
        case "汁物": return "Soup"
        case "ごはん": return "Rice"
        case "麺類": return "Noodles"
        default: return "Recipe"
        }
    }
}

private struct RecipeMetric: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.custom("HiraMinProN-W6", size: 28))
                .foregroundStyle(Color.ink)
            EyebrowText(text: label)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}

// MARK: - Ingredients Section

private struct IngredientsSection: View {
    let recipe: RecipeDetail
    let onEditIngredients: () -> Void
    let onAddMissingToShoppingList: () -> Void

    private var missingIngredients: [RecipeIngredientDetail] {
        recipe.ingredients.filter { $0.status == .missing || $0.status == .missingSeasoning }
    }

    /// 足りないのが「無くても作れる調味料」だけか
    private var onlyOptionalMissing: Bool {
        !missingIngredients.contains { $0.status == .missing }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Section head
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Ingredients")
                        Text("材料 (\(recipe.servings.map { "\($0)人分" } ?? ""))")
                            .font(.custom("HiraMinProN-W6", size: 15))
                            .foregroundStyle(Color.ink)
                    }
                    Spacer()
                    Button(action: onEditIngredients) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 15, weight: .light))
                            .foregroundStyle(Color.ink)
                            .frame(width: 34, height: 34)
                            .overlay(
                                RoundedRectangle(cornerRadius: CornerRadius.v2)
                                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("材料を編集")
                }
            }
            .padding(.top, 28)
            .padding(.bottom, 0)

            // Ingredient rows
            VStack(spacing: 0) {
                ForEach(Array(recipe.ingredients.enumerated()), id: \.element.id) { i, ingredient in
                    HStack(alignment: .center, spacing: 12) {
                        // Name
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ingredient.name)
                                .font(.custom("HiraMinProN-W3", size: 16))
                                .foregroundStyle(Color.ink)
                        }

                        Spacer()

                        // Quantity
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            if let amt = ingredient.requiredAmount {
                                Text(QuantityFormatter.format(amt))
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(Color.ink)
                            }
                            Text(ingredient.requiredUnit)
                                .font(.system(size: 11))
                                .foregroundStyle(Color.sub)
                        }
                        .frame(minWidth: 48, alignment: .trailing)

                        // Status
                        Text(statusLabel(ingredient.status))
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(0.6)
                            .foregroundStyle(statusColor(ingredient.status))
                            .frame(minWidth: 56, alignment: .trailing)
                    }
                    .padding(.vertical, 14)
                    .overlay(alignment: .top) { HairlineView() }
                    .overlay(alignment: .bottom) {
                        if i == recipe.ingredients.count - 1 { HairlineView() }
                    }
                }
            }
            .padding(.top, 16)

            // Missing alert
            if !missingIngredients.isEmpty {
                Button(action: onAddMissingToShoppingList) {
                    HStack(spacing: 14) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 18, weight: .light))
                            .foregroundStyle(Color.ochre)
                        VStack(alignment: .leading, spacing: 3) {
                            EyebrowText(
                                text: onlyOptionalMissing
                                    ? "無くても作れる調味料"
                                    : "\(missingIngredients.count) missing item\(missingIngredients.count > 1 ? "s" : "")",
                                color: .ochre
                            )
                            Text(missingIngredients.map { $0.name }.joined(separator: "、") + "を買い物リストに追加")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.ink)
                        }
                        Spacer()
                        Image(systemName: "cart.badge.plus")
                            .font(.system(size: 14, weight: .light))
                            .foregroundStyle(Color.ochre)
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                        .stroke(Color.ochre, lineWidth: 0.5)
                )
                .padding(.top, 18)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 4)
    }

    private func statusLabel(_ status: IngredientStatus) -> String {
        switch status {
        case .inStock:   return "○ 在庫あり"
        case .missing:   return "✕ 不足"
        case .seasoning: return "◇ 調味料"
        case .missingSeasoning: return "△ なし"
        case .unknown:   return "— 不明"
        }
    }

    private func statusColor(_ status: IngredientStatus) -> Color {
        switch status {
        case .inStock:   return Color.sage
        case .missing:   return Color.clay
        case .seasoning: return Color.muted
        case .missingSeasoning: return Color.ochre
        case .unknown:   return Color.muted
        }
    }
}

private struct IngredientEditorSheet: View {
    @ObservedObject var viewModel: RecipeDetailViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 6) {
                        EyebrowText(text: "Edit ingredients")
                        Text("使う食材を変える")
                            .font(.custom("HiraMinProN-W6", size: 22))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 28)
                    .padding(.bottom, 18)

                    VStack(spacing: 0) {
                        ForEach($viewModel.editableIngredients) { $ingredient in
                            EditableIngredientRow(
                                ingredient: $ingredient,
                                onDelete: {
                                    viewModel.removeEditableIngredient(id: ingredient.id)
                                }
                            )
                            .padding(.horizontal, 22)
                            HairlineView()
                        }
                    }

                    Button {
                        viewModel.addEditableIngredient()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .medium))
                            Text("食材を追加")
                                .font(.system(size: 13, weight: .regular))
                        }
                        .foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.v2)
                                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 22)
                    .padding(.top, 18)

                    Button {
                        Task { await viewModel.saveEditedRecipeToMyRecipes() }
                    } label: {
                        if viewModel.isSavingMyRecipe {
                            ProgressView().tint(Color.bg)
                        } else {
                            Text("マイレシピに保存")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(viewModel.isSavingMyRecipe)
                    .padding(.horizontal, 22)
                    .padding(.top, 22)
                    .padding(.bottom, 40)
                }
            }
            .background(Color.bg)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("閉じる") {
                        dismiss()
                    }
                    .foregroundStyle(Color.ink)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

private struct PersonalRecipeNoteSection: View {
    @ObservedObject var viewModel: RecipeDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    EyebrowText(text: "My note")
                    Text("自分用メモ")
                        .font(.custom("HiraMinProN-W6", size: 16))
                        .foregroundStyle(Color.ink)
                }
                Spacer()
                Button {
                    Task { await viewModel.savePersonalNoteToMyRecipes() }
                } label: {
                    if viewModel.isSavingMyRecipe {
                        ProgressView()
                            .scaleEffect(0.8)
                            .tint(Color.ink)
                    } else {
                        Text("保存")
                            .font(Typography.captionSemibold)
                    }
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.ink)
            }

            TextEditor(text: $viewModel.personalNote)
                .font(Typography.bodySerifSm)
                .foregroundStyle(Color.ink)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 84)
                .padding(10)
                .background(Color.surfaceSunken)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                        .stroke(Color.hairlineStrong, lineWidth: 0.5)
                )
        }
        .padding(.horizontal, 22)
        .padding(.top, 22)
    }
}

private struct EditableIngredientRow: View {
    @Binding var ingredient: EditableRecipeIngredient
    let onDelete: () -> Void

    private let unitOptions = UnitOptions.inventory + ["適量"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    EyebrowText(text: "食材")
                    TextField("食材名", text: $ingredient.name)
                        .font(.custom("HiraMinProN-W3", size: 16))
                        .foregroundStyle(Color.ink)
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                        }
                }

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(Color.clay)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)
            }

            HStack(alignment: .bottom, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    EyebrowText(text: "量")
                    TextField("1", text: $ingredient.amountText)
                        .keyboardType(.decimalPad)
                        .keyboardDoneButton()
                        .font(.custom("HiraMinProN-W3", size: 16))
                        .foregroundStyle(Color.ink)
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                        }
                }
                .frame(width: 90)

                VStack(alignment: .leading, spacing: 6) {
                    EyebrowText(text: "単位")
                    Menu {
                        ForEach(unitOptions, id: \.self) { unit in
                            Button(unit) {
                                ingredient.unit = unit
                            }
                        }
                    } label: {
                        HStack {
                            Text(ingredient.unit.isEmpty ? "個" : ingredient.unit)
                                .font(.custom("HiraMinProN-W3", size: 16))
                                .foregroundStyle(Color.ink)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 11, weight: .light))
                                .foregroundStyle(Color.muted)
                        }
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                        }
                    }
                }

                Spacer()
            }
        }
        .padding(.vertical, 16)
    }
}

// MARK: - CTA Section

private struct CTASection: View {
    @ObservedObject var viewModel: RecipeDetailViewModel

    var body: some View {
        Button {
            Task { await viewModel.addToTodayDinner() }
        } label: {
            Text("今日作る · Add to tonight")
        }
        .buttonStyle(PrimaryButtonStyle())
        .padding(.horizontal, 22)
        .padding(.top, 28)
        .padding(.bottom, 36)
    }
}

// MARK: - Cooked Result Sheet

private struct CookedResultSheet: View {
    let result: InventoryDeductionResult
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Result")
                        Text("在庫を更新しました")
                            .font(.custom("HiraMinProN-W6", size: 22))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 28)
                    .padding(.bottom, 20)

                    HairlineView()

                    // Deducted items
                    if !result.deducted.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            EyebrowText(text: "使った食材")
                                .padding(.horizontal, 22)
                                .padding(.top, 20)
                                .padding(.bottom, 12)

                            ForEach(Array(result.deducted.enumerated()), id: \.offset) { _, item in
                                HStack {
                                    Text(item.name)
                                        .font(.system(size: 15))
                                        .foregroundStyle(Color.ink)
                                    Spacer()
                                    Text("−\(QuantityFormatter.format(item.deducted)) \(item.unit)")
                                        .font(.system(size: 13))
                                        .foregroundStyle(Color.sage)
                                }
                                .padding(.horizontal, 22)
                                .padding(.vertical, 12)
                                .overlay(alignment: .top) { HairlineView() }
                            }
                        }
                    }

                    // Missing items
                    if !result.missing.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            EyebrowText(text: "在庫不足だった食材", color: .ochre)
                                .padding(.horizontal, 22)
                                .padding(.top, 24)
                                .padding(.bottom, 12)

                            ForEach(result.missing, id: \.self) { name in
                                HStack {
                                    Image(systemName: "exclamationmark.triangle")
                                        .font(.system(size: 13, weight: .light))
                                        .foregroundStyle(Color.ochre)
                                    Text(name)
                                        .font(.system(size: 15))
                                        .foregroundStyle(Color.ink)
                                    Spacer()
                                    Text("在庫なし")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color.ochre)
                                }
                                .padding(.horizontal, 22)
                                .padding(.vertical, 12)
                                .overlay(alignment: .top) { HairlineView() }
                            }
                        }
                    }

                    // Unit mismatch items（単位が合わず消費しなかった食材）
                    if !result.skippedUnitMismatch.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            EyebrowText(text: "単位が合わないので消費していません", color: .ochre)
                                .padding(.horizontal, 22)
                                .padding(.top, 24)
                                .padding(.bottom, 12)

                            ForEach(result.skippedUnitMismatch, id: \.self) { name in
                                HStack {
                                    Image(systemName: "exclamationmark.triangle")
                                        .font(.system(size: 13, weight: .light))
                                        .foregroundStyle(Color.ochre)
                                    Text(name)
                                        .font(.system(size: 15))
                                        .foregroundStyle(Color.ink)
                                    Spacer()
                                    Text("未消費")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color.ochre)
                                }
                                .padding(.horizontal, 22)
                                .padding(.vertical, 12)
                                .overlay(alignment: .top) { HairlineView() }
                            }
                        }
                    }

                    Spacer(minLength: 40)
                }
            }
            .background(Color.bg)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                        .font(.system(size: 14))
                        .foregroundStyle(Color.ink)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Helpers (kept for backward compat)

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

extension View {
    func cornerRadius(radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}


private struct StepEditorSheet: View {
    @ObservedObject var viewModel: RecipeDetailViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 6) {
                        EyebrowText(text: "Edit steps")
                        Text("手順を自分用に変える")
                            .font(.custom("HiraMinProN-W6", size: 22))
                            .foregroundStyle(Color.ink)
                        Text("マスタの手順は変わらず、マイレシピ側に保存されます。")
                            .font(Typography.caption)
                            .foregroundStyle(Color.sub)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 28)
                    .padding(.bottom, 18)

                    VStack(spacing: 0) {
                        ForEach(Array(viewModel.editableSteps.enumerated()), id: \.element.id) { index, step in
                            EditableStepRow(
                                index: index,
                                step: binding(for: step.id),
                                canMoveUp: index > 0,
                                canMoveDown: index < viewModel.editableSteps.count - 1,
                                onMoveUp: { viewModel.moveEditableStep(id: step.id, offset: -1) },
                                onMoveDown: { viewModel.moveEditableStep(id: step.id, offset: 1) },
                                onDelete: { viewModel.removeEditableStep(id: step.id) }
                            )
                            .padding(.horizontal, 22)
                            HairlineView()
                        }
                    }

                    Button {
                        viewModel.addEditableStep()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .medium))
                            Text("手順を追加")
                                .font(.system(size: 13, weight: .regular))
                        }
                        .foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.v2)
                                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 22)
                    .padding(.top, 18)

                    Button {
                        Task { await viewModel.saveStepsToMyRecipes() }
                    } label: {
                        if viewModel.isSavingMyRecipe {
                            ProgressView().tint(Color.bg)
                        } else {
                            Text("マイレシピに保存")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(viewModel.isSavingMyRecipe)
                    .padding(.horizontal, 22)
                    .padding(.top, 22)
                    .padding(.bottom, 40)
                }
            }
            .background(Color.bg)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("閉じる") { dismiss() }
                        .foregroundStyle(Color.ink)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private func binding(for id: UUID) -> Binding<EditableRecipeStep> {
        Binding(
            get: { viewModel.editableSteps.first(where: { $0.id == id }) ?? EditableRecipeStep(title: "", description: "") },
            set: { newValue in
                if let index = viewModel.editableSteps.firstIndex(where: { $0.id == id }) {
                    viewModel.editableSteps[index] = newValue
                }
            }
        )
    }
}

private struct EditableStepRow: View {
    let index: Int
    @Binding var step: EditableRecipeStep
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                EyebrowText(text: "Step \(index + 1)")
                Spacer()
                Button(action: onMoveUp) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 13, weight: .light))
                        .foregroundStyle(Color.muted)
                        .frame(width: 30, height: 30)
                }
                .disabled(!canMoveUp)
                .opacity(canMoveUp ? 1 : 0.35)
                Button(action: onMoveDown) {
                    Image(systemName: "arrow.down")
                        .font(.system(size: 13, weight: .light))
                        .foregroundStyle(Color.muted)
                        .frame(width: 30, height: 30)
                }
                .disabled(!canMoveDown)
                .opacity(canMoveDown ? 1 : 0.35)
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(Color.clay)
                        .frame(width: 30, height: 30)
                }
            }

            TextField("手順のタイトル", text: $step.title)
                .font(.custom("HiraMinProN-W6", size: 16))
                .foregroundStyle(Color.ink)
                .padding(.bottom, 8)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                }

            TextEditor(text: $step.description)
                .font(Typography.bodySerifSm)
                .foregroundStyle(Color.ink)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 64)
                .padding(10)
                .background(Color.surfaceSunken)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                        .stroke(Color.hairlineStrong, lineWidth: 0.5)
                )

            TextField("コツ（任意）", text: $step.tips)
                .font(Typography.bodySerifSm)
                .foregroundStyle(Color.ink)
                .padding(.bottom, 8)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                }
        }
        .padding(.vertical, 16)
    }
}
