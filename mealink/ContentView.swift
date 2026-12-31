//
//  ContentView.swift
//  mealink
//
//  Main tab view with custom tab bar and home screen
//

import SwiftUI

struct ContentView: View {
    let userId: UUID?
    let showOnboardingWelcome: Bool
    let onOnboardingWelcomeShown: () -> Void
    private let dataProvider: any DataProvider = SupabaseProviderFactory.make() ?? MockDataProvider()
    @AppStorage(AppSettings.colorSchemeKey) private var colorScheme = AppSettings.defaultColorScheme
    @State private var selectedTab = 0
    @State private var homePopToRootID = 0
    @State private var inventoryPopToRootID = 0
    @State private var recordPopToRootID = 0
    @State private var searchPopToRootID = 0
    @State private var myPagePopToRootID = 0
    @State private var guideStep: Int? = nil

    init(
        userId: UUID? = nil,
        showOnboardingWelcome: Bool = false,
        onOnboardingWelcomeShown: @escaping () -> Void = {}
    ) {
        self.userId = userId
        self.showOnboardingWelcome = showOnboardingWelcome
        self.onOnboardingWelcomeShown = onOnboardingWelcomeShown
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView(dataProvider: dataProvider, selectedTab: $selectedTab,
                         popToRootID: homePopToRootID,
                         showOnboardingWelcome: showOnboardingWelcome,
                         onOnboardingWelcomeShown: onOnboardingWelcomeShown)
                    .tag(0)
                InventoryView(dataProvider: dataProvider, popToRootID: inventoryPopToRootID)
                    .tag(1)
                CaptureView(popToRootID: recordPopToRootID)
                    .tag(2)
                RecipeRootView(dataProvider: dataProvider, popToRootID: searchPopToRootID)
                    .tag(3)
                MyPageView(dataProvider: dataProvider, popToRootID: myPagePopToRootID)
                    .tag(4)
            }
            .toolbar(.hidden, for: .tabBar)

            if let step = guideStep {
                OnboardingGuideOverlay(
                    stepIndex: step,
                    onNext: advanceGuide,
                    onBack: { moveGuide(to: step - 1) },
                    onSkip: finishGuide
                )
                    .zIndex(10)
            }

            AppTabBar(selectedTab: $selectedTab, onSameTabTapped: { tab in
                if tab == 0 { homePopToRootID += 1 }
                if tab == 1 { inventoryPopToRootID += 1 }
                if tab == 2 { recordPopToRootID += 1 }
                if tab == 3 { searchPopToRootID += 1 }
                if tab == 4 { myPagePopToRootID += 1 }
            })
        }
        .preferredColorScheme(preferredScheme)
        .onAppear {
            if let userId, !AppSettings.hasSeenGuide(userId: userId), guideStep == nil {
                startGuide()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .startOnboardingGuide)) { _ in
            startGuide()
        }
        .onAppear {
#if DEBUG
            print("[Supabase] moduleAvailable=\(SupabaseClients.shared.moduleAvailable), isConfigured=\(SupabaseClients.shared.isConfigured)")
#endif
        }
    }

    private func startGuide() {
        moveGuide(to: 0)
    }

    private func moveGuide(to step: Int) {
        guard OnboardingGuide.steps.indices.contains(step) else { return }
        guideStep = step
        selectedTab = OnboardingGuide.steps[step].tab
    }

    private func advanceGuide() {
        guard let step = guideStep else { return }
        if step + 1 >= OnboardingGuide.steps.count {
            finishGuide()
        } else {
            moveGuide(to: step + 1)
        }
    }

    private func finishGuide() {
        guideStep = nil
        if let userId { AppSettings.markGuideSeen(userId: userId) }
        selectedTab = 0
    }

    private var preferredScheme: ColorScheme? {
        AppSettings.preferredColorScheme(for: colorScheme)
    }
}

// MARK: - Custom Tab Bar

private struct AppTabBar: View {
    @Binding var selectedTab: Int
    var onSameTabTapped: (Int) -> Void = { _ in }

    private struct TabItem {
        let tag: Int
        let label: String
        let icon: String
        let isCenter: Bool
    }

    private let items: [TabItem] = [
        TabItem(tag: 0, label: "ホーム",   icon: "house",            isCenter: false),
        TabItem(tag: 1, label: "在庫",     icon: "tray.2",           isCenter: false),
        TabItem(tag: 2, label: "記録",     icon: "plus",             isCenter: true),
        TabItem(tag: 3, label: "検索",     icon: "magnifyingglass",  isCenter: false),
        TabItem(tag: 4, label: "マイ",     icon: "person",           isCenter: false),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HairlineView()

            HStack(spacing: 0) {
                ForEach(items, id: \.tag) { item in
                    Button {
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            if selectedTab == item.tag {
                                onSameTabTapped(item.tag)
                            } else {
                                selectedTab = item.tag
                            }
                        }
                    } label: {
                        tabLabel(item)
                    }
                    .buttonStyle(StaticTabButtonStyle())
                    .frame(maxWidth: .infinity)
                    .frame(height: 34)
                    .contentShape(Rectangle())
                }
            }
            .padding(.top, 9)
            .padding(.bottom, 7)
            .animation(nil, value: selectedTab)
        }
        .background(Color.bg.ignoresSafeArea(edges: .bottom))
    }

    @ViewBuilder
    private func tabLabel(_ item: TabItem) -> some View {
        let isActive = selectedTab == item.tag

        ZStack {
            Color.clear
                .frame(width: 52, height: 34)

            if item.isCenter {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .fill(isActive ? Color.ink : Color.bg)
                    .frame(width: 42, height: 34)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(isActive ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
                    )
                    .overlay(
                        Image(systemName: item.icon)
                            .font(.system(size: 17, weight: .light))
                            .foregroundStyle(isActive ? Color.bg : Color.ink)
                            .frame(width: 22, height: 22)
                    )
            } else {
                Image(systemName: item.icon)
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(isActive ? Color.ink : Color.muted)
                    .frame(width: 42, height: 34)
            }
        }
    }
}

private struct StaticTabButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(1)
            .scaleEffect(1)
    }
}

#Preview {
    ContentView()
}

// MARK: - Home View

private struct HomeView: View {
    let dataProvider: any DataProvider
    @Binding var selectedTab: Int
    let popToRootID: Int
    let showOnboardingWelcome: Bool
    let onOnboardingWelcomeShown: () -> Void
    private let planRepo = DailyPlanRepository()
    private let shoppingRepo = SupabaseShoppingListRepository()
    private let leftoverRepo = SupabaseLeftoverStockRepository()
    private let notificationScheduler = MealinkNotificationScheduler()
    @AppStorage(AppSettings.notificationEnabledKey) private var notificationEnabled = AppSettings.defaultNotificationEnabled
    @AppStorage(AppSettings.expiryNotificationEnabledKey) private var expiryNotificationEnabled = AppSettings.defaultExpiryNotificationEnabled
    @AppStorage(AppSettings.expiryNotificationHourKey) private var expiryNotificationHour = AppSettings.defaultExpiryNotificationHour
    @AppStorage(AppSettings.leftoverReminderEnabledKey) private var leftoverReminderEnabled = AppSettings.defaultLeftoverReminderEnabled
    @AppStorage(AppSettings.mealReminderEnabledKey) private var mealReminderEnabled = AppSettings.defaultMealReminderEnabled
    @AppStorage(AppSettings.mealReminderHourKey) private var mealReminderHour = AppSettings.defaultMealReminderHour

    @State private var navigationPath = NavigationPath()
    @State private var plan: DailyPlan?
    @State private var plannedRecipes: [DBRecipeSummaryRow] = []
    @State private var suggestions: [DBRecipeSummaryRow] = []
    @State private var oneMoreSuggestions: [OneMoreRecipeSuggestion] = []
    @State private var expiringItems: [InventoryItem] = []  // アラート対象の在庫行
    @State private var leftoverItems: [LeftoverStockItem] = []
    @State private var expiringLeftoverIds: Set<UUID> = []
    @State private var shoppingItems: [ShoppingListItem] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var isAddingRecipe = false
    @State private var showCalendar = false
    @State private var showShoppingList = false
    @State private var showLeftovers = false
    @State private var isShowingOnboardingWelcome: Bool
    @State private var recipeToDelete: DBRecipeSummaryRow?

    init(
        dataProvider: any DataProvider,
        selectedTab: Binding<Int>,
        popToRootID: Int,
        showOnboardingWelcome: Bool = false,
        onOnboardingWelcomeShown: @escaping () -> Void = {}
    ) {
        self.dataProvider = dataProvider
        self._selectedTab = selectedTab
        self.popToRootID = popToRootID
        self.showOnboardingWelcome = showOnboardingWelcome
        self.onOnboardingWelcomeShown = onOnboardingWelcomeShown
        self._isShowingOnboardingWelcome = State(initialValue: showOnboardingWelcome)
    }

    // MARK: - Date helpers

