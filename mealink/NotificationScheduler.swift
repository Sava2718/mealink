import Foundation
import UserNotifications

struct MealinkNotificationScheduler {
    func scheduleIfAuthorized(
        expiringInventory: [InventoryItem],  // アラート対象の在庫行
        expiringLeftovers: [LeftoverStockItem],
        notificationsEnabled: Bool,
        expiryEnabled: Bool,
        expiryHour: Int,
        leftoverEnabled: Bool,
        mealReminderEnabled: Bool,
        mealReminderHour: Int
    ) async {
        let center = UNUserNotificationCenter.current()
        await clearExpiringNotifications(center: center)
        await clearMealReminder(center: center)
        guard notificationsEnabled else { return }

        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        if expiryEnabled {
            for item in expiringInventory.prefix(3) {
                // 通知は在庫行単位。追加で買った新しい行には来ない
                let purchased = DateFormatterUtil.purchasedLabel(item.purchasedAt).map { "（\($0)）" } ?? ""
                await schedule(
                    id: "mealink_inventory_\(item.id.uuidString)",
                    title: item.freshnessLevel == .check
                        ? "\(item.name)\(purchased)、期限の目安を過ぎています"
                        : "\(item.name)\(purchased)、そろそろ使い切りどきです",
                    body: "これで作れる料理を見てみましょう。",
                    hour: expiryHour,
                    repeats: false
                )
            }
        }

        if leftoverEnabled {
            for item in expiringLeftovers.prefix(3) {
                await schedule(
                    id: "mealink_leftover_\(item.id.uuidString)",
                    title: "\(item.name)、今日食べるとちょうどよさそうです",
                    body: "冷蔵庫に残っているご飯を確認しましょう。",
                    hour: expiryHour,
                    repeats: false
                )
            }
        }

        if mealReminderEnabled {
            await scheduleMealReminder(hour: mealReminderHour)
        }
    }

    func requestAuthorization() async throws -> Bool {
        try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    func clearScheduledNotifications() async {
        let center = UNUserNotificationCenter.current()
        let identifiers = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix("mealink_") }
        if !identifiers.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    func scheduleMealReminderIfAuthorized(
        notificationsEnabled: Bool,
        mealReminderEnabled: Bool,
        mealReminderHour: Int
    ) async {
        let center = UNUserNotificationCenter.current()
        await clearMealReminder(center: center)
        guard notificationsEnabled, mealReminderEnabled else { return }

        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        await scheduleMealReminder(hour: mealReminderHour)
    }

    private func clearExpiringNotifications(center: UNUserNotificationCenter) async {
        let identifiers = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix("mealink_inventory_") || $0.hasPrefix("mealink_leftover_") }
        if !identifiers.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    private func clearMealReminder(center: UNUserNotificationCenter) async {
        center.removePendingNotificationRequests(withIdentifiers: ["mealink_meal_reminder"])
    }

    private func scheduleMealReminder(hour: Int) async {
        await schedule(
            id: "mealink_meal_reminder",
            title: "今日の食事を記録しませんか",
            body: "食べたものを残して、今月の記録を振り返れるようにしましょう。",
            hour: hour,
            repeats: true
        )
    }

    private func schedule(id: String, title: String, body: String, hour: Int, repeats: Bool) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        var date = DateComponents()
        date.hour = AppSettings.clampedHour(hour)
        date.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: repeats)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
