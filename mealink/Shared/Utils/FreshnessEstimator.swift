import Foundation

enum FreshnessLevel {
    case ok      // まだ大丈夫
    case soon    // そろそろ
    case today   // 今日使いたい（残り0〜1日）
    case check   // 要確認（目安超過）
    case unknown // 日持ち日数なし・購入日なし
}

struct FreshnessEstimator {

    /// 鮮度レベルを判定する
    /// - Parameters:
    ///   - purchasedAt: 購入日（"yyyy-MM-dd"）。nilなら目安計算不能
    ///   - defaultShelfDays: 食材マスタの標準日持ち日数。nilなら目安計算不能
    ///   - expiresAt: ユーザー手入力の賞味期限（"yyyy-MM-dd"）。あればこちらを優先
    ///   - today: 判定基準日（テスト用に注入可能）
    static func level(
        purchasedAt: String?,
        defaultShelfDays: Int?,
        expiresAt: String?,
        today: Date = Date()
    ) -> FreshnessLevel {
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: today)

        // useByDate を決定
        let useByDate: Date
        let usedExpiresAt: Bool

        if let expiresAt, let date = DateFormatterUtil.toDate(expiresAt) {
            useByDate = date
            usedExpiresAt = true
        } else if let purchasedAt, let purchasedDate = DateFormatterUtil.toDate(purchasedAt),
                  let shelfDays = defaultShelfDays {
            guard let date = calendar.date(byAdding: .day, value: shelfDays, to: purchasedDate) else {
                return .unknown
            }
            useByDate = date
            usedExpiresAt = false
        } else {
            return .unknown
        }

        let components = calendar.dateComponents([.day], from: todayStart, to: useByDate)
        guard let remaining = components.day else { return .unknown }

        if remaining < 0 { return .check }
        if remaining <= 1 { return .today }

        // .soon 閾値
        let soonThreshold: Int
        if usedExpiresAt {
            soonThreshold = 2
        } else if let shelfDays = defaultShelfDays {
            soonThreshold = max(2, Int(ceil(Double(shelfDays) * 0.34)))
        } else {
            soonThreshold = 2
        }

        if remaining <= soonThreshold { return .soon }
        return .ok
    }
}
