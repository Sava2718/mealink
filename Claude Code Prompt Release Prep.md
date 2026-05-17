# Claude Code 実行プロンプト: mealink リリース準備 - 認証統合と設定画面

mealinkをApp Storeに提出するために必要な認証統合・設定画面・アカウント管理機能を実装する。
コア機能はPhase 1Aで完成済み、Phase 1Bは後回し。本プロンプトは「リリースに必要な裏側」を固める。

## ゴール

このプロンプトの完了基準:
- Sign In with Apple と メール+パスワード認証が両方使える
- ログイン/サインアップ/ログアウト/パスワードリセットが動く
- 設定画面から各種機能にアクセスできる
- アカウント削除がアプリ内で完結する(App Store審査必須要件)
- 利用規約・プライバシーポリシーが表示できる

## 前提

- ターゲット: 一人暮らし若年層
- データベース: Supabase (project_id: magtuazhxjlcthhqkdsh)
- 言語/FW: SwiftUI + supabase-swift
- Phase 1A 完了済み
- DBは認証関連 ON DELETE CASCADE 設定済み(inventory含む全テーブル)

## 最初にやること: 既存コードの調査

実装に入る前に必ず確認:

1. プロジェクト全体のディレクトリ構造
2. Supabaseクライアントの初期化箇所(`SupabaseClient`のシングルトン管理方法)
3. 現状の認証実装(メール+パスワードがどう動いてるか)
4. 既存の画面遷移パターン(NavigationStack、TabView)
5. ColorやFont等の共通スタイル
6. 既存の設定画面があれば、その実装

既存実装を尊重し、新しい依存ライブラリは原則追加しない。Sign In with Apple用には Apple純正のAuthenticationServices を使う。

---

## タスク1: Sign In with Apple の統合

### 前提条件

Apple Developer Programでの設定が事前に必要:
- App ID で "Sign In with Apple" capability を有効化
- Xcode のターゲット設定で "Sign in with Apple" capability 追加
- Supabase Dashboard で Apple Provider を有効化、Service IDとSecret Keyを設定

これらの設定はMikiが事前にやっておく前提。コード側の実装に集中する。

### 実装内容

#### 1.1 AuthenticationServices のラッパー作成

```swift
// AppleSignInCoordinator.swift
import AuthenticationServices

class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private var currentNonce: String?
    private var completion: ((Result<AppleSignInResult, Error>) -> Void)?
    
    struct AppleSignInResult {
        let identityToken: String
        let nonce: String
        let email: String?
        let fullName: PersonNameComponents?
    }
    
    func signIn(completion: @escaping (Result<AppleSignInResult, Error>) -> Void) {
        self.completion = completion
        
        let nonce = randomNonceString()
        currentNonce = nonce
        
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
        
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }
    
    // Delegate methods...
    // randomNonceString, sha256 ヘルパー...
}
```

ノンス生成とSHA256のヘルパーも実装する(Apple公式のサンプルコードがあるのでそれを参考に)。

#### 1.2 Supabase との統合

```swift
// AuthService.swift に追加
extension AuthService {
    func signInWithApple() async throws {
        let coordinator = AppleSignInCoordinator()
        let result = try await withCheckedThrowingContinuation { continuation in
            coordinator.signIn { result in
                continuation.resume(with: result)
            }
        }
        
        // SupabaseにApple identity tokenを渡す
        try await supabase.auth.signInWithIdToken(
            credentials: .init(
                provider: .apple,
                idToken: result.identityToken,
                nonce: result.nonce
            )
        )
    }
}
```

#### 1.3 UI実装

サインアップ/ログイン画面に Apple のボタンを追加:

```swift
SignInWithAppleButton(.signIn) { request in
    request.requestedScopes = [.fullName, .email]
} onCompletion: { result in
    // 処理は AppleSignInCoordinator 経由でやるのが望ましいが、
    // SignInWithAppleButton 標準のクロージャでも可
}
.signInWithAppleButtonStyle(.black)
.frame(height: 50)
.cornerRadius(8)
```

