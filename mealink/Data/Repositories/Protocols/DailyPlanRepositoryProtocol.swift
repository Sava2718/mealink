import Foundation

/// 献立計画データの操作を定義するプロトコル
protocol DailyPlanRepositoryProtocol {

    /// 今日の夕食献立を取得
    func fetchTodayDinnerPlan() async throws -> DailyPlan?

    /// 今日の夕食献立を作成または更新
    func upsertTodayDinner(planRecipeId: UUID?) async throws

    /// 今日の夕食献立にレシピを追加
    func addRecipeToDinnerPlan(recipeId: UUID) async throws

    /// 今日の夕食献立からレシピを削除
    func removeRecipeFromDinnerPlan(recipeId: UUID) async throws

    /// 今日の夕食献立のレシピを置き換え
    func replaceRecipeInDinnerPlan(oldRecipeId: UUID, newRecipeId: UUID) async throws

    /// 今日の日付文字列を返す (YYYY-MM-DD)
    func todayDateString() -> String
}
