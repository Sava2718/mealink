import SwiftUI
import Combine
#if canImport(Supabase)
import Supabase
#endif

// MARK: - MyPage View

struct MyPageView: View {
    let dataProvider: any DataProvider
    let popToRootID: Int

    @StateObject private var viewModel = MyPageViewModel()
    @State private var showSettings = false
    @State private var showCalendar = false
    @State private var showFavorites = false
    @State private var showLeftovers = false
    @State private var showMyRecipes = false
    @State private var showSwipeTest = false

    init(dataProvider: any DataProvider, popToRootID: Int = 0) {
        self.dataProvider = dataProvider
        self.popToRootID = popToRootID
    }

    var body: some View {
        ZStack {
            NavigationStack {
                Group {
                    if viewModel.showAuth {
                        AuthView()
                    } else {
                        MyPageContent(
                            viewModel: viewModel,
                            showSettings: $showSettings,
                            showCalendar: $showCalendar,
                            showFavorites: $showFavorites,
                            showLeftovers: $showLeftovers,
                            showMyRecipes: $showMyRecipes,
                            showSwipeTest: $showSwipeTest
                        )
                    }
                }
                .navigationDestination(isPresented: $showSettings) {
                    MyPageSettingsView(viewModel: viewModel)
                }
                .task { await viewModel.refresh() }
                .onChange(of: popToRootID) { _, _ in
                    showSettings = false
                    showCalendar = false
                    showFavorites = false
                    showLeftovers = false
                    showMyRecipes = false
                    showSwipeTest = false
                }
            }

            if showLeftovers {
                LeftoverStockView(onBack: closeLeftovers)
                .zIndex(1)
            }

            if showMyRecipes {
                MyRecipesView(onBack: closeMyRecipes)
                .zIndex(1)
            }

            if showFavorites {
                FavoritesView(
                    dataProvider: dataProvider,
                    popToRootID: 0,
                    showsBackButton: true,
                    onBack: closeFavorites
                )
                .zIndex(1)
            }

            if showCalendar {
                CalendarView(onBack: closeCalendar, embedsInNavigationStack: true)
                .zIndex(1)
            }

            if showSwipeTest {
                SwipeTestView(
                    onClose: closeSwipeTest
                )
                .zIndex(1)
            }
        }
    }

    private func closeSwipeTest() {
        showSwipeTest = false
    }

    private func closeLeftovers() {
        showLeftovers = false
    }

    private func closeMyRecipes() {
        showMyRecipes = false
    }

    private func closeFavorites() {
        showFavorites = false
    }

    private func closeCalendar() {
        showCalendar = false
    }
}

// MARK: - Main Content

private struct MyPageContent: View {
    @ObservedObject var viewModel: MyPageViewModel
    @Binding var showSettings: Bool
    @Binding var showCalendar: Bool
    @Binding var showFavorites: Bool
    @Binding var showLeftovers: Bool
    @Binding var showMyRecipes: Bool
    @Binding var showSwipeTest: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Header ────────────────────────────────────────
                HStack(alignment: .top) {
                    EyebrowText(text: "Records")
                    Spacer()
                    Button { showSettings = true } label: {
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "gearshape")
                                    .font(.system(size: 16, weight: .light))
                                    .foregroundStyle(Color.ink)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)
                .padding(.bottom, 22)

                HairlineView()

