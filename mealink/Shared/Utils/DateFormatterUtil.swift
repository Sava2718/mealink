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

    /// 今日の日付を yyyy-MM-dd 形式で取得
    static func todayString() -> String {
        return yyyyMMdd.string(from: Date())
    }

    /// Date を yyyy-MM-dd 形式の文字列に変換
    static func toString(_ date: Date) -> String {
        return yyyyMMdd.string(from: date)
    }

    /// yyyy-MM-dd 形式の文字列を Date に変換
    static func toDate(_ string: String) -> Date? {
        return yyyyMMdd.date(from: string)
    }
}
