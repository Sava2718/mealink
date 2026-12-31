import Foundation

struct ShoppingListItem: Identifiable, Hashable, Decodable {
    let id: UUID
    let ingredientId: UUID?
    let name: String
    var amount: Double
    let unit: String
    let source: String
    let sourceRecipeId: UUID?
    var checkedAt: String?
    let addedToInventoryAt: String?
    let createdAt: String?
    var sortOrder: Int
    /// 追加時に選んだ食品／非食品の区分。未設定（旧データ・自動生成）は nil
    var isFood: Bool?
    /// レシピの不足量（150g など）。amount / unit は買う量（1パック）。手動で足した項目は nil
    var neededAmount: Double?
    var neededUnit: String?

    init(
        id: UUID,
        ingredientId: UUID?,
        name: String,
        amount: Double,
        unit: String,
        source: String,
        sourceRecipeId: UUID?,
        checkedAt: String?,
        addedToInventoryAt: String?,
        createdAt: String?,
        sortOrder: Int = 0,
        isFood: Bool? = nil
    ) {
        self.id = id
        self.ingredientId = ingredientId
        self.name = name
        self.amount = amount
        self.unit = unit
        self.source = source
        self.sourceRecipeId = sourceRecipeId
        self.checkedAt = checkedAt
        self.addedToInventoryAt = addedToInventoryAt
        self.createdAt = createdAt
        self.sortOrder = sortOrder
        self.isFood = isFood
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        ingredientId = try container.decodeIfPresent(UUID.self, forKey: .ingredientId)
        name = try container.decode(String.self, forKey: .name)
        amount = try container.decodeIfPresent(Double.self, forKey: .amount) ?? 1
        unit = try container.decodeIfPresent(String.self, forKey: .unit) ?? ""
        source = try container.decodeIfPresent(String.self, forKey: .source) ?? "manual"
        sourceRecipeId = try container.decodeIfPresent(UUID.self, forKey: .sourceRecipeId)
        checkedAt = try container.decodeIfPresent(String.self, forKey: .checkedAt)
        addedToInventoryAt = try container.decodeIfPresent(String.self, forKey: .addedToInventoryAt)
        createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        sortOrder = try container.decodeIfPresent(Int.self, forKey: .sortOrder) ?? 0
        isFood = try container.decodeIfPresent(Bool.self, forKey: .isFood)
        neededAmount = try container.decodeIfPresent(Double.self, forKey: .neededAmount)
        neededUnit = try container.decodeIfPresent(String.self, forKey: .neededUnit)
    }

    /// 「150g必要」。大さじ・小さじは単位を先に書く
    var neededText: String? {
        guard let neededAmount, neededAmount > 0, let neededUnit, !neededUnit.isEmpty else { return nil }
        let number = QuantityFormatter.format(neededAmount)
        let isSpoon = neededUnit == "大さじ" || neededUnit == "小さじ"
        return (isSpoon ? neededUnit + number : number + neededUnit) + "必要"
    }

    var amountText: String {
        QuantityFormatter.format(amount)
    }

    var isChecked: Bool {
        checkedAt != nil
    }

    var recipeText: String {
        switch source {
        case "one_more_item":
            return "あと一品提案"
        case "recipe_shortage":
            return "レシピ不足"
        default:
            return "手動追加"
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case ingredientId = "ingredient_id"
        case name
        case amount = "quantity"
        case unit
        case source
        case sourceRecipeId = "source_recipe_id"
        case checkedAt = "checked_at"
        case addedToInventoryAt = "added_to_inventory_at"
        case createdAt = "created_at"
        case sortOrder = "sort_order"
        case isFood = "is_food"
        case neededAmount = "needed_quantity"
        case neededUnit = "needed_unit"
    }
}

struct ShoppingListInsertRequest {
    let ingredientId: UUID?
    let name: String
    let quantity: Double
    let unit: String
    let source: String
    let sourceRecipeId: UUID?
    /// 追加時に選んだ食品／非食品の区分。未指定は nil
    var isFood: Bool? = nil
    var neededQuantity: Double? = nil
    var neededUnit: String? = nil
}

/// レシピで足りない食材。買う単位への換算はリポジトリ側で行う
struct RecipeShortageRequest {
    let ingredientId: UUID
    let name: String
    /// 足りない量。分からない時は nil
    let shortage: Double?
    let unit: String
    let source: String
    let sourceRecipeId: UUID?
}

/// ユーザーごとの食品／非食品の仕分け辞書（認証ユーザーに紐づけて保存し、端末を替えても引き継ぐ）
struct UserItemDictionaryEntry: Decodable {
    let normalizedName: String
    let isFood: Bool
    let ingredientId: UUID?

