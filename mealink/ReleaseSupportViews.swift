import SwiftUI

struct ChangePasswordView: View {
    @EnvironmentObject private var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmation = ""
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SettingsBackHeader(title: "パスワード変更", eyebrow: "Password", onBack: { dismiss() })

                VStack(alignment: .leading, spacing: 18) {
                    ReleaseSecureField(title: "Current password", placeholder: "現在のパスワード", text: $currentPassword)
                    ReleaseSecureField(title: "New password", placeholder: "新しいパスワード", text: $newPassword)
                    ReleaseSecureField(title: "Confirm password", placeholder: "確認入力", text: $confirmation)

                    VStack(alignment: .leading, spacing: 7) {
                        ReleaseValidationRow(text: "8文字以上", isValid: newPassword.count >= 8)
                        ReleaseValidationRow(text: "英字を含む", isValid: newPassword.rangeOfCharacter(from: .letters) != nil)
                        ReleaseValidationRow(text: "数字を含む", isValid: newPassword.rangeOfCharacter(from: .decimalDigits) != nil)
                        ReleaseValidationRow(text: "確認入力が一致", isValid: !confirmation.isEmpty && newPassword == confirmation)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .padding(.horizontal, 22)
                        .padding(.top, 16)
                }

                if let successMessage {
                    Text(successMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.sage)
                        .padding(.horizontal, 22)
                        .padding(.top, 16)
                }

                Button {
                    Task { await save() }
                } label: {
                    if isSaving {
                        ProgressView().tint(Color.bg)
                    } else {
                        Text("変更を保存")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isSaving || !canSave)
                .opacity(canSave ? 1 : 0.45)
                .padding(.horizontal, 22)
                .padding(.top, 28)
            }
            .padding(.bottom, 90)
        }
        .background(Color.bg)
        .navigationBarHidden(true)
    }

    private var canSave: Bool {
        !currentPassword.isEmpty
            && AuthService.isStrongPassword(newPassword)
            && newPassword == confirmation
    }

    private func save() async {
        isSaving = true
        errorMessage = nil
        successMessage = nil
        defer { isSaving = false }

        do {
            try await authService.changePassword(
                currentPassword: currentPassword,
                newPassword: newPassword,
                confirmation: confirmation
            )
            successMessage = "パスワードを変更しました"
            currentPassword = ""
            newPassword = ""
            confirmation = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct DeleteAccountView: View {
    @EnvironmentObject private var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var step: DeleteStep = .warning
    @State private var confirmationText = ""
    @State private var isDeleting = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SettingsBackHeader(title: "アカウントの削除", eyebrow: "Delete account", onBack: { dismiss() })

                VStack(alignment: .leading, spacing: 18) {
                    if step == .warning {
                        warningContent
                    } else {
                        finalContent
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .padding(.horizontal, 22)
                        .padding(.top, 16)
                }
            }
            .padding(.bottom, 90)
        }
        .background(Color.bg)
        .navigationBarHidden(true)
    }

    private var warningContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("アカウントを削除すると、以下のデータが永久に削除されます。")
                .font(.custom("HiraMinProN-W3", size: 15))
                .foregroundStyle(Color.ink)
                .lineSpacing(6)

            VStack(alignment: .leading, spacing: 10) {
                DeleteWarningRow(text: "すべての食材在庫")
                DeleteWarningRow(text: "お気に入りレシピ")
                DeleteWarningRow(text: "食事記録")
                DeleteWarningRow(text: "作り置き在庫")
                DeleteWarningRow(text: "調理イベント・マイレシピ")
            }
            .padding(16)
            .background(Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
            )

            Button("削除を続ける") {
                step = .final
            }
            .buttonStyle(DangerButtonStyle())

            Button("キャンセル") {
                dismiss()
            }
            .buttonStyle(GhostButtonStyle())
        }
    }

    private var finalContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("完全に削除するには、下に「DELETE」と入力してください。この操作は取り消せません。")
                .font(.custom("HiraMinProN-W3", size: 15))
                .foregroundStyle(Color.ink)
                .lineSpacing(6)

            TextField("DELETE", text: $confirmationText)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .font(.system(size: 16))
                .foregroundStyle(Color.ink)
                .padding(.vertical, 10)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                }

            Button {
                Task { await deleteAccount() }
            } label: {
                if isDeleting {
                    ProgressView().tint(Color.clay)
                } else {
                    Text("完全に削除する")
                }
            }
            .buttonStyle(DangerButtonStyle())
            .disabled(isDeleting || confirmationText != "DELETE")
            .opacity(confirmationText == "DELETE" ? 1 : 0.45)

            Button("戻る") {
                step = .warning
                errorMessage = nil
            }
            .buttonStyle(GhostButtonStyle())
        }
    }

    private func deleteAccount() async {
        isDeleting = true
        errorMessage = nil
        defer { isDeleting = false }

        do {
            try await authService.deleteAccount()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private enum DeleteStep {
    case warning
    case final
}

private struct DeleteWarningRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "minus.circle")
                .font(.system(size: 13, weight: .light))
                .foregroundStyle(Color.clay)
            Text(text)
                .font(Typography.small)
                .foregroundStyle(Color.ink)
        }
    }
}

