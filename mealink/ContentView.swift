//
//  ContentView.swift
//  mealink
//
//  Main tab view with custom tab bar and home screen
//

import SwiftUI

struct ContentView: View {
    private let dataProvider: any DataProvider = SupabaseProviderFactory.make() ?? MockDataProvider()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(dataProvider: dataProvider, selectedTab: $selectedTab)
                .tabItem {
                    Label("ホーム", systemImage: "house")
                }
                .tag(0)

            InventoryView(dataProvider: dataProvider)
                .tabItem {
                    Label("在庫", systemImage: "cabinet")
                }
                .tag(1)

            CaptureView()
                .tabItem {
                    Label("記録", systemImage: "plus.circle.fill")
                }
                .tag(2)

            RecipeRootView(dataProvider: dataProvider)
                .tabItem {
                    Label("検索", systemImage: "magnifyingglass")
                }
                .tag(3)

            MyPageView()
                .tabItem {
                    Label("マイページ", systemImage: "person.circle")
                }
                .tag(4)
        }
        .preferredColorScheme(.light)
        .onAppear {
#if DEBUG
            print("[Supabase] moduleAvailable=\(SupabaseClients.shared.moduleAvailable), isConfigured=\(SupabaseClients.shared.isConfigured)")
#endif
        }
    }
}

#Preview {
    ContentView()
}

// MARK: - Home View

private struct HomeView: View {
    let dataProvider: any DataProvider
    @Binding var selectedTab: Int
    private let planRepo = DailyPlanRepository()
    private let mealRecordRepo = MealRecordRepository()