    enum CodingKeys: String, CodingKey {
        case normalizedName = "normalized_name"
        case isFood = "is_food"
        case ingredientId = "ingredient_id"
    }
}

struct UserItemDictionaryUpsert {
    let normalizedName: String
    let isFood: Bool
    let ingredientId: UUID?
}

protocol ShoppingListRepository {
    func fetchActiveItems() async throws -> [ShoppingListItem]
    func addItem(_ request: ShoppingListInsertRequest) async throws
    /// レシピの不足分を、買う単位に直して追加する（150g → 1パック）。
    /// 同じ食材がリストにあれば行を増やさず、必要量を足してから買う数を計算し直す
    func addRecipeShortage(_ request: RecipeShortageRequest) async throws
    /// clearsNeededAmount: 別の食材に変えた時に true。前の食材の必要量を消す
    func updateItem(id: UUID, name: String, quantity: Double, unit: String, ingredientId: UUID?, clearsNeededAmount: Bool) async throws
    func updateChecked(id: UUID, isChecked: Bool) async throws
    func deleteItem(id: UUID) async throws
    func updateSortOrder(orderedIds: [UUID]) async throws
    func clearCheckedItems() async throws -> Int
    /// 1件を在庫へ追加し、追加した inventory の id を返す（Undo用）。
    /// 保存場所と単位は食材マスタに合わせる（卵1パック → 冷蔵に10個）
    func addItemToInventory(_ item: ShoppingListItem) async throws -> UUID
    /// addItemToInventory の取り消し（在庫行を消し、リスト項目を未チェックに戻す）
    func undoAddItemToInventory(itemId: UUID, inventoryId: UUID) async throws
    /// 仕分け辞書の取得。テーブル未作成などで失敗した場合は呼び出し側で辞書なしとして扱う
    func fetchUserItemDictionary() async throws -> [UserItemDictionaryEntry]
    /// 仕分け結果を辞書へ保存する（失敗しても買い物完了自体は止めない想定）
    func saveUserItemDictionary(_ entries: [UserItemDictionaryUpsert]) async throws
}

#if canImport(Supabase)
import Supabase

final class SupabaseShoppingListRepository: ShoppingListRepository {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    func fetchActiveItems() async throws -> [ShoppingListItem] {
        let uid = try requireUserId()
        do {
            let response = try await client
                .from("shopping_list_items")
                .select("id,ingredient_id,name,quantity,unit,source,source_recipe_id,checked_at,added_to_inventory_at,created_at,sort_order,is_food,needed_quantity,needed_unit")
                .eq("user_id", value: uid.uuidString)
                .order("sort_order", ascending: true)
                .order("created_at", ascending: true)
                .execute()

            let rows: [ShoppingListItem] = try JSONDecoderUtil.decode([ShoppingListItem].self, from: response.data)
            return rows.filter { $0.addedToInventoryAt == nil }
        } catch {
            guard isMissingSortOrderError(error) else { throw error }
            return try await fetchLegacyActiveItems(userId: uid)
        }
    }

    func addItem(_ request: ShoppingListInsertRequest) async throws {
        let uid = try requireUserId()
        let sortOrder = try await nextSortOrder()
        let payload = ShoppingListInsertPayload(
            user_id: uid,
            ingredient_id: request.ingredientId,
            name: request.name,
            quantity: request.quantity,
            unit: request.unit,
            source: request.source,
            source_recipe_id: request.sourceRecipeId,
            sort_order: sortOrder,
            is_food: request.isFood,
            needed_quantity: request.neededQuantity,
            needed_unit: request.neededUnit
        )

        do {
            _ = try await client
                .from("shopping_list_items")
                .insert(payload, returning: .minimal)
                .execute()
        } catch {
            // is_food カラム未追加（マイグレーション未実行）の場合は区分なしで保存する。
            // 区分はユーザー辞書側にも保存されるため、仕分け自体は辞書で判定できる
            guard isMissingSortOrderError(error) else { throw error }
            let noFoodKindPayload = ShoppingListInsertNoFoodKindPayload(
                user_id: uid,
                ingredient_id: request.ingredientId,
                name: request.name,
                quantity: request.quantity,
                unit: request.unit,
                source: request.source,
                source_recipe_id: request.sourceRecipeId,
                sort_order: sortOrder
            )
            do {
                _ = try await client
                    .from("shopping_list_items")
                    .insert(noFoodKindPayload, returning: .minimal)
                    .execute()
                return
            } catch {
                guard isMissingSortOrderError(error) else { throw error }
            }
            let legacyPayload = ShoppingListLegacyInsertPayload(
                user_id: uid,
                ingredient_id: request.ingredientId,
                name: request.name,
                quantity: request.quantity,
                unit: request.unit,
                source: request.source,
                source_recipe_id: request.sourceRecipeId
            )
            _ = try await client
                .from("shopping_list_items")
                .insert(legacyPayload, returning: .minimal)
                .execute()
        }
    }

