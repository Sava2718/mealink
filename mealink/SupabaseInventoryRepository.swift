import Foundation

protocol InventoryRepository {
    func searchIngredients(keyword: String) async throws -> [IngredientSuggestion]
    func fetchRecentIngredients(limit: Int) async throws -> [IngredientSuggestion]
    func insertUserIngredient(name: String) async throws -> IngredientSuggestion
    func insertInventory(items: [InventoryInsertRequest]) async throws
    func updateInventory(id: UUID, quantity: Double, unit: String, location: String, expiresAt: String?) async throws
    func deleteInventory(id: UUID) async throws
}

struct IngredientSuggestion: Identifiable, Equatable {
    let id: UUID
    let name: String
    let category: String?
    let unit: String?
    var normalizedName: String? = nil
    var nameKana: String? = nil
    var subUnit: String? = nil
    var subUnitAmount: Double? = nil

    var units: IngredientUnits {
        IngredientUnits(unit: unit, subUnit: subUnit, subUnitAmount: subUnitAmount)
    }

    /// 入力名と完全一致／正規化一致するか（表記揺れの自動紐づけ用）
    func matchesExactly(_ input: String) -> Bool {
        let key = input.ingredientMatchKey()
        guard !key.isEmpty else { return false }
        return [name, normalizedName, nameKana]
            .compactMap { $0 }
            .contains { $0.ingredientMatchKey() == key }
    }
}

struct InventoryInsertRequest: Identifiable {
    let id = UUID()
    let ingredientId: UUID
    let quantity: Double
    let unit: String
    let location: String
    let expiresAt: String?
    let inventoryId: UUID = UUID()
}

#if canImport(Supabase)
import Supabase

final class SupabaseInventoryRepository: InventoryRepository {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

func searchIngredients(keyword: String) async throws -> [IngredientSuggestion] {
    let raw = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !raw.isEmpty else { return [] }

    let uid = try requireSessionUserId()

    let norm = raw.lowercased()
    // 濁音・半濁音を清音化（連濁対策: "とうふ" で "きぬどうふ" を検索できるように）
    let plain = devoiceKana(norm)

    let response = try await client
        .from("ingredients")
        .select("id,name,category,unit,sub_unit,sub_unit_amount,scope,status,owner_user_id,normalized_name,name_kana")
        .or("normalized_name.ilike.\(norm)%,name.ilike.%\(raw)%,name_kana.ilike.%\(norm)%,name_kana_plain.ilike.%\(plain)%")
        .or("and(scope.eq.master,status.eq.active),and(scope.eq.user,owner_user_id.eq.\(uid.uuidString),status.in.(active,pending))")
        .order("name", ascending: true)
        .limit(10)
        .execute()

    let rows: [IngredientRow] = try decodeResponse(data: response.data)
    return rows.map { $0.toSuggestion() }
}

private func devoiceKana(_ input: String) -> String {
    let voiced   = Array("がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽ")
    let unvoiced = Array("かきくけこさしすせそたちつてとはひふへほはひふへほ")
    return String(input.map { ch in
        if let i = voiced.firstIndex(of: ch) { return unvoiced[i] }
        return ch
    })
}


