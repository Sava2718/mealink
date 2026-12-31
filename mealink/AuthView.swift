import SwiftUI
import Combine

// MARK: - Auth View

struct AuthView: View {
    @EnvironmentObject private var authService: AuthService
    @State private var mode: AuthScreenMode = .welcome
    @State private var errorMessage: String?
    @State private var isAppleLoading = false

    var body: some View {
        ZStack {
            Color.bg.ignoresSafeArea()

            switch mode {
            case .welcome:
                WelcomeAuthView(
                    errorMessage: errorMessage,
                    isAppleLoading: isAppleLoading,
                    onApple: {
                        Task { await signInWithApple() }
                    },
                    onEmail: {
                        errorMessage = nil
                        mode = .email
                    }
                )
            case .email:
                EmailAuthView(
                    onBack: {
                        errorMessage = nil
                        mode = .welcome
                    },
                    onReset: {
                        errorMessage = nil
                        mode = .reset
                    }
                )
            case .reset:
                PasswordResetView(
                    onBack: {
                        errorMessage = nil
                        mode = .email
                    }
                )
            }
        }
        .environmentObject(authService)
    }

    private func signInWithApple() async {
        isAppleLoading = true
        errorMessage = nil
        defer { isAppleLoading = false }

        do {
            try await authService.signInWithApple()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private enum AuthScreenMode {
    case welcome
    case email
    case reset
}

// MARK: - Welcome

private struct WelcomeAuthView: View {
    let errorMessage: String?
    let isAppleLoading: Bool
    let onApple: () -> Void
    let onEmail: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 40)

            VStack(alignment: .leading, spacing: 0) {
                EyebrowText(text: "Welcome")

                Text("MEALINK")
                    .font(.custom("HiraMinProN-W6", size: 48))
                    .foregroundStyle(Color.ink)
                    .tracking(1.8)
                    .padding(.top, 12)

                Text("一人暮らしの自炊を\nもっとカンタンに。")
                    .font(.custom("HiraMinProN-W3", size: 18))
                    .foregroundStyle(Color.ink)
                    .lineSpacing(8)
                    .padding(.top, 12)

                Text("冷蔵庫の中身、今日作る料理、食事の記録までひとつにまとめます。")
                    .font(.custom("HiraMinProN-W3", size: 13))
                    .foregroundStyle(Color.sub)
                    .lineSpacing(6)
                    .padding(.top, 18)
            }

            Spacer()

            VStack(spacing: 12) {
                Button(action: onApple) {
                    HStack(spacing: 10) {
                        if isAppleLoading {
                            ProgressView()
                                .tint(Color.bg)
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "apple.logo")
                                .font(.system(size: 16, weight: .medium))
                        }
                        Text("Apple IDで続ける")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isAppleLoading)

                Button(action: onEmail) {
                    HStack(spacing: 10) {
                        Image(systemName: "envelope")
                            .font(.system(size: 15, weight: .light))
                        Text("メールで続ける")
                    }
                }
                .buttonStyle(GhostButtonStyle())
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(Typography.caption)
                    .foregroundStyle(Color.clay)
                    .padding(.top, 14)
            }

            LegalConsentText()
                .padding(.top, 18)
                .padding(.bottom, 26)
        }
        .padding(.horizontal, 32)
    }
}

// MARK: - Legal Consent

/// 登録前に読めるよう、文中の「利用規約」「プライバシーポリシー」をタップで開けるようにする
private struct LegalConsentText: View {
    @State private var openedDocument: LegalDocument?

    private enum LegalDocument: String, Identifiable {
        case terms
        case privacy

        var id: String { rawValue }

        var title: String {
            switch self {
            case .terms:   return "利用規約"
            case .privacy: return "プライバシーポリシー"
            }
        }

        var resourceName: String {
            switch self {
            case .terms:   return "terms_of_service"
            case .privacy: return "privacy_policy"
            }
        }
    }