                MyPageSummarySection(
                    mealCount: viewModel.monthlyMealCount,
                    latestCookingTitle: viewModel.latestCookingTitle,
                    latestCookingDate: viewModel.latestCookingDateLabel
                )

                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Library")
                        Text("記録を見る")
                            .font(.custom("HiraMinProN-W6", size: 15))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.bottom, 10)

                    MyPageLinkRow(
                        icon: "takeoutbag.and.cup.and.straw",
                        eyebrow: "Leftovers",
                        title: "作り置き",
                        action: { showLeftovers = true }
                    )
                    MyPageLinkRow(
                        icon: "book.closed",
                        eyebrow: "Cooked",
                        title: "マイレシピ・調理履歴",
                        action: { showMyRecipes = true }
                    )
                    MyPageLinkRow(
                        icon: "heart",
                        eyebrow: "Favorites",
                        title: "お気に入りレシピ",
                        action: { showFavorites = true }
                    )
                    MyPageLinkRow(
                        icon: "calendar",
                        eyebrow: "Meal calendar",
                        title: "食べた記録カレンダー",
                        action: { showCalendar = true }
                    )
                    MyPageLinkRow(
                        icon: "hand.draw",
                        eyebrow: "Dev",
                        title: "スワイプ試験用画面",
                        action: { showSwipeTest = true }
                    )
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)
                .padding(.bottom, 32)
            }
            .padding(.bottom, 80)
        }
        .background(Color.bg)
    }
}

private struct MyPageSummarySection: View {
    let mealCount: Int
    let latestCookingTitle: String?
    let latestCookingDate: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            EyebrowText(text: "This month")
                .padding(.bottom, 10)

            HStack(spacing: 12) {
                MyPageSummaryMetric(
                    title: "食事記録",
                    value: "\(mealCount)",
                    caption: "今月"
                )
                MyPageSummaryMetric(
                    title: "直近の調理",
                    value: latestCookingTitle ?? "なし",
                    caption: latestCookingDate ?? "未記録"
                )
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 24)
        .padding(.bottom, 10)
    }
}

private struct MyPageSummaryMetric: View {
    let title: String
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Typography.caption)
                .foregroundStyle(Color.sub)
            Text(value)
                .font(.custom("HiraMinProN-W6", size: 18))
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(caption)
                .font(Typography.caption)
                .foregroundStyle(Color.muted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.surfaceSunken)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
        )
    }
}

