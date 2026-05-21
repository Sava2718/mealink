import Foundation

struct LeftoverStockItem: Identifiable, Hashable, Decodable {
    let id: UUID
    let cookingEventId: UUID
    var remainingPercent: Double
    let bestBefore: String?
    let storageLocation: String?
    let notes: String?
    let createdAt: String?
    let cookingEvent: LeftoverCookingEvent?

    var name: String {
        cookingEvent?.title ?? notes ?? "作り置き"
    }

    var quantity: Double {
        remainingPercent
    }

    var sourceRecipeId: UUID? {
        cookingEvent?.sourceRecipeId
    }

    var quantityText: String {
        "残り\(QuantityFormatter.format(remainingPercent))%"
    }

    var isConsumed: Bool {
        remainingPercent <= 0
    }

    enum CodingKeys: String, CodingKey {
        case id
        case cookingEventId = "cooking_event_id"
        case remainingPercent = "remaining_percent"
        case bestBefore = "best_before"
        case storageLocation = "storage_location"
        case notes
        case createdAt = "created_at"
        case cookingEvent = "cooking_events"
    }
}

struct LeftoverCookingEvent: Hashable, Decodable {
    let title: String
    let sourceRecipeId: UUID?

    enum CodingKeys: String, CodingKey {
        case title
        case sourceRecipeId = "source_recipe_id"
    }
}

struct LeftoverStockInsertRequest {
    let name: String
    let quantity: Double
    let unit: String
    let sourceRecipeId: UUID?
    let bestBefore: String?
}

protocol LeftoverStockRepository {
    func fetchActiveItems() async throws -> [LeftoverStockItem]
    func addItem(_ request: LeftoverStockInsertRequest) async throws
    func addStock(cookingEventId: UUID, remainingPercent: Double, bestBefore: String?, storageLocation: String) async throws
    func consume(id: UUID, remainingQuantity: Double) async throws
}

#if canImport(Supabase)
import Supabase

final class SupabaseLeftoverStockRepository: LeftoverStockRepository {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    func fetchActiveItems() async throws -> [LeftoverStockItem] {
        let uid = try requireUserId()
        let response = try await client
            .from("leftover_stock")
            .select("id,cooking_event_id,remaining_percent,best_before,storage_location,notes,created_at,cooking_events(title,source_recipe_id)")
            .eq("user_id", value: uid.uuidString)
            .gt("remaining_percent", value: 0)
            .order("best_before", ascending: true)
            .execute()

        let rows: [LeftoverStockItem] = try JSONDecoderUtil.decode([LeftoverStockItem].self, from: response.data)
        return rows.filter { !$0.isConsumed }
    }

    func addItem(_ request: LeftoverStockInsertRequest) async throws {
        let uid = try requireUserId()
        let eventPayload = CookingEventInsertPayload(
            user_id: uid,
            source_recipe_id: request.sourceRecipeId,
            title: request.name,
            servings_made: max(request.quantity, 1),
            used_ingredients: [],
            was_edited: false,
            notes: request.unit.isEmpty ? nil : "\(QuantityFormatter.format(max(request.quantity, 1)))\(request.unit)"
        )

        let eventResponse = try await client
            .from("cooking_events")
            .insert(eventPayload, returning: .representation)
            .single()
            .execute()
        let eventRow: CookingEventIdRow = try JSONDecoderUtil.decode(CookingEventIdRow.self, from: eventResponse.data)

        try await addStock(
            cookingEventId: eventRow.id,
            remainingPercent: 100,
            bestBefore: request.bestBefore,
            storageLocation: "冷蔵"
        )
    }

    func addStock(cookingEventId: UUID, remainingPercent: Double, bestBefore: String?, storageLocation: String) async throws {
        let uid = try requireUserId()
        let stockPayload = LeftoverStockInsertPayload(
            user_id: uid,
            cooking_event_id: cookingEventId,
            remaining_percent: min(max(remainingPercent, 0), 100),
            best_before: bestBefore,
            storage_location: storageLocation,
            notes: nil
        )

        _ = try await client
            .from("leftover_stock")
            .insert(stockPayload, returning: .minimal)
            .execute()
    }

    func consume(id: UUID, remainingQuantity: Double) async throws {
        let uid = try requireUserId()
        let now = ISO8601DateFormatter().string(from: Date())
        let payload = LeftoverStockUpdatePayload(
            remaining_percent: max(remainingQuantity, 0),
            updated_at: now
        )

        _ = try await client
            .from("leftover_stock")
            .update(payload)
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    private func requireUserId() throws -> UUID {
        guard let uid = client.auth.currentSession?.user.id else {
            throw AuthRequiredError()
        }
        return uid
    }
}

private struct CookingEventInsertPayload: Encodable {
    let user_id: UUID
    let source_recipe_id: UUID?
    let title: String
    let servings_made: Double
    let used_ingredients: [String]
    let was_edited: Bool
    let notes: String?
}

private struct CookingEventIdRow: Decodable {
    let id: UUID
}

private struct LeftoverStockInsertPayload: Encodable {
    let user_id: UUID
    let cooking_event_id: UUID
    let remaining_percent: Double
    let best_before: String?
    let storage_location: String
    let notes: String?
}

private struct LeftoverStockUpdatePayload: Encodable {
    let remaining_percent: Double
    let updated_at: String
}
#endif
