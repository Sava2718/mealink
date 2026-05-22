//
//  MealRecordRepository.swift
//  mealink
//
//  Repository implementation for meal record operations with Supabase
//

import Foundation
#if canImport(Supabase)
import Supabase
#endif

#if canImport(Supabase)
final class MealRecordRepository: MealRecordRepositoryProtocol {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    func recordMeal(date: String, mealSlot: String) async throws -> UUID {
        print("📝 [MealRecord] Recording meal for date: \(date), slot: \(mealSlot)")

        let response = try await client
            .rpc("rpc_record_meal", params: ["p_plan_date": date, "p_meal_slot": mealSlot])
            .execute()

        let data = response.data
        guard let uuidString = String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\"", with: ""),
              let recordId = UUID(uuidString: uuidString) else {
            throw NSError(domain: "MealRecord", code: -1,
                         userInfo: [NSLocalizedDescriptionKey: "Invalid response from rpc_record_meal"])
        }

        print("✅ [MealRecord] Created record: \(recordId)")
        return recordId
    }

    func recordRecipe(date: String, mealSlot: String, recipeId: UUID) async throws -> UUID {
        print("📝 [MealRecord] Recording single recipe: \(recipeId), date: \(date), slot: \(mealSlot)")

        let uid = try requireUserId()

        struct MealRecordPayload: Encodable {
            let user_id: UUID
            let record_date: String
            let meal_slot: String
        }

        let recordPayload = MealRecordPayload(
            user_id: uid,
            record_date: date,
            meal_slot: mealSlot
        )

        _ = try await client
            .from("meal_records")
            .upsert(recordPayload, onConflict: "user_id,record_date,meal_slot", returning: .minimal)
            .execute()

        let recordResponse = try await client
            .from("meal_records")
            .select("id")
            .eq("user_id", value: uid.uuidString)
            .eq("record_date", value: date)
            .eq("meal_slot", value: mealSlot)
            .limit(1)
            .execute()

        let recordRows: [MealRecordIdRow] = try JSONDecoderUtil.decode([MealRecordIdRow].self, from: recordResponse.data)
        guard let recordId = recordRows.first?.id else {
            throw NSError(
                domain: "MealRecord",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Meal record was not found after upsert"]
            )
        }

        let existingResponse = try await client
            .from("meal_record_recipes")
            .select("id")
            .eq("meal_record_id", value: recordId.uuidString)
            .eq("recipe_id", value: recipeId.uuidString)
            .limit(1)
            .execute()

        let existingRows: [MealRecordRecipeIdRow] = try JSONDecoderUtil.decode([MealRecordRecipeIdRow].self, from: existingResponse.data)
        guard existingRows.isEmpty else {
            print("ℹ️ [MealRecord] Recipe already recorded for this meal")
            return recordId
        }

        let allRecipeResponse = try await client
            .from("meal_record_recipes")
            .select("id")
            .eq("meal_record_id", value: recordId.uuidString)
            .execute()

        let allRecipeRows: [MealRecordRecipeIdRow] = try JSONDecoderUtil.decode([MealRecordRecipeIdRow].self, from: allRecipeResponse.data)

        struct MealRecordRecipePayload: Encodable {
            let meal_record_id: UUID
            let recipe_id: UUID
            let sort_order: Int
        }

        let recipePayload = MealRecordRecipePayload(
            meal_record_id: recordId,
            recipe_id: recipeId,
            sort_order: allRecipeRows.count
        )

        _ = try await client
            .from("meal_record_recipes")
            .insert(recipePayload)
            .execute()

        print("✅ [MealRecord] Recorded single recipe in record: \(recordId)")
        return recordId
    }

    func recordFreeText(date: String, mealSlot: String, notes: String) async throws -> UUID {
        let uid = try requireUserId()

        struct MealRecordPayload: Encodable {
            let user_id: UUID
            let record_date: String
            let meal_slot: String
            let free_text: String
        }

        let payload = MealRecordPayload(
            user_id: uid,
            record_date: date,
            meal_slot: mealSlot,
            free_text: notes
        )

        _ = try await client
            .from("meal_records")
            .upsert(payload, onConflict: "user_id,record_date,meal_slot", returning: .minimal)
            .execute()

        let response = try await client
            .from("meal_records")
            .select("id")
            .eq("user_id", value: uid.uuidString)
            .eq("record_date", value: date)
            .eq("meal_slot", value: mealSlot)
            .limit(1)
            .execute()

        let rows: [MealRecordIdRow] = try JSONDecoderUtil.decode([MealRecordIdRow].self, from: response.data)
        guard let recordId = rows.first?.id else {
            throw NSError(
                domain: "MealRecord",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Meal record was not found after free text upsert"]
            )
        }
        return recordId
    }

    func recordCookingEvent(
        date: String,
        mealSlot: String,
        cookingEventId: UUID,
        recipeId: UUID?,
        consumedPercent: Double
    ) async throws -> UUID {
        let uid = try requireUserId()

        struct MealRecordPayload: Encodable {
            let user_id: UUID
            let record_date: String
            let meal_slot: String
            let cooking_event_id: UUID
            let consumed_percent: Double
        }

        let payload = MealRecordPayload(
            user_id: uid,
            record_date: date,
            meal_slot: mealSlot,
            cooking_event_id: cookingEventId,
            consumed_percent: consumedPercent
        )

        _ = try await client
            .from("meal_records")
            .upsert(payload, onConflict: "user_id,record_date,meal_slot", returning: .minimal)
            .execute()

        let response = try await client
            .from("meal_records")
            .select("id")
            .eq("user_id", value: uid.uuidString)
            .eq("record_date", value: date)
            .eq("meal_slot", value: mealSlot)
            .limit(1)
            .execute()

        let rows: [MealRecordIdRow] = try JSONDecoderUtil.decode([MealRecordIdRow].self, from: response.data)
        guard let recordId = rows.first?.id else {
            throw NSError(
                domain: "MealRecord",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Meal record was not found after cooking event upsert"]
            )
        }

        if let recipeId {
            let existingResponse = try await client
                .from("meal_record_recipes")
                .select("id")
                .eq("meal_record_id", value: recordId.uuidString)
                .eq("recipe_id", value: recipeId.uuidString)
                .limit(1)
                .execute()
            let existingRows: [MealRecordRecipeIdRow] = try JSONDecoderUtil.decode([MealRecordRecipeIdRow].self, from: existingResponse.data)

            if existingRows.isEmpty {
                let allRecipeResponse = try await client
                    .from("meal_record_recipes")
                    .select("id")
                    .eq("meal_record_id", value: recordId.uuidString)
                    .execute()
                let allRecipeRows: [MealRecordRecipeIdRow] = try JSONDecoderUtil.decode([MealRecordRecipeIdRow].self, from: allRecipeResponse.data)

                struct MealRecordRecipePayload: Encodable {
                    let meal_record_id: UUID
                    let recipe_id: UUID
                    let sort_order: Int
                }

                try await client
                    .from("meal_record_recipes")
                    .insert(MealRecordRecipePayload(meal_record_id: recordId, recipe_id: recipeId, sort_order: allRecipeRows.count))
                    .execute()
            }
        }

        return recordId
    }

    func fetchCalendarMeals(startDate: String, endDate: String, mealSlot: String) async throws -> [CalendarMealItem] {
        print("📅 [MealRecord] Fetching calendar from \(startDate) to \(endDate)")

        var params = [
            "p_start_date": startDate,
            "p_end_date": endDate
        ]
        if mealSlot != "all" {
            params["p_meal_slot"] = mealSlot
        }

        let response = try await client
            .rpc("rpc_get_meal_calendar", params: params)
            .execute()

        // Debug: print raw response
        if let jsonString = String(data: response.data, encoding: .utf8) {
            print("📦 [MealRecord] Raw response: \(jsonString)")
        }

        do {
            let items: [CalendarMealItem] = try JSONDecoderUtil.decode([CalendarMealItem].self, from: response.data)
            print("✅ [MealRecord] Fetched \(items.count) calendar items")
            return items
        } catch {
            print("❌ [MealRecord] Decode error: \(error)")
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .typeMismatch(let type, let context):
                    print("❌ Type mismatch: \(type), context: \(context)")
                case .valueNotFound(let type, let context):
                    print("❌ Value not found: \(type), context: \(context)")
                case .keyNotFound(let key, let context):
                    print("❌ Key not found: \(key), context: \(context)")
                case .dataCorrupted(let context):
                    print("❌ Data corrupted: \(context)")
                @unknown default:
                    print("❌ Unknown decoding error")
                }
            }
            throw error
        }
    }

    func fetchMealRecordDetail(date: String, mealSlot: String) async throws -> [MealRecordDetail] {
        print("🔍 [MealRecord] Fetching detail for \(date)")

        var params = ["p_record_date": date]
        if mealSlot != "all" {
            params["p_meal_slot"] = mealSlot
        }

        let response = try await client
            .rpc("rpc_get_meal_record_detail", params: params)
            .execute()

        let details: [MealRecordDetail] = try JSONDecoderUtil.decode([MealRecordDetail].self, from: response.data)
        print("✅ [MealRecord] Fetched \(details.count) recipes in record")
        return details
    }

    private func requireUserId() throws -> UUID {
        guard let uid = client.auth.currentSession?.user.id else {
            throw AuthRequiredError()
        }
        return uid
    }
}

private struct MealRecordIdRow: Decodable {
    let id: UUID
}

private struct MealRecordRecipeIdRow: Decodable {
    let id: UUID
}
#endif
