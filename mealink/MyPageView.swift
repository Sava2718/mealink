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
    @Environment(\.dismiss) private var dismiss

    private let preferences: [(jp: String, en: String, value: String?)] = [
        ("通知設定",   "Notifications", "On"),
        ("プライバシー", "Privacy",       nil),
        ("食の目標",   "Goals",         "未設定"),
        ("人数設定",   "Servings",      "2 people"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Nav header ────────────────────────────────────
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(Color.ink)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    EyebrowText(text: "Settings")
                    Spacer()
                    Color.clear.frame(width: 20)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)

                HairlineView()

                // ── Account section ───────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Account")
                    Text("設定。")
                        .font(.custom("HiraMinProN-W6", size: 26))
                        .foregroundStyle(Color.ink)
                        .padding(.top, 8)

                    HStack(spacing: 16) {
                        Circle()
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                            .frame(width: 44, height: 44)
                            .overlay(
                                Image(systemName: "person")
                                    .font(.system(size: 20, weight: .light))
                                    .foregroundStyle(Color.ink)
                            )
                        VStack(alignment: .leading, spacing: 3) {
                            Text(viewModel.displayName)
                                .font(.custom("HiraMinProN-W3", size: 15))
                                .foregroundStyle(Color.ink)
                            EyebrowText(text: "Signed in")
                        }
                    }
                    .padding(.vertical, 16)
                    .overlay(alignment: .top) { HairlineView() }
                    .overlay(alignment: .bottom) { HairlineView() }
                    .padding(.top, 24)
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)

                // ── Preferences section ───────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Preferences")
                        .padding(.bottom, 12)

                    ForEach(Array(preferences.enumerated()), id: \.offset) { i, pref in
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(pref.jp)
                                    .font(.custom("HiraMinProN-W3", size: 15))
                                    .foregroundStyle(Color.ink)
                                EyebrowText(text: pref.en)
                            }
                            Spacer()
                            if let val = pref.value {
                                Text(val)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.sub)
                            }
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .light))
                                .foregroundStyle(Color.muted)
                        }
                        .padding(.vertical, 16)
                        .overlay(alignment: .top) { HairlineView() }
                        .overlay(alignment: .bottom) {
                            if i == preferences.count - 1 { HairlineView() }
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 32)

                // ── Logout ────────────────────────────────────────
                Button {
                    Task { await viewModel.logout() }
                } label: {
                    Text("ログアウト")
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(0.8)
                        .textCase(.uppercase)
                        .foregroundColor(Color.clay)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.v2)
                                .stroke(Color.clay, lineWidth: 0.5)
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)
                .padding(.top, 32)
                .padding(.bottom, 36)
            }
        }
        .background(Color.bg)
        .navigationBarHidden(true)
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
