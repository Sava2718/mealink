import Foundation
import Combine
#if canImport(Supabase)
import Supabase
#endif

enum AuthError: LocalizedError {
    case clientUnavailable
    case unsupported
    case notSignedIn
    case weakPassword
    case passwordMismatch

    var errorDescription: String? {
        switch self {
        case .clientUnavailable:
            return "認証サービスに接続できません"
        case .unsupported:
            return "この環境では認証機能を利用できません"
        case .notSignedIn:
            return "ログインが必要です"
        case .weakPassword:
            return "パスワードは8文字以上で、英字と数字を含めてください"
        case .passwordMismatch:
            return "確認用パスワードが一致しません"
        }
    }
}

enum AuthProvider: String {
    case email
    case apple
    case magicLink
    case anonymous
    case unknown

    var label: String {
        switch self {
        case .email:
            return "メール"
        case .apple:
            return "Apple ID"
        case .magicLink:
            return "Magic Link"
        case .anonymous:
            return "匿名"
        case .unknown:
            return "不明"
        }
    }
}

@MainActor
final class AuthService: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var currentProvider: AuthProvider = .unknown
    @Published var pendingPasswordReset = false

#if canImport(Supabase)
    private let client: SupabaseClient?
    private var authListenerTask: Task<Void, Never>?

    init(client: SupabaseClient? = SupabaseClients.shared.client) {
        self.client = client
        refreshFromCurrentSession()
        startAuthListener()
    }

    deinit {
        authListenerTask?.cancel()
    }

    /// Magic Link をメールに送信する（onOpenURLは別ステップで処理）
    func sendMagicLink(email: String) async throws {
        guard let client else { throw AuthError.clientUnavailable }
        try await client.auth.signInWithOTP(
            email: email,
            redirectTo: URL(string: "mealink://login-callback")
        )
    }

    func signInWithEmail(email: String, password: String) async throws {
        guard let client else { throw AuthError.clientUnavailable }
        try await client.auth.signIn(
            email: email.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password
        )
        refreshFromCurrentSession()
        NotificationCenter.default.post(name: .authStateDidChange, object: nil)
    }

    func signUpWithEmail(email: String, password: String) async throws {
        guard let client else { throw AuthError.clientUnavailable }
        guard Self.isStrongPassword(password) else { throw AuthError.weakPassword }
        try await client.auth.signUp(
            email: email.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password,
            redirectTo: URL(string: "mealink://login-callback")
        )
        refreshFromCurrentSession()
        NotificationCenter.default.post(name: .authStateDidChange, object: nil)
    }

    func resetPassword(email: String) async throws {
        guard let client else { throw AuthError.clientUnavailable }
        try await client.auth.resetPasswordForEmail(
            email.trimmingCharacters(in: .whitespacesAndNewlines),
            redirectTo: URL(string: "mealink://reset-password")
        )
    }

    func signInWithApple() async throws {
        guard let client else { throw AuthError.clientUnavailable }
        let coordinator = AppleSignInCoordinator()
        let result = try await withCheckedThrowingContinuation { continuation in
            coordinator.signIn { result in
                continuation.resume(with: result)
            }
        }

        try await client.auth.signInWithIdToken(
            credentials: .init(
                provider: .apple,
                idToken: result.identityToken,
                nonce: result.nonce
            )
        )
        refreshFromCurrentSession()
        NotificationCenter.default.post(name: .authStateDidChange, object: nil)
    }

    /// パスワードリセットリンク経由でログイン後、新しいパスワードを設定する（現在のパスワード不要）
    func setNewPassword(_ newPassword: String) async throws {
        guard let client else { throw AuthError.clientUnavailable }
        guard Self.isStrongPassword(newPassword) else { throw AuthError.weakPassword }
        try await client.auth.update(user: UserAttributes(password: newPassword))
        pendingPasswordReset = false
        refreshFromCurrentSession()
    }

    func changePassword(currentPassword: String, newPassword: String, confirmation: String) async throws {
        guard let client else { throw AuthError.clientUnavailable }
        guard let email = currentUser?.email else { throw AuthError.notSignedIn }
        guard newPassword == confirmation else { throw AuthError.passwordMismatch }
        guard Self.isStrongPassword(newPassword) else { throw AuthError.weakPassword }

        try await client.auth.signIn(email: email, password: currentPassword)
        try await client.auth.update(user: UserAttributes(password: newPassword))
        refreshFromCurrentSession()
    }

    func deleteAccount() async throws {
        guard let client else { throw AuthError.clientUnavailable }
        guard currentUser != nil else { throw AuthError.notSignedIn }

        struct DeleteResponse: Decodable {
            let success: Bool?
            let error: String?
        }

        let response: DeleteResponse = try await client.functions.invoke("delete-user")
        if response.success == true {
            try? await client.auth.signOut()
            clearLocalAuthState()
        } else {
            throw NSError(
                domain: "DeleteAccount",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: response.error ?? "アカウント削除に失敗しました"]
            )
        }
    }

    /// ログアウト（セッション破棄）
    func signOut() async throws {
        guard let client else { throw AuthError.clientUnavailable }
        try await client.auth.signOut()
        clearLocalAuthState()
    }

    private func clearLocalAuthState() {
        currentUser = nil
        isAuthenticated = false
        currentProvider = .unknown
        NotificationCenter.default.post(name: .authStateDidChange, object: nil)
    }

    func logout() async throws {
        try await signOut()
    }

    func refreshFromCurrentSession() {
        let user = client?.auth.currentSession?.user
        currentUser = user
        isAuthenticated = user != nil
        currentProvider = Self.detectProvider(from: user)
    }

    private func startAuthListener() {
        guard authListenerTask == nil, let client else { return }
        authListenerTask = Task { [weak self] in
            for await state in client.auth.authStateChanges {
                await MainActor.run {
                    self?.currentUser = state.session?.user
                    self?.isAuthenticated = state.session?.user != nil
                    self?.currentProvider = Self.detectProvider(from: state.session?.user)
                    NotificationCenter.default.post(name: .authStateDidChange, object: nil)
                }
            }
        }
    }

    static func detectProvider(from user: User?) -> AuthProvider {
        guard let user else { return .unknown }
        if let provider = metadataProvider(from: user.appMetadata["provider"]?.value) {
            return provider
        }
        if user.email?.isEmpty == false {
            return .email
        }
        return .unknown
    }

    private static func metadataProvider(from value: Any?) -> AuthProvider? {
        guard let value else { return nil }
        let raw = (value as? String) ?? "\(value)"
        switch raw {
        case "email":
            return .email
        case "apple":
            return .apple
        case "anonymous":
            return .anonymous
        default:
            return raw.contains("otp") ? .magicLink : .unknown
        }
    }
#else
    private let client: Any? = nil
    init() {}
    func sendMagicLink(email: String) async throws { throw AuthError.unsupported }
    func signInWithEmail(email: String, password: String) async throws { throw AuthError.unsupported }
    func signUpWithEmail(email: String, password: String) async throws { throw AuthError.unsupported }
    func resetPassword(email: String) async throws { throw AuthError.unsupported }
    func signInWithApple() async throws { throw AuthError.unsupported }
    func setNewPassword(_ newPassword: String) async throws { throw AuthError.unsupported }
    func changePassword(currentPassword: String, newPassword: String, confirmation: String) async throws { throw AuthError.unsupported }
    func deleteAccount() async throws { throw AuthError.unsupported }
    func signOut() async throws { throw AuthError.unsupported }
    func logout() async throws { throw AuthError.unsupported }
    func refreshFromCurrentSession() {}
#endif

    static func isStrongPassword(_ password: String) -> Bool {
        guard password.count >= 8 else { return false }
        let hasLetter = password.rangeOfCharacter(from: .letters) != nil
        let hasNumber = password.rangeOfCharacter(from: .decimalDigits) != nil
        return hasLetter && hasNumber
    }
}