    var body: some View {
        Text(consentText)
            .font(.system(size: 12))
            .foregroundStyle(Color.sub)
            .tint(Color.ink)
            .lineSpacing(5)
            .environment(\.openURL, OpenURLAction { url in
                guard let host = url.host, let document = LegalDocument(rawValue: host) else {
                    return .systemAction
                }
                openedDocument = document
                return .handled
            })
            .sheet(item: $openedDocument) { document in
                LegalDocumentView(title: document.title, resourceName: document.resourceName)
            }
    }

    private var consentText: AttributedString {
        AttributedString("続行することで、") + link(to: .terms) + AttributedString("と")
            + link(to: .privacy) + AttributedString("に同意したものとみなされます。")
    }

    private func link(to document: LegalDocument) -> AttributedString {
        var text = AttributedString(document.title)
        text.link = URL(string: "mealink-legal://\(document.rawValue)")
        text.underlineStyle = .single
        return text
    }
}

// MARK: - Email Auth

private struct EmailAuthView: View {
    let onBack: () -> Void
    let onReset: () -> Void

    @EnvironmentObject private var authService: AuthService
    @State private var mode: EmailAuthMode = .signIn
    @State private var signInEmail = ""
    @State private var signInPassword = ""
    @State private var signUpEmail = ""
    @State private var signUpPassword = ""
    @State private var signUpConfirmation = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var infoMessage: String?
    @FocusState private var focusedField: Field?

    private enum Field {
        case email
        case password
        case confirmation
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                segmentedMode
                    .padding(.top, 26)

                VStack(alignment: .leading, spacing: 18) {
                    AuthTextField(
                        title: "Email address",
                        placeholder: "you@example.com",
                        text: emailBinding,
                        isSecure: false
                    )
                    .focused($focusedField, equals: .email)

                    AuthTextField(
                        title: "Password",
                        placeholder: "8文字以上",
                        text: passwordBinding,
                        isSecure: true
                    )
                    .focused($focusedField, equals: .password)

                    if mode == .signUp {
                        AuthTextField(
                            title: "Confirm password",
                            placeholder: "もう一度入力",
                            text: $signUpConfirmation,
                            isSecure: true
                        )
                        .focused($focusedField, equals: .confirmation)

                        passwordValidation
                    }
                }
                .padding(.top, 28)

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .lineSpacing(4)
                        .padding(.top, 14)
                }

                if let infoMessage {
                    Text(infoMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.sage)
                        .lineSpacing(4)
                        .padding(.top, 14)
                }