### 注意点

- 初回サインアップ時のみ email と fullName が返ってくる、2回目以降はnil
- 初回情報はSupabaseのprofileテーブル(あれば)に保存しておく必要がある
- 取得した emailが "@privaterelay.appleid.com" の形式の場合はApple Private Relay経由

---

## タスク2: メール+パスワード認証の改善

### 既存実装の確認と改善

現状動いている認証フローを確認し、以下を強化:

1. **パスワード強度バリデーション**
   - 最低8文字、英数字必須
   - サインアップ時にリアルタイムバリデーション表示

2. **パスワードリセット**
   - 「パスワードを忘れた」リンクからメール送信
   - Supabaseの `auth.resetPasswordForEmail()` を使用
   - リセットメール内のリンクからアプリに戻り、新パスワード設定

3. **メール確認(任意)**
   - サインアップ後のメール確認ステップ
   - Supabase設定で `Enable email confirmations` の設定に合わせる

### UI構成

```
[認証画面の構成]

[ウェルカム画面]
   ┌──────────────────────────────┐
   │  🍳 mealink                   │
   │  一人暮らしの自炊を            │
   │  カンタンに                    │
   │                              │
   │  [🍎 Apple IDで続ける]        │
   │  [📧 メールで続ける]          │
   │                              │
   │  続行することで利用規約と     │
   │  プライバシーポリシーに       │
   │  同意したとみなされます       │
   └──────────────────────────────┘

[メール認証画面] (タブ切替)
   ┌──────────────────────────────┐
   │  [ ログイン | 新規登録 ]      │
   │                              │
   │  メールアドレス [          ]  │
   │  パスワード     [          ]  │
   │                              │
   │  [ログイン]                   │
   │                              │
   │  パスワードをお忘れですか?    │
   └──────────────────────────────┘

[パスワードリセット画面]
   ┌──────────────────────────────┐
   │  パスワードリセット            │
   │                              │
   │  登録メールアドレス [       ] │
   │                              │
   │  [リセットメールを送信]       │
   └──────────────────────────────┘
```

---

## タスク3: 設定画面の実装

### 画面構成

```
[設定]
   ┌──────────────────────────────┐
   │ アカウント                     │
   │  📧 miki@example.com          │
   │     プロバイダー: Apple ID    │
   │  🔐 パスワードを変更           │ ← メール認証ユーザーのみ
   │  🚪 ログアウト                 │
   │                              │
   │ 通知                          │
   │  🔔 通知を有効にする [ON]      │
   │  ⏰ 賞味期限通知   [ON]        │
   │      通知時刻: 9:00            │
   │  🍱 作り置きリマインダー [ON]  │
   │  📝 食事記録リマインダー [OFF] │
   │      通知時刻: 21:00           │
   │                              │
   │ アプリ設定                    │
   │  🌙 ダークモード   [自動]      │
   │  👤 デフォルト人数 [2人前]     │
   │  📅 作り置き賞味期限 [3日]     │
   │                              │
   │ サポート                      │
   │  📖 使い方ガイド               │
   │  💬 お問い合わせ               │
   │  ⭐ App Storeで評価する        │
   │                              │
   │ 情報                          │
   │  📄 利用規約                   │
   │  🔒 プライバシーポリシー       │
   │  📚 オープンソースライセンス   │
   │  ℹ️ バージョン 1.0.0           │
   │                              │
   │ ⚠️ アカウントを削除             │
   └──────────────────────────────┘
```

### 各セクションの実装

#### 3.1 アカウントセクション

```swift
struct AccountSection: View {
    @ObservedObject var auth: AuthService
    
    var body: some View {
        Section("アカウント") {
            HStack {
                Image(systemName: "envelope.fill")
                Text(auth.currentUser?.email ?? "")
            }
            
            // プロバイダー表示
            if let provider = auth.currentProvider {
                HStack {
                    Image(systemName: providerIcon(provider))
                    Text("プロバイダー: \(providerLabel(provider))")
                        .foregroundStyle(.secondary)
                }
            }
            
            // メール認証ユーザーのみパスワード変更可能
            if auth.currentProvider == .email {
                NavigationLink("パスワードを変更") {
                    ChangePasswordView()
                }
            }
            
            Button("ログアウト", role: .destructive) {
                Task { await auth.signOut() }
            }
        }
    }
}
```

