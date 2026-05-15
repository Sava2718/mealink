import SwiftUI
import Combine

// MARK: - Auth View

struct AuthView: View {
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        ZStack {
            Color(hex: "#FFF8F4").ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 60)

                    // ── Logo ──────────────────────────────────────────
                    ZStack {
                        LinearGradient(
                            colors: [Color.primary, Color.primaryDark],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        Text("🍳")
                            .font(.system(size: 38))
                    }
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .shadow(color: Color.primary.opacity(0.25), radius: 14, x: 0, y: 6)

                    // ── App name ──────────────────────────────────────
                    Text("MEALINK")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundStyle(Color.textColor)
                        .tracking(2)
                        .padding(.top, Spacing.xl)

                    // ── Subcopy ───────────────────────────────────────
                    Text("冷蔵庫から、今日の献立まで。\n食生活、最適化。")
                        .font(Typography.small)
                        .foregroundStyle(Color.textLight)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.top, Spacing.xs + 2)

                    // ── State-dependent content ───────────────────────
                    if viewModel.sent {
                        AuthSentView(email: viewModel.email)
                            .padding(.top, 48)
                    } else {
                        AuthEmailInputView(viewModel: viewModel)
                            .padding(.top, 48)
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 28)
            }
        }
    }
}

// MARK: - Email Input State

private struct AuthEmailInputView: View {
    @ObservedObject var viewModel: AuthViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Label
            Text("メールアドレス")
                .font(Typography.captionSemibold)
                .foregroundStyle(Color.textColor)
                .padding(.bottom, Spacing.sm)

            // Text field
            TextField("you@example.com", text: $viewModel.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(Typography.body)
                .foregroundStyle(Color.textColor)
                .padding(.vertical, 14)
                .padding(.horizontal, Spacing.lg)
                .background(Color.card)
                .cornerRadius(CornerRadius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.md)
                        .stroke(focused ? Color.primary : Color.border, lineWidth: 1)
                )
                .focused($focused)

            // Error
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(Typography.caption)
                    .foregroundStyle(Color.danger)
                    .padding(.top, Spacing.sm)
            }

            // CTA
            Button {
                focused = false
                Task { await viewModel.sendLink() }
            } label: {
                HStack(spacing: Spacing.sm) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.8)
                    }
                    Text("ログインリンクを送る")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    viewModel.isFormValid
                        ? Color.primary
                        : Color.primary.opacity(0.45)
                )
                .cornerRadius(CornerRadius.md)
                .shadow(color: Color.primary.opacity(0.31), radius: 10, x: 0, y: 4)
            }
            .disabled(viewModel.isLoading || !viewModel.isFormValid)
            .padding(.top, Spacing.lg)

            // Note
            Text("パスワード不要・Magic Link 認証\n続行することで利用規約に同意します")
                .font(Typography.tinyRegular)
                .foregroundStyle(Color.textLight)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.lg)
        }
    }
}

// MARK: - Sent State

private struct AuthSentView: View {
    let email: String

    var body: some View {
        VStack(spacing: 0) {

            // ✓ icon
            ZStack {
                Circle()
                    .fill(Color(hex: "#E8F5E9"))
                    .frame(width: 64, height: 64)
                Text("✓")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Color.success)
            }

            Text("メールを確認してください")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.textColor)
                .padding(.top, Spacing.lg)

            Text("\(email) に\nログインリンクを送りました。")
                .font(Typography.small)
                .foregroundStyle(Color.textLight)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.top, Spacing.sm)

            // Banner
            Text("📬 リンクをタップでログイン")
                .font(Typography.captionSemibold)
                .foregroundStyle(Color.primaryDark)
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(Color.primaryLight)
                .cornerRadius(CornerRadius.sm)
                .padding(.top, Spacing.xxl)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - View Model

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var isLoading = false
    @Published var sent = false
    @Published var errorMessage: String?

    private let service = AuthService()

    var isFormValid: Bool {
        let t = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.contains("@") && t.contains(".")
    }

    func sendLink() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await service.sendMagicLink(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            sent = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