    /// 名前がかなのみの場合にカタカナ→ひらがな化して返す。それ以外は nil。
    private static func hiraganaIfKanaOnly(_ name: String) -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let kana = CharacterSet(charactersIn: "ぁ-んァ-ヶー・")
        guard !trimmed.isEmpty,
              trimmed.unicodeScalars.allSatisfy({ kana.contains($0) }) else { return nil }
        return trimmed.applyingTransform(.hiraganaToKatakana, reverse: true) ?? trimmed
    }

    func insertUserIngredient(name: String) async throws -> IngredientSuggestion {
        // 確実に user_id を取得（ログイン必須）
        let uid = try requireSessionUserId()
        // まず重複チェック（同一ユーザー & scope=user & normalized_name一致）
        let normalized = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let dupResponse = try await client
            .from("ingredients")
            .select("id,name,category,unit,sub_unit,sub_unit_amount,scope,status,owner_user_id,normalized_name,name_kana")
            .eq("scope", value: "user")
            .eq("owner_user_id", value: uid.uuidString) // クエリ条件は文字列で渡す必要がある
            .eq("normalized_name", value: normalized)
            .limit(1)
            .execute()

        let existing: [IngredientRow] = try decodeResponse(data: dupResponse.data)
        if let first = existing.first {
            return first.toSuggestion()
        }


        // ユーザー個人登録: category/unit 等が NULL にならないようデフォルトを入れる。
        // name=表示名、normalized_name=重複チェック・検索用の正規化名（trim+lowercase）。
        // 名前がかなのみなら name_kana にひらがな化して入れる（漢字の読みは推測しない）。
        let payload = UserIngredientInsert(
            name: name,
            normalized_name: normalized,
            name_kana: Self.hiraganaIfKanaOnly(name),
            category: "その他",
            unit: "個",
            base_unit: "個",
            standard_amount: 1,
            storage_type: "fridge",  // 既存値は英語（fridge/pantry/freezer）
            scope: "user",
            status: "pending",
            owner_user_id: uid
        )
        let response = try await client
            .from("ingredients")
            .insert(payload, returning: .representation)
            .single()
            .execute()
        let row: IngredientRow = try decodeResponse(data: response.data)
        return row.toSuggestion()
    }

    func fetchRecentIngredients(limit: Int) async throws -> [IngredientSuggestion] {
        let uid = try requireSessionUserId()
        let response = try await client
            .from("inventory")
            .select("ingredients_id, ingredients:ingredients_id(id, name, category, unit)")
            .eq("user_id", value: uid.uuidString)
            .order("updated_at", ascending: false)
            .limit(limit)
            .execute()

        struct InvWithIngredient: Decodable {
            let ingredients_id: UUID?
            let ingredients: IngredientRow?
        }
        let rows: [InvWithIngredient] = try decodeResponse(data: response.data)
        var seen = Set<UUID>()
        return rows.compactMap { row -> IngredientSuggestion? in
            guard let ing = row.ingredients, let id = row.ingredients_id else { return nil }
            guard seen.insert(id).inserted else { return nil }
            return ing.toSuggestion()
        }
    }

    func insertInventory(items: [InventoryInsertRequest]) async throws {
        guard !items.isEmpty else { return }
        let uid = try requireSessionUserId()
        let today = DateFormatterUtil.todayString()
        let payloads = items.map {
            InventoryInsertRow(
                id: $0.inventoryId,
                ingredients_id: $0.ingredientId,
                quantity: $0.quantity,
                unit: $0.unit,
                expires_at: $0.expiresAt,
                location: $0.location,
                user_id: uid,
                purchased_at: today
            )
        }
        _ = try await client
            .from("inventory")
            .insert(payloads, returning: .minimal)
            .execute()
    }

    func updateInventory(id: UUID, quantity: Double, unit: String, location: String, expiresAt: String?) async throws {
        let uid = try requireSessionUserId()

        struct UpdatePayload: Encodable {
            let quantity: Double
            let unit: String
            let location: String
            let expires_at: String?
            let updated_at: String
        }

        let now = ISO8601DateFormatter().string(from: Date())
        let payload = UpdatePayload(
            quantity: quantity,
            unit: unit,
            location: location,
            expires_at: expiresAt,
            updated_at: now
        )

        _ = try await client
            .from("inventory")
            .update(payload)
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    func deleteInventory(id: UUID) async throws {
        let uid = try requireSessionUserId()

        _ = try await client
            .from("inventory")
            .delete()
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    /// ログイン必須（Magic Link 前提）。未ログインなら明示的にエラーを返す。
    fileprivate func requireSessionUserId() throws -> UUID {
        guard let uid = client.auth.currentSession?.user.id else {
            throw AuthRequiredError()
        }
        return uid
    }
}

struct AuthRequiredError: LocalizedError {
    var errorDescription: String? { "ログインが必要です" }
}

private struct IngredientRow: Decodable {
    let id: UUID
    let name: String
    let category: String?
    let unit: String?
    let scope: String?
    let status: String?
    let owner_user_id: UUID?
    let normalized_name: String?
    let name_kana: String?
    let sub_unit: String?
    let sub_unit_amount: Double?

    func toSuggestion() -> IngredientSuggestion {
        IngredientSuggestion(
            id: id, name: name, category: category, unit: unit,
            normalizedName: normalized_name, nameKana: name_kana,
            subUnit: sub_unit, subUnitAmount: sub_unit_amount
        )
    }
}

private struct UserIngredientInsert: Encodable {
    let name: String
    let normalized_name: String
    let name_kana: String?
    let category: String
    let unit: String
    let base_unit: String
    let standard_amount: Double
    let storage_type: String
    let scope: String
    let status: String
    let owner_user_id: UUID
}

private struct InventoryInsertRow: Encodable {
    let id: UUID
    let ingredients_id: UUID
    let quantity: Double
    let unit: String
    let expires_at: String?
    let location: String
    let user_id: UUID
    let purchased_at: String
}

private func decodeResponse<T: Decodable>(data: Data?) throws -> T {
    return try JSONDecoderUtil.decode(T.self, from: data)
}
#endif
