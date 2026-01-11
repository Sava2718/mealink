import Foundation
#if canImport(Supabase)
import Supabase
#endif

struct DailyPlan: Decodable {
    let id: UUID
    let user_id: UUID
    let plan_date: String
    let meal_slot: String
    let planned_recipe_id: UUID?
    let status: String?
}

#if canImport(Supabase)
final class DailyPlanRepository: DailyPlanRepositoryProtocol {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    /// 今日(JST)の日付文字列を返す (YYYY-MM-DD)
    func todayDateString() -> String {
        return DateFormatterUtil.todayString()
    }

    func fetchTodayDinnerPlan() async throws -> DailyPlan? {
        let uid = try requireUserId()
        let planDate = todayDateString()
        let response = try await client
            .from("daily_plans")
            .select("*")
            .eq("user_id", value: uid.uuidString)
            .eq("plan_date", value: planDate)
            .eq("meal_slot", value: "dinner")
            .limit(1)
            .execute()

        if let raw = String(data: response.data ?? Data(), encoding: .utf8) {
            print("[DailyPlan fetch] raw:", raw)
        }
        // maybeSingle が無いSDKのため配列デコード→firstで対応
        let rows: [DailyPlan] = try decodeResponse(data: response.data) ?? []
        return rows.first
    }

    func upsertTodayDinner(planRecipeId: UUID?) async throws {
        let uid = try requireUserId()
        let planDate = todayDateString()
        struct Payload: Encodable {
            let user_id: UUID
            let plan_date: String
            let meal_slot: String
            let planned_recipe_id: UUID?
        }
        let payload = Payload(
            user_id: uid,
            plan_date: planDate,
            meal_slot: "dinner",
            planned_recipe_id: planRecipeId
        )
        _ = try await client
            .from("daily_plans")
            .upsert(payload, onConflict: "user_id,plan_date,meal_slot", returning: .minimal)
            .execute()
    }

    // MARK: - Junction Table RPC Methods

    /// Add recipe to today's dinner via RPC
    func addRecipeToDinnerPlan(recipeId: UUID) async throws {
        let planDate = todayDateString()
        _ = try await client
            .rpc("rpc_add_recipe_to_today_dinner", params: [
                "p_recipe_id": recipeId.uuidString,
                "p_plan_date": planDate
            ])
            .execute()
    }

    /// Remove recipe from today's dinner via RPC
    func removeRecipeFromDinnerPlan(recipeId: UUID) async throws {
        let planDate = todayDateString()
        _ = try await client
            .rpc("rpc_remove_recipe_from_today_dinner", params: [
                "p_recipe_id": recipeId.uuidString,
                "p_plan_date": planDate
            ])
            .execute()
    }

    /// Replace recipe in today's dinner via RPC
    func replaceRecipeInDinnerPlan(oldRecipeId: UUID, newRecipeId: UUID) async throws {
        let planDate = todayDateString()
        _ = try await client
            .rpc(
                "rpc_replace_recipe_in_today_dinner",
                params: [
                    "p_old_recipe_id": oldRecipeId.uuidString,
                    "p_new_recipe_id": newRecipeId.uuidString,
                    "p_plan_date": planDate
                ]
            )
            .execute()
    }

    private func requireUserId() throws -> UUID {
        guard let uid = client.auth.currentSession?.user.id else {
            throw AuthRequiredError()
        }
        return uid
    }
}

private func decodeResponse<T: Decodable>(data: Data?) throws -> T? {
    return try JSONDecoderUtil.decodeOptional(T.self, from: data)
}

#endif
