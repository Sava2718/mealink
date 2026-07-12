import Foundation

// MARK: - Result Model

struct InventoryDeductionResult {
    struct Item {
        let name: String
        let deducted: Double
        let unit: String
        let wasEmpty: Bool   // 在庫不足だった
    }
    let cookingEventId: UUID?
    let deducted: [Item]
    let missing: [String]    // 在庫が無かった食材名
}

// MARK: - Service

#if canImport(Supabase)
import Supabase

@MainActor
final class InventoryDeductionService {
    private let client: SupabaseClient?

    init() {
        self.client = SupabaseClients.shared.client
    }

    func deduct(recipe: RecipeDetail) async throws -> InventoryDeductionResult {
        guard let client else { throw DeductionError.notAuthenticated }
        guard let userId = client.auth.currentUser?.id else {
            throw DeductionError.notAuthenticated
        }

        var deducted: [InventoryDeductionResult.Item] = []
        var missing: [String] = []
        let cookingEventId = try await createCookingEvent(recipe: recipe, userId: userId)

        for ingredient in recipe.ingredients where ingredient.status != .seasoning {
            guard let ingredientId = ingredient.ingredientId,
                  let requiredAmount = ingredient.requiredAmount else {
                continue
            }

            // 在庫を取得
            let response = try await client
                .from("inventory")
                .select("id, quantity, unit")
                .eq("user_id", value: userId.uuidString)
                .eq("ingredients_id", value: ingredientId.uuidString)
                .order("expires_at", ascending: true)
                .execute()

            struct InvRow: Decodable {
                let id: UUID
                let quantity: Double?
                let unit: String?
            }
            let rows: [InvRow] = try JSONDecoderUtil.decode([InvRow].self, from: response.data)

            if rows.isEmpty {
                missing.append(ingredient.name)
                continue
            }

            // 古い順に減算
            var remaining = requiredAmount
            var totalDeducted = 0.0

            for row in rows where remaining > 0 {
                let available = row.quantity ?? 0
                if available <= 0 { continue }

                let take = min(available, remaining)
                let newQty = available - take
                remaining -= take
                totalDeducted += take

                if newQty <= 0 {
                    try await client
                        .from("inventory")
                        .delete()
                        .eq("id", value: row.id.uuidString)
                        .execute()
                } else {
                    struct QtyUpdate: Encodable { let quantity: Double }
                    try await client
                        .from("inventory")
                        .update(QtyUpdate(quantity: newQty))
                        .eq("id", value: row.id.uuidString)
                        .execute()
                }
            }

            if totalDeducted > 0 {
                let unit = rows.first?.unit ?? ingredient.requiredUnit
                deducted.append(InventoryDeductionResult.Item(
                    name: ingredient.name,
                    deducted: totalDeducted,
                    unit: unit,
                    wasEmpty: remaining > 0
                ))
            }

            if remaining > 0 {
                missing.append(ingredient.name)
            }
        }

        return InventoryDeductionResult(cookingEventId: cookingEventId, deducted: deducted, missing: missing)
    }

    private func createCookingEvent(recipe: RecipeDetail, userId: UUID) async throws -> UUID {
        guard let client else { throw DeductionError.notAuthenticated }

        let payload = CookingEventInsertPayload(
            user_id: userId,
            source_recipe_id: recipe.id,
            title: recipe.name,
            servings_made: Double(recipe.servings ?? AppSettings.currentDefaultServings),
            used_ingredients: recipe.ingredients
                .filter { $0.status != .seasoning }
                .map {
                    UsedIngredientSnapshot(
                        ingredient_id: $0.ingredientId,
                        name: $0.name,
                        amount: $0.requiredAmount,
                        unit: $0.requiredUnit
                    )
                },
            was_edited: false,
            notes: nil
        )

        let response = try await client
            .from("cooking_events")
            .insert(payload, returning: .representation)
            .single()
            .execute()
        let row: CookingEventIdRow = try JSONDecoderUtil.decode(CookingEventIdRow.self, from: response.data)
        return row.id
    }
}

private struct CookingEventInsertPayload: Encodable {
    let user_id: UUID
    let source_recipe_id: UUID?
    let title: String
    let servings_made: Double
    let used_ingredients: [UsedIngredientSnapshot]
    let was_edited: Bool
    let notes: String?
}

private struct UsedIngredientSnapshot: Encodable {
    let ingredient_id: UUID?
    let name: String
    let amount: Double?
    let unit: String
}

private struct CookingEventIdRow: Decodable {
    let id: UUID
}

enum DeductionError: LocalizedError {
    case notAuthenticated
    var errorDescription: String? { "ログインが必要です" }
}
#endif