    @State private var navigationPath = NavigationPath()
    @State private var plan: DailyPlan?
    @State private var plannedRecipes: [DBRecipeSummaryRow] = []
    @State private var suggestions: [DBRecipeSummaryRow] = []
    @State private var expiringItems: [AggregatedInventoryItem] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var isAddingRecipe = false
    @State private var showRecordSuccess = false
    @State private var showCalendar = false

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xxl) {
                    // Header
                    HStack {
                        Text("今日の夜ごはん")
                            .font(Typography.pageTitle)
                            .foregroundStyle(Color.textColor)
                        Spacer()
                        DateChip()
                            .onTapGesture {
                                showCalendar = true
                            }
                    }

                    if isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    } else if let message = errorMessage {
                        Text(message)
                            .foregroundColor(.danger)
                            .font(Typography.bodyMedium)
                    } else {
                        // Today's menu section
                        VStack(spacing: Spacing.md) {
                            if !plannedRecipes.isEmpty {
                                let _ = print("🍽️ [HomeView] Displaying \(plannedRecipes.count) recipes")
                                ForEach(plannedRecipes) { recipe in
                                    SwipeToDeleteCard(
                                        onTap: { navigationPath.append(recipe.recipe_id) },
                                        onDelete: { removeRecipe(recipe: recipe) }
                                    ) {
                                        MainMenuCard(recipe: recipe, onRecordTapped: {
                                            recordMeal()
                                        })
                                    }
                                }

                                // Add another dish button
                                Button {
                                    isAddingRecipe = true
                                } label: {
                                    HStack {
                                        Image(systemName: "plus")
                                            .font(.system(size: 16, weight: .semibold))
                                        Text("もう一品追加する")
                                    }
                                    .font(Typography.bodyMedium)
                                    .foregroundStyle(Color.textLight)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, Spacing.lg)
                                    .background(Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: CornerRadius.md)
                                            .strokeBorder(
                                                Color.border,
                                                style: StrokeStyle(lineWidth: 2, dash: [6, 4])
                                            )
                                    )
                                }
                            } else {
                                // Empty state
                                VStack(spacing: Spacing.lg) {
                                    Text("🍽️")
                                        .font(.system(size: 48))
                                    Text("今日の献立がまだ決まっていません")
                                        .font(Typography.body)
                                        .foregroundStyle(Color.textLight)
                                    Button("献立を探す") {
                                        isAddingRecipe = true
                                    }
                                    .primaryButtonStyle()
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Spacing.xxxl)
                            }
                        }

                        // Suggestions section
                        if !suggestions.isEmpty {
                            VStack(alignment: .leading, spacing: Spacing.md) {
                                HStack {
                                    Text("今ある食材で作れる")
                                        .font(Typography.sectionTitle)
                                        .foregroundStyle(Color.textColor)
                                    Spacer()
                                    Button {
                                        isAddingRecipe = true
                                    } label: {
                                        HStack(spacing: 2) {
                                            Text("もっと見る")
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 12))
                                        }
                                    }
                                    .linkButtonStyle()
                                }

                                VStack(spacing: Spacing.sm) {
                                    ForEach(suggestions.prefix(3)) { recipe in
                                        SuggestionCard(recipe: recipe) {
                                            addRecipe(recipe)
                                        }
                                    }
                                }
                            }
                        }

                        // Expiry alert cards
                        if !expiringItems.isEmpty {
                            VStack(spacing: Spacing.sm) {
                                ForEach(expiringItems.prefix(3)) { item in
                                    AlertCard(
                                        title: "賞味期限が近い食材",
                                        message: expiryAlertMessage(for: item),
                                        actionLabel: "確認",
                                        action: { selectedTab = 1 }
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.top, Spacing.xl)
                .padding(.bottom, 100) // Space for tab bar
            }
            .background(Color.bg)
            .task { await loadData() }
            .navigationDestination(isPresented: $isAddingRecipe) {
                AddRecipeView(
                    dataProvider: dataProvider
                ) { selectedRecipe in
                    addRecipe(selectedRecipe)
                    isAddingRecipe = false
                }
            }
            .navigationDestination(for: UUID.self) { recipeId in
                RecipeDetailView(recipeId: recipeId)
            }
            .navigationDestination(isPresented: $showCalendar) {
                CalendarView()
            }
            .alert("記録しました", isPresented: $showRecordSuccess) {
                Button("OK") { }
            } message: {
                Text("今日の夜ごはんを記録しました")
            }
        }
    }

    @MainActor
    private func loadData() async {
        isLoading = true
        errorMessage = nil
        do {
            async let dinnerRecipes = dataProvider.fetchTodayDinnerRecipes()
            async let allRecipes   = dataProvider.fetchRecipeSummary()
            async let allInventory = dataProvider.fetchAggregatedInventory()

            plannedRecipes = try await dinnerRecipes
            print("🍽️ [HomeView] Loaded \(plannedRecipes.count) dinner recipes")

            suggestions = try await Array(allRecipes.filter { $0.can_cook }.prefix(4))

            let inventory = try await allInventory
            expiringItems = inventory.filter { item in
                guard let expiry = item.earliestExpiry else { return false }
                return ExpiryDateFormatter.isExpiringSoon(expiry)
            }
            print("⚠️ [HomeView] Expiring items: \(expiringItems.count)")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ [HomeView] Error loading data: \(error)")
        }
        isLoading = false
    }

    private func expiryAlertMessage(for item: AggregatedInventoryItem) -> String {
        guard let expiry = item.earliestExpiry else { return "\(item.name)の賞味期限が近いです" }
        let label = ExpiryDateFormatter.formatExpiry(expiry)
        switch label {
        case "期限切れ": return "\(item.name)がすでに期限切れです"
        case "今日":    return "\(item.name)が今日で期限切れになります"
        case "明日":    return "\(item.name)が明日で期限切れになります"
        default:        return "\(item.name)が\(label)で期限切れです"
        }
    }

    private func addRecipe(_ recipe: DBRecipeSummaryRow) {
        Task {
            guard let repo = planRepo else { return }
            do {
                if !plannedRecipes.contains(where: { $0.recipe_id == recipe.recipe_id }) {
                    print("➕ [HomeView] Adding recipe: \(recipe.recipe_name)")
                    try await repo.addRecipeToDinnerPlan(recipeId: recipe.recipe_id)
                }
                await loadData()
            } catch {
                await MainActor.run {
                    errorMessage = "献立の保存に失敗しました。\n\(error.localizedDescription)"
                }
            }
        }
    }

    private func removeRecipe(recipe: DBRecipeSummaryRow) {
        print("🗑️ [HomeView] Removing recipe: \(recipe.recipe_name)")
        let previousRecipes = plannedRecipes
        plannedRecipes.removeAll { $0.recipe_id == recipe.recipe_id }

        Task {
            guard let repo = planRepo else {
                await MainActor.run {
                    errorMessage = "献立の削除機能が利用できません"
                    plannedRecipes = previousRecipes
                }
                return
            }

            do {
                try await repo.removeRecipeFromDinnerPlan(recipeId: recipe.recipe_id)
                await loadData()
            } catch {
                await MainActor.run {
                    plannedRecipes = previousRecipes
                    errorMessage = "献立の削除に失敗しました。\n\(error.localizedDescription)"
                }
            }
        }
    }

    private func recordMeal() {
        print("📝 [HomeView] Recording meal")

        Task {
            guard let repo = mealRecordRepo else {
                await MainActor.run {
                    errorMessage = "記録機能が利用できません"
                }
                return
            }

            do {
                let todayString = DateFormatterUtil.todayString()
                let recordId = try await repo.recordMeal(date: todayString, mealSlot: "dinner")
                print("✅ [HomeView] Meal recorded: \(recordId)")

                await MainActor.run {
                    showRecordSuccess = true
                }
            } catch {
                await MainActor.run {
                    errorMessage = "記録に失敗しました: \(error.localizedDescription)"
                }
                print("❌ [HomeView] Error recording meal: \(error)")
            }
        }
    }
}