    func addRecipeShortage(_ request: RecipeShortageRequest) async throws {
        let master = try await fetchMasterUnits(ingredientId: request.ingredientId)
        let units = IngredientUnits(
            unit: master?.unit,
            subUnit: master?.sub_unit,
            subUnitAmount: master?.sub_unit_amount
        )
        let converter = UnitConverter(
            mainUnit: master?.unit,
            baseUnit: master?.base_unit,
            standardAmount: master?.standard_amount,
            subUnit: master?.sub_unit,
            subUnitAmount: master?.sub_unit_amount
        )
        // 「適量」や単位なしは量として扱わない
        let hasAmount = (request.shortage ?? 0) > 0 && !request.unit.isEmpty && request.unit != "適量"
        let needed = hasAmount ? request.shortage : nil
        let neededUnit = hasAmount ? request.unit : nil

        let existing = try await fetchActiveItems().first {
            !$0.isChecked && $0.ingredientId == request.ingredientId && $0.unit == units.purchaseUnit
        }
        if let existing {
            // 量が分からない不足は、すでにある1行で足りるとみなす
            guard let needed, let neededUnit else { return }
            if let total = Self.combinedNeed(existing: existing, needed: needed, unit: neededUnit, request: request, converter: converter) {
                let quantity = units.purchaseQuantity(needed: total.quantity, unit: total.unit, converter: converter)
                try await updateNeed(
                    id: existing.id,
                    quantity: max(existing.amount, quantity),
                    neededQuantity: total.quantity,
                    neededUnit: total.unit
                )
                return
            }
        }

        try await addItem(
            ShoppingListInsertRequest(
                ingredientId: request.ingredientId,
                name: request.name,
                quantity: units.purchaseQuantity(needed: needed, unit: request.unit, converter: converter),
                unit: units.purchaseUnit,
                source: request.source,
                sourceRecipeId: request.sourceRecipeId,
                neededQuantity: needed,
                neededUnit: neededUnit
            )
        )
    }

    /// リストにある必要量に、新しい不足量を足す。単位が違って足せない時は nil
    static func combinedNeed(
        existing: ShoppingListItem,
        needed: Double,
        unit: String,
        request: RecipeShortageRequest,
        converter: UnitConverter
    ) -> (quantity: Double, unit: String)? {
        guard let current = existing.neededAmount, let currentUnit = existing.neededUnit else {
            return (needed, unit)
        }
        var added = needed
        if currentUnit != unit {
            guard let from = converter.baseAmountPerUnit(unit),
                  let to = converter.baseAmountPerUnit(currentUnit), to > 0 else { return nil }
            added = needed * from / to
        }
        // 同じレシピからもう一度押した時は、二重に足さない
        if let recipeId = request.sourceRecipeId, existing.sourceRecipeId == recipeId {
            return (max(current, added), currentUnit)
        }
        return (current + added, currentUnit)
    }

