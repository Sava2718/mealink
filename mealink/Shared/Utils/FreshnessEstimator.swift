import Foundation

enum FreshnessLevel {
    case ok      // まだ大丈夫
    case soon    // そろそろ期限
    case today   // 今日使いたい（残り0〜1日）
    case check   // 要確認（目安超過）
    case unknown // 日持ち日数なし・購入日なし

    /// アラート対象か（そろそろ期限／今日使いたい／要確認）
    var isAlert: Bool { self == .soon || self == .today || self == .check }

    /// 悪い順の比較用（小さいほど悪い）。行単位判定の最悪値集約に使う
    var severityRank: Int {
        switch self {
        case .check: return 0
        case .today: return 1
        case .soon: return 2
        case .ok: return 3
        case .unknown: return 4
        }
    }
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

        guard let useByDate = useByDate(purchasedAt: purchasedAt, defaultShelfDays: defaultShelfDays, expiresAt: expiresAt) else {
            return .unknown
        }
        let usedExpiresAt = expiresAt.flatMap { DateFormatterUtil.toDate($0) } != nil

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

    /// 期限の目安日。在庫行ごとに判定する（食材単位で混ぜない）。
    /// expires_at（手入力）があればそれ、無ければ purchased_at + default_shelf_days。
    static func useByDate(purchasedAt: String?, defaultShelfDays: Int?, expiresAt: String?) -> Date? {
        if let expiresAt, let date = DateFormatterUtil.toDate(expiresAt) {
            return date
        }
        guard let purchasedAt, let purchasedDate = DateFormatterUtil.toDate(purchasedAt),
              let shelfDays = defaultShelfDays else {
            return nil
        }
        return Calendar.current.date(byAdding: .day, value: shelfDays, to: purchasedDate)
    }
}
