import SwiftUI
import Combine

// MARK: - Auth View

struct AuthView: View {
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        ZStack {
            Color.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {

                // ── Wordmark ─────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Magic Link")

                    Text("MEALINK")
                        .font(.custom("HiraMinProN-W6", size: 44))
                        .foregroundStyle(Color.ink)
                        .tracking(1.8)
                        .padding(.top, 12)

                    Text("冷蔵庫から、今日の献立まで。\n食生活を、もう少しだけ丁寧に。")
                        .font(.custom("HiraMinProN-W3", size: 12))
                        .foregroundStyle(Color.sub)
                        .lineSpacing(6)
                        .padding(.top, 10)
                }
                .padding(.top, 60)
                .padding(.horizontal, 32)

                Spacer()

                // ── Email input or Sent ───────────────────────────────
                Group {
                    if viewModel.sent {
                        AuthSentView(email: viewModel.email)
                    } else {
                        AuthEmailInputView(viewModel: viewModel)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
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

            // Underline email field
            EyebrowText(text: "Email address")

            ZStack(alignment: .bottom) {
                TextField("you@example.com", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(.system(size: 16))
                    .foregroundStyle(Color.ink)
                    .padding(.vertical, 10)
                    .focused($focused)

                Rectangle()
                    .fill(focused ? Color.ink : Color.hairlineStrong)
                    .frame(height: 0.5)
            }
            .padding(.top, 8)

            // Error
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(Typography.caption)
                    .foregroundStyle(Color.clay)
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
                            .tint(Color.bg)
                            .scaleEffect(0.8)
                    }
                    Text("ログインリンクを送る")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(viewModel.isLoading || !viewModel.isFormValid)
            .opacity(viewModel.isFormValid ? 1 : 0.45)
            .padding(.top, 28)

            // Note
            Text("パスワード不要 · Magic Link 認証\n続行することで利用規約に同意します")
                .font(.system(size: 11))
                .foregroundStyle(Color.muted)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 16)
        }
    }
}

// MARK: - Sent State

private struct AuthSentView: View {
    let email: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            EyebrowText(text: "Sent")

            Text("メールを確認してください")
                .font(.custom("HiraMinProN-W6", size: 26))
                .foregroundStyle(Color.ink)
                .padding(.top, 8)

            Text("\(email) に\nログインリンクを送りました。")
                .font(.custom("HiraMinProN-W3", size: 13))
                .foregroundStyle(Color.sub)
                .lineSpacing(6)
                .padding(.top, 12)

            Text("↗ メール内のリンクをタップ")
                .font(.system(size: 12))
                .foregroundStyle(Color.ink)
                .tracking(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                        .stroke(Color.ink, lineWidth: 0.5)
                )
                .padding(.top, 28)
        }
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
