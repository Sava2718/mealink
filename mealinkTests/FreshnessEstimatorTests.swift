import Testing
@testable import mealink

// 固定の「今日」として 2026-07-14 を使用
private let fixedToday = DateFormatterUtil.toDate("2026-07-14")!

struct FreshnessEstimatorTests {

    // MARK: - 各レベルの境界値

    @Test func okLevel() {
        // shelf=10日、購入4日前 → remaining=6日、soon閾値=ceil(10*0.34)=4日 → ok
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-10",
            defaultShelfDays: 10,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .ok)
    }

    @Test func soonLevel_estimatedThreshold() {
        // shelf=10日、購入7日前 → useBy=2026-07-17 → remaining=3日、閾値=4日 → soon
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-07",
            defaultShelfDays: 10,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .soon)
    }

    @Test func todayLevel() {
        // shelf=3日、購入3日前 → useBy=今日 → remaining=0 → today
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-11",
            defaultShelfDays: 3,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .today)
    }

    @Test func todayLevelRemaining1() {
        // useBy=明日 → remaining=1 → today
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-12",
            defaultShelfDays: 3,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .today)
    }

    @Test func checkLevel() {
        // shelf=3日、購入5日前 → useBy=2026-07-12 → remaining=-2 → check
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-09",
            defaultShelfDays: 3,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .check)
    }

    // MARK: - expires_at 優先

    @Test func expiresAtTakesPriority() {
        // purchasedAt=7日前(shelf=30日)だとok相当だが、expires_atが明後日なら today
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-07",
            defaultShelfDays: 30,
            expiresAt: "2026-07-15",
            today: fixedToday
        )
        #expect(level == .today)
    }

    @Test func expiresAtSoonThresholdIsFixed2() {
        // expires_at指定時 soon閾値は固定2日 → remaining=2 → soon
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-01",
            defaultShelfDays: 30,
            expiresAt: "2026-07-16",
            today: fixedToday
        )
        #expect(level == .soon)
    }

    @Test func expiresAtRemaining3IsOk() {
        // expires_at指定時 remaining=3 → ok（閾値2なので）
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-01",
            defaultShelfDays: 30,
            expiresAt: "2026-07-17",
            today: fixedToday
        )
        #expect(level == .ok)
    }

    // MARK: - unknown の3パターン

    @Test func unknownWhenNoPurchasedAt() {
        let level = FreshnessEstimator.level(
            purchasedAt: nil,
            defaultShelfDays: 10,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .unknown)
    }

    @Test func unknownWhenNoShelfDays() {
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-10",
            defaultShelfDays: nil,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .unknown)
    }

    @Test func unknownWhenBothNil() {
        let level = FreshnessEstimator.level(
            purchasedAt: nil,
            defaultShelfDays: nil,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .unknown)
    }

    // MARK: - shelfDays=2 の短命食材で .soon 閾値が2日になること

    @Test func shelfDays2SoonThresholdIs2() {
        // shelf=2日、閾値=max(2, ceil(2*0.34))=max(2,1)=2
        // remaining=2 → soon
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-12",
            defaultShelfDays: 2,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .soon)
    }

    @Test func shelfDays2Remaining3IsOk() {
        // shelf=2日、remaining=3 → ok
        let level = FreshnessEstimator.level(
            purchasedAt: "2026-07-13",
            defaultShelfDays: 2,
            expiresAt: nil,
            today: fixedToday
        )
        #expect(level == .ok)
    }
}