private struct MyPageLinkRow: View {
    let icon: String
    let eyebrow: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(Color.ink)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    EyebrowText(text: eyebrow)
                    Text(title)
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .foregroundStyle(Color.ink)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .light))
                    .foregroundStyle(Color.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 18)
            .overlay(alignment: .top) {
                Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Settings View

struct MyPageSettingsView: View {
    @ObservedObject var viewModel: MyPageViewModel
    @EnvironmentObject private var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppSettings.notificationEnabledKey) private var notificationEnabled = AppSettings.defaultNotificationEnabled
    @AppStorage(AppSettings.expiryNotificationEnabledKey) private var expiryNotificationEnabled = AppSettings.defaultExpiryNotificationEnabled
    @AppStorage(AppSettings.expiryNotificationHourKey) private var expiryNotificationHour = AppSettings.defaultExpiryNotificationHour
    @AppStorage(AppSettings.leftoverReminderEnabledKey) private var leftoverReminderEnabled = AppSettings.defaultLeftoverReminderEnabled
    @AppStorage(AppSettings.mealReminderEnabledKey) private var mealReminderEnabled = AppSettings.defaultMealReminderEnabled
    @AppStorage(AppSettings.mealReminderHourKey) private var mealReminderHour = AppSettings.defaultMealReminderHour
    @AppStorage(AppSettings.colorSchemeKey) private var colorScheme = AppSettings.defaultColorScheme
    @AppStorage(AppSettings.defaultServingsKey) private var defaultServings = AppSettings.defaultServings
    @AppStorage(AppSettings.leftoverDefaultDaysKey) private var leftoverDefaultDays = AppSettings.defaultLeftoverDays
    @State private var showLogoutConfirm = false
    @State private var notificationPermissionMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                HairlineView()
                accountSection
                notificationSection
                appSettingsSection
                supportSection
                informationSection
                dangerSection
            }
            .padding(.bottom, 90)
        }
        .background(Color.bg)
        .navigationBarHidden(true)
        .sheet(isPresented: $showLogoutConfirm) {
            LogoutConfirmSheet {
                Task { await viewModel.logout() }
            }
            .presentationDetents([.height(240)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(20)
        }
        .onChange(of: notificationEnabled) { _, enabled in
            if enabled {
                requestNotificationAuthorization()
                updateMealReminderSchedule()
            } else {
                Task { await MealinkNotificationScheduler().clearScheduledNotifications() }
            }
        }
        .onChange(of: expiryNotificationEnabled) { _, enabled in
            if notificationEnabled && enabled { requestNotificationAuthorization() }
        }
        .onChange(of: expiryNotificationHour) { _, _ in
            expiryNotificationHour = AppSettings.clampedHour(expiryNotificationHour)
        }
        .onChange(of: leftoverReminderEnabled) { _, enabled in
            if notificationEnabled && enabled { requestNotificationAuthorization() }
        }
        .onChange(of: mealReminderEnabled) { _, enabled in
            if notificationEnabled && enabled { requestNotificationAuthorization() }
            updateMealReminderSchedule()
        }
        .onChange(of: mealReminderHour) { _, _ in
            mealReminderHour = AppSettings.clampedHour(mealReminderHour)
            updateMealReminderSchedule()
        }
    }

    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 34, height: 34)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .light))
                            .foregroundStyle(Color.ink)
                    )
            }
            .buttonStyle(.plain)
            Spacer()
            EyebrowText(text: "Settings")
            Spacer()
            Color.clear.frame(width: 34, height: 34)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 14)
    }

    private var accountSection: some View {
        SettingsSection(title: "Account") {
            HStack(spacing: 16) {
                Circle()
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: providerIcon)
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(Color.ink)
                    )
                VStack(alignment: .leading, spacing: 3) {
                    Text(authService.currentUser?.email ?? viewModel.displayName)
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .foregroundStyle(Color.ink)
                    EyebrowText(text: "Provider: \(authService.currentProvider.label)")
                }
                Spacer()
            }
            .settingsRowChrome()

            if authService.currentProvider == .email || authService.currentProvider == .magicLink {
                NavigationLink {
                    ChangePasswordView()
                } label: {
                    SettingsLinkRow(icon: "lock", title: "パスワードを変更", eyebrow: "Password")
                }
                .buttonStyle(.plain)
            }

            Button {
                showLogoutConfirm = true
            } label: {
                SettingsLinkRow(icon: "rectangle.portrait.and.arrow.right", title: "ログアウト", eyebrow: "Sign out", color: .clay)
            }
            .buttonStyle(.plain)
        }
    }

    private var notificationSection: some View {
        SettingsSection(title: "Notifications") {
            ToggleRow(icon: "bell", title: "通知を有効にする", eyebrow: "All notifications", isOn: $notificationEnabled)
            if notificationEnabled {
                ToggleRow(icon: "calendar.badge.clock", title: "賞味期限通知", eyebrow: AppSettings.hourLabel(expiryNotificationHour), isOn: $expiryNotificationEnabled)
                if expiryNotificationEnabled {
                    Stepper(value: $expiryNotificationHour, in: AppSettings.notificationHourRange) {
                        SettingsLabel(icon: "clock", title: "賞味期限通知時刻", eyebrow: AppSettings.hourLabel(expiryNotificationHour))
                    }
                    .settingsRowChrome()
                }
                ToggleRow(icon: "takeoutbag.and.cup.and.straw", title: "作り置きリマインダー", eyebrow: "Leftovers", isOn: $leftoverReminderEnabled)
                ToggleRow(icon: "fork.knife", title: "食事記録リマインダー", eyebrow: AppSettings.hourLabel(mealReminderHour), isOn: $mealReminderEnabled)
                if mealReminderEnabled {
                    Stepper(value: $mealReminderHour, in: AppSettings.notificationHourRange) {
                        SettingsLabel(icon: "clock.badge", title: "食事記録リマインダー時刻", eyebrow: AppSettings.hourLabel(mealReminderHour))
                    }
                    .settingsRowChrome()
                }
            }
            if let notificationPermissionMessage {
                Text(notificationPermissionMessage)
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
                    .padding(.horizontal, 4)
                    .padding(.top, 8)
            }
        }
    }

    private var appSettingsSection: some View {
        SettingsSection(title: "App settings") {
            VStack(alignment: .leading, spacing: 10) {
                SettingsLabel(icon: "moon", title: "ダークモード", eyebrow: "Appearance")
                Picker("ダークモード", selection: $colorScheme) {
                    ForEach(AppColorScheme.allCases) { scheme in
                        Text(scheme.label).tag(scheme.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
            .settingsRowChrome()

            Stepper(value: $defaultServings, in: AppSettings.servingRange) {
                SettingsLabel(icon: "person.2", title: "デフォルト人数", eyebrow: "\(defaultServings)人前")
            }
            .settingsRowChrome()

            Stepper(value: $leftoverDefaultDays, in: AppSettings.leftoverDaysRange) {
                SettingsLabel(icon: "clock", title: "作り置き賞味期限", eyebrow: "\(leftoverDefaultDays)日")
            }
            .settingsRowChrome()
        }
    }

    private var supportSection: some View {
        SettingsSection(title: "Support") {
            NavigationLink {
                UserGuideView()
            } label: {
                SettingsLinkRow(icon: "book", title: "使い方ガイド", eyebrow: "Guide")
            }
            .buttonStyle(.plain)

            Button {
                openURL("mailto:\(AppSettings.supportEmail)?subject=mealink%E3%81%AB%E3%81%A4%E3%81%84%E3%81%A6")
            } label: {
                SettingsLinkRow(icon: "bubble.left", title: "お問い合わせ", eyebrow: "Contact")
            }
            .buttonStyle(.plain)

            Button {
                openURL(AppSettings.appStoreReviewURLString)
            } label: {
                SettingsLinkRow(icon: "star", title: "App Storeで評価する", eyebrow: "Review")
            }
            .buttonStyle(.plain)
        }
    }

    private var informationSection: some View {
        SettingsSection(title: "Information") {
            NavigationLink {
                LegalDocumentView(title: "利用規約", resourceName: "terms_of_service")
            } label: {
                SettingsLinkRow(icon: "doc.text", title: "利用規約", eyebrow: "Terms")
            }
            .buttonStyle(.plain)

            NavigationLink {
                LegalDocumentView(title: "プライバシーポリシー", resourceName: "privacy_policy")
            } label: {
                SettingsLinkRow(icon: "lock.shield", title: "プライバシーポリシー", eyebrow: "Privacy")
            }
            .buttonStyle(.plain)

            NavigationLink {
                OpenSourceLicensesView()
            } label: {
                SettingsLinkRow(icon: "shippingbox", title: "オープンソースライセンス", eyebrow: "Licenses")
            }
            .buttonStyle(.plain)

            HStack {
                SettingsLabel(icon: "info.circle", title: "バージョン", eyebrow: appVersion)
                Spacer()
            }
            .settingsRowChrome()
        }
    }

    private var dangerSection: some View {
        SettingsSection(title: "Danger zone") {
            NavigationLink {
                DeleteAccountView()
            } label: {
                SettingsLinkRow(icon: "exclamationmark.triangle", title: "アカウントを削除", eyebrow: "Delete account", color: .clay)
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 20)
    }

    private var providerIcon: String {
        switch authService.currentProvider {
        case .apple:
            return "apple.logo"
        case .email, .magicLink:
            return "envelope"
        case .anonymous:
            return "person.crop.circle.badge.questionmark"
        case .unknown:
            return "person"
        }
    }

    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = info?["CFBundleVersion"] as? String
        return build.map { "\(version) (\($0))" } ?? version
    }

    private func openURL(_ rawValue: String) {
        guard let url = URL(string: rawValue) else { return }
        UIApplication.shared.open(url)
    }

    private func requestNotificationAuthorization() {
        Task {
            do {
                let granted = try await MealinkNotificationScheduler().requestAuthorization()
                await MainActor.run {
                    notificationPermissionMessage = granted ? nil : "通知は端末の設定で許可できます。"
                }
            } catch {
                await MainActor.run {
                    notificationPermissionMessage = "通知の許可確認に失敗しました。"
                }
            }
        }
    }

    private func updateMealReminderSchedule() {
        Task {
            await MealinkNotificationScheduler().scheduleMealReminderIfAuthorized(
                notificationsEnabled: notificationEnabled,
                mealReminderEnabled: mealReminderEnabled,
                mealReminderHour: mealReminderHour
            )
        }
    }
}

private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            EyebrowText(text: title)
                .padding(.horizontal, 22)
                .padding(.bottom, 12)
            content
                .padding(.horizontal, 22)
        }
        .padding(.top, 30)
    }
}