                Button {
                    focusedField = nil
                    Task { await submit() }
                } label: {
                    HStack(spacing: 8) {
                        if isLoading {
                            ProgressView()
                                .tint(Color.bg)
                                .scaleEffect(0.8)
                        }
                        Text(mode == .signIn ? "ログイン" : "新規登録")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isLoading || !canSubmit)
                .opacity(canSubmit ? 1 : 0.45)
                .padding(.top, 28)

                if mode == .signIn {
                    Button("パスワードをお忘れですか？") {
                        onReset()
                    }
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.ink)
                    .buttonStyle(.plain)
                    .padding(.top, 18)
                }
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 24)
        }
        .onDisappear {
            clearAllCredentials()
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            Button(action: onBack) {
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

            VStack(alignment: .leading, spacing: 4) {
                EyebrowText(text: "Email")
                Text("メールで続ける")
                    .font(.custom("HiraMinProN-W6", size: 26))
                    .foregroundStyle(Color.ink)
            }
        }
    }

    private var segmentedMode: some View {
        HStack(spacing: 0) {
            ForEach(EmailAuthMode.allCases, id: \.self) { item in
                Button {
                    guard mode != item else { return }
                    clearAllCredentials()
                    mode = item
                    errorMessage = nil
                    infoMessage = nil
                } label: {
                    Text(item.title)
                        .font(Typography.captionSemibold)
                        .foregroundStyle(mode == item ? Color.bg : Color.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(mode == item ? Color.ink : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.ink, lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
    }

    private var passwordValidation: some View {
        VStack(alignment: .leading, spacing: 7) {
            ValidationRow(text: "8文字以上", isValid: signUpPassword.count >= 8)
            ValidationRow(text: "英字を含む", isValid: signUpPassword.rangeOfCharacter(from: .letters) != nil)
            ValidationRow(text: "数字を含む", isValid: signUpPassword.rangeOfCharacter(from: .decimalDigits) != nil)
            ValidationRow(text: "確認入力が一致", isValid: !signUpConfirmation.isEmpty && signUpPassword == signUpConfirmation)
        }
    }

    private var emailBinding: Binding<String> {
        Binding(
            get: { mode == .signIn ? signInEmail : signUpEmail },
            set: { mode == .signIn ? (signInEmail = $0) : (signUpEmail = $0) }
        )
    }

    private var passwordBinding: Binding<String> {
        Binding(
            get: { mode == .signIn ? signInPassword : signUpPassword },
            set: { mode == .signIn ? (signInPassword = $0) : (signUpPassword = $0) }
        )
    }

    private var canSubmit: Bool {
        let currentEmail = mode == .signIn ? signInEmail : signUpEmail
        let currentPassword = mode == .signIn ? signInPassword : signUpPassword
        let validEmail = currentEmail.contains("@") && currentEmail.contains(".")
        guard validEmail, !currentPassword.isEmpty else { return false }
        if mode == .signUp {
            return AuthService.isStrongPassword(signUpPassword) && signUpPassword == signUpConfirmation
        }
        return true
    }

    private func submit() async {
        isLoading = true
        errorMessage = nil
        infoMessage = nil
        defer { isLoading = false }

        do {
            switch mode {
            case .signIn:
                try await authService.signInWithEmail(email: signInEmail, password: signInPassword)
            case .signUp:
                try await authService.signUpWithEmail(email: signUpEmail, password: signUpPassword)
                infoMessage = "確認メールが届いている場合は、メール内のリンクを開いてください。"
            }
        } catch {
            errorMessage = friendlyAuthError(error, mode: mode)
        }
    }

    private func friendlyAuthError(_ error: Error, mode: EmailAuthMode) -> String {
        if let authError = error as? AuthError {
            return authError.localizedDescription
        }
        let raw = error.localizedDescription.lowercased()
        if raw.contains("invalid login credentials") || raw.contains("invalid_credentials") || raw.contains("email not confirmed") {
            return "メールアドレスまたはパスワードが違います"
        }
        if raw.contains("user already registered") || raw.contains("already been registered") {
            return "このメールアドレスはすでに登録されています"
        }
        if raw.contains("rate limit") || raw.contains("too many requests") {
            return "しばらく時間をおいてから再度お試しください"
        }
        if raw.contains("network") || raw.contains("connection") || raw.contains("offline") {
            return "ネットワークに接続できません。通信状況を確認してください"
        }
        return mode == .signIn
            ? "ログインに失敗しました。もう一度お試しください"
            : "登録に失敗しました。もう一度お試しください"
    }

    private func clearAllCredentials() {
        focusedField = nil
        signInEmail = ""
        signInPassword = ""
        signUpEmail = ""
        signUpPassword = ""
        signUpConfirmation = ""
    }
}

private enum EmailAuthMode: CaseIterable {
    case signIn
    case signUp

    var title: String {
        switch self {
        case .signIn:
            return "ログイン"
        case .signUp:
            return "新規登録"
        }
    }
}

private struct AuthTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let isSecure: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            EyebrowText(text: title)

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .font(.system(size: 16))
            .foregroundStyle(Color.ink)
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.hairlineStrong)
                    .frame(height: 0.5)
            }
        }
    }
}

private struct ValidationRow: View {
    let text: String
    let isValid: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isValid ? "checkmark.circle" : "circle")
                .font(.system(size: 12, weight: .light))
                .foregroundStyle(isValid ? Color.sage : Color.muted)
            Text(text)
                .font(Typography.caption)
                .foregroundStyle(isValid ? Color.sage : Color.muted)
        }
    }
}

// MARK: - Password Reset

private struct PasswordResetView: View {
    let onBack: () -> Void

