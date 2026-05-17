import Foundation

// MARK: - Result Model

struct InventoryDeductionResult {
    struct Item {
        let name: String
        let deducted: Double
        let unit: String
        let wasEmpty: Bool   // 在庫不足だった
    }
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

        return InventoryDeductionResult(deducted: deducted, missing: missing)
    }
}

enum DeductionError: LocalizedError {
    case notAuthenticated
    var errorDescription: String? { "ログインが必要です" }
}
#endif