    private static let eyebrowDateFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "ja_JP")
        fmt.dateFormat = "M月d日 (E)"
        return fmt
    }()

    private var eyebrowDate: String {
        Self.eyebrowDateFormatter.string(from: Date())
    }

    // MARK: - Body

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(spacing: 0) {

                    // ── Header ──────────────────────────────────────────
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(eyebrowDate)
                                .font(.custom("HiraMinProN-W6", size: 18))
                                .foregroundStyle(Color.ink)
                        }
                        Spacer()
                        Button {
                            showShoppingList = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checklist")
                                    .font(.system(size: 15, weight: .light))
                                Text("\(shoppingItems.filter { !$0.isChecked }.count)")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundStyle(Color.ink)
                            .frame(height: 34)
                            .padding(.horizontal, 12)
                            .background(Color.bg)
                            .overlay(
                                RoundedRectangle(cornerRadius: CornerRadius.v2)
                                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("買い物リストを開く")
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 20)
                    .padding(.bottom, 20)

                    HairlineView()

                    // ── Loading / Error ──────────────────────────────────
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)

                    } else if let message = errorMessage {
                        Text(message)
                            .font(Typography.small)
                            .foregroundStyle(Color.clay)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 40)
                            .frame(maxWidth: .infinity, alignment: .leading)

                    } else {
                        if isShowingOnboardingWelcome {
                            OnboardingWelcomeBanner {
                                isShowingOnboardingWelcome = false
                            }
                            .padding(.horizontal, 22)
                            .padding(.top, 22)
                            .padding(.bottom, 6)
                        }

                        // ── Expiry alerts ────────────────────────────────
                        if !expiringItems.isEmpty {
                            VStack(spacing: 10) {
                                ForEach(expiringItems.prefix(3)) { item in
                                    Button { selectedTab = 1 } label: {
                                        HStack(spacing: 14) {
                                            Image(systemName: "exclamationmark.triangle")
                                                .font(.system(size: 14))
                                                .foregroundStyle(Color.ochre)
                                            VStack(alignment: .leading, spacing: 3) {
                                                EyebrowText(text: expiryDaysLabel(for: item), color: Color.ochre)
                                                Text(expiryAlertMessage(for: item))
                                                    .font(Typography.small)
                                                    .foregroundStyle(Color.ink)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 12))
                                                .foregroundStyle(Color.ochre)
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: CornerRadius.v2)
                                                .stroke(Color.ochre, lineWidth: 0.5)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 22)
                            .padding(.top, 22)
                            .padding(.bottom, 10)
                        }

                        // ── Empty state ──────────────────────────────────
                        if plannedRecipes.isEmpty {
                            VStack(spacing: 14) {
                                EyebrowText(text: "Tonight's plan")
                                Text("まだ決まっていません")
                                    .font(Typography.bodySerif)
                                    .foregroundStyle(Color.sub)
                                Button("献立を探す") { isAddingRecipe = true }
                                    .buttonStyle(PrimaryButtonStyle())
                                    .padding(.horizontal, 40)
                                    .padding(.top, 8)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                            .padding(.bottom, 36)
                            .padding(.horizontal, 22)

                            HairlineView()
                        }

                        // ── Planned recipes ──────────────────────────────
                        if !plannedRecipes.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(Array(plannedRecipes.enumerated()), id: \.element.recipe_id) { index, recipe in
                                    if index == 0 {
                                        // Main dish — editorial card
                                        Button {
                                            navigationPath.append(recipe.recipe_id)
                                        } label: {
                                            VStack(alignment: .leading, spacing: 0) {
                                                EyebrowText(text: "Main · 主菜")
                                                    .padding(.horizontal, 22)
                                                    .padding(.top, 22)
                                                    .padding(.bottom, 10)

                                                recipeImage(recipe, height: 200)

                                                VStack(alignment: .leading, spacing: 10) {
                                                    Text(recipe.recipe_name)
                                                        .font(Typography.displaySmall)
                                                        .foregroundStyle(Color.ink)

                                                    HStack(spacing: 16) {
                                                        Text("\(recipe.cook_time ?? 0) min")
                                                            .font(Typography.caption)
                                                            .foregroundStyle(Color.sub)
                                                        Text("|")
                                                            .font(Typography.caption)
                                                            .foregroundStyle(Color.hairlineStrong)
                                                        Text("\(recipe.servings ?? 0) servings")
                                                            .font(Typography.caption)
                                                            .foregroundStyle(Color.sub)
                                                        Text("|")
                                                            .font(Typography.caption)
                                                            .foregroundStyle(Color.hairlineStrong)
                                                        if recipe.can_cook {
                                                            Text("○ READY")
                                                                .font(.system(size: 10, weight: .semibold))
                                                                .tracking(0.8)
                                                                .foregroundStyle(Color.sage)
                                                        } else {
                                                            Text("− \(recipe.shortage_items_count) items")
                                                                .font(.system(size: 10, weight: .semibold))
                                                                .tracking(0.8)
                                                                .foregroundStyle(Color.ochre)
                                                        }
                                                    }
                                                    MissingSeasoningNote(recipe: recipe)
                                                }
                                                .padding(.horizontal, 22)
                                                .padding(.top, 14)
                                                .padding(.bottom, 22)
                                            }
                                            .background(Color.bg)
                                        }
                                        .buttonStyle(.plain)
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                recipeToDelete = recipe
                                            } label: {
                                                Label("献立から削除", systemImage: "trash")
                                            }
                                        }

                                    } else {
                                        // Side dish — compact row
                                        HairlineView()
                                        EyebrowText(text: "Side · 副菜")
                                            .padding(.horizontal, 22)
                                            .padding(.top, 22)
                                            .padding(.bottom, 10)
                                        Button {
                                            navigationPath.append(recipe.recipe_id)
                                        } label: {
                                            HStack(spacing: 14) {
                                                recipeThumb(recipe)
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(recipe.recipe_name)
                                                        .font(Typography.bodySerif)
                                                        .foregroundStyle(Color.ink)
                                                    Text("\(recipe.cook_time ?? 0) min · 副菜")
                                                        .font(Typography.caption)
                                                        .foregroundStyle(Color.sub)
                                                }
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.system(size: 13))
                                                    .foregroundStyle(Color.muted)
                                            }
                                            .padding(.horizontal, 22)
                                            .padding(.vertical, 14)
                                            .background(Color.bg)
                                        }
                                        .buttonStyle(.plain)
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                recipeToDelete = recipe
                                            } label: {
                                                Label("献立から削除", systemImage: "trash")
                                            }
                                        }
                                    }
                                }
                            }

                            // "もう一品追加する" dashed row
                            VStack(spacing: 0) {
                                HomeDashedLine()
                                Button {
                                    isAddingRecipe = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "plus")
                                            .font(.system(size: 12))
                                        Text("もう一品追加する")
                                            .font(.system(size: 12, weight: .regular))
                                            .tracking(0.5)
                                    }
                                    .foregroundStyle(Color.sub)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                }
                                HomeDashedLine()
                            }
                            .padding(.horizontal, 22)
                        }

                        // ── From your fridge ─────────────────────────────
                        if !suggestions.isEmpty {
                            HairlineView()
                            VStack(alignment: .leading, spacing: 0) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        EyebrowText(text: "From your fridge")
                                        Text("今ある食材で作れる")
                                            .font(Typography.heading)
                                            .foregroundStyle(Color.ink)
                                    }
                                    Spacer()
                                    Button {
                                        isAddingRecipe = true
                                    } label: {
                                        Text("View all")
                                            .font(Typography.eyebrow)
                                            .tracking(1.2)
                                            .foregroundStyle(Color.sub)
                                    }
                                }
                                .padding(.horizontal, 22)
                                .padding(.top, 24)
                                .padding(.bottom, 8)

                                let list = Array(suggestions.prefix(3))
                                ForEach(Array(list.enumerated()), id: \.element.recipe_id) { idx, recipe in
                                    if idx > 0 { HairlineView() }
                                    Button {
                                        navigationPath.append(recipe.recipe_id)
                                    } label: {
                                        HStack(spacing: 16) {
                                            recipeThumb(recipe, size: 72)
                                            VStack(alignment: .leading, spacing: 4) {
                                                EyebrowText(text: String.categoryLabel(recipe.category))
                                                Text(recipe.recipe_name)
                                                    .font(Typography.bodySerif)
                                                    .foregroundStyle(Color.ink)
                                                HStack(spacing: 10) {
                                                    Text("\(recipe.cook_time ?? 0) min")
                                                        .font(.system(size: 11))
                                                        .foregroundStyle(Color.sub)
                                                    Text("·")
                                                        .font(.system(size: 11))
                                                        .foregroundStyle(Color.muted)
                                                    if recipe.can_cook {
                                                        Text(recipe.missingSeasoningNote.map { "○ 作れる（\($0)）" } ?? "○ 作れる")
                                                            .lineLimit(1)
                                                            .font(.system(size: 11, weight: .semibold))
                                                            .foregroundStyle(Color.sage)
                                                    } else {
                                                        Text("− \(recipe.shortage_items_count) 不足")
                                                            .font(.system(size: 11, weight: .semibold))
                                                            .foregroundStyle(Color.ochre)
                                                    }
                                                }
                                            }
                                            Spacer()
                                            Button {
                                                addRecipe(recipe)
                                            } label: {
                                                Image(systemName: "plus")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundStyle(Color.ink)
                                            }
                                        }
                                        .padding(.horizontal, 22)
                                        .padding(.vertical, 14)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // ── One more item ────────────────────────────────
                        if !oneMoreSuggestions.isEmpty {
                            HairlineView()
                            VStack(alignment: .leading, spacing: 0) {
                                VStack(alignment: .leading, spacing: 3) {
                                    EyebrowText(text: "One more item")
                                    Text("あと一品あれば作れる")
                                        .font(Typography.heading)
                                        .foregroundStyle(Color.ink)
                                }
                                .padding(.horizontal, 22)
                                .padding(.top, 24)
                                .padding(.bottom, 8)

                                ForEach(Array(oneMoreSuggestions.prefix(3).enumerated()), id: \.element.recipe.recipe_id) { idx, suggestion in
                                    if idx > 0 { HairlineView() }
                                    OneMoreRecipeRow(
                                        suggestion: suggestion,
                                        onOpen: { navigationPath.append(suggestion.recipe.recipe_id) },
                                        onAdd: { addMissingIngredientToShoppingList(suggestion) }
                                    )
                                }
                            }
                        }

                        // ── Leftovers ──────────────────────────────────
                        if !leftoverItems.isEmpty {
                            HairlineView()
                            VStack(alignment: .leading, spacing: 0) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        EyebrowText(text: "Leftovers")
                                        Text("冷蔵庫に残っているご飯")
                                            .font(Typography.heading)
                                            .foregroundStyle(Color.ink)
                                    }
                                    Spacer()
                                    Button {
                                        showLeftovers = true
                                    } label: {
                                        Text("Manage")
                                            .font(Typography.eyebrow)
                                            .tracking(1.2)
                                            .foregroundStyle(Color.sub)
                                    }
                                }
                                .padding(.horizontal, 22)
                                .padding(.top, 24)
                                .padding(.bottom, 8)

                                ForEach(Array(leftoverItems.prefix(3).enumerated()), id: \.element.id) { idx, item in
                                    if idx > 0 { HairlineView() }
                                    LeftoverHomeRow(
                                        item: item,
                                        isExpiring: expiringLeftoverIds.contains(item.id)
                                    ) {
                                        showLeftovers = true
                                    }
                                }
                            }
                        }

                        Spacer().frame(height: 40)
                    }
                }
            }
            .background(Color.bg)
            .task { await loadData() }
            .onAppear {
                isShowingOnboardingWelcome = isShowingOnboardingWelcome || showOnboardingWelcome
                if showOnboardingWelcome {
                    onOnboardingWelcomeShown()
                }
            }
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
            .navigationDestination(isPresented: $showShoppingList) {
                ShoppingListView(
                    repository: shoppingRepo,
                    initialItems: shoppingItems
                ) {
                    await loadData()
                }
            }
            .navigationDestination(isPresented: $showLeftovers) {
                LeftoverStockView()
            }
            .onChange(of: popToRootID) { _, _ in
                navigationPath = NavigationPath()
                isAddingRecipe = false
                showCalendar = false
                showShoppingList = false
                showLeftovers = false
            }
            .alert("献立から削除", isPresented: Binding(
                get: { recipeToDelete != nil },
                set: { if !$0 { recipeToDelete = nil } }
            )) {
                Button("削除", role: .destructive) {
                    if let recipe = recipeToDelete {
                        removeRecipe(recipe: recipe)
                        recipeToDelete = nil
                    }
                }
                Button("キャンセル", role: .cancel) { recipeToDelete = nil }
            } message: {
                Text("「\(recipeToDelete?.recipe_name ?? "")」を献立から削除しますか？")
            }
        }
    }

    // MARK: - Image helpers

    @ViewBuilder
    private func recipeImage(_ recipe: DBRecipeSummaryRow, height: CGFloat) -> some View {
        if let urlString = recipe.photo_url, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().aspectRatio(contentMode: .fill)
                default:
                    recipePlaceholder
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
            .padding(.horizontal, 22)
        } else {
            recipePlaceholder
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                .padding(.horizontal, 22)
        }
    }

    @ViewBuilder
    private func recipeThumb(_ recipe: DBRecipeSummaryRow, size: CGFloat = 60) -> some View {
        if let urlString = recipe.thumb_url ?? recipe.photo_url, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().aspectRatio(contentMode: .fill)
                default:
                    recipePlaceholder
                }
            }
            .frame(width: size, height: size)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
        } else {
            recipePlaceholder
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
        }
    }

    private var recipePlaceholder: some View {
        Color.surfaceSunken
            .overlay(
                Image(systemName: "fork.knife")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.muted)
            )
    }

    // MARK: - Data logic (unchanged)

    @MainActor
    private func loadData() async {
        isLoading = true
        errorMessage = nil
        do {
            async let dinnerRecipes = dataProvider.fetchTodayDinnerRecipes()
            async let allRecipesTask = dataProvider.fetchRecipeSummary()
            async let allInventory = dataProvider.fetchAggregatedInventory()

            plannedRecipes = try await dinnerRecipes
            print("🍽️ [HomeView] Loaded \(plannedRecipes.count) dinner recipes")

            let allRecipes = try await allRecipesTask
            let inventory = try await allInventory

            // 作れるレシピ全体から、期限の近い食材をよく使うものを優先する。
            // 同点なら足りない調味料が少ないもの、それも同じならRPCの並び順
            var urgency: [UUID: Int] = [:]
            for item in inventory {
                switch item.freshnessLevel {
                case .check:        urgency[item.id] = 3
                case .today:        urgency[item.id] = 2
                case .soon:         urgency[item.id] = 1
                case .ok, .unknown: break
                }
            }
            let usage = (try? await dataProvider.fetchIngredientUsage(ingredientIds: Array(urgency.keys))) ?? [:]
            let ranked = allRecipes.filter { $0.can_cook }.enumerated().map { offset, recipe in
                let score = (usage[recipe.recipe_id] ?? []).reduce(0) { $0 + (urgency[$1] ?? 0) }
                return (recipe: recipe, score: score, offset: offset)
            }
            suggestions = ranked.sorted { lhs, rhs in
                if lhs.score != rhs.score { return lhs.score > rhs.score }
                let lhsMissing = lhs.recipe.missing_seasonings.count
                let rhsMissing = rhs.recipe.missing_seasonings.count
                if lhsMissing != rhsMissing { return lhsMissing < rhsMissing }
                return lhs.offset < rhs.offset
            }.prefix(4).map { $0.recipe }

            oneMoreSuggestions = try await buildOneMoreSuggestions(from: allRecipes, inventory: inventory)
            if let shoppingRepo {
                shoppingItems = try await shoppingRepo.fetchActiveItems()
            } else {
                shoppingItems = try await buildShoppingItems(from: plannedRecipes, inventory: inventory)
            }
            // 期限アラートは在庫行単位。追加で買った新しい行は対象にならない
            expiringItems = inventory
                .flatMap(\.alertRecords)
                .sorted { lhs, rhs in
                    if lhs.freshnessLevel.severityRank != rhs.freshnessLevel.severityRank {
                        return lhs.freshnessLevel.severityRank < rhs.freshnessLevel.severityRank
                    }
                    return (lhs.useByDate ?? .distantFuture) < (rhs.useByDate ?? .distantFuture)
                }

            if let leftoverRepo {
                leftoverItems = try await leftoverRepo.fetchActiveItems()
                    .sorted { lhs, rhs in
                        (lhs.bestBefore ?? "9999-12-31") < (rhs.bestBefore ?? "9999-12-31")
                    }
            } else {
                leftoverItems = []
            }

            let expiringLeftovers = leftoverItems.filter { item in
                guard let bestBefore = item.bestBefore else { return false }
                return ExpiryDateFormatter.isExpiringSoon(bestBefore)
            }
            expiringLeftoverIds = Set(expiringLeftovers.map(\.id))
            await notificationScheduler.scheduleIfAuthorized(
                expiringInventory: expiringItems,
                expiringLeftovers: expiringLeftovers,
                notificationsEnabled: notificationEnabled,
                expiryEnabled: expiryNotificationEnabled,
                expiryHour: expiryNotificationHour,
                leftoverEnabled: leftoverReminderEnabled,
                mealReminderEnabled: mealReminderEnabled,
                mealReminderHour: mealReminderHour
            )
            print("⚠️ [HomeView] Expiring items: \(expiringItems.count)")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ [HomeView] Error loading data: \(error)")
        }
        isLoading = false
    }

    private func buildShoppingItems(from recipes: [DBRecipeSummaryRow], inventory: [AggregatedInventoryItem]) async throws -> [ShoppingListItem] {
        var grouped: [String: ShoppingListItem] = [:]

        for recipe in recipes {
            let requirements = try await dataProvider.fetchRecipeRequirements(recipeId: recipe.recipe_id)
            for requirement in requirements {
                // 調味料は存在判定: 在庫にあれば不足にしない、無ければ不足として買う
                if isSeasoning(requirement, inventory: inventory) {
                    guard !existsInStock(requirement, inventory: inventory) else { continue }
                } else {
                    guard (requirement.shortageAmount ?? 0) > 0 else { continue }
                }

                let key = "\(requirement.ingredientName)|\(requirement.requiredUnit)"
                let amount = requirement.shortageAmount ?? requirement.requiredAmount ?? 1
                if var existing = grouped[key] {
                    existing.amount += amount
                    grouped[key] = existing
                } else {
                    grouped[key] = ShoppingListItem(
                        id: UUID(),
                        ingredientId: requirement.ingredientId,
                        name: requirement.ingredientName,
                        amount: amount,
                        unit: requirement.requiredUnit,
                        source: "recipe_shortage",
                        sourceRecipeId: recipe.recipe_id,
                        checkedAt: nil,
                        addedToInventoryAt: nil,
                        createdAt: nil
                    )
                }
            }
        }

        return grouped.values.sorted { lhs, rhs in
            lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }

    private func buildOneMoreSuggestions(from recipes: [DBRecipeSummaryRow], inventory: [AggregatedInventoryItem]) async throws -> [OneMoreRecipeSuggestion] {
        var result: [OneMoreRecipeSuggestion] = []
        let candidates = recipes.filter { !$0.can_cook && $0.shortage_items_count == 1 }

        for recipe in candidates.prefix(12) {
            let requirements = try await dataProvider.fetchRecipeRequirements(recipeId: recipe.recipe_id)
            // 不足が1つだけのレシピを、調味料の存在判定込みで数え直す
            let missingItems = requirements.filter { isMissing($0, inventory: inventory) && $0.ingredientId != nil }
            guard missingItems.count == 1, let missing = missingItems.first else { continue }
            result.append(OneMoreRecipeSuggestion(recipe: recipe, missing: missing))
            if result.count >= 3 { break }
        }

        return result
    }

    /// 調味料かどうか（カテゴリ優先、無ければ在庫のカテゴリ、それも無ければ名前推定）
    private func isSeasoning(_ requirement: DBRecipeRequirementRow, inventory: [AggregatedInventoryItem]) -> Bool {
        let stockCategory = inventory.first {
            ($0.id == requirement.ingredientId)
                || $0.name.ingredientMatchKey() == requirement.ingredientName.ingredientMatchKey()
        }?.category
        return SeasoningPolicy.isSeasoning(
            category: requirement.ingredientCategory ?? stockCategory,
            name: requirement.ingredientName
        )
    }

    private func existsInStock(_ requirement: DBRecipeRequirementRow, inventory: [AggregatedInventoryItem]) -> Bool {
        inventory.contains {
            ($0.id == requirement.ingredientId)
                || $0.name.ingredientMatchKey() == requirement.ingredientName.ingredientMatchKey()
        }
    }

    /// 「作れない」理由になる不足か。調味料は味の決め手だけを存在判定で見る。それ以外は量比較
    private func isMissing(_ requirement: DBRecipeRequirementRow, inventory: [AggregatedInventoryItem]) -> Bool {
        if isSeasoning(requirement, inventory: inventory) {
            return requirement.isKeySeasoning && !existsInStock(requirement, inventory: inventory)
        }
        return (requirement.shortageAmount ?? 0) > 0
    }

    private func expiryDaysLabel(for item: InventoryItem) -> String {
        guard let useBy = item.useByDate else { return "Alert" }
        let label = ExpiryDateFormatter.formatExpiry(DateFormatterUtil.toString(useBy))
        switch label {
        case "期限切れ": return "Expired"
        case "今日":    return "Today"
        case "明日":    return "1 day left"
        default:        return "\(label) left"
        }
    }

    private func expiryAlertMessage(for item: InventoryItem) -> String {
        // どの行か分かるよう量・購入日を添える
        var subject = "\(item.name)（\(item.quantityLabel)"
        if let purchased = DateFormatterUtil.purchasedLabel(item.purchasedAt) {
            subject += "・\(purchased)"
        }
        subject += "）"
        switch item.freshnessLevel {
        case .check: return "\(subject)は期限の目安を過ぎています。要確認です"
        case .today: return "\(subject)は今日が期限の目安です"
        default:     return "\(subject)はそろそろ期限です"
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

    private func addMissingIngredientToShoppingList(_ suggestion: OneMoreRecipeSuggestion) {
        Task {
            guard let shoppingRepo, let ingredientId = suggestion.missing.ingredientId else {
                await MainActor.run { errorMessage = "買い物リスト機能が利用できません" }
                return
            }

            do {
                try await shoppingRepo.addRecipeShortage(
                    RecipeShortageRequest(
                        ingredientId: ingredientId,
                        name: suggestion.missing.ingredientName,
                        shortage: suggestion.missing.shortageAmount,
                        unit: suggestion.missing.requiredUnit,
                        source: "one_more_item",
                        sourceRecipeId: suggestion.recipe.recipe_id
                    )
                )
                await loadData()
            } catch {
                await MainActor.run {
                    errorMessage = "買い物リストへの追加に失敗しました。\n\(error.localizedDescription)"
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

}

private struct OneMoreRecipeSuggestion: Hashable {
    let recipe: DBRecipeSummaryRow
    let missing: DBRecipeRequirementRow
}

private struct OnboardingWelcomeBanner: View {
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 16, weight: .light))
                .foregroundStyle(Color.sage)
                .frame(width: 22, height: 22)

            VStack(alignment: .leading, spacing: 4) {
                EyebrowText(text: "Ready to cook", color: Color.sage)
                Text("早速作ってみよう。今ある食材で作れそうな料理を出してみました。")
                    .font(Typography.small)
                    .foregroundStyle(Color.ink)
                    .lineSpacing(2)
            }

            Spacer(minLength: 8)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.muted)
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
        )
    }
}

private struct OneMoreRecipeRow: View {
    let suggestion: OneMoreRecipeSuggestion
    let onOpen: () -> Void
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onOpen) {
                HStack(spacing: 14) {
                    recipeThumb
                    VStack(alignment: .leading, spacing: 4) {
                        Text(suggestion.recipe.recipe_name)
                            .font(Typography.bodySerif)
                            .foregroundStyle(Color.ink)
                        Text("あと\(suggestion.missing.ingredientName)があれば作れます")
                            .font(Typography.caption)
                            .foregroundStyle(Color.ochre)
                    }

                    Spacer()
                }
            }
            .buttonStyle(.plain)

            Button(action: onAdd) {
                Image(systemName: "cart.badge.plus")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.ink)
                    .frame(width: 34, height: 34)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 14)
    }

    private var recipeThumb: some View {
        Group {
            if let urlString = suggestion.recipe.thumb_url ?? suggestion.recipe.photo_url,
               let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().aspectRatio(contentMode: .fill)
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: 60, height: 60)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
    }

    private var placeholder: some View {
        Color.surfaceSunken
            .overlay(
                Image(systemName: "fork.knife")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.muted)
            )
    }
}

