//
//  MyPageView.swift
//  mealink
//
//  User profile and health screen
//

import SwiftUI
import Combine
#if canImport(Supabase)
import Supabase
#endif

struct MyPageView: View {
    @StateObject private var viewModel = MyPageViewModel()
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .topTrailing) {
                Group {
                    if viewModel.showAuth {
                        AuthView()
                    } else {
                        HealthLogView()
                    }
                }

                // Settings button overlay (top-right)
                if !viewModel.showAuth {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(Color.textLight)
                            .frame(width: 40, height: 40)
                            .background(Color.card)
                            .clipShape(Circle())
                            .shadow(
                                color: ShadowStyle.standard.color,
                                radius: ShadowStyle.standard.radius,
                                x: ShadowStyle.standard.x,
                                y: ShadowStyle.standard.y
                            )
                    }
                    .padding(.trailing, Spacing.lg)
                    .padding(.top, Spacing.xl + 50) // Below status bar
                }
            }
            .background(
                NavigationLink(
                    destination: MyPageSettingsView(viewModel: viewModel),
                    isActive: $showSettings
                ) { EmptyView() }
                .hidden()
            )
            .task {
                await viewModel.refresh()
            }
        }
    }
}

@MainActor
final class MyPageViewModel: ObservableObject {
    @Published var showAuth: Bool = true
    @Published var displayName: String = "ユーザー"
    private let authService = AuthService()

    func refresh() async {
#if canImport(Supabase)
        guard let client = SupabaseClients.shared.client else {
            showAuth = true
            return
        }
        if let session = client.auth.currentSession {
            let user = session.user
            let provider = providerName(from: user)
            if provider == "anonymous" {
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
        do {
            try await authService.logout()
        } catch {
            // UIには大きく影響しないため、ここではエラーを握りつぶす
        }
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

// MARK: - Settings View

struct MyPageSettingsView: View {
    @ObservedObject var viewModel: MyPageViewModel

    var body: some View {
        List {
            // User profile section
            Section {
                HStack(spacing: Spacing.md) {
                    Circle()
                        .fill(Color.accent)
                        .frame(width: 48, height: 48)
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundStyle(.white)
                        )
                    VStack(alignment: .leading, spacing: 4) {
                        Text(viewModel.displayName)
                            .font(Typography.sectionTitle)
                            .foregroundStyle(Color.textColor)
                        Text("ログイン中")
                            .font(Typography.caption)
                            .foregroundStyle(Color.textLight)
                    }
                }
                .padding(.vertical, Spacing.sm)
            }

            // Settings section
            Section {
                Label("通知設定", systemImage: "bell")
                    .font(Typography.body)
                Label("プライバシー設定", systemImage: "lock")
                    .font(Typography.body)
            }

            // Logout section
            Section {
                Button(role: .destructive) {
                    Task { await viewModel.logout() }
                } label: {
                    Label("ログアウト", systemImage: "rectangle.portrait.and.arrow.forward")
                        .font(Typography.body)
                }
            }
        }
        .navigationTitle("設定")
    }
}
