import Foundation

/// DailyPlanRepository のモック実装（テスト用）
final class MockDailyPlanRepository: DailyPlanRepositoryProtocol {

    // MARK: - Mock Data Storage

    private var mockPlan: DailyPlan?
    private var mockRecipeIds: [UUID] = []

    // MARK: - Configuration

    var shouldThrowError = false
    var errorToThrow: Error = NSError(domain: "MockError", code: -1, userInfo: nil)

    // MARK: - Initialization

    init(mockPlan: DailyPlan? = nil, mockRecipeIds: [UUID] = []) {
        self.mockPlan = mockPlan
        self.mockRecipeIds = mockRecipeIds
    }

    // MARK: - DailyPlanRepositoryProtocol

    func fetchTodayDinnerPlan() async throws -> DailyPlan? {
        if shouldThrowError {
            throw errorToThrow
        }
        return mockPlan
    }

    func upsertTodayDinner(planRecipeId: UUID?) async throws {
        if shouldThrowError {
            throw errorToThrow
        }
        if let recipeId = planRecipeId {
            mockRecipeIds = [recipeId]
        } else {
            mockRecipeIds = []
        }
        mockPlan = DailyPlan(
            id: UUID(),
            user_id: UUID(),
            plan_date: todayDateString(),
            meal_slot: "dinner",
            planned_recipe_id: planRecipeId,
            status: "active"
        )
    }

    func addRecipeToDinnerPlan(recipeId: UUID) async throws {
        if shouldThrowError {
            throw errorToThrow
        }
        if !mockRecipeIds.contains(recipeId) {
            mockRecipeIds.append(recipeId)
        }
    }

    func removeRecipeFromDinnerPlan(recipeId: UUID) async throws {
        if shouldThrowError {
            throw errorToThrow
        }
        mockRecipeIds.removeAll { $0 == recipeId }
    }

    func replaceRecipeInDinnerPlan(oldRecipeId: UUID, newRecipeId: UUID) async throws {
        if shouldThrowError {
            throw errorToThrow
        }
        if let index = mockRecipeIds.firstIndex(of: oldRecipeId) {
            mockRecipeIds[index] = newRecipeId
        }
    }

    func todayDateString() -> String {
        return DateFormatterUtil.todayString()
    }

    // MARK: - Test Helpers

    /// モックデータをリセット
    func reset() {
        mockPlan = nil
        mockRecipeIds = []
        shouldThrowError = false
    }

    /// 現在のレシピIDリストを取得
    func getCurrentRecipeIds() -> [UUID] {
        return mockRecipeIds
    }
}