#### 3.2 通知セクション

UserDefaults または専用テーブルで設定を永続化。
通知の実装には UNUserNotificationCenter を使用。

```swift
struct NotificationSection: View {
    @AppStorage("notification_enabled") var notificationEnabled = true
    @AppStorage("expiry_notification_enabled") var expiryNotifEnabled = true
    @AppStorage("expiry_notification_hour") var expiryNotifHour = 9
    @AppStorage("leftover_reminder_enabled") var leftoverReminderEnabled = true
    @AppStorage("meal_reminder_enabled") var mealReminderEnabled = false
    @AppStorage("meal_reminder_hour") var mealReminderHour = 21
    
    var body: some View {
        Section("通知") {
            Toggle("通知を有効にする", isOn: $notificationEnabled)
                .onChange(of: notificationEnabled) { _, newValue in
                    if newValue {
                        requestNotificationPermission()
                    }
                }
            
            if notificationEnabled {
                Toggle("賞味期限通知", isOn: $expiryNotifEnabled)
                Toggle("作り置きリマインダー", isOn: $leftoverReminderEnabled)
                Toggle("食事記録リマインダー", isOn: $mealReminderEnabled)
            }
        }
    }
}
```

通知のスケジューリングは別途 NotificationManager クラスで管理。**Phase 1A段階では通知のON/OFFスイッチだけ用意し、実際の通知スケジュールはPhase 2で実装**。スイッチが切り替わった時点でローカル通知の登録/解除を呼べる構造だけ準備しておく。

#### 3.3 アプリ設定セクション

```swift
struct AppSettingsSection: View {
    @AppStorage("color_scheme") var colorScheme = "auto"  // auto/light/dark
    @AppStorage("default_servings") var defaultServings = 2
    @AppStorage("leftover_default_days") var leftoverDefaultDays = 3
    
    var body: some View {
        Section("アプリ設定") {
            Picker("ダークモード", selection: $colorScheme) {
                Text("自動").tag("auto")
                Text("ライト").tag("light")
                Text("ダーク").tag("dark")
            }
            
            Stepper("デフォルト人数: \(defaultServings)人前",
                    value: $defaultServings, in: 1...4)
            
            Stepper("作り置き賞味期限: \(leftoverDefaultDays)日",
                    value: $leftoverDefaultDays, in: 1...7)
        }
    }
}
```

ダークモード切替はアプリ全体に反映: `preferredColorScheme` modifier をルートViewに適用。

#### 3.4 サポートセクション

```swift
Section("サポート") {
    NavigationLink("使い方ガイド") {
        UserGuideView()  // 簡単なオンボーディング画面
    }
    
    Button("お問い合わせ") {
        // mailto: リンクで標準メールアプリを開く
        if let url = URL(string: "mailto:support@mealink.example?subject=mealinkについて") {
            UIApplication.shared.open(url)
        }
    }
    
    Button("App Storeで評価する") {
        // App Storeのアプリページに遷移
        // リリース後に正しいURLを設定
        if let url = URL(string: "https://apps.apple.com/app/idXXXXXXX?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
}
```

#### 3.5 情報セクション

利用規約とプライバシーポリシーは:
- アプリ内にMarkdownファイルを同梱して表示
- または、Webページ(運営者のサイト)をWKWebViewで表示

おすすめはアプリ内同梱。Markdown表示用のViewを作る。

```swift
struct LegalDocumentView: View {
    let title: String
    let resourceName: String  // "terms_of_service" or "privacy_policy"
    
    @State private var content: String = ""
    
    var body: some View {
        ScrollView {
            Text(.init(content))  // Markdownレンダリング
                .padding()
        }
        .navigationTitle(title)
        .task {
            if let url = Bundle.main.url(forResource: resourceName, withExtension: "md"),
               let text = try? String(contentsOf: url, encoding: .utf8) {
                content = text
            }
        }
    }
}
```

