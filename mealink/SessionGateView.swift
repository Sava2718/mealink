import SwiftUI
#if canImport(Supabase)
import Supabase
#endif

struct SessionGateView: View {
    @StateObject private var authService = AuthService()

    var body: some View {
        Group {
            if authService.isAuthenticated && authService.pendingPasswordReset {
                NewPasswordAfterResetView()
            } else if authService.isAuthenticated {
                ContentView()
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
    }
}

extension Notification.Name {
    static let authStateDidChange = Notification.Name("authStateDidChange")
    static let authPasswordRecovery = Notification.Name("authPasswordRecovery")
}