private struct SettingsLabel: View {
    let icon: String
    let title: String
    let eyebrow: String
    var color: Color = .ink

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.custom("HiraMinProN-W3", size: 15))
                    .foregroundStyle(color)
                EyebrowText(text: eyebrow, color: color == .clay ? .clay : .sub)
            }
        }
    }
}

private struct SettingsLinkRow: View {
    let icon: String
    let title: String
    let eyebrow: String
    var color: Color = .ink

    var body: some View {
        HStack(spacing: 14) {
            SettingsLabel(icon: icon, title: title, eyebrow: eyebrow, color: color)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .light))
                .foregroundStyle(color == .clay ? Color.clay : Color.muted)
        }
        .settingsRowChrome()
    }
}

private struct ToggleRow: View {
    let icon: String
    let title: String
    let eyebrow: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            SettingsLabel(icon: icon, title: title, eyebrow: eyebrow)
        }
        .tint(Color.ink)
        .settingsRowChrome()
    }
}

private extension View {
    func settingsRowChrome() -> some View {
        self
            .padding(.vertical, 16)
            .overlay(alignment: .top) { HairlineView() }
    }
}

// MARK: - View Model

@MainActor
final class MyPageViewModel: ObservableObject {
    @Published var showAuth: Bool = true
    @Published var displayName: String = "ユーザー"
    @Published var monthlyMealCount: Int = 0
    @Published var latestCookingTitle: String?
    @Published var latestCookingDateLabel: String?
    private let authService = AuthService()
    #if canImport(Supabase)
    private let mealRecordRepository = MealRecordRepository()
    private let cookingEventRepository = SupabaseCookingEventRepository()
    #endif