`mealink_terms_of_service.md` と `mealink_privacy_policy.md` をプロジェクトに追加してbundleから読む。

バージョン表示:
```swift
Text("バージョン \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")")
```

---

## タスク4: アカウント削除機能 (App Store審査必須)

### 重要性

2022年6月以降、App Storeで「アプリ内でアカウント作成できる」アプリは「**アプリ内でアカウント削除もできる**」必要があり、これを満たさないと審査で却下される。

### 実装内容

#### 4.1 削除確認フロー

```
[設定 → アカウントを削除]
    ↓
[警告画面 1]
   ┌──────────────────────────────┐
   │  ⚠️ アカウントの削除          │
   │                              │
   │  アカウントを削除すると、     │
   │  以下のデータが永久に         │
   │  消えます:                    │
   │                              │
   │  - すべての食材在庫           │
   │  - お気に入りレシピ           │
   │  - 食事記録                   │
   │  - 作り置き在庫               │
   │  - 調理イベント(マイレシピ)   │
   │                              │
   │  この操作は取り消せません。   │
   │                              │
   │  [削除を続ける] [キャンセル]  │
   └──────────────────────────────┘
    ↓
[再認証画面]
   ┌──────────────────────────────┐
   │  本人確認のため、              │
   │  再度ログインしてください     │
   │                              │
   │  [Apple認証] or [パスワード入力]│
   └──────────────────────────────┘
    ↓
[最終確認]
   ┌──────────────────────────────┐
   │  本当に削除しますか?          │
   │                              │
   │  [完全に削除する] [キャンセル]│
   └──────────────────────────────┘
    ↓
[削除実行]
  - Supabase の auth.admin.deleteUser API呼び出し
  - CASCADE で関連データ自動削除
  - サインアウト
  - ウェルカム画面へ
```

#### 4.2 Supabaseでの削除実装

`supabase-swift` のクライアント側からは直接 `auth.admin.deleteUser` は呼べない(service_role keyが必要)ため、Supabase Edge Functionで実装する。

```typescript
// supabase/functions/delete-user/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

serve(async (req) => {
  try {
    // ユーザーJWTからuser_idを取得
    const authHeader = req.headers.get('Authorization')!
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: authHeader } } }
    )
    
    const { data: { user } } = await supabaseClient.auth.getUser()
    if (!user) throw new Error('Not authenticated')
    
    // admin clientでユーザー削除(CASCADE)
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
    )
    
    const { error } = await supabaseAdmin.auth.admin.deleteUser(user.id)
    if (error) throw error
    
    return new Response(JSON.stringify({ success: true }), {
      headers: { 'Content-Type': 'application/json' }
    })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' }
    })
  }
})
```

iOS側からはこの Edge Function を呼び出すだけ:

```swift
func deleteAccount() async throws {
    let response: DeleteResponse = try await supabase.functions
        .invoke("delete-user")
    
    if response.success {
        try await supabase.auth.signOut()
        // ウェルカム画面に遷移
    }
}
```

**注意**: Edge Functionのデプロイが必要。Mikiが事前に `supabase functions deploy delete-user` を実行する。

---

## タスク5: ログアウト機能

シンプルな実装:

```swift
func signOut() async throws {
    try await supabase.auth.signOut()
    // ローカルのState/UserDefaultsをクリア
    // ウェルカム画面に遷移
}
```

設定画面の「ログアウト」ボタンから呼ぶ。確認ダイアログを挟む:

```swift
Button("ログアウト", role: .destructive) {
    showSignOutConfirm = true
}
.confirmationDialog(
    "ログアウトしますか?",
    isPresented: $showSignOutConfirm
) {
    Button("ログアウト", role: .destructive) {
        Task { await auth.signOut() }
    }
}
```

---

## タスク6: パスワード変更画面 (メール認証ユーザー向け)