private struct LeftoverHomeRow: View {
    let item: LeftoverStockItem
    let isExpiring: Bool
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(isExpiring ? Color.ochre : Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: isExpiring ? "clock.badge.exclamationmark" : "takeoutbag.and.cup.and.straw")
                            .font(.system(size: 18, weight: .light))
                            .foregroundStyle(isExpiring ? Color.ochre : Color.ink)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.ink)
                    HStack(spacing: 8) {
                        Text(item.quantityText)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.sub)
                        if let bestBefore = item.bestBefore {
                            Text("· \(ExpiryDateFormatter.formatExpiry(bestBefore))")
                                .font(.system(size: 11, weight: isExpiring ? .semibold : .regular))
                                .foregroundStyle(isExpiring ? Color.ochre : Color.sub)
                        }
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .light))
                    .foregroundStyle(isExpiring ? Color.ochre : Color.muted)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Shopping List

private struct ShoppingListView: View {
    let repository: ShoppingListRepository?
    let initialItems: [ShoppingListItem]
    let onChanged: () async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var items: [ShoppingListItem]
    @State private var ingredientName = ""
    @State private var quantity = "1"
    @State private var unit = ""
    @State private var suggestions: [IngredientSuggestion] = []
    @State private var selectedIngredient: IngredientSuggestion?
    /// 候補を選んだ時に自動で入れた単位。品名を変えたら戻すために覚えておく
    @State private var autoFilledUnit: String?
    @State private var isLoading = false
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @State private var searchTask: Task<Void, Never>?
    @State private var editingItem: ShoppingListItem?
    @State private var undoState: ShoppingUndoState?
    @State private var undoDismissTask: Task<Void, Never>?
    /// 追加フォームの食品／非食品区分（デフォルトは食品）
    @State private var isFoodInput = true
    /// ユーザーが区分トグルを手動で切り替えたか（辞書による自動反映で上書きしないため）
    @State private var hasManuallySelectedFoodKind = false
    /// ユーザー辞書のキャッシュ（正規化名 → 食品かどうか）。トグル初期値の自動反映に使う
    @State private var dictionaryIsFoodByKey: [String: Bool] = [:]
    @State private var finishClassifications: [ShoppingFinishClassification] = []
    @State private var showFinishSheet = false
    @State private var isPreparingFinish = false
    /// チェックが無いままゴミ箱を押した時の案内
    @State private var showsTrashHint = false
    @State private var trashHintTask: Task<Void, Never>?