    private func updateNeed(id: UUID, quantity: Double, neededQuantity: Double, neededUnit: String) async throws {
        let uid = try requireUserId()
        _ = try await client
            .from("shopping_list_items")
            .update(ShoppingListNeedPayload(quantity: quantity, needed_quantity: neededQuantity, needed_unit: neededUnit))
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    func updateItem(id: UUID, name: String, quantity: Double, unit: String, ingredientId: UUID?, clearsNeededAmount: Bool) async throws {
        let uid = try requireUserId()
        let payload = ShoppingListUpdatePayload(
            ingredient_id: ingredientId,
            name: name,
            quantity: quantity,
            unit: unit,
            clearsNeededAmount: clearsNeededAmount
        )

        _ = try await client
            .from("shopping_list_items")
            .update(payload)
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    func updateChecked(id: UUID, isChecked: Bool) async throws {
        let uid = try requireUserId()
        let checkedAt = isChecked ? ISO8601DateFormatter().string(from: Date()) : nil
        let payload = ShoppingListCheckedPayload(checked_at: checkedAt)

        _ = try await client
            .from("shopping_list_items")
            .update(payload)
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    func deleteItem(id: UUID) async throws {
        let uid = try requireUserId()

        _ = try await client
            .from("shopping_list_items")
            .delete()
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    func updateSortOrder(orderedIds: [UUID]) async throws {
        let uid = try requireUserId()

        do {
            for (index, id) in orderedIds.enumerated() {
                let payload = ShoppingListSortPayload(sort_order: (index + 1) * 1024)
                _ = try await client
                    .from("shopping_list_items")
                    .update(payload)
                    .eq("id", value: id.uuidString)
                    .eq("user_id", value: uid.uuidString)
                    .execute()
            }
        } catch {
            guard isMissingSortOrderError(error) else { throw error }
        }
    }

    func clearCheckedItems() async throws -> Int {
        let uid = try requireUserId()
        let targets = try await fetchActiveItems().filter(\.isChecked)
        guard !targets.isEmpty else { return 0 }

        for item in targets {
            _ = try await client
                .from("shopping_list_items")
                .delete()
                .eq("id", value: item.id.uuidString)
                .eq("user_id", value: uid.uuidString)
                .execute()
        }

        return targets.count
    }

    func addItemToInventory(_ item: ShoppingListItem) async throws -> UUID {
        let uid = try requireUserId()
        guard let ingredientId = item.ingredientId else {
            throw ShoppingListInventoryError.notLinkedIngredient
        }
        let master = try await fetchMasterUnits(ingredientId: ingredientId)
        let stock = IngredientUnits(
            unit: master?.unit,
            subUnit: master?.sub_unit,
            subUnitAmount: master?.sub_unit_amount
        ).stockAmount(quantity: item.amount, unit: item.unit)
        let inventoryId = UUID()
        let row = ShoppingInventoryInsertPayload(
            id: inventoryId,
            ingredients_id: ingredientId,
            quantity: stock.quantity,
            unit: stock.unit,
            expires_at: nil,
            location: StorageLocation.label(storageType: master?.storage_type),
            user_id: uid,
            purchased_at: DateFormatterUtil.todayString()
        )
        _ = try await client
            .from("inventory")
            .insert(row, returning: .minimal)
            .execute()

        let now = ISO8601DateFormatter().string(from: Date())
        _ = try await client
            .from("shopping_list_items")
            .update(ShoppingListAddedPayload(added_to_inventory_at: now, checked_at: now))
            .eq("id", value: item.id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()

        return inventoryId
    }

    func undoAddItemToInventory(itemId: UUID, inventoryId: UUID) async throws {
        let uid = try requireUserId()
        _ = try await client
            .from("inventory")
            .delete()
            .eq("id", value: inventoryId.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()

        _ = try await client
            .from("shopping_list_items")
            .update(ShoppingListAddedPayload(added_to_inventory_at: nil, checked_at: nil, clearNilFields: true))
            .eq("id", value: itemId.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    func fetchUserItemDictionary() async throws -> [UserItemDictionaryEntry] {
        let uid = try requireUserId()
        let response = try await client
            .from("user_item_dictionary")
            .select("normalized_name,is_food,ingredient_id")
            .eq("user_id", value: uid.uuidString)
            .execute()
        return try JSONDecoderUtil.decode([UserItemDictionaryEntry].self, from: response.data)
    }

    func saveUserItemDictionary(_ entries: [UserItemDictionaryUpsert]) async throws {
        guard !entries.isEmpty else { return }
        let uid = try requireUserId()
        let now = ISO8601DateFormatter().string(from: Date())
        let payloads = entries.map {
            UserItemDictionaryPayload(
                user_id: uid,
                normalized_name: $0.normalizedName,
                is_food: $0.isFood,
                ingredient_id: $0.ingredientId,
                updated_at: now
            )
        }
        _ = try await client
            .from("user_item_dictionary")
            .upsert(payloads, onConflict: "user_id,normalized_name", returning: .minimal)
            .execute()
    }

    /// 買う量・在庫に入れる量の計算に使う、食材マスタの単位と保存場所
    private struct MasterUnitsRow: Decodable {
        let storage_type: String?
        let unit: String?
        let sub_unit: String?
        let sub_unit_amount: Double?
        let base_unit: String?
        let standard_amount: Double?
    }

    private func fetchMasterUnits(ingredientId: UUID) async throws -> MasterUnitsRow? {
        let response = try await client
            .from("ingredients")
            .select("storage_type,unit,sub_unit,sub_unit_amount,base_unit,standard_amount")
            .eq("id", value: ingredientId.uuidString)
            .limit(1)
            .execute()
        return try JSONDecoderUtil.decode([MasterUnitsRow].self, from: response.data).first
    }

    private func requireUserId() throws -> UUID {
        guard let uid = client.auth.currentSession?.user.id else {
            throw AuthRequiredError()
        }
        return uid
    }

    private func nextSortOrder() async throws -> Int {
        let rows = try await fetchActiveItems()
        return ((rows.map(\.sortOrder).max() ?? 0) + 1024)
    }

    private func fetchLegacyActiveItems(userId: UUID) async throws -> [ShoppingListItem] {
        let response = try await client
            .from("shopping_list_items")
            .select("id,ingredient_id,name,quantity,unit,source,source_recipe_id,checked_at,added_to_inventory_at,created_at")
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: true)
            .execute()

        let rows: [ShoppingListItem] = try JSONDecoderUtil.decode([ShoppingListItem].self, from: response.data)
        return rows.filter { $0.addedToInventoryAt == nil }
    }

    private func isMissingSortOrderError(_ error: Error) -> Bool {
        let description = "\(error) \(error.localizedDescription)".lowercased()
        return description.contains("shopping_list_items.sort_order")
            || description.contains("sort_order")
            || description.contains("column")
                && description.contains("does not exist")
                && description.contains("shopping_list_items")
    }
}

private struct ShoppingListInsertPayload: Encodable {
    let user_id: UUID
    let ingredient_id: UUID?
    let name: String
    let quantity: Double
    let unit: String
    let source: String
    let source_recipe_id: UUID?
    let sort_order: Int
    let is_food: Bool?
    // nil の時は送られない
    let needed_quantity: Double?
    let needed_unit: String?
}

private struct ShoppingListInsertNoFoodKindPayload: Encodable {
    let user_id: UUID
    let ingredient_id: UUID?
    let name: String
    let quantity: Double
    let unit: String
    let source: String
    let source_recipe_id: UUID?
    let sort_order: Int
}

private struct ShoppingListLegacyInsertPayload: Encodable {
    let user_id: UUID
    let ingredient_id: UUID?
    let name: String
    let quantity: Double
    let unit: String
    let source: String
    let source_recipe_id: UUID?
}

private struct ShoppingListUpdatePayload: Encodable {
    let ingredient_id: UUID?
    let name: String
    let quantity: Double
    let unit: String
    let clearsNeededAmount: Bool

    enum CodingKeys: String, CodingKey {
        case ingredient_id, name, quantity, unit, needed_quantity, needed_unit
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(ingredient_id, forKey: .ingredient_id)
        try container.encode(name, forKey: .name)
        try container.encode(quantity, forKey: .quantity)
        try container.encode(unit, forKey: .unit)
        if clearsNeededAmount {
            try container.encodeNil(forKey: .needed_quantity)
            try container.encodeNil(forKey: .needed_unit)
        }
    }
}

private struct ShoppingListNeedPayload: Encodable {
    let quantity: Double
    let needed_quantity: Double
    let needed_unit: String
}

private struct ShoppingListCheckedPayload: Encodable {
    let checked_at: String?

    enum CodingKeys: String, CodingKey {
        case checked_at
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if let checked_at {
            try container.encode(checked_at, forKey: .checked_at)
        } else {
            try container.encodeNil(forKey: .checked_at)
        }
    }
}

private struct ShoppingListSortPayload: Encodable {
    let sort_order: Int
}

private struct ShoppingListAddedPayload: Encodable {
    let added_to_inventory_at: String?
    let checked_at: String?
    /// true のとき nil を明示的に送る（Undoでクリアするため）。false のとき nil の項目は送らない
    var clearNilFields: Bool = false

    enum CodingKeys: String, CodingKey {
        case added_to_inventory_at
        case checked_at
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if let added_to_inventory_at {
            try container.encode(added_to_inventory_at, forKey: .added_to_inventory_at)
        } else if clearNilFields {
            try container.encodeNil(forKey: .added_to_inventory_at)
        }
        if let checked_at {
            try container.encode(checked_at, forKey: .checked_at)
        } else if clearNilFields {
            try container.encodeNil(forKey: .checked_at)
        }
    }
}

enum ShoppingListInventoryError: LocalizedError {
    case notLinkedIngredient

    var errorDescription: String? {
        switch self {
        case .notLinkedIngredient:
            return "食材に紐づいていない項目は在庫に追加できません"
        }
    }
}

private struct UserItemDictionaryPayload: Encodable {
    let user_id: UUID
    let normalized_name: String
    let is_food: Bool
    let ingredient_id: UUID?
    let updated_at: String
}

private struct ShoppingInventoryInsertPayload: Encodable {
    let id: UUID
    let ingredients_id: UUID
    let quantity: Double
    let unit: String
    let expires_at: String?
    let location: String
    let user_id: UUID
    let purchased_at: String
}
#endif
