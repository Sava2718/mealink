import Foundation
import UserNotifications

struct MealinkNotificationScheduler {
    func scheduleIfAuthorized(
        expiringInventory: [AggregatedInventoryItem],
        expiringLeftovers: [LeftoverStockItem],
        notificationsEnabled: Bool,
        expiryEnabled: Bool,
        leftoverEnabled: Bool
    ) async {
        let center = UNUserNotificationCenter.current()
        await clearMealinkNotifications(center: center)
        guard notificationsEnabled else { return }

        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        if expiryEnabled {
            for item in expiringInventory.prefix(3) {
                await schedule(
                    id: "mealink_inventory_\(item.id.uuidString)",
                    title: "\(item.name)、そろそろ使い切りどきです",
                    body: "これで作れる料理を見てみましょう。"
                )
            }
        }

        if leftoverEnabled {
            for item in expiringLeftovers.prefix(3) {
                await schedule(
                    id: "mealink_leftover_\(item.id.uuidString)",
                    title: "\(item.name)、今日食べるとちょうどよさそうです",
                    body: "冷蔵庫に残っているご飯を確認しましょう。"
                )
            }
        }
    }

    func requestAuthorization() async throws -> Bool {
        try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    private func clearMealinkNotifications(center: UNUserNotificationCenter) async {
        let identifiers = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix("mealink_inventory_") || $0.hasPrefix("mealink_leftover_") }
        if !identifiers.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    private func schedule(id: String, title: String, body: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        var date = DateComponents()
        date.hour = 9
        date.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
