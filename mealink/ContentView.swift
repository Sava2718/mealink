//
//  ContentView.swift
//  mealink
//
//  Main tab view with custom tab bar and home screen
//

import SwiftUI

struct ContentView: View {
    private let dataProvider: any DataProvider = SupabaseProviderFactory.make() ?? MockDataProvider()
    @State private var selectedTab: Tab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content
            TabView(selection: $selectedTab) {
                HomeView(dataProvider: dataProvider)
                    .tag(Tab.home)

                InventoryView(dataProvider: dataProvider)
                    .tag(Tab.inventory)

                CaptureView()
                    .tag(Tab.record)

                RecipeRootView(dataProvider: dataProvider)
                    .tag(Tab.search)

                MyPageView()
                    .tag(Tab.mypage)
            }
            .background(Color.bg)

            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .preferredColorScheme(.light)
        .onAppear {
#if DEBUG
            print("[Supabase] moduleAvailable=\(SupabaseClients.shared.moduleAvailable), isConfigured=\(SupabaseClients.shared.isConfigured)")
#endif
        }
    }
}

// MARK: - Tab Enum

enum Tab: String, CaseIterable {
    case home = "ホーム"
    case inventory = "在庫"
    case record = "記録"
    case search = "検索"
    case mypage = "マイページ"

    var icon: String {
        switch self {
        case .home: return "house"
        case .inventory: return "cabinet"
        case .record: return "plus"
        case .search: return "magnifyingglass"
        case .mypage: return "person.circle"
        }
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selectedTab: Tab

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                if tab == .record {
                    // Center FAB button
                    Button {
                        selectedTab = tab
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color.primary)
                                .frame(width: 56, height: 56)
                                .shadow(
                                    color: ShadowStyle.fab.color,
                                    radius: ShadowStyle.fab.radius,
                                    x: ShadowStyle.fab.x,
                                    y: ShadowStyle.fab.y
                                )

                            Image(systemName: tab.icon)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                    }
                    .offset(y: -20)
                    .frame(maxWidth: .infinity)
                } else {
                    // Regular tab button
                    Button {
                        selectedTab = tab
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 24))
                                .foregroundStyle(selectedTab == tab ? Color.primary : Color.textLight)

                            Text(tab.rawValue)
                                .font(Typography.tiny)
                                .foregroundStyle(selectedTab == tab ? Color.primary : Color.textLight)
                                .fontWeight(selectedTab == tab ? .semibold : .regular)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 80)
        .background(Color.card)
        .overlay(
            Rectangle()
                .fill(Color.border)
                .frame(height: 1),
            alignment: .top
        )
        .edgesIgnoringSafeArea(.bottom)
    }
}

#Preview {
    ContentView()
}

// MARK: - Home View

private struct HomeView: View {
    let dataProvider: any DataProvider
    private let planRepo = DailyPlanRepository()

    @State private var plan: DailyPlan?
    @State private var plannedRecipe: DBRecipeSummaryRow?
    @State private var suggestions: [DBRecipeSummaryRow] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showSearch = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xxl) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("おはよう 👋")
                                .font(Typography.greeting)
                                .foregroundStyle(Color.textLight)
                            Text("今日の夜ごはん")
                                .font(Typography.pageTitle)
                                .foregroundStyle(Color.textColor)
                        }
                        Spacer()
                        DateChip()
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
                            if let recipe = plannedRecipe {
                                MainMenuCard(recipe: recipe)

                                HStack(spacing: Spacing.sm) {
                                    Button("変更") { showSearch = true }
                                        .secondaryButtonStyle()

                                    Button("削除") {
                                        // TODO: Delete action
                                    }
                                    .dangerButtonStyle()
                                }

                                Button {
                                    showSearch = true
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
                                        showSearch = true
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
                                        showSearch = true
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
                                            // TODO: Add to today's menu
                                        }
                                    }
                                }
                            }
                        }

                        // Alert card (example)
                        AlertCard(
                            title: "賞味期限が近い食材",
                            message: "牛乳があと2日で期限切れです",
                            actionLabel: "確認",
                            action: {
                                // TODO: Navigate to inventory
                            }
                        )
                    }
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.top, Spacing.xl)
                .padding(.bottom, 100) // Space for tab bar
            }
            .background(Color.bg)
            .task { await loadData() }
            .navigationDestination(isPresented: $showSearch) {
                SearchView(
                    dataProvider: dataProvider,
                    planRepo: planRepo
                ) {
                    showSearch = false
                    Task { await loadData() }
                }
            }
        }
    }

    @MainActor
    private func loadData() async {
        isLoading = true
        errorMessage = nil
        do {
            // Load today's plan
            guard let repo = planRepo else {
                errorMessage = "Supabaseが利用できません"
                isLoading = false
                return
            }
            let fetchedPlan = try await repo.fetchTodayDinnerPlan()
            plan = fetchedPlan

            // Load recipes
            let allRecipes = try await dataProvider.fetchRecipeSummary()

            // Find planned recipe
            if let recipeId = fetchedPlan?.planned_recipe_id {
                plannedRecipe = allRecipes.first { $0.recipe_id == recipeId }
            } else {
                plannedRecipe = nil
            }

            // Get suggestions (can cook recipes)
            suggestions = Array(allRecipes.filter { $0.can_cook }.prefix(4))
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Date Chip

private struct DateChip: View {
    var body: some View {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日(E)"
        formatter.locale = Locale(identifier: "ja_JP")
        let dateString = formatter.string(from: Date())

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

// MARK: - Search View

private struct SearchView: View {
    let dataProvider: any DataProvider
    let planRepo: DailyPlanRepository?
    let onDecide: () -> Void

    @State private var recipes: [DBRecipeSummaryRow] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        List {
            if isLoading {
                HStack { Spacer(); ProgressView(); Spacer() }
            } else if let message = errorMessage {
                Text(message).foregroundColor(.danger)
            } else {
                ForEach(recipes) { recipe in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(recipe.recipe_name)
                            .font(Typography.sectionTitle)
                        HStack(spacing: 8) {
                            if let m = recipe.cook_time {
                                Text("約\(m)分")
                                    .font(Typography.caption)
                            }
                            if let s = recipe.servings {
                                Text("\(s)人前")
                                    .font(Typography.caption)
                            }
                        }
                        .foregroundStyle(Color.textLight)

                        Button {
                            Task {
                                do {
                                    guard let repo = planRepo else {
                                        errorMessage = "Supabaseが利用できません"
                                        return
                                    }
                                    try await repo.upsertTodayDinner(planRecipeId: recipe.recipe_id)
                                    onDecide()
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                            }
                        } label: {
                            Text("今日はこれにする")
                                .frame(maxWidth: .infinity)
                        }
                        .primaryButtonStyle(cornerRadius: CornerRadius.md)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("献立を選ぶ")
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            recipes = try await dataProvider.fetchRecipeSummary()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