    private let inventoryRepository = SupabaseInventoryRepository()

    init(
        repository: ShoppingListRepository?,
        initialItems: [ShoppingListItem],
        onChanged: @escaping () async -> Void
    ) {
        self.repository = repository
        self.initialItems = initialItems
        self.onChanged = onChanged
        _items = State(initialValue: initialItems)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                shoppingHeader
                HairlineView()
                titleSection
                manualAddSection

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .padding(.horizontal, 22)
                        .padding(.bottom, 12)
                }

                if items.isEmpty {
                    VStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                            .frame(width: 52, height: 52)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 20, weight: .light))
                                    .foregroundStyle(Color.sage)
                            )
                        Text("買い足すものはありません")
                            .font(.custom("HiraMinProN-W3", size: 15))
                            .foregroundStyle(Color.sub)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 44)
                    .padding(.horizontal, 22)
                } else {
                    // チェックしても移動しないよう、セクション分けせず1つのリストで表示する
                    shoppingItemsSection(title: "リスト", items: orderedItems)
                }
            }
            .padding(.top, Spacing.xl)
            .padding(.bottom, 150)
        }
        .background(Color.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task { await reload() }
        .sheet(item: $editingItem) { item in
            ShoppingListEditSheet(
                item: item,
                onSave: { name, amount, unit, ingredientId in
                    await updateItem(item, name: name, amount: amount, unit: unit, ingredientId: ingredientId)
                },
                onDelete: {
                    await deleteItem(item)
                }
            )
        }
        .sheet(isPresented: $showFinishSheet) {
            ShoppingFinishSheet(
                classifications: $finishClassifications,
                isSubmitting: isLoading,
                onCancel: { showFinishSheet = false },
                onConfirm: {
                    showFinishSheet = false
                    Task { await finishShopping(classifications: finishClassifications) }
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .overlay(alignment: .bottomLeading) {
            VStack(alignment: .leading, spacing: 12) {
                if let undoState {
                    undoBanner(undoState)
                } else if showsTrashHint {
                    Text("買ったものにチェックを付けてから押してください")
                        .font(Typography.caption)
                        .foregroundStyle(Color.bg)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.ink)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                }
                trashButton
            }
            .padding(.horizontal, 22)
            // 下のタブバー（高さ50）に隠れない位置に置く
            .padding(.bottom, 66)
        }
    }

    /// 左下に常に置くゴミ箱。チェック済みの項目を仕分け確認に回し、リストから消して食品は在庫に入れる
    private var trashButton: some View {
        let isActive = !checkedItems.isEmpty
        return Button {
            if isActive {
                Task { await prepareFinishShopping() }
            } else {
                showTrashHint()
            }
        } label: {
            Image(systemName: isPreparingFinish ? "hourglass" : "trash")
                .font(.system(size: 19, weight: .light))
                .foregroundStyle(isActive ? Color.bg : Color.muted)
                .frame(width: 52, height: 52)
                .background(isActive ? Color.ink : Color.bg)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                        .stroke(isActive ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
        .disabled(isPreparingFinish || isLoading)
        .accessibilityLabel("チェックした項目を削除して在庫に追加")
    }

    private func undoBanner(_ state: ShoppingUndoState) -> some View {
        HStack(spacing: 14) {
            Text("\(state.entries.count)件を在庫に追加しました")
                .font(Typography.caption)
                .foregroundStyle(Color.bg)
                .lineLimit(1)
            Spacer()
            Button("取り消す") {
                Task { await undoFinishShopping() }
            }
            .font(Typography.captionSemibold)
            .foregroundStyle(Color.bg)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.ink)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
    }

    private func showTrashHint() {
        showsTrashHint = true
        trashHintTask?.cancel()
        trashHintTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            showsTrashHint = false
        }
    }

    private var orderedItems: [ShoppingListItem] {
        items.sorted { lhs, rhs in
            if lhs.sortOrder == rhs.sortOrder {
                return (lhs.createdAt ?? "") < (rhs.createdAt ?? "")
            }
            return lhs.sortOrder < rhs.sortOrder
        }
    }

    private var checkedItems: [ShoppingListItem] {
        orderedItems.filter(\.isChecked)
    }

    private func shoppingItemsSection(title: String, items sectionItems: [ShoppingListItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                EyebrowText(text: title)
                Spacer()
                Text("\(sectionItems.count)")
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 8)

            VStack(spacing: 0) {
                ForEach(Array(sectionItems.enumerated()), id: \.element.id) { index, item in
                    if index > 0 { HairlineView() }
                    ShoppingListRow(
                        item: item,
                        onToggle: { toggleChecked(item) },
                        onEdit: { editingItem = item },
                        onDelete: { Task { await deleteItem(item) } },
                        onMoveUp: { Task { await moveItem(item, direction: .up, within: sectionItems) } },
                        onMoveDown: { Task { await moveItem(item, direction: .down, within: sectionItems) } },
                        canMoveUp: index > 0,
                        canMoveDown: index < sectionItems.count - 1
                    )
                }
            }
            .padding(.horizontal, 22)
        }
    }

    private var shoppingHeader: some View {
        HStack {
            Button { dismiss() } label: {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(Color.ink)
                    )
            }
            .buttonStyle(.plain)

            Spacer()
            EyebrowText(text: "Shopping list")
            Spacer()
            Color.clear.frame(width: 32, height: 32)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 4)
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("買い物リスト")
                .font(.custom("HiraMinProN-W6", size: 26))
                .foregroundStyle(Color.ink)
            if items.isEmpty {
                Text("買い足したい食材を追加できます")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.sub)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 28)
        .padding(.bottom, 18)
    }

    private var manualAddSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            EyebrowText(text: "Add item")
            HStack(alignment: .bottom, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    TextField("品名", text: $ingredientName)
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.ink)
                        .onChange(of: ingredientName) { _, newValue in
                            onIngredientNameChanged(newValue)
                        }
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                        }
                }
                TextField("1", text: $quantity)
                    .keyboardType(.decimalPad)
                    .keyboardDoneButton()
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .frame(width: 48)
                    .padding(.bottom, 8)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                    }
                TextField("個", text: $unit)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .frame(width: 48)
                    .padding(.bottom, 8)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                    }
                Button {
                    Task { await addManualItem() }
                } label: {
                    Image(systemName: isSubmitting ? "hourglass" : "plus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.bg)
                        .frame(width: 34, height: 34)
                        .background(Color.ink)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                }
                .buttonStyle(.plain)
                .disabled(isSubmitting || ingredientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(ingredientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }

            // 食品／非食品の区分。選ばなくても追加でき、デフォルトは食品
            HStack(spacing: 8) {
                foodKindButton(title: "食品", isFood: true)
                foodKindButton(title: "非食品", isFood: false)
                Spacer()
                Text(isFoodInput ? "買い物完了時に在庫へ追加されます" : "在庫には追加されません")
                    .font(Typography.caption)
                    .foregroundStyle(Color.muted)
            }

            if !suggestions.isEmpty {
                VStack(spacing: 0) {
                    ForEach(suggestions.prefix(4)) { suggestion in
                        Button {
                            selectSuggestion(suggestion)
                        } label: {
                            HStack {
                                Text(suggestion.name)
                                    .font(Typography.bodySerifSm)
                                    .foregroundStyle(Color.ink)
                                Spacer()
                                Text(suggestion.units.purchaseUnit)
                                    .font(Typography.caption)
                                    .foregroundStyle(Color.muted)
                            }
                            .padding(.vertical, 10)
                        }
                        .buttonStyle(.plain)
                        HairlineView()
                    }
                }
            }

            if let successMessage {
                Text(successMessage)
                    .font(Typography.caption)
                    .foregroundStyle(Color.sage)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }

    private func foodKindButton(title: String, isFood: Bool) -> some View {
        let isSelected = isFoodInput == isFood
        return Button {
            isFoodInput = isFood
            hasManuallySelectedFoodKind = true
        } label: {
            Text(title)
                .font(Typography.captionSemibold)
                .foregroundStyle(isSelected ? Color.bg : Color.sub)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.ink : Color.clear)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(isSelected ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
    }

    private func reload() async {
        guard let repository else {
            items = initialItems
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            items = try await repository.fetchActiveItems()
            await onChanged()
        } catch {
            errorMessage = error.localizedDescription
        }
        // 辞書が読めなくても買い物リスト自体は使えるようにする
        if let dictionary = try? await repository.fetchUserItemDictionary() {
            var byKey: [String: Bool] = [:]
            for entry in dictionary {
                byKey[entry.normalizedName] = entry.isFood
            }
            dictionaryIsFoodByKey = byKey
        }
    }

    private func toggleChecked(_ item: ShoppingListItem) {
        // チェックは通常の TODO リストとして扱う。その場で付くだけで
        // 並び順・セクションは変わらない。在庫への追加は買い物完了時にまとめて行う
        let nextChecked = !item.isChecked
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].checkedAt = nextChecked ? ISO8601DateFormatter().string(from: Date()) : nil
        }
        Task {
            guard let repository else { return }
            do {
                try await repository.updateChecked(id: item.id, isChecked: nextChecked)
                await onChanged()
            } catch {
                await MainActor.run { errorMessage = error.localizedDescription }
                await reload()
            }
        }
    }

    /// 手入力名が食材マスタと完全一致／正規化一致したらその食材を返す
    private func exactMatchIngredient(name: String) async -> IngredientSuggestion? {
        guard let inventoryRepository else { return nil }
        let keyword = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty else { return nil }
        let results = (try? await inventoryRepository.searchIngredients(keyword: keyword)) ?? []
        let matches = results.filter { $0.matchesExactly(keyword) }
        // 同名が複数ある場合は先頭（検索結果は名前順）を採用する
        return matches.first
    }

    private func showUndo(entries: [ShoppingUndoEntry]) {
        guard !entries.isEmpty else { return }
        undoState = ShoppingUndoState(entries: entries)
        undoDismissTask?.cancel()
        undoDismissTask = Task {
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            await MainActor.run { undoState = nil }
        }
    }

    private func undoFinishShopping() async {
        guard let repository, let undoState else { return }
        undoDismissTask?.cancel()
        self.undoState = nil
        do {
            for entry in undoState.entries {
                try await repository.undoAddItemToInventory(itemId: entry.itemId, inventoryId: entry.inventoryId)
            }
            successMessage = "在庫追加を取り消しました"
            await reload()
            try? await Task.sleep(for: .seconds(2))
            successMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func clearAutoFilledUnit() {
        if let autoFilledUnit, unit == autoFilledUnit { unit = "" }
        autoFilledUnit = nil
    }

    private func onIngredientNameChanged(_ text: String) {
        // 候補を選んで品名が入っただけの時は、選択を消さず再検索もしない
        if let selectedIngredient, selectedIngredient.name == text { return }
        clearAutoFilledUnit()
        selectedIngredient = nil
        successMessage = nil
        // 辞書に覚えている文字列なら、区分トグルの初期値に反映する
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            hasManuallySelectedFoodKind = false
            isFoodInput = true
        } else if !hasManuallySelectedFoodKind,
                  let remembered = dictionaryIsFoodByKey[trimmed.ingredientMatchKey()] {
            isFoodInput = remembered
        }
        guard let inventoryRepository else { return }
        let keyword = text.trimmingCharacters(in: .whitespacesAndNewlines)
        searchTask?.cancel()
        guard !keyword.isEmpty else {
            suggestions = []
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            do {
                let results = try await inventoryRepository.searchIngredients(keyword: keyword)
                await MainActor.run { suggestions = results }
            } catch {
                await MainActor.run { errorMessage = error.localizedDescription }
            }
        }
    }

    private func selectSuggestion(_ suggestion: IngredientSuggestion) {
        searchTask?.cancel()
        selectedIngredient = suggestion
        isFoodInput = true
        hasManuallySelectedFoodKind = true
        ingredientName = suggestion.name
        // 買う時の単位を入れる（卵=パック）。数量は変えない。
        // 先に「300 g」のようにレシピの単位で書いてあれば、それを残す
        if !suggestion.units.purchaseUnit.isEmpty, unit.isEmpty || unit != suggestion.unit {
            unit = suggestion.units.purchaseUnit
            autoFilledUnit = unit
        }
        suggestions = []
    }

    private func addManualItem() async {
        guard let repository else {
            errorMessage = "買い物リスト機能が利用できません"
            return
        }
        let name = ingredientName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            let isFood = isFoodInput
            // 食品のときだけ、候補をタップしていなくても完全一致／正規化一致で自動で紐づける
            let linked: IngredientSuggestion?
            if !isFood {
                linked = nil
            } else if let selectedIngredient {
                linked = selectedIngredient
            } else {
                linked = await exactMatchIngredient(name: name)
            }
            let savedName = linked?.name ?? name
            let amount = Double(quantity) ?? 1
            try await repository.addItem(
                ShoppingListInsertRequest(
                    ingredientId: linked?.id,
                    name: savedName,
                    quantity: amount > 0 ? amount : 1,
                    unit: unit.isEmpty ? (linked?.units.purchaseUnit ?? "") : unit,
                    source: "manual",
                    sourceRecipeId: nil,
                    isFood: isFood
                )
            )
            // 区分の選択はユーザー辞書にも覚え、次回同じ文字列で自動反映する
            let dictionaryKey = savedName.ingredientMatchKey()
            dictionaryIsFoodByKey[dictionaryKey] = isFood
            try? await repository.saveUserItemDictionary([
                UserItemDictionaryUpsert(
                    normalizedName: dictionaryKey,
                    isFood: isFood,
                    ingredientId: linked?.id
                )
            ])
            ingredientName = ""
            quantity = "1"
            unit = ""
            autoFilledUnit = nil
            selectedIngredient = nil
            suggestions = []
            isFoodInput = true
            hasManuallySelectedFoodKind = false
            successMessage = "買い物リストに追加しました"
            await reload()
            try? await Task.sleep(for: .seconds(2))
            successMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateItem(_ item: ShoppingListItem, name: String, amount: Double, unit: String, ingredientId: UUID?) async {
        guard let repository else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            var linkedId = ingredientId
            var linkedName = name
            var linkedUnit = unit
            if linkedId == nil, let match = await exactMatchIngredient(name: name) {
                linkedId = match.id
                linkedName = match.name
                if linkedUnit.isEmpty { linkedUnit = match.units.purchaseUnit }
            }
            try await repository.updateItem(
                id: item.id,
                name: linkedName,
                quantity: amount,
                unit: linkedUnit,
                ingredientId: linkedId,
                clearsNeededAmount: item.neededAmount != nil && item.ingredientId != linkedId
            )
            successMessage = "買い物リストを更新しました"
            await reload()
            try? await Task.sleep(for: .seconds(2))
            successMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func moveItem(_ item: ShoppingListItem, direction: ShoppingListMoveDirection, within sectionItems: [ShoppingListItem]) async {
        guard let repository else { return }
        guard let sectionIndex = sectionItems.firstIndex(where: { $0.id == item.id }) else { return }
        let targetIndex = direction == .up ? sectionIndex - 1 : sectionIndex + 1
        guard sectionItems.indices.contains(targetIndex) else { return }

        let target = sectionItems[targetIndex]
        var nextItems = orderedItems
        guard
            let currentGlobalIndex = nextItems.firstIndex(where: { $0.id == item.id }),
            let targetGlobalIndex = nextItems.firstIndex(where: { $0.id == target.id })
        else { return }

        nextItems.swapAt(currentGlobalIndex, targetGlobalIndex)
        let orderedIds = nextItems.map(\.id)
        items = nextItems.enumerated().map { index, item in
            var next = item
            next.sortOrder = (index + 1) * 1024
            return next
        }

        do {
            try await repository.updateSortOrder(orderedIds: orderedIds)
            await reload()
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }

    /// 削除前の仕分け確認を用意する。
    /// 辞書に覚えているものは辞書を優先し、無ければ食材マスタ一致／紐づけ済みを食品側にする
    private func prepareFinishShopping() async {
        guard let repository else { return }
        let targets = checkedItems
        guard !targets.isEmpty, !isPreparingFinish else { return }
        isPreparingFinish = true
        errorMessage = nil
        defer { isPreparingFinish = false }

        // 辞書テーブル未作成などで読めなくても、辞書なしで仕分けできるようにする
        let dictionary = (try? await repository.fetchUserItemDictionary()) ?? []
        var dictionaryByKey: [String: UserItemDictionaryEntry] = [:]
        for entry in dictionary {
            dictionaryByKey[entry.normalizedName] = entry
        }

        var classifications: [ShoppingFinishClassification] = []
        for item in targets {
            let key = item.name.ingredientMatchKey()
            if let declaredIsFood = item.isFood {
                // 追加時に選んだ区分を最優先する。食品でマスタ未一致でも
                // 仕分けシートでは追加側に入り、ユーザー固有食材として在庫化される
                var ingredientId = item.ingredientId
                var ingredientName: String?
                var ingredientUnit: String?
                if declaredIsFood, ingredientId == nil,
                   let match = await exactMatchIngredient(name: item.name) {
                    ingredientId = match.id
                    ingredientName = match.name
                    ingredientUnit = match.units.purchaseUnit
                }
                classifications.append(
                    ShoppingFinishClassification(
                        item: item,
                        ingredientId: ingredientId,
                        ingredientName: ingredientName,
                        ingredientUnit: ingredientUnit,
                        isFood: declaredIsFood
                    )
                )
            } else if let remembered = dictionaryByKey[key] {
                classifications.append(
                    ShoppingFinishClassification(
                        item: item,
                        ingredientId: remembered.ingredientId ?? item.ingredientId,
                        ingredientName: nil,
                        ingredientUnit: nil,
                        isFood: remembered.isFood
                    )
                )
            } else if let ingredientId = item.ingredientId {
                classifications.append(
                    ShoppingFinishClassification(
                        item: item,
                        ingredientId: ingredientId,
                        ingredientName: nil,
                        ingredientUnit: nil,
                        isFood: true
                    )
                )
            } else if let match = await exactMatchIngredient(name: item.name) {
                classifications.append(
                    ShoppingFinishClassification(
                        item: item,
                        ingredientId: match.id,
                        ingredientName: match.name,
                        ingredientUnit: match.units.purchaseUnit,
                        isFood: true
                    )
                )
            } else {
                classifications.append(
                    ShoppingFinishClassification(
                        item: item,
                        ingredientId: nil,
                        ingredientName: nil,
                        ingredientUnit: nil,
                        isFood: false
                    )
                )
            }
        }
        finishClassifications = classifications
        showFinishSheet = true
    }

    /// 買い物完了: 仕分け確認で食品側になったものは在庫に追加し、
    /// それ以外はリストから削除のみ。仕分け結果はユーザー辞書に覚える
    private func finishShopping(classifications: [ShoppingFinishClassification]) async {
        guard let repository else { return }
        guard !classifications.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        var undoEntries: [ShoppingUndoEntry] = []
        var deletedOtherCount = 0
        var dictionaryEntries: [UserItemDictionaryUpsert] = []
        do {
            for classification in classifications {
                let item = classification.item
                if classification.isFood {
                    var ingredientId = classification.ingredientId
                    var ingredientName = classification.ingredientName
                    var ingredientUnit = classification.ingredientUnit
                    if ingredientId == nil {
                        // マスタに無い食品はユーザー固有食材として作成して在庫に入れる
                        guard let inventoryRepository else {
                            throw ShoppingListInventoryError.notLinkedIngredient
                        }
                        let created = try await inventoryRepository.insertUserIngredient(name: item.name)
                        ingredientId = created.id
                        ingredientName = created.name
                        ingredientUnit = created.units.purchaseUnit
                    }
                    guard let resolvedIngredientId = ingredientId else {
                        throw ShoppingListInventoryError.notLinkedIngredient
                    }
                    let linkedName = ingredientName ?? item.name
                    let linkedUnit = item.unit.isEmpty ? (ingredientUnit ?? "") : item.unit
                    if item.ingredientId != resolvedIngredientId || item.name != linkedName || item.unit != linkedUnit {
                        try await repository.updateItem(
                            id: item.id,
                            name: linkedName,
                            quantity: item.amount,
                            unit: linkedUnit,
                            ingredientId: resolvedIngredientId,
                            clearsNeededAmount: false
                        )
                    }
                    let target = ShoppingListItem(
                        id: item.id,
                        ingredientId: resolvedIngredientId,
                        name: linkedName,
                        amount: item.amount,
                        unit: linkedUnit,
                        source: item.source,
                        sourceRecipeId: item.sourceRecipeId,
                        checkedAt: item.checkedAt,
                        addedToInventoryAt: item.addedToInventoryAt,
                        createdAt: item.createdAt,
                        sortOrder: item.sortOrder
                    )
                    let inventoryId = try await repository.addItemToInventory(target)
                    undoEntries.append(ShoppingUndoEntry(itemId: item.id, inventoryId: inventoryId))
                    dictionaryEntries.append(
                        UserItemDictionaryUpsert(
                            normalizedName: item.name.ingredientMatchKey(),
                            isFood: true,
                            ingredientId: resolvedIngredientId
                        )
                    )
                } else {
                    try await repository.deleteItem(id: item.id)
                    deletedOtherCount += 1
                    dictionaryEntries.append(
                        UserItemDictionaryUpsert(
                            normalizedName: item.name.ingredientMatchKey(),
                            isFood: false,
                            ingredientId: classification.ingredientId
                        )
                    )
                }
            }
            // 辞書保存に失敗しても買い物完了自体は成立させる
            try? await repository.saveUserItemDictionary(dictionaryEntries)
            await reload()
            if undoEntries.isEmpty {
                successMessage = "\(deletedOtherCount)件のチェック済み項目を削除しました"
                try? await Task.sleep(for: .seconds(2))
                successMessage = nil
            } else {
                showUndo(entries: undoEntries)
            }
        } catch {
            // 途中まで進んだ分の仕分けは覚え、追加済み分はUndoできるようにする
            try? await repository.saveUserItemDictionary(dictionaryEntries)
            errorMessage = error.localizedDescription
            await reload()
            showUndo(entries: undoEntries)
        }
    }

    private func deleteItem(_ item: ShoppingListItem) async {
        guard let repository else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await repository.deleteItem(id: item.id)
            successMessage = "買い物リストから削除しました"
            await reload()
            try? await Task.sleep(for: .seconds(2))
            successMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

}

private struct ShoppingUndoState {
    let entries: [ShoppingUndoEntry]
}

private struct ShoppingUndoEntry {
    let itemId: UUID
    let inventoryId: UUID
}

/// 買い物完了時の仕分け1件分
private struct ShoppingFinishClassification: Identifiable {
    let item: ShoppingListItem
    let ingredientId: UUID?
    let ingredientName: String?
    let ingredientUnit: String?
    var isFood: Bool

    var id: UUID { item.id }
}

/// 削除前に食品／非食品を仕分ける確認シート。行タップで反転できる
private struct ShoppingFinishSheet: View {
    @Binding var classifications: [ShoppingFinishClassification]
    let isSubmitting: Bool
    let onCancel: () -> Void
    let onConfirm: () -> Void

    private var foodClassifications: [ShoppingFinishClassification] {
        classifications.filter(\.isFood)
    }

    private var otherClassifications: [ShoppingFinishClassification] {
        classifications.filter { !$0.isFood }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                EyebrowText(text: "Finish shopping")
                Text("買い物を完了しますか？")
                    .font(.custom("HiraMinProN-W6", size: 24))
                    .foregroundStyle(Color.ink)
                    .padding(.top, 8)
                Text("行をタップすると、在庫に追加するかどうかを切り替えられます。仕分けは覚えて、次回から自動で振り分けます。")
                    .font(Typography.small)
                    .foregroundStyle(Color.sub)
                    .padding(.top, 8)
                    .padding(.bottom, 22)

                classificationSection(
                    title: "在庫に追加するもの",
                    entries: foodClassifications,
                    emptyText: "在庫に追加するものはありません"
                )
                classificationSection(
                    title: "追加しないもの",
                    entries: otherClassifications,
                    emptyText: "追加しないものはありません"
                )
                .padding(.top, 22)

                HStack(spacing: 10) {
                    Button("キャンセル", action: onCancel)
                        .buttonStyle(ShoppingListCompactButtonStyle())
                    Button(role: .destructive, action: onConfirm) {
                        Label("削除して在庫に追加", systemImage: "trash")
                    }
                    .buttonStyle(ShoppingListCompactButtonStyle(color: .clay))
                    .disabled(isSubmitting || classifications.isEmpty)
                }
                .padding(.top, 28)
            }
            .padding(.horizontal, 22)
            .padding(.top, 26)
            .padding(.bottom, 32)
        }
        .background(Color.bg)
    }

    private func classificationSection(
        title: String,
        entries: [ShoppingFinishClassification],
        emptyText: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                EyebrowText(text: title)
                Spacer()
                Text("\(entries.count)")
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
            }
            .padding(.bottom, 8)

            if entries.isEmpty {
                Text(emptyText)
                    .font(Typography.small)
                    .foregroundStyle(Color.muted)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        if index > 0 { HairlineView() }
                        Button {
                            toggle(entry)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: entry.isFood ? "refrigerator" : "bag")
                                    .font(.system(size: 15, weight: .light))
                                    .foregroundStyle(entry.isFood ? Color.sage : Color.muted)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(entry.item.name)
                                        .font(.custom("HiraMinProN-W3", size: 16))
                                        .foregroundStyle(Color.ink)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    Text(entry.isFood ? "食品として在庫に追加" : "在庫に追加せず削除")
                                        .font(.system(size: 11))
                                        .foregroundStyle(Color.sub)
                                }
                                Text("\(entry.item.amountText)\(entry.item.unit)")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Color.ink)
                                Image(systemName: "arrow.up.arrow.down")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(Color.muted)
                            }
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func toggle(_ entry: ShoppingFinishClassification) {
        guard let index = classifications.firstIndex(where: { $0.id == entry.id }) else { return }
        classifications[index].isFood.toggle()
    }
}

private struct ShoppingListRow: View {
    let item: ShoppingListItem

    private var rowSubtitle: String {
        if item.isFood == false {
            return "非食品 · 在庫には追加されません"
        }
        if item.ingredientId == nil {
            return item.isFood == true
                ? "食品 · 買い物完了時に在庫へ追加されます"
                : "その他 · 編集から食材に紐づけできます"
        }
        return [item.recipeText, item.neededText].compactMap { $0 }.joined(separator: " · ")
    }
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let canMoveUp: Bool
    let canMoveDown: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Button(action: onToggle) {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .fill(item.isChecked ? Color.ink : Color.clear)
                    .frame(width: 26, height: 26)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(item.isChecked ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
                    )
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .light))
                            .foregroundStyle(Color.bg)
                            .opacity(item.isChecked ? 1 : 0)
                    )
            }
            .buttonStyle(.plain)

            Button(action: onToggle) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(item.name)
                        .font(.custom("HiraMinProN-W3", size: 16))
                        .foregroundStyle(item.isChecked ? Color.muted : Color.ink)
                        .strikethrough(item.isChecked, color: Color.muted)
                    Text(rowSubtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sub)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Text("\(item.amountText)\(item.unit)")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(item.isChecked ? Color.muted : Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Menu {
                Button("編集", action: onEdit)
                Button("上へ移動", action: onMoveUp)
                    .disabled(!canMoveUp)
                Button("下へ移動", action: onMoveDown)
                    .disabled(!canMoveDown)
                Button("削除", role: .destructive, action: onDelete)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.muted)
                    .frame(width: 28, height: 28)
            }
        }
        .padding(.vertical, 16)
    }
}

