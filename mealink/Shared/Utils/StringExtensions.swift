import Foundation

/// String の拡張ユーティリティ
extension String {

    /// 文字列の正規化（空白トリム）
    /// 空の場合は "未分類" を返す
    func normalizedCuisine() -> String {
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "未分類" : trimmed
    }

    /// Optional String の正規化
    /// nil または空の場合は "未分類" を返す
    static func normalizedCuisine(_ value: String?) -> String {
        guard let value = value else { return "未分類" }
        return value.normalizedCuisine()
    }
}