struct UserGuideView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SettingsBackHeader(title: "使い方ガイド", eyebrow: "Guide", onBack: { dismiss() })

            VStack(alignment: .leading, spacing: 16) {
                Text("実際の画面を見ながら、5つのステップで使い方を案内します。")
                    .font(.custom("HiraMinProN-W3", size: 15))
                    .foregroundStyle(Color.ink)
                    .lineSpacing(6)

                Button {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        NotificationCenter.default.post(name: .startOnboardingGuide, object: nil)
                    }
                } label: {
                    Text("ガイドを始める")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.bg)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.ink, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.top, 24)

            Spacer()
        }
        .background(Color.bg)
        .navigationBarHidden(true)
    }
}

struct LegalDocumentView: View {
    let title: String
    let resourceName: String

    @Environment(\.dismiss) private var dismiss
    @State private var content = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SettingsBackHeader(title: title, eyebrow: "Legal", onBack: { dismiss() })

                if content.isEmpty {
                    Text("ドキュメントを読み込めませんでした")
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.clay)
                        .padding(22)
                } else if let attributed = try? AttributedString(
                    markdown: content,
                    // 既定の解釈だと改行が消えて全文が1段落につながるため、改行を残す
                    options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
                ) {
                    Text(attributed)
                        .font(.custom("HiraMinProN-W3", size: 14))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(5)
                        .textSelection(.enabled)
                        .padding(22)
                } else {
                    Text(content)
                        .font(.custom("HiraMinProN-W3", size: 14))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(5)
                        .textSelection(.enabled)
                        .padding(22)
                }
            }
        }
        .background(Color.bg)
        .navigationBarHidden(true)
        .task { loadContent() }
    }

    private func loadContent() {
        guard
            let url = Bundle.main.url(forResource: resourceName, withExtension: "md"),
            let text = try? String(contentsOf: url, encoding: .utf8)
        else {
            content = ""
            return
        }
        // 見出し記号（#）はそのまま文字として出てしまうので外す
        content = text
            .components(separatedBy: "\n")
            .map { line in
                line.hasPrefix("#")
                    ? String(line.drop(while: { $0 == "#" })).trimmingCharacters(in: .whitespaces)
                    : line
            }
            .joined(separator: "\n")
    }
}

struct OpenSourceLicensesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SettingsBackHeader(title: "ライセンス", eyebrow: "Licenses", onBack: { dismiss() })
                Text("このアプリでは Supabase Swift SDK および Apple 標準フレームワークを利用しています。各ライセンスは配布元の表示に従います。")
                    .font(.custom("HiraMinProN-W3", size: 15))
                    .foregroundStyle(Color.ink)
                    .lineSpacing(6)
                    .padding(22)
            }
        }
        .background(Color.bg)
        .navigationBarHidden(true)
    }
}

private struct SettingsBackHeader: View {
    let title: String
    let eyebrow: String
    let onBack: () -> Void

    var body: some View {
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
                EyebrowText(text: eyebrow)
                Text(title)
                    .font(.custom("HiraMinProN-W6", size: 24))
                    .foregroundStyle(Color.ink)
            }
            Spacer()
        }
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .padding(.bottom, 20)
        .overlay(alignment: .bottom) { HairlineView() }
    }
}

private struct ReleaseSecureField: View {
    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            EyebrowText(text: title)
            SecureField(placeholder, text: $text)
                .font(.system(size: 16))
                .foregroundStyle(Color.ink)
                .padding(.vertical, 10)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                }
        }
    }
}

private struct ReleaseValidationRow: View {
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