private enum ShoppingListMoveDirection {
    case up
    case down
}

private struct ShoppingListCompactButtonStyle: ButtonStyle {
    var color: Color = .ink

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.captionSemibold)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(color.opacity(0.65), lineWidth: 0.5)
            )
            .opacity(configuration.isPressed ? 0.65 : 1)
    }
}

private struct ShoppingListEditSheet: View {
    let item: ShoppingListItem
    let onSave: (String, Double, String, UUID?) async -> Void
    let onDelete: () async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var quantity: String
    @State private var unit: String
    @State private var linkedIngredientId: UUID?
    @State private var suggestions: [IngredientSuggestion] = []
    @State private var searchTask: Task<Void, Never>?
    @State private var suppressNameSearch = false
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    private let inventoryRepository = SupabaseInventoryRepository()

    init(
        item: ShoppingListItem,
        onSave: @escaping (String, Double, String, UUID?) async -> Void,
        onDelete: @escaping () async -> Void
    ) {
        self.item = item
        self.onSave = onSave
        self.onDelete = onDelete
        _name = State(initialValue: item.name)
        _quantity = State(initialValue: item.amountText)
        _unit = State(initialValue: item.unit)
        _linkedIngredientId = State(initialValue: item.ingredientId)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                EyebrowText(text: linkedIngredientId == nil ? "Other item" : "Food item")
                TextField("名前", text: $name)
                    .font(Typography.bodySerif)
                    .textFieldStyle(.plain)
                    .onChange(of: name) { _, newValue in
                        onNameChanged(newValue)
                    }
                    .padding(.bottom, 8)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                    }

