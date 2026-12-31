import SwiftUI
#if canImport(Supabase)
import Supabase
#endif

struct SessionGateView: View {
    @StateObject private var authService = AuthService()
    @State private var onboardingState: OnboardingGateState = .idle
    @State private var loadedProfileUserId: UUID?
    @State private var showOnboardingWelcome = false

    var body: some View {
        Group {
            if authService.isAuthenticated && authService.pendingPasswordReset {
                NewPasswordAfterResetView()
            } else if authService.isAuthenticated {
                authenticatedContent
            } else {
                AuthView()
            }
        }
        .environmentObject(authService)
        .id(authService.isAuthenticated)
        .task {
            await refreshSession()
        }
        .onReceive(NotificationCenter.default.publisher(for: .authStateDidChange)) { _ in
            Task { await refreshSession() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .authPasswordRecovery)) { _ in
            Task {
                authService.pendingPasswordReset = true
                authService.refreshFromCurrentSession()
            }
        }
    }

    @MainActor
    private func refreshSession() async {
        authService.refreshFromCurrentSession()
        await loadOnboardingStateIfNeeded()
    }

    @ViewBuilder
    private var authenticatedContent: some View {
        switch onboardingState {
        case .idle, .loading:
            OnboardingGateLoadingView()
        case .needsOnboarding(let userId):
            OnboardingInventoryView(userId: userId) {
                showOnboardingWelcome = true
                onboardingState = .ready
            }
        case .ready:
            ContentView(userId: currentUserId, showOnboardingWelcome: showOnboardingWelcome) {
                showOnboardingWelcome = false
            }
        case .failed(let message):
            OnboardingGateErrorView(message: message) {
                Task { await loadOnboardingStateIfNeeded(force: true) }
            }
        }
    }

    @MainActor
    private func loadOnboardingStateIfNeeded(force: Bool = false) async {
        guard authService.isAuthenticated else {
            onboardingState = .idle
            loadedProfileUserId = nil
            showOnboardingWelcome = false
            return
        }

        guard let userId = currentUserId else {
            onboardingState = .failed("ユーザー情報を取得できませんでした")
            return
        }

        // ログイン直後は通知が続けて届くため、同じユーザーを読み込み中・読み込み済みなら何もしない
        if !force, loadedProfileUserId == userId, onboardingState != .idle {
            return
        }

        loadedProfileUserId = userId
        onboardingState = .loading

#if canImport(Supabase)
        guard let repository = ProfileRepository() else {
            onboardingState = .failed("プロフィール情報に接続できません")
            return
        }

        do {
            let profile = try await repository.ensureProfile(userId: userId)
            // 待っている間にログアウト・別アカウントに切り替わっていたら、古い結果は捨てる
            guard loadedProfileUserId == userId else { return }
            onboardingState = profile.onboardedAt == nil ? .needsOnboarding(userId) : .ready
        } catch {
            guard loadedProfileUserId == userId else { return }
            onboardingState = .failed(error.localizedDescription)
        }
#else
        onboardingState = .failed("この環境ではプロフィール管理を利用できません")
#endif
    }

    private var currentUserId: UUID? {
#if canImport(Supabase)
        authService.currentUser?.id
#else
        nil
#endif
    }
}

extension Notification.Name {
    static let authStateDidChange = Notification.Name("authStateDidChange")
    static let authPasswordRecovery = Notification.Name("authPasswordRecovery")
}

private enum OnboardingGateState: Equatable {
    case idle
    case loading
    case needsOnboarding(UUID)
    case ready
    case failed(String)
}

private struct OnboardingGateLoadingView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
            Text("準備しています")
                .font(Typography.small)
                .foregroundStyle(Color.sub)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.bg)
    }
}

private struct OnboardingGateErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 24, weight: .light))
                .foregroundStyle(Color.ochre)
            Text("プロフィールを読み込めませんでした")
                .font(Typography.heading)
                .foregroundStyle(Color.ink)
            Text(message)
                .font(Typography.small)
                .foregroundStyle(Color.sub)
                .multilineTextAlignment(.center)
            Button("再試行", action: onRetry)
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 8)
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.bg)
    }
}
