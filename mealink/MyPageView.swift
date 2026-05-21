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

    init(dataProvider: any DataProvider, popToRootID: Int = 0) {
        self.dataProvider = dataProvider
        self.popToRootID = popToRootID
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.showAuth {
                    AuthView()
                } else {
                    MyPageContent(
                        viewModel: viewModel,
                        showSettings: $showSettings,
                        showCalendar: $showCalendar,
                        showFavorites: $showFavorites
                    )
                }
            }
            .navigationDestination(isPresented: $showSettings) {
                MyPageSettingsView(viewModel: viewModel)
            }
            .navigationDestination(isPresented: $showCalendar) {
                CalendarView()
            }
            .navigationDestination(isPresented: $showFavorites) {
                FavoritesView(
                    dataProvider: dataProvider,
                    popToRootID: 0,
                    showsBackButton: true,
                    onBack: { showFavorites = false }
                )
            }
            .task { await viewModel.refresh() }
            .onChange(of: popToRootID) { _, _ in
                showSettings = false
                showCalendar = false
                showFavorites = false
            }
        }
    }
}

// MARK: - Main Content

private struct MyPageContent: View {
    @ObservedObject var viewModel: MyPageViewModel
    @Binding var showSettings: Bool
    @Binding var showCalendar: Bool
    @Binding var showFavorites: Bool

    private let nutritionData: [(en: String, jp: String, value: Double)] = [
        ("Protein",  "タンパク質", 0.75),
        ("Fat",      "脂質",     0.60),
        ("Carbs",    "炭水化物",  0.85),
        ("Fiber",    "食物繊維",  0.45),
        ("Vitamins", "ビタミン",  0.70),
    ]

    private let meals: [(tag: String, menu: String, muted: Bool)] = [
        ("朝 · MORNING", "トースト・目玉焼き", false),
        ("昼 · NOON",    "コンビニ弁当",       false),
        ("夜 · EVENING", "未記録",             true),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Header ────────────────────────────────────────
                HStack(alignment: .top) {
                    EyebrowText(text: "Today · Health")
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

                // ── Score ─────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Today's score")

                    HStack(alignment: .bottom, spacing: 10) {
                        Text("78")
                            .font(.custom("HiraMinProN-W6", size: 96))
                            .foregroundStyle(Color.ink)
                            .kerning(-3)

                        Text("/ 100")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.sub)
                            .padding(.bottom, 14)

                        Spacer()

                        Text("↑ +6 from yesterday")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.sage)
                            .padding(.bottom, 14)
                    }
                    .padding(.top, 8)

                    HStack(spacing: 0) {
                        Rectangle()
                            .fill(Color.ink)
                            .frame(width: 2)
                        Text("あと野菜を一品食べると、バランスが整います。")
                            .font(.custom("HiraMinProN-W3", size: 13))
                            .foregroundStyle(Color.ink)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.surface)
                    }
                    .padding(.top, 14)
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)
                .padding(.bottom, 32)

                HairlineView()

                // ── Nutrition ─────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Nutrition")
                        Text("栄養バランス")
                            .font(.custom("HiraMinProN-W6", size: 15))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.bottom, 20)

                    VStack(spacing: 16) {
                        ForEach(nutritionData, id: \.en) { item in
                            NutritionRowV2(en: item.en, jp: item.jp, value: item.value)
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)

                // ── Meals ─────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Today's meals")
                        Text("今日の食事")
                            .font(.custom("HiraMinProN-W6", size: 15))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.bottom, 0)
                    .padding(.top, 28)

                    ForEach(Array(meals.enumerated()), id: \.offset) { i, meal in
                        HStack(spacing: 16) {
                            EyebrowText(text: meal.tag)
                                .frame(width: 100, alignment: .leading)
                            Text(meal.menu)
                                .font(.custom("HiraMinProN-W3", size: 15))
                                .foregroundStyle(meal.muted ? Color.muted : Color.ink)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .light))
                                .foregroundStyle(Color.muted)
                        }
                        .padding(.vertical, 14)
                        .overlay(alignment: .top) { HairlineView() }
                        .overlay(alignment: .bottom) {
                            if i == meals.count - 1 { HairlineView() }
                        }
                    }
                }
                .padding(.horizontal, 22)

                // ── Links ─────────────────────────────────────────
                VStack(spacing: 0) {
                    MyPageLinkRow(
                        icon: "heart",
                        eyebrow: "Favorites",
                        title: "お気に入りレシピ",
                        action: { showFavorites = true }
                    )
                    MyPageLinkRow(
                        icon: "calendar",
                        eyebrow: "Calendar",
                        title: "食事カレンダーを開く",
                        action: { showCalendar = true }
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

// MARK: - Nutrition Row v2

private struct NutritionRowV2: View {
    let en: String
    let jp: String
    let value: Double

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(en.uppercased())
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(Color.muted)
                    Text(jp)
                        .font(.custom("HiraMinProN-W3", size: 14))
                        .foregroundStyle(Color.ink)
                }
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("\(Int(value * 100))")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.ink)
                    Text("%")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.sub)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.hairline)
                        .frame(height: 1)
                    Rectangle()
                        .fill(Color.ink)
                        .frame(width: geo.size.width * CGFloat(value), height: 2)
                        .offset(y: -0.5)
                }
            }
            .frame(height: 2)
        }
    }
}

