import SwiftUI

enum AppSettings {
    static let notificationEnabledKey = "notification_enabled"
    static let expiryNotificationEnabledKey = "expiry_notification_enabled"
    static let expiryNotificationHourKey = "expiry_notification_hour"
    static let leftoverReminderEnabledKey = "leftover_reminder_enabled"
    static let mealReminderEnabledKey = "meal_reminder_enabled"
    static let mealReminderHourKey = "meal_reminder_hour"
    static let colorSchemeKey = "color_scheme"
    static let defaultServingsKey = "default_servings"
    static let leftoverDefaultDaysKey = "leftover_default_days"
    static let coachMarkGuideSeenKey = "coach_mark_guide_seen"

    static let defaultNotificationEnabled = true
    static let defaultExpiryNotificationEnabled = true
    static let defaultExpiryNotificationHour = 9
    static let defaultLeftoverReminderEnabled = true
    static let defaultMealReminderEnabled = false
    static let defaultMealReminderHour = 21
    // 色トークンがライト前提の固定値のため、当面はライト固定。
    // 保存済みの color_scheme 値は将来のダーク対応用に残し、読み捨てる。
    static let defaultColorScheme = AppColorScheme.light.rawValue
    static let defaultServings = 2
    static let defaultLeftoverDays = 3

    static let servingRange = 1...4
    static let leftoverDaysRange = 1...7
    static let notificationHourRange = 0...23

    static let supportEmail = "support@example.com"
    static let appStoreReviewURLString = "https://apps.apple.com/app/id0000000000?action=write-review"

    static func preferredColorScheme(for rawValue: String) -> ColorScheme? {
        // ダーク対応（色トークンの動的化）が済むまでは、保存値によらずライト固定。
        // 対応時は AppColorScheme(rawValue: rawValue)?.preferredColorScheme に戻す。
        .light
    }

    static func hourLabel(_ hour: Int) -> String {
        "\(clampedHour(hour)):00"
    }

    static func clampedHour(_ hour: Int) -> Int {
        min(max(hour, notificationHourRange.lowerBound), notificationHourRange.upperBound)
    }

    static var currentDefaultServings: Int {
        let value = UserDefaults.standard.object(forKey: defaultServingsKey) as? Int ?? defaultServings
        return min(max(value, servingRange.lowerBound), servingRange.upperBound)
    }
}

enum AppColorScheme: String, CaseIterable, Identifiable {
    case system = "auto"
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system:
            return "自動"
        case .light:
            return "ライト"
        case .dark:
            return "ダーク"
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}