// MARK: - Date Chip

private struct DateChip: View {
    var body: some View {
        let dateString = DateFormatterUtil.jpMonthDayWeekday.string(from: Date())

        return Text(dateString)
            .font(Typography.caption)
            .foregroundStyle(Color.primary)
            .fontWeight(.semibold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.primaryLight)
            .clipShape(Capsule())
    }
}

// MARK: - Main Menu Card

private struct MainMenuCard: View {
    let recipe: DBRecipeSummaryRow
    let onRecordTapped: (() -> Void)?

    init(recipe: DBRecipeSummaryRow, onRecordTapped: (() -> Void)? = nil) {
        self.recipe = recipe
        self.onRecordTapped = onRecordTapped
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            // Image
            if let urlString = recipe.photo_url, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure, .empty:
                        gradientPlaceholder
                    @unknown default:
                        gradientPlaceholder
                    }
                }
                .frame(height: 140)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.xl))
            } else {
                gradientPlaceholder
                    .frame(height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.xl))
            }

            // Info
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(recipe.recipe_name)
                    .font(Typography.heading)
                    .foregroundStyle(Color.textColor)

                HStack(spacing: Spacing.md) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 16))
                        Text("\(recipe.cook_time ?? 0)分")
                            .font(Typography.small)
                    }

                    HStack(spacing: 4) {
                        Image(systemName: "person.2")
                            .font(.system(size: 16))
                        Text("\(recipe.servings ?? 0)人分")
                            .font(Typography.small)
                    }

                    if recipe.can_cook {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .bold))
                            Text("作れる")
                                .font(Typography.captionSemibold)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: "#E8F5E9"))
                        .foregroundStyle(Color.success)
                        .clipShape(Capsule())
                    }
                }
                .foregroundStyle(Color.textLight)

                // Record button
                if let onRecordTapped = onRecordTapped {
                    Button {
                        onRecordTapped()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle")
                            Text("記録する")
                        }
                        .font(Typography.bodyMedium)
                        .foregroundStyle(Color.success)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.success.opacity(0.1))
                        .cornerRadius(CornerRadius.md)
                    }
                }
            }
        }
        .padding(Spacing.lg)
        .background(Color.card)
        .cornerRadius(CornerRadius.xxxl)
        .shadow(
            color: ShadowStyle.elevated.color,
            radius: ShadowStyle.elevated.radius,
            x: ShadowStyle.elevated.x,
            y: ShadowStyle.elevated.y
        )
    }

    private var gradientPlaceholder: some View {
        LinearGradient(
            colors: [Color.primaryLight, Color(hex: "#FFD4C4")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            Image(systemName: "fork.knife")
                .font(.system(size: 64))
                .foregroundStyle(Color.primary.opacity(0.5))
        )
    }
}

// MARK: - Other Tab Views

private struct CaptureView: View {
    var body: some View {
        NavigationStack {
            RecordInputView()
        }
    }
}

private struct RecipeRootView: View {
    let dataProvider: any DataProvider
    var body: some View {
        TodayMenuView(dataProvider: dataProvider)
    }
}

// MARK: - Add Recipe View

private struct AddRecipeView: View {
    let dataProvider: any DataProvider
    let onSelect: (DBRecipeSummaryRow) -> Void

