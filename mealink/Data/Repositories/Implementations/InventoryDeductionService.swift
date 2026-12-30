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
    let missing: [String]    // 在庫が無かった／不足した食材名
    let skippedUnitMismatch: [String]  // 単位換算できず消費しなかった食材名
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
        var skippedUnitMismatch: [String] = []
        let cookingEventId = try await createCookingEvent(recipe: recipe, userId: userId)

        for ingredient in recipe.ingredients where ingredient.status != .seasoning {
            guard let ingredientId = ingredient.ingredientId,
                  let requiredAmount = ingredient.requiredAmount else {
                continue
            }

            // 食材の単位基盤を取得（unit=メイン単位、base_unit=換算の物差し）
            struct UnitBasisRow: Decodable {
                let unit: String?
                let base_unit: String?
                let standard_amount: Double?
                let sub_unit: String?
                let sub_unit_amount: Double?
            }
            // マイグレーション未実行でも壊れないよう、取得失敗時は換算なし扱いにする
            let basisRows: [UnitBasisRow] = await {
                guard let basisResponse = try? await client
                    .from("ingredients")
                    .select("unit, base_unit, standard_amount, sub_unit, sub_unit_amount")
                    .eq("id", value: ingredientId.uuidString)
                    .limit(1)
                    .execute() else { return [] }
                return (try? JSONDecoderUtil.decode([UnitBasisRow].self, from: basisResponse.data)) ?? []
            }()
            let converter = UnitConverter(
                mainUnit: basisRows.first?.unit,
                baseUnit: basisRows.first?.base_unit,
                standardAmount: basisRows.first?.standard_amount,
                subUnit: basisRows.first?.sub_unit,
                subUnitAmount: basisRows.first?.sub_unit_amount
            )

            // レシピ分量を基準単位量に換算。できない場合は引かずに報告する
            // 例: 牛乳300ml → 300（ml）、豆腐150g → 150（g）、卵3個 → 240（g）
            guard let needFactor = converter.baseAmountPerUnit(ingredient.requiredUnit) else {
                skippedUnitMismatch.append(ingredient.name)
                continue
            }
            var remaining = requiredAmount * needFactor  // 基準単位量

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

            // 古い順に、基準単位に換算して減算し、行の元の単位に戻して保存する
            // 例: 牛乳1パック(=1000ml) − 300ml → 700ml → 0.7パック
            // 例: 卵1パック(=10個=800g) − 3個(=240g) → 560g → 0.7パック
            // 例: 豆腐1丁(=300g) − 150g → 150g → 0.5丁
            var totalDeductedBase = 0.0
            var anyConvertibleRow = false

            for row in rows where remaining > 0 {
                let available = row.quantity ?? 0
                if available <= 0 { continue }
                guard let rowFactor = converter.baseAmountPerUnit(row.unit ?? "") else {
                    continue  // 換算できない在庫行は触らない
                }
                anyConvertibleRow = true
                let have = available * rowFactor
                let take = min(have, remaining)
                let leftBase = have - take
                remaining -= take
                totalDeductedBase += take

                let epsilon = (converter.baseUnit == "個") ? 0.01 : 1.0
                if leftBase < epsilon {
                    try await client
                        .from("inventory")
                        .delete()
                        .eq("id", value: row.id.uuidString)
                        .execute()
                } else {
                    let newQty = (leftBase / rowFactor * 1000).rounded() / 1000
                    struct QtyUpdate: Encodable { let quantity: Double }
                    try await client
                        .from("inventory")
                        .update(QtyUpdate(quantity: newQty))
                        .eq("id", value: row.id.uuidString)
                        .execute()
                }
            }

            if !anyConvertibleRow {
                skippedUnitMismatch.append(ingredient.name)
                continue
            }

            if totalDeductedBase > 0 {
                deducted.append(InventoryDeductionResult.Item(
                    name: ingredient.name,
                    deducted: (totalDeductedBase / needFactor * 1000).rounded() / 1000,
                    unit: ingredient.requiredUnit,
                    wasEmpty: remaining > 0
                ))
            }

            if remaining > 0 {
                missing.append(ingredient.name)
            }
        }

        return InventoryDeductionResult(
            cookingEventId: cookingEventId,
            deducted: deducted,
            missing: missing,
            skippedUnitMismatch: skippedUnitMismatch
        )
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


// MARK: - Unit Converter

/// 食材の単位基盤（ingredients.unit / base_unit / standard_amount / sub_unit）による換算。
/// 換算経路: sub_unit →(sub_unit_amount) unit →(standard_amount) base_unit
/// 例: 卵 unit=個, sub_unit=パック(10), base_unit=g, standard_amount=80
///     → 1パック=800g、1個=80g。レシピ3個=240g、在庫1パック=800g で引ける。
struct UnitConverter {
    let mainUnit: String?
    let baseUnit: String?
    let standardAmount: Double?
    let subUnit: String?
    let subUnitAmount: Double?

    /// その単位1つあたりの基準単位量。換算できない単位は nil。
    func baseAmountPerUnit(_ unit: String) -> Double? {
        let u = unit.trimmingCharacters(in: .whitespaces)
        guard !u.isEmpty, u != "適量" else { return nil }
        // 基準単位が無い食材は、同単位同士だけ引けるよう単位自体を物差しにする
        guard let base = baseUnit, !base.isEmpty else {
            return (u == mainUnit) ? 1 : nil
        }
        if u == base { return 1 }
        if u == mainUnit, let std = standardAmount, std > 0 { return std }
        if u == subUnit, let sub = subUnitAmount, let std = standardAmount, sub > 0, std > 0 {
            return sub * std
        }
        // エイリアス: パック売りの液体（牛乳等）は在庫が「本」で入っていることがある。
        // データ側 sub_unit='本' と二重で安全に、1本=1パックとして扱う。
        if u == "本", mainUnit == "パック", base == "ml",
           let std = standardAmount, std > 0 {
            return std
        }
        // 全食材共通の換算
        switch (u, base) {
        case ("kg", "g"): return 1000
        case ("L", "ml"): return 1000
        case ("大さじ", "ml"): return 15
        case ("小さじ", "ml"): return 5
        default: return nil
        }
    }
}

enum DeductionError: LocalizedError {
    case notAuthenticated
    var errorDescription: String? { "ログインが必要です" }
}
#endif
