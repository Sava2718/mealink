import Foundation

/// 日付フォーマットのユーティリティ
/// アプリ全体で使用する DateFormatter を提供し、重複を避ける
struct DateFormatterUtil {

    /// 日本のタイムゾーンとカレンダー
    private static let japanCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? .current
        calendar.locale = Locale(identifier: "ja_JP")
        return calendar
    }()

    /// yyyy-MM-dd 形式（データベース用）
    /// 例: "2026-01-12"
    static let yyyyMMdd: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = japanCalendar
        formatter.timeZone = japanCalendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    /// M月d日(E) 形式（UI表示用、日本語曜日付き）
    /// 例: "1月12日(日)"
    static let jpMonthDayWeekday: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日(E)"
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.calendar = japanCalendar
        return formatter
    }()

    /// 今日の日付を yyyy-MM-dd 形式で取得（JST基準）
    static func todayString() -> String {
        // JST の「今日」を正確に計算
        let now = Date()
        let jstComponents = japanCalendar.dateComponents([.year, .month, .day], from: now)

        // 日付成分から Date を再構築（時刻を00:00:00にリセット）
        guard let todayMidnight = japanCalendar.date(from: jstComponents) else {
            // フォールバック: 通常のフォーマット
            return yyyyMMdd.string(from: now)
        }

        return yyyyMMdd.string(from: todayMidnight)
    }

    /// Date を yyyy-MM-dd 形式の文字列に変換
    static func toString(_ date: Date) -> String {
        return yyyyMMdd.string(from: date)
    }

    /// yyyy-MM-dd 形式の文字列を Date に変換
    static func toDate(_ string: String) -> Date? {
        // timestamptz 文字列（"2026-12-31T..."）でも日付部分だけ読む
        return yyyyMMdd.date(from: String(string.prefix(10)))
    }

    /// 購入日の表示ラベル（例: "12/31購入"）。読めなければ nil
    static func purchasedLabel(_ string: String?) -> String? {
        guard let string, let date = toDate(string) else { return nil }
        let components = japanCalendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else { return nil }
        return "\(month)/\(day)購入"
    }
}