    func refresh() async {
#if canImport(Supabase)
        guard let client = SupabaseClients.shared.client else { showAuth = true; return }
        if let session = client.auth.currentSession {
            let user = session.user
            if providerName(from: user) == "anonymous" {
                showAuth = true
            } else {
                showAuth = false
                displayName = user.email ?? "ログイン中ユーザー"
                await loadSummary()
            }
        } else {
            showAuth = true
        }
#else
        showAuth = true
#endif
    }

    func logout() async {
        do { try await authService.logout() } catch {}
        showAuth = true
    }

    private func loadSummary() async {
        #if canImport(Supabase)
        do {
            let mealItems = try await loadMonthlyMeals()
            let cookingItems: [CookingEventItem]
            if let cookingEventRepository {
                cookingItems = try await cookingEventRepository.fetchRecentEvents(limit: 1)
            } else {
                cookingItems = []
            }
            monthlyMealCount = mealItems.count
            latestCookingTitle = cookingItems.first?.title
            latestCookingDateLabel = cookingItems.first?.cookedDateLabel
        } catch {
            monthlyMealCount = 0
            latestCookingTitle = nil
            latestCookingDateLabel = nil
        }
        #endif
    }

    private func loadMonthlyMeals() async throws -> [CalendarMealItem] {
        #if canImport(Supabase)
        guard let mealRecordRepository else { return [] }
        let calendar = Calendar.current
        let now = Date()
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        let end = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: start) ?? now
        return try await mealRecordRepository.fetchCalendarMeals(
            startDate: DateFormatterUtil.toString(start),
            endDate: DateFormatterUtil.toString(end),
            mealSlot: "all"
        )
        #else
        return []
        #endif
    }