    @State private var recipes: [DBRecipeSummaryRow] = []
    @State private var selectedCuisine: String = "すべて"
    @State private var searchText: String = ""
    @State private var showCanMakeOnly: Bool = false
    @State private var isLoading = true
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Search bar
                HStack(spacing: Spacing.md) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Color.textLight)
                    TextField("レシピ検索...", text: $searchText)
                        .font(Typography.body)
                        .foregroundStyle(Color.textColor)
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.vertical, 14)
                .background(Color.card)
                .cornerRadius(CornerRadius.lg)

                // Category chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.sm) {
                        ForEach(categories, id: \.self) { category in
                            CategoryChip(
                                label: category,
                                selected: category == selectedCuisine
                            )
                            .onTapGesture {
                                selectedCuisine = category
                            }
                        }
                    }
                }

                // Filter info bar
                HStack {
                    Text("\(filteredRecipes.count)件")
                        .font(Typography.small)
                        .foregroundStyle(Color.textLight)

                    Spacer()

                    HStack(spacing: Spacing.sm) {
                        Text("作れるものだけ")
                            .font(Typography.small)
                            .foregroundStyle(Color.textLight)

                        Toggle("", isOn: $showCanMakeOnly)
                            .labelsHidden()
                            .scaleEffect(0.8)
                    }
                }

                // Recipe grid
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, Spacing.xxxl)
                } else if let message = errorMessage {
                    Text(message)
                        .foregroundColor(.danger)
                        .font(Typography.bodyMedium)
                } else {
                    let list = filteredRecipes
                    if list.isEmpty {
                        VStack(spacing: Spacing.lg) {
                            Text("🔍")
                                .font(.system(size: 48))
                            Text("該当するレシピがありません")
                                .font(Typography.body)
                                .foregroundStyle(Color.textLight)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.xxxl)
                    } else {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ],
                            spacing: 12
                        ) {
                            ForEach(list) { recipe in
                                RecipeCard(recipe: recipe) {
                                    print("📝 [AddRecipeView] Recipe card tapped: \(recipe.recipe_name)")
                                    onSelect(recipe)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.xl)
            .padding(.bottom, 100)
        }
        .background(Color.bg)
        .navigationTitle("レシピを選ぶ")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            recipes = try await dataProvider.fetchRecipeSummary()
            if !categories.contains(selectedCuisine) { selectedCuisine = "すべて" }
            isLoading = false
        } catch {
            errorMessage = "レシピの取得に失敗しました。\n\(error.localizedDescription)"
            isLoading = false
        }
    }

    private var categories: [String] {
        let allCategories = ["すべて", "主菜", "副菜", "汁物", "ごはん", "麺類"]
        return allCategories
    }

    private var filteredRecipes: [DBRecipeSummaryRow] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        // Search filter
        let searchFiltered: [DBRecipeSummaryRow]
        if trimmed.isEmpty {
            searchFiltered = recipes
        } else {
            searchFiltered = recipes.filter { $0.recipe_name.localizedCaseInsensitiveContains(trimmed) }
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

    private func normalizedCuisine(_ cuisine: String?) -> String {
        return String.normalizedCuisine(cuisine)
    }
}

// MARK: - Swipe To Delete Card

private struct SwipeToDeleteCard<Content: View>: View {
    let onTap: () -> Void
    let onDelete: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var offset: CGFloat = 0
    @State private var dragStartOffset: CGFloat = 0
    @State private var isHorizontalDrag = false
    @State private var suppressTap = false
    @State private var isDeleting = false

    private let revealWidth: CGFloat = 88
    private var isOpen: Bool { offset < -10 }

    var body: some View {
        ZStack(alignment: .trailing) {
            Button {
                guard !isDeleting else { return }
                isDeleting = true
                onDelete()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .medium))
                    Text("削除")
                        .font(Typography.tiny)
                }
                .foregroundStyle(.white)
                .frame(width: revealWidth)
                .frame(maxHeight: .infinity)
                .background(Color.danger)
                .cornerRadius(CornerRadius.xxxl)
            }
            .buttonStyle(.plain)
            .disabled(!isOpen || isDeleting)
            .opacity(isOpen ? 1 : 0)
            .zIndex(0)

            content()
                .contentShape(Rectangle())
                .offset(x: offset)
                .zIndex(1)
                .onTapGesture {
                    guard !suppressTap else { return }
                    if isOpen {
                        close()
                    } else {
                        onTap()
                    }
                }
                .highPriorityGesture(
                    DragGesture(minimumDistance: 6, coordinateSpace: .local)
                        .onChanged { value in
                            let horizontal = value.translation.width
                            let vertical = value.translation.height

                            if !isHorizontalDrag {
                                guard abs(horizontal) > 4 else { return }
                                guard abs(horizontal) > abs(vertical) * 1.1 else { return }
                                isHorizontalDrag = true
                                dragStartOffset = offset
                            }

                            let proposedOffset = dragStartOffset + horizontal
                            offset = min(0, max(-revealWidth, proposedOffset))
                        }
                        .onEnded { value in
                            defer {
                                isHorizontalDrag = false
                                dragStartOffset = offset
                            }

                            guard isHorizontalDrag else { return }

                            suppressTap = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                suppressTap = false
                            }

                            let predictedOffset = dragStartOffset + value.predictedEndTranslation.width
                            let shouldOpen = offset < -revealWidth * 0.45 || predictedOffset < -revealWidth * 0.65

                            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                offset = shouldOpen ? -revealWidth : 0
                            }
                        }
                )
        }
        .frame(maxWidth: .infinity)
        .clipped()
    }

    private func close() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            offset = 0
            dragStartOffset = 0
        }
    }
}