                HStack(spacing: 18) {
                    TextField("1", text: $quantity)
                        .keyboardType(.decimalPad)
                        .keyboardDoneButton()
                        .font(Typography.bodySerif)
                        .frame(width: 90)
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                        }
                    TextField("単位", text: $unit)
                        .font(Typography.bodySerif)
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                        }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 14) {
                        Image(systemName: linkedIngredientId == nil ? "text.cursor" : "carrot")
                            .font(.system(size: 18, weight: .light))
                            .foregroundStyle(Color.ink)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(linkedIngredientId == nil ? "その他として保存" : "食材として保存")
                                .font(.custom("HiraMinProN-W3", size: 15))
                                .foregroundStyle(Color.ink)
                            EyebrowText(text: linkedIngredientId == nil ? "チェックしても在庫には入りません" : "チェックすると在庫へ追加されます")
                        }
                    }

                    if linkedIngredientId != nil {
                        Button("その他に戻す") {
                            linkedIngredientId = nil
                            suggestions = []
                        }
                        .buttonStyle(LinkButtonStyle())
                    } else {
                        Button {
                            Task { await createAndLinkIngredient() }
                        } label: {
                            Label("食材として登録して紐づけ", systemImage: "plus.circle")
                        }
                        .buttonStyle(LinkButtonStyle())
                        .disabled(isSubmitting || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .padding(.vertical, 12)
                .overlay(alignment: .top) { HairlineView() }
                .overlay(alignment: .bottom) { HairlineView() }

                if !suggestions.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(suggestions.prefix(4)) { suggestion in
                            Button {
                                selectSuggestion(suggestion)
                            } label: {
                                HStack {
                                    Text(suggestion.name)
                                        .font(Typography.bodySerifSm)
                                        .foregroundStyle(Color.ink)
                                    Spacer()
                                    Text(suggestion.units.purchaseUnit)
                                        .font(Typography.caption)
                                        .foregroundStyle(Color.muted)
                                }
                                .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)
                            HairlineView()
                        }
                    }
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                }

                Button(role: .destructive) {
                    Task {
                        isSubmitting = true
                        await onDelete()
                        isSubmitting = false
                        dismiss()
                    }
                } label: {
                    Text("削除")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(GhostButtonStyle())
                .disabled(isSubmitting)

                Spacer()
            }
            .padding(22)
            .background(Color.bg)
            .navigationTitle("買い物リストを編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        Task {
                            isSubmitting = true
                            let amount = Double(quantity) ?? item.amount
                            await onSave(
                                name.trimmingCharacters(in: .whitespacesAndNewlines),
                                max(amount, 0.01),
                                unit.trimmingCharacters(in: .whitespacesAndNewlines),
                                linkedIngredientId
                            )
                            isSubmitting = false
                            dismiss()
                        }
                    }
                    .disabled(isSubmitting || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func onNameChanged(_ text: String) {
        if suppressNameSearch {
            suppressNameSearch = false
            return
        }
        linkedIngredientId = nil
        errorMessage = nil
        guard let inventoryRepository else { return }
        let keyword = text.trimmingCharacters(in: .whitespacesAndNewlines)
        searchTask?.cancel()
        guard !keyword.isEmpty else {
            suggestions = []
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            do {
                let results = try await inventoryRepository.searchIngredients(keyword: keyword)
                await MainActor.run { suggestions = results }
            } catch {
                await MainActor.run { errorMessage = error.localizedDescription }
            }
        }
    }

    private func selectSuggestion(_ suggestion: IngredientSuggestion) {
        searchTask?.cancel()
        suppressNameSearch = true
        name = suggestion.name
        if !suggestion.units.purchaseUnit.isEmpty, unit.isEmpty || unit != suggestion.unit {
            unit = suggestion.units.purchaseUnit
        }
        linkedIngredientId = suggestion.id
        suggestions = []
    }

    private func createAndLinkIngredient() async {
        guard let inventoryRepository else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            let suggestion = try await inventoryRepository.insertUserIngredient(name: trimmed)
            suppressNameSearch = true
            name = suggestion.name
            unit = suggestion.unit ?? unit
            linkedIngredientId = suggestion.id
            suggestions = []
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Other Tab Views

private struct CaptureView: View {
    let popToRootID: Int

    var body: some View {
        NavigationStack {
            RecordInputView(popToRootID: popToRootID)
        }
    }
}

private struct RecipeRootView: View {
    let dataProvider: any DataProvider
    let popToRootID: Int

    var body: some View {
        TodayMenuView(dataProvider: dataProvider, popToRootID: popToRootID)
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
            VStack(alignment: .leading, spacing: 0) {
                // Search bar — underline style (matches TodayMenuView)
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .light))
                        .foregroundStyle(Color.muted)
                    TextField("レシピを検索...", text: $searchText)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.ink)
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .light))
                                .foregroundStyle(Color.muted)
                        }
                    }
                }
                .padding(.vertical, 10)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)

                // Category tabs — underline style (matches TodayMenuView)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        ForEach(categories, id: \.self) { cat in
                            let isActive = selectedCuisine == cat
                            Button { selectedCuisine = cat } label: {
                                Text(cat)
                                    .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                                    .foregroundStyle(isActive ? Color.ink : Color.muted)
                                    .padding(.vertical, 14)
                                    .overlay(alignment: .bottom) {
                                        Rectangle()
                                            .fill(isActive ? Color.ink : Color.clear)
                                            .frame(height: 1.5)
                                    }
                                    .padding(.trailing, 24)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.leading, 22)
                }
                .padding(.top, 16)
                .overlay(alignment: .bottom) { HairlineView() }

                // Filter bar
                HStack {
                    EyebrowText(text: "\(filteredRecipes.count) recipes")
                    Spacer()
                    HStack(spacing: 8) {
                        Text("作れるものだけ")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.sub)
                        Toggle("", isOn: $showCanMakeOnly)
                            .labelsHidden()
                            .scaleEffect(0.75)
                            .tint(Color.ink)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)

                // Content
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 60)
                } else if let message = errorMessage {
                    Text(message)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 22)
                        .padding(.top, 60)
                } else if filteredRecipes.isEmpty {
                    Text("該当するレシピがありません")
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.muted)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 60)
                } else {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 14),
                            GridItem(.flexible(), spacing: 14)
                        ],
                        spacing: 24
                    ) {
                        ForEach(filteredRecipes) { recipe in
                            RecipeCard(recipe: recipe) {
                                onSelect(recipe)
                            }
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 32)
                }
            }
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
            let queryKeys = recipeSearchKeys(trimmed)
            searchFiltered = recipes.filter { recipe in
                recipeSearchKeys(recipe.recipe_name).contains { candidate in
                    queryKeys.contains { query in
                        candidate.contains(query)
                    }
                } || recipeSearchKeys(recipe.name_kana ?? "").contains { candidate in
                    queryKeys.contains { query in
                        candidate.contains(query)
                    }
                }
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

    private func recipeSearchKeys(_ text: String) -> [String] {
        let alias = text
            .replacingOccurrences(of: "鮭", with: "さけ")
            .replacingOccurrences(of: "塩", with: "しお")
            .replacingOccurrences(of: "焼き", with: "やき")
            .replacingOccurrences(of: "焼", with: "やき")
        let normalized = alias.searchNormalized()
        let hiragana = normalized.toHiragana().searchNormalized()
        let katakana = normalized.toKatakana().searchNormalized()
        return Array(Set([
            normalized,
            hiragana,
            katakana,
            normalized.removingLongVowels(),
            hiragana.removingLongVowels(),
            katakana.removingLongVowels()
        ].filter { !$0.isEmpty }))
    }
}