```
[パスワード変更]
   ┌──────────────────────────────┐
   │  現在のパスワード [          ]│
   │  新しいパスワード [          ]│
   │  確認入力        [          ]│
   │                              │
   │  ・8文字以上                  │
   │  ・英数字を含む              │
   │                              │
   │  [変更を保存]                 │
   └──────────────────────────────┘
```

実装:

```swift
func changePassword(current: String, new: String) async throws {
    // 1. 現在のパスワードでサインインを試みて確認
    guard let email = supabase.auth.currentUser?.email else {
        throw AuthError.notSignedIn
    }
    
    try await supabase.auth.signIn(email: email, password: current)
    
    // 2. 新パスワードに更新
    try await supabase.auth.update(
        user: UserAttributes(password: new)
    )
}
```

---

## タスク7: ウェルカム画面と初回オンボーディング

### ウェルカム画面 (未ログイン時)

サインアップ/ログインへの導線。アプリの簡単な紹介。

```swift
struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 16) {
                Image("logo")  // mealinkロゴ
                    .resizable()
                    .frame(width: 100, height: 100)
                
                Text("mealink")
                    .font(.largeTitle.bold())
                
                Text("一人暮らしの自炊を\nもっとカンタンに")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            VStack(spacing: 12) {
                SignInWithAppleButton(.continue) { ... } onCompletion: { ... }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                
                Button {
                    // メール認証画面へ
                } label: {
                    HStack {
                        Image(systemName: "envelope.fill")
                        Text("メールで続ける")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color(.systemGray6))
                    .foregroundStyle(.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(.horizontal)
            
            Text("続行することで[利用規約](terms)と\n[プライバシーポリシー](privacy)に同意したとみなされます")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.bottom)
        }
    }
}
```

### オンボーディング (初回ログイン後、任意)

Phase 1Bリリース時には省略可能。ウェルカム画面後にメイン画面に直接遷移してOK。

---

## タスク8: 認証状態の管理 (AuthService)

```swift
@MainActor
class AuthService: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    @Published var currentProvider: AuthProvider?
    
    enum AuthProvider {
        case email
        case apple
    }
    
    init() {
        Task { await observeAuthState() }
    }
    
    func observeAuthState() async {
        for await change in supabase.auth.authStateChanges {
            self.currentUser = change.session?.user
            self.isAuthenticated = change.session != nil
            self.currentProvider = detectProvider(from: change.session?.user)
        }
    }
    
    func signInWithEmail(email: String, password: String) async throws { ... }
    func signUpWithEmail(email: String, password: String) async throws { ... }
    func signInWithApple() async throws { ... }
    func signOut() async throws { ... }
    func resetPassword(email: String) async throws { ... }
    func deleteAccount() async throws { ... }
}
```

ルートViewで AuthService の状態に応じてWelcome/MainTabを切り替え:

```swift
@main
struct mealinkApp: App {
    @StateObject var auth = AuthService()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isAuthenticated {
                    MainTabView()
                } else {
                    WelcomeView()
                }
            }
            .environmentObject(auth)
        }
    }
}
```

---

## タスク9: 法務系ドキュメントのアプリ内バンドル

### ファイル追加

以下の2ファイルをXcodeプロジェクトに追加:
- `terms_of_service.md`
- `privacy_policy.md`

これらのファイルは別途提供される(`mealink_terms_of_service.md`、`mealink_privacy_policy.md`)。

**重要**: ドキュメント内の `[運営者名]`、`[連絡先メールアドレス]` のプレースホルダーをMikiの情報で置き換えてからbundleに含める。

### 表示画面

```swift
struct LegalDocumentView: View {
    let title: String
    let resourceName: String
    
    @State private var content: String = ""
    
    var body: some View {
        ScrollView {
            if let attributed = try? AttributedString(markdown: content) {
                Text(attributed)
                    .padding()
                    .textSelection(.enabled)
            } else {
                Text(content)
                    .padding()
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            loadContent()
        }
    }
    
    private func loadContent() {
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            content = "ドキュメントを読み込めませんでした"
            return
        }
        content = text
    }
}
```