    @EnvironmentObject private var authService: AuthService
    @State private var email = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var sent = false
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 14) {
                Button(action: onBack) {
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

                VStack(alignment: .leading, spacing: 4) {
                    EyebrowText(text: "Reset password")
                    Text("パスワードリセット")
                        .font(.custom("HiraMinProN-W6", size: 26))
                        .foregroundStyle(Color.ink)
                }
            }

            Text("登録済みのメールアドレスに、パスワード再設定用のリンクを送ります。")
                .font(.custom("HiraMinProN-W3", size: 13))
                .foregroundStyle(Color.sub)
                .lineSpacing(6)
                .padding(.top, 24)

            AuthTextField(
                title: "Email address",
                placeholder: "you@example.com",
                text: $email,
                isSecure: false
            )
            .focused($isFocused)
            .padding(.top, 26)

            if let errorMessage {
                Text(errorMessage)
                    .font(Typography.caption)
                    .foregroundStyle(Color.clay)
                    .lineSpacing(4)
                    .padding(.top, 14)
            }

            if sent {
                Text("リセットメールを送信しました。メール内のリンクを開いてください。")
                    .font(Typography.caption)
                    .foregroundStyle(Color.sage)
                    .lineSpacing(4)
                    .padding(.top, 14)
            }

            Button {
                isFocused = false
                Task { await sendReset() }
            } label: {
                HStack(spacing: 8) {
                    if isLoading {
                        ProgressView()
                            .tint(Color.bg)
                            .scaleEffect(0.8)
                    }
                    Text("リセットメールを送信")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(isLoading || !email.contains("@"))
            .opacity(email.contains("@") ? 1 : 0.45)
            .padding(.top, 28)

            Spacer()
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 24)
    }

    private func sendReset() async {
        isLoading = true
        errorMessage = nil
        sent = false
        defer { isLoading = false }

        do {
            try await authService.resetPassword(email: email)
            sent = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - New Password After Reset

struct NewPasswordAfterResetView: View {
    @EnvironmentObject private var authService: AuthService
    @State private var password = ""
    @State private var confirmation = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @FocusState private var focusedField: Field?

    private enum Field { case password, confirmation }

    var body: some View {
        ZStack {
            Color.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: 40)

                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Reset password")
                    Text("新しいパスワードを\n設定してください")
                        .font(.custom("HiraMinProN-W6", size: 32))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(6)
                        .padding(.top, 12)
                    Text("パスワードリセットリンクから開きました。新しいパスワードを入力してください。")
                        .font(.custom("HiraMinProN-W3", size: 13))
                        .foregroundStyle(Color.sub)
                        .lineSpacing(6)
                        .padding(.top, 14)
                }

                VStack(alignment: .leading, spacing: 18) {
                    AuthTextField(
                        title: "New password",
                        placeholder: "8文字以上",
                        text: $password,
                        isSecure: true
                    )
                    .focused($focusedField, equals: .password)

                    AuthTextField(
                        title: "Confirm password",
                        placeholder: "もう一度入力",
                        text: $confirmation,
                        isSecure: true
                    )
                    .focused($focusedField, equals: .confirmation)

                    VStack(alignment: .leading, spacing: 7) {
                        ValidationRow(text: "8文字以上", isValid: password.count >= 8)
                        ValidationRow(text: "英字を含む", isValid: password.rangeOfCharacter(from: .letters) != nil)
                        ValidationRow(text: "数字を含む", isValid: password.rangeOfCharacter(from: .decimalDigits) != nil)
                        ValidationRow(text: "確認入力が一致", isValid: !confirmation.isEmpty && password == confirmation)
                    }
                }
                .padding(.top, 32)

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .lineSpacing(4)
                        .padding(.top, 14)
                }

                Button {
                    focusedField = nil
                    Task { await save() }
                } label: {
                    HStack(spacing: 8) {
                        if isLoading {
                            ProgressView().tint(Color.bg).scaleEffect(0.8)
                        }
                        Text("パスワードを設定する")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isLoading || !canSubmit)
                .opacity(canSubmit ? 1 : 0.45)
                .padding(.top, 28)

                Spacer()
            }
            .padding(.horizontal, 32)
        }
    }

    private var canSubmit: Bool {
        AuthService.isStrongPassword(password) && password == confirmation
    }

    private func save() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await authService.setNewPassword(password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