// MARK: - Swipe To Delete Card

private struct SwipeToDeleteCard<Content: View>: View {
    let onTap: () -> Void
    let onDelete: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var offset: CGFloat = 0
    @State private var dragStartOffset: CGFloat = 0
    @State private var suppressTap = false

    private let revealWidth: CGFloat = 88
    private var isOpen: Bool { offset < -10 }

    var body: some View {
        ZStack(alignment: .trailing) {
            Button {
                close()
                onDelete()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .regular))
                    Text("削除")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(1)
                        .textCase(.uppercase)
                }
                .foregroundStyle(Color.bg)
                .frame(width: revealWidth)
                .frame(maxHeight: .infinity)
                .background(Color.clay)
            }
            .buttonStyle(.plain)
            .disabled(!isOpen)
            .opacity(isOpen ? 1 : 0)
            .zIndex(3)

            content()
                .contentShape(Rectangle())
                .offset(x: offset)
                .zIndex(1)
                // タップも含め UIKit 側で一元管理。SwiftUI .onTapGesture は削除。
                .overlay(
                    HorizontalSwipeDetector(
                        isOpen: isOpen,
                        onTap: {
                            guard !suppressTap else { return }
                            if isOpen { close() } else { onTap() }
                        },
                        onBegan: { dragStartOffset = offset },
                        onChanged: { t in
                            offset = min(0, max(-revealWidth, dragStartOffset + t))
                        },
                        onEnded: { t, vx in
                            suppressTap = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { suppressTap = false }
                            let predicted = dragStartOffset + t + vx * 0.12
                            let shouldOpen = offset < -revealWidth * 0.45 || predicted < -revealWidth * 0.65
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                offset = shouldOpen ? -revealWidth : 0
                            }
                        },
                        onCancelled: {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) { offset = 0 }
                        }
                    )
                )
                .allowsHitTesting(!isOpen)

            if isOpen {
                HStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            close()
                        }

                    Color.clear
                        .frame(width: revealWidth)
                        .allowsHitTesting(false)
                }
                .zIndex(2)
            }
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