---

## 動作確認

実装完了後、以下を確認:

### 認証フロー
- [ ] 初回起動でウェルカム画面が表示される
- [ ] Apple IDボタンでサインインできる
- [ ] メールアドレスで新規登録できる
- [ ] メールアドレスでログインできる
- [ ] 弱いパスワードでサインアップしようとするとバリデーションエラー
- [ ] パスワードリセットメールが届く
- [ ] パスワードリセット後、新パスワードでログインできる

### 設定画面
- [ ] 設定画面にアクセスでき、アカウント情報が表示される
- [ ] ログアウトすると、ウェルカム画面に戻る
- [ ] メール認証ユーザーはパスワード変更ができる
- [ ] Apple認証ユーザーはパスワード変更ボタンが表示されない
- [ ] ダークモード切替がアプリ全体に反映される
- [ ] デフォルト人数等の設定が永続化される

### アカウント削除
- [ ] 設定画面から「アカウントを削除」できる
- [ ] 削除前の警告と再認証が機能する
- [ ] 削除後、ユーザーデータがDBから消える(CASCADE)
- [ ] 削除後、ウェルカム画面に戻る

### 法務系
- [ ] 利用規約が設定画面から閲覧できる
- [ ] プライバシーポリシーが設定画面から閲覧できる
- [ ] Markdownがちゃんとレンダリングされる

### バージョン情報
- [ ] バージョン番号が正しく表示される

## 進め方の推奨

1. **タスク8 (AuthService)** を先に実装 — 認証状態の基盤
2. **タスク7 (ウェルカム画面)** — 認証されてない時の入り口
3. **タスク2 (メール認証)** — 既存改善、まず動く形に
4. **タスク1 (Apple Sign In)** — Apple Developer Programの設定が必要
5. **タスク3 (設定画面)** — 各セクションを順次実装
6. **タスク6 (パスワード変更)**
7. **タスク5 (ログアウト)**
8. **タスク4 (アカウント削除)** — Edge Functionのデプロイが必要
9. **タスク9 (法務系)** — ドキュメントをbundleに追加

### 重要な設計指針

- **既存実装を尊重**: AuthService等が既にあれば、それを拡張
- **State管理は最小限**: AuthService は @EnvironmentObject で全体共有
- **エラーハンドリング**: 認証エラーはユーザーフレンドリーに表示(Alert推奨)
- **App Store審査を意識**: アカウント削除は審査で必ずチェックされる、必ず動くこと
- **詰まったら止まって質問**: 特にApple Developer Programの設定や Edge Function周りは要相談

### Mikiの事前準備が必要なもの

Claude Codeに任せる前に、Miki側で:
- [ ] Apple Developer Programで Sign In with Apple capability の有効化
- [ ] Supabase Dashboard で Apple Provider の有効化、Service IDとSecret Keyの設定
- [ ] 利用規約・プライバシーポリシーの `[運営者名]`、`[連絡先メールアドレス]` を実際の情報に置換
- [ ] Supabase Edge Function `delete-user` のデプロイ
- [ ] Xcodeのターゲット設定で "Sign in with Apple" capability 追加

これらが揃わないと、Claude Codeが進めても動作確認できない。

---

## 補足: 本番リリース前の最終チェックリスト

このプロンプト完了後、本番リリース前に以下を確認:

- [ ] App Store Connect に新規アプリを登録
- [ ] アプリのアイコン、スクリーンショット準備
- [ ] アプリ説明文、キーワード、サブタイトル設定
- [ ] プライバシー詳細(App Privacy)を App Store Connect で入力
- [ ] テストフライト配信、Mikiの友人知人にテスト依頼
- [ ] 本番DBを別Supabaseプロジェクトに分けるか、現行を本番化するか判断
- [ ] バックアップ体制の確認(Supabaseの自動バックアップ)
- [ ] サポート用メールアドレスの準備
- [ ] (任意) ランディングページの準備