#if canImport(Supabase)
    private func providerName(from user: User) -> String? {
        if let any = user.appMetadata["provider"]?.value {
            return any as? String ?? "\(any)"
        }
        return nil
    }
#endif
}

// MARK: - Swipe Test View

private struct SwipeTestView: View {
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Header ────────────────────────────────────────
                HStack {
                    Button(action: onClose) {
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
                    EyebrowText(text: "Dev · Swipe test")
                    Spacer()
                    Color.clear.frame(width: 32, height: 32)
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 4)

                HairlineView()

                // ── 説明 ──────────────────────────────────────────
                VStack(alignment: .leading, spacing: 12) {
                    Text("スワイプバック試験")
                        .font(.custom("HiraMinProN-W6", size: 24))
                        .foregroundStyle(Color.ink)

                    Text("左端（約30px以内）から右方向にスワイプすると、この画面が指に追従して動きます。\n画面幅の40%以上スワイプするか、勢いがあればマイページに戻ります。")
                        .font(Typography.small)
                        .foregroundStyle(Color.sub)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 22)
                .padding(.top, 32)
                .padding(.bottom, 32)

                HairlineView()

                // ── チェックリスト ────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Check")
                        .padding(.bottom, 16)

                    ForEach(checkItems, id: \.self) { item in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "circle")
                                .font(.system(size: 14, weight: .light))
                                .foregroundStyle(Color.muted)
                                .padding(.top, 1)
                            Text(item)
                                .font(Typography.small)
                                .foregroundStyle(Color.ink)
                                .lineSpacing(3)
                        }
                        .padding(.bottom, 14)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)

                // ── スクロールテスト用ダミーコンテンツ ─────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Scroll test")
                        .padding(.bottom, 12)
                    Text("↕ このエリアで縦スクロールしても、横スワイプと競合しないことを確認してください。")
                        .font(Typography.small)
                        .foregroundStyle(Color.sub)
                        .lineSpacing(4)

                    ForEach(0..<10, id: \.self) { i in
                        HairlineView()
                        Text("ダミー行 \(i + 1)")
                            .font(Typography.small)
                            .foregroundStyle(Color.muted)
                            .padding(.vertical, 16)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 32)
                .padding(.bottom, 80)
            }
        }
        .background(Color.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .interactiveSwipeBack(onDismiss: onClose)
    }

    private let checkItems = [
        "左端から右スワイプ → 画面が指に追従する",
        "40%以上スワイプして離す → マイページに戻る",
        "40%未満で離す → 元の位置に戻る",
        "縦スクロール中に横スワイプしない",
        "左方向スワイプは反応しない",
        "レスポンスが速くアニメが自然",
    ]
}

// MARK: - Logout Confirm Sheet

private struct LogoutConfirmSheet: View {
    let onConfirm: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.hairlineStrong)
                .frame(width: 32, height: 3)
                .padding(.top, 14)
                .padding(.bottom, 24)

            VStack(alignment: .leading, spacing: 6) {
                EyebrowText(text: "Sign out")
                Text("ログアウトしますか？")
                    .font(.custom("HiraMinProN-W6", size: 20))
                    .foregroundStyle(Color.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)

            Spacer()

            VStack(spacing: 10) {
                Button {
                    dismiss()
                    onConfirm()
                } label: {
                    Text("ログアウト")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.bg)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.clay)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                }
                .buttonStyle(.plain)

                Button {
                    dismiss()
                } label: {
                    Text("キャンセル")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.sub)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.v2)
                                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 32)
        }
        .background(Color.bg)
    }
}