// MARK: - Horizontal Swipe Detector (UIKit)
// overlay として content の上に配置する透明 UIView にジェスチャーを直付けする。
// - gestureRecognizerShouldBegin で縦方向なら即 false → ScrollView が縦スクロールを引き継ぐ
// - cancelsTouchesInView = false → ボタンなど配下のタッチをキャンセルしない
// - shouldRecognizeSimultaneously = true → ScrollView / SwiftUI ジェスチャーと共存

private struct HorizontalSwipeDetector: UIViewRepresentable {
    var isOpen: Bool
    var onTap: () -> Void
    var onBegan: () -> Void
    var onChanged: (CGFloat) -> Void
    var onEnded: (CGFloat, CGFloat) -> Void
    var onCancelled: () -> Void

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.addGestureRecognizer(context.coordinator.pan)
        v.addGestureRecognizer(context.coordinator.tap)
        return v
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.update(isOpen: isOpen, onTap: onTap, onBegan: onBegan,
                                   onChanged: onChanged, onEnded: onEnded, onCancelled: onCancelled)
    }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        private var isOpen: Bool = false
        private var onTap: (() -> Void)?
        private var onBegan: (() -> Void)?
        private var onChanged: ((CGFloat) -> Void)?
        private var onEnded: ((CGFloat, CGFloat) -> Void)?
        private var onCancelled: (() -> Void)?
        private var didBegin = false

        lazy var pan: UIPanGestureRecognizer = {
            let g = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            g.delegate = self
            g.cancelsTouchesInView = false
            g.delaysTouchesBegan = false
            return g
        }()

        lazy var tap: UITapGestureRecognizer = {
            let g = UITapGestureRecognizer(target: self, action: #selector(handleTap))
            g.delegate = self
            g.cancelsTouchesInView = false
            return g
        }()

        func update(isOpen: Bool,
                    onTap: @escaping () -> Void,
                    onBegan: @escaping () -> Void,
                    onChanged: @escaping (CGFloat) -> Void,
                    onEnded: @escaping (CGFloat, CGFloat) -> Void,
                    onCancelled: @escaping () -> Void) {
            self.isOpen = isOpen
            self.onTap = onTap
            self.onBegan = onBegan
            self.onChanged = onChanged
            self.onEnded = onEnded
            self.onCancelled = onCancelled
        }

        @objc func handleTap() {
            onTap?()
        }

        @objc func handlePan(_ g: UIPanGestureRecognizer) {
            let t = g.translation(in: g.view).x
            let v = g.velocity(in: g.view).x
            switch g.state {
            case .began:
                didBegin = true
                onBegan?()
            case .changed:
                guard didBegin else { return }
                onChanged?(t)
            case .ended:
                guard didBegin else { didBegin = false; return }
                didBegin = false
                onEnded?(t, v)
            default:
                if didBegin {
                    didBegin = false
                    onCancelled?()
                }
            }
        }

        // タップは常に許可、パンは水平優勢 + 左 or（開放時）右のみ
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            if g is UITapGestureRecognizer { return true }
            guard let pan = g as? UIPanGestureRecognizer else { return true }
            let vel = pan.velocity(in: pan.view)
            guard abs(vel.x) > abs(vel.y) * 2.0 else { return false }
            return vel.x < 0 || isOpen
        }

        // ScrollView / SwiftUI ジェスチャーと同時認識を許可
        func gestureRecognizer(_ g: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            return true
        }
    }
}

// MARK: - Home Dashed Line

private struct HomeDashedLine: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: geo.size.width, y: 0))
            }
            .stroke(style: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
            .foregroundColor(Color.hairlineStrong)
        }
        .frame(height: 1)
    }
}