// MARK: - Settings View

struct MyPageSettingsView: View {
    @ObservedObject var viewModel: MyPageViewModel
    @EnvironmentObject private var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @AppStorage("notification_enabled") private var notificationEnabled = true
    @AppStorage("expiry_notification_enabled") private var expiryNotificationEnabled = true
    @AppStorage("leftover_reminder_enabled") private var leftoverReminderEnabled = true
    @AppStorage("meal_reminder_enabled") private var mealReminderEnabled = false
    @AppStorage("meal_reminder_hour") private var mealReminderHour = 21
    @AppStorage("color_scheme") private var colorScheme = "auto"
    @AppStorage("default_servings") private var defaultServings = 2
    @AppStorage("leftover_default_days") private var leftoverDefaultDays = 3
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
        .confirmationDialog("ログアウトしますか？", isPresented: $showLogoutConfirm, titleVisibility: .visible) {
            Button("ログアウト", role: .destructive) {
                Task { await viewModel.logout() }
            }
            Button("キャンセル", role: .cancel) {}
        }
        .onChange(of: notificationEnabled) { _, enabled in
            if enabled { requestNotificationAuthorization() }
        }
        .onChange(of: expiryNotificationEnabled) { _, enabled in
            if notificationEnabled && enabled { requestNotificationAuthorization() }
        }
        .onChange(of: leftoverReminderEnabled) { _, enabled in
            if notificationEnabled && enabled { requestNotificationAuthorization() }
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
                ToggleRow(icon: "calendar.badge.clock", title: "賞味期限通知", eyebrow: "9:00", isOn: $expiryNotificationEnabled)
                ToggleRow(icon: "takeoutbag.and.cup.and.straw", title: "作り置きリマインダー", eyebrow: "Leftovers", isOn: $leftoverReminderEnabled)
                ToggleRow(icon: "fork.knife", title: "食事記録リマインダー", eyebrow: "\(mealReminderHour):00", isOn: $mealReminderEnabled)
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
                    Text("自動").tag("auto")
                    Text("ライト").tag("light")
                    Text("ダーク").tag("dark")
                }
                .pickerStyle(.segmented)
            }
            .settingsRowChrome()

            Stepper(value: $defaultServings, in: 1...4) {
                SettingsLabel(icon: "person.2", title: "デフォルト人数", eyebrow: "\(defaultServings)人前")
            }
            .settingsRowChrome()

            Stepper(value: $leftoverDefaultDays, in: 1...7) {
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
                openURL("mailto:support@example.com?subject=mealink%E3%81%AB%E3%81%A4%E3%81%84%E3%81%A6")
            } label: {
                SettingsLinkRow(icon: "bubble.left", title: "お問い合わせ", eyebrow: "Contact")
            }
            .buttonStyle(.plain)

            Button {
                openURL("https://apps.apple.com/app/id0000000000?action=write-review")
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
    private let authService = AuthService()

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

#if canImport(Supabase)
    private func providerName(from user: User) -> String? {
        if let any = user.appMetadata["provider"]?.value {
            return any as? String ?? "\(any)"
        }
        return nil
    }
#endif
}
