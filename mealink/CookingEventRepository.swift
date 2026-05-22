import Foundation

struct CookingEventItem: Identifiable, Hashable, Decodable {
    let id: UUID
    let sourceRecipeId: UUID?
    let title: String
    let cookedAt: String
    let servingsMade: Double
    let usedIngredients: [CookingEventIngredient]
    let wasEdited: Bool
    let notes: String?
    let createdAt: String?

    var cookedDate: Date? {
        DateParser.parse(cookedAt)
    }

    var cookedDateString: String {
        guard let cookedDate else {
            return String(cookedAt.prefix(10))
        }
        return DateFormatterUtil.toString(cookedDate)
    }

    var cookedDateLabel: String {
        guard let cookedDate else { return cookedAt }
        return DateFormatterUtil.jpMonthDayWeekday.string(from: cookedDate)
    }

    var ingredientSummary: String {
        let names = usedIngredients.map(\.name).filter { !$0.isEmpty }
        guard !names.isEmpty else { return "使った食材の記録なし" }
        return names.prefix(4).joined(separator: "、")
    }

    enum CodingKeys: String, CodingKey {
        case id
        case sourceRecipeId = "source_recipe_id"
        case title
        case cookedAt = "cooked_at"
        case servingsMade = "servings_made"
        case usedIngredients = "used_ingredients"
        case wasEdited = "was_edited"
        case notes
        case createdAt = "created_at"
    }
}

struct CookingEventIngredient: Hashable, Decodable {
    let ingredientId: UUID?
    let name: String
    let amount: Double?
    let unit: String?

    enum CodingKeys: String, CodingKey {
        case ingredientId = "ingredient_id"
        case name
        case amount
        case unit
    }
}

private enum DateParser {
    static func parse(_ value: String) -> Date? {
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = fractional.date(from: value) {
            return date
        }

        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        if let date = plain.date(from: value) {
            return date
        }

        return DateFormatterUtil.toDate(String(value.prefix(10)))
    }
}

protocol CookingEventRepository {
    func fetchRecentEvents(limit: Int) async throws -> [CookingEventItem]
    func fetchEvents(startDate: String, endDate: String) async throws -> [CookingEventItem]
}

#if canImport(Supabase)
import Supabase

final class SupabaseCookingEventRepository: CookingEventRepository {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    func fetchRecentEvents(limit: Int = 50) async throws -> [CookingEventItem] {
        let uid = try requireUserId()
        let response = try await client
            .from("cooking_events")
            .select(selectColumns)
            .eq("user_id", value: uid.uuidString)
            .order("cooked_at", ascending: false)
            .limit(limit)
            .execute()

        return try JSONDecoderUtil.decode([CookingEventItem].self, from: response.data)
    }

    func fetchEvents(startDate: String, endDate: String) async throws -> [CookingEventItem] {
        let uid = try requireUserId()
        let response = try await client
            .from("cooking_events")
            .select(selectColumns)
            .eq("user_id", value: uid.uuidString)
            .gte("cooked_at", value: "\(startDate)T00:00:00+09:00")
            .lte("cooked_at", value: "\(endDate)T23:59:59+09:00")
            .order("cooked_at", ascending: false)
            .execute()

        return try JSONDecoderUtil.decode([CookingEventItem].self, from: response.data)
    }

    private var selectColumns: String {
        "id,source_recipe_id,title,cooked_at,servings_made,used_ingredients,was_edited,notes,created_at"
    }

    private func requireUserId() throws -> UUID {
        guard let uid = client.auth.currentSession?.user.id else {
            throw AuthRequiredError()
        }
        return uid
    }
}
#endif
