import Foundation

/// 賞味期限の表示フォーマットと期限切れ判定のユーティリティ
struct ExpiryDateFormatter {

    /// 賞味期限を「今日」「明日」「あとX日」「期限切れ」形式に変換
    /// - Parameter dateString: yyyy-MM-dd 形式の日付文字列
    /// - Returns: フォーマットされた文字列
    static func formatExpiry(_ dateString: String) -> String {
        guard let date = DateFormatterUtil.toDate(dateString) else {
            return dateString
        }

        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: date)

        guard let days = components.day else {
            return dateString
        }

        switch days {
        case 0:
            return "今日"
        case 1:
            return "明日"
        case ..<0:
            return "期限切れ"
        default:
            return "あと\(days)日"
        }
    }

    /// 賞味期限が近いかどうかを判定（3日以内）
    /// - Parameter dateString: yyyy-MM-dd 形式の日付文字列
    /// - Returns: 3日以内なら true
    static func isExpiringSoon(_ dateString: String) -> Bool {
        guard let date = DateFormatterUtil.toDate(dateString) else {
            return false
        }

        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: date)

        guard let days = components.day else {
            return false
        }

        return days <= 3
    }

    /// 賞味期限が切れているかを判定
    /// - Parameter dateString: yyyy-MM-dd 形式の日付文字列
    /// - Returns: 期限切れなら true
    static func isExpired(_ dateString: String) -> Bool {
        guard let date = DateFormatterUtil.toDate(dateString) else {
            return false
        }

        return date < Date()
    }
}
