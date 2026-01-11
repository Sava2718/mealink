import Foundation

protocol DataProvider {
    func fetchRecipeSummary() async throws -> [DBRecipeSummaryRow]
    func fetchRecipeRequirements(recipeId: UUID) async throws -> [DBRecipeRequirementRow]
    func fetchInventory() async throws -> [InventoryItem]
    func fetchAggregatedInventory() async throws -> [AggregatedInventoryItem]
    func fetchTodayDinnerRecipes() async throws -> [DBRecipeSummaryRow]
}

struct DBRecipeSummaryRow: Identifiable, Decodable, Hashable {
    let recipe_id: UUID
    let recipe_name: String
    let cuisine: String?
    let cook_time: Int?
    let servings: Int?
    let photo_url: String?
    let shortage_items_count: Int
    let can_cook: Bool

    var id: UUID { recipe_id }

    enum CodingKeys: String, CodingKey {
        case recipe_id
        case recipe_name
        case cuisine
        case cook_time
        case servings
        case photo_url
        case shortage_items_count
        case can_cook
    }
}

struct DBRecipeRequirementRow: Identifiable, Decodable, Hashable {
    // JSONに id は無いので計算プロパティで一意キーを生成
    let ingredientName: String
    let requiredAmount: Int?
    let requiredUnit: String
    let inStockAmount: Double?
    let shortageAmount: Double?
    let recipeId: UUID?
    let recipeName: String?

    var id: String { "\(ingredientName)|\(requiredUnit)" }

    enum CodingKeys: String, CodingKey {
        case ingredientName = "ingredient_name"
        case requiredAmount = "required_amount"
        case requiredUnit = "required_unit"
        case inStockAmount = "in_stock_amount"
        case shortageAmount = "shortage_amount"
        case recipeId = "recipe_id"
        case recipeName = "recipe_name"
    }
}

/// Mock implementation to unblock UI until DB is wired.
final class MockDataProvider: DataProvider {
    func fetchRecipeSummary() async throws -> [DBRecipeSummaryRow] {
        [
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "鶏肉と野菜のパステルグリル",
                cuisine: "洋食",
                cook_time: 15,
                servings: 2,
                photo_url: nil,
                shortage_items_count: 1,
                can_cook: false
            )
        ]
    }

    func fetchRecipeRequirements(recipeId: UUID) async throws -> [DBRecipeRequirementRow] {
        [
            DBRecipeRequirementRow(
                ingredientName: "にんじん",
                requiredAmount: 2,
                requiredUnit: "本",
                inStockAmount: 1,
                shortageAmount: 1,
                recipeId: recipeId,
                recipeName: "サンプル"
            )
        ]
    }

    func fetchInventory() async throws -> [InventoryItem] {
        let carrotId = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let tomatoId = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
        let cabbageId = UUID(uuidString: "00000000-0000-0000-0000-000000000003")!
        let chickenId = UUID(uuidString: "00000000-0000-0000-0000-000000000004")!

        return [
            InventoryItem(id: UUID(), ingredientId: carrotId, name: "にんじん", quantityLabel: "1本", fill: 0.4, emoji: "🥕", category: "野菜", alert: false, expiresAt: "2026-01-15", location: "冷蔵庫"),
            InventoryItem(id: UUID(), ingredientId: carrotId, name: "にんじん", quantityLabel: "2本", fill: 0.8, emoji: "🥕", category: "野菜", alert: false, expiresAt: "2026-01-20", location: "野菜室"),
            InventoryItem(id: UUID(), ingredientId: tomatoId, name: "トマト", quantityLabel: "2個", fill: 0.25, emoji: "🍅", category: "野菜", alert: true, expiresAt: "2026-01-12", location: "冷蔵庫"),
            InventoryItem(id: UUID(), ingredientId: tomatoId, name: "トマト", quantityLabel: "1個", fill: 0.12, emoji: "🍅", category: "野菜", alert: false, expiresAt: "2026-01-18", location: "冷蔵庫"),
            InventoryItem(id: UUID(), ingredientId: cabbageId, name: "キャベツ", quantityLabel: "半玉", fill: 0.6, emoji: "🥬", category: "野菜", alert: false, expiresAt: "2026-01-16", location: "野菜室"),
            InventoryItem(id: UUID(), ingredientId: chickenId, name: "鶏むね肉", quantityLabel: "300g", fill: 0.75, emoji: "🍗", category: "肉・魚", alert: true, expiresAt: "2026-01-13", location: "冷蔵庫"),
        ]
    }

    func fetchAggregatedInventory() async throws -> [AggregatedInventoryItem] {
        let items = try await fetchInventory()
        return aggregateInventory(items: items)
    }

    private func aggregateInventory(items: [InventoryItem]) -> [AggregatedInventoryItem] {
        let grouped = Dictionary(grouping: items, by: { $0.ingredientId })

        return grouped.map { ingredientId, records in
            let totalQuantity = Double(records.count) // Simplified for mock
            let unit = extractUnit(from: records.first?.quantityLabel ?? "")
            let earliestExpiry = records.compactMap { $0.expiresAt }.sorted().first
            let alert = records.contains { $0.alert }

            return AggregatedInventoryItem(
                id: ingredientId,
                name: records.first?.name ?? "",
                totalQuantity: totalQuantity,
                unit: unit,
                emoji: records.first?.emoji ?? "🥫",
                category: records.first?.category ?? "その他",
                recordCount: records.count,
                earliestExpiry: earliestExpiry,
                alert: alert,
                records: records
            )
        }.sorted { $0.name < $1.name }
    }

    private func extractUnit(from label: String) -> String {
        // Simple unit extraction for mock (本, 個, g, etc.)
        if label.contains("本") { return "本" }
        if label.contains("個") { return "個" }
        if label.contains("g") { return "g" }
        if label.contains("玉") { return "玉" }
        return ""
    }

    func fetchTodayDinnerRecipes() async throws -> [DBRecipeSummaryRow] {
        [
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "鶏肉と野菜のパステルグリル",
                cuisine: "洋食",
                cook_time: 15,
                servings: 2,
                photo_url: nil,
                shortage_items_count: 1,
                can_cook: false
            ),
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "味噌汁",
                cuisine: "汁物",
                cook_time: 10,
                servings: 2,
                photo_url: nil,
                shortage_items_count: 0,
                can_cook: true
            ),
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "サラダ",
                cuisine: "副菜",
                cook_time: 5,
                servings: 2,
                photo_url: nil,
                shortage_items_count: 0,
                can_cook: true
            )
        ]
    }
}

#if canImport(Supabase)
import Supabase

final class SupabaseDataProvider: DataProvider {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func fetchRecipeSummary() async throws -> [DBRecipeSummaryRow] {
        let response = try await client
            .rpc("rpc_recipe_summary")
            .execute()

        let raw = String(data: response.data ?? Data(), encoding: .utf8)
        if let raw { print("[RecipeSummary] raw json:", raw) }

        do {
            let rows: [DBRecipeSummaryRow] = try decodeResponse(data: response.data)
            print("[RecipeSummary] count:", rows.count)
            return rows
        } catch {
            if let raw { print("[RecipeSummary] decode error raw:", raw) }
            throw error
        }
    }

    func fetchRecipeRequirements(recipeId: UUID) async throws -> [DBRecipeRequirementRow] {
        let response = try await client
            .rpc("rpc_recipe_requirements", params: ["p_recipe_id": recipeId.uuidString])
            .execute()

        let raw = String(data: response.data ?? Data(), encoding: .utf8)
        if let raw { print("[RecipeRequirements] raw json:", raw) }

        do {
            let rows: [DBRecipeRequirementRow] = try decodeResponse(data: response.data)
            print("[RecipeRequirements] count:", rows.count)
            return rows
        } catch {
            if let raw { print("[RecipeRequirements] decode error raw:", raw) }
            throw error
        }
    }

    func fetchInventory() async throws -> [InventoryItem] {
        let query = """
id,
user_id,
ingredients_id,
quantity,
unit,
location,
expires_at,
updated_at,
ingredients:ingredients_id(
  name,
  category,
  unit
)
"""
        print("📦 [SupabaseDataProvider] Fetching inventory from database...")
        let response = try await client
            .from("inventory")
            .select(query)
            .execute()

        let raw = String(data: response.data ?? Data(), encoding: .utf8)
        if let raw { print("[Inventory] raw json:", raw) }

        let rows: [InventoryRow] = try decodeResponse(data: response.data)
        print("✅ [SupabaseDataProvider] Fetched \(rows.count) inventory rows")
        return rows.map { $0.toDomain() }
    }

    func fetchAggregatedInventory() async throws -> [AggregatedInventoryItem] {
        print("📊 [SupabaseDataProvider] Starting aggregation...")
        let items = try await fetchInventory()
        print("📊 [SupabaseDataProvider] Got \(items.count) items, now aggregating...")
        let result = aggregateInventory(items: items)
        print("✅ [SupabaseDataProvider] Aggregation complete: \(result.count) aggregated items")
        return result
    }

    private func aggregateInventory(items: [InventoryItem]) -> [AggregatedInventoryItem] {
        let grouped = Dictionary(grouping: items, by: { $0.ingredientId })

        return grouped.map { ingredientId, records in
            // Calculate total quantity (sum all quantities)
            let totalQuantity = records.compactMap { record -> Double? in
                // Parse quantity from quantityLabel (e.g., "2個" -> 2.0, "300g" -> 300.0)
                let label = record.quantityLabel
                let numericString = label.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                return Double(numericString)
            }.reduce(0, +)

            // Use unit from first record
            let unit = extractUnit(from: records.first?.quantityLabel ?? "")

            // Find earliest expiration date
            let earliestExpiry = records.compactMap { $0.expiresAt }.sorted().first

            // Check if any record has alert status
            let alert = records.contains { $0.alert } || isExpiringSoon(expiresAt: earliestExpiry)

            return AggregatedInventoryItem(
                id: ingredientId,
                name: records.first?.name ?? "",
                totalQuantity: totalQuantity,
                unit: unit,
                emoji: records.first?.emoji ?? "🥫",
                category: records.first?.category ?? "その他",
                recordCount: records.count,
                earliestExpiry: earliestExpiry,
                alert: alert,
                records: records
            )
        }.sorted { $0.name < $1.name }
    }

    private func extractUnit(from label: String) -> String {
        // Extract unit from quantityLabel (e.g., "2個" -> "個", "300g" -> "g")
        if label.contains("本") { return "本" }
        if label.contains("個") { return "個" }
        if label.contains("g") { return "g" }
        if label.contains("kg") { return "kg" }
        if label.contains("玉") { return "玉" }
        if label.contains("ml") { return "ml" }
        if label.contains("L") { return "L" }
        if label.contains("枚") { return "枚" }
        if label.contains("パック") { return "パック" }
        return ""
    }

    private func isExpiringSoon(expiresAt: String?) -> Bool {
        guard let expiresAt else { return false }

        // Parse ISO8601 date string
        let formatter = ISO8601DateFormatter()
        guard let expiryDate = formatter.date(from: expiresAt) else { return false }

        // Check if expiring within 3 days
        let now = Date()
        let threeDaysFromNow = Calendar.current.date(byAdding: .day, value: 3, to: now) ?? now
        return expiryDate <= threeDaysFromNow
    }

    func fetchTodayDinnerRecipes() async throws -> [DBRecipeSummaryRow] {
        // Calculate today's date in JST (same pattern as DailyPlanRepository)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? .current
        let comps = calendar.dateComponents([.year, .month, .day], from: Date())
        let date = calendar.date(from: comps) ?? Date()
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: date)

        let response = try await client
            .rpc(
                "rpc_today_dinner_recipes",
                params: ["p_plan_date": todayString]
            )
            .execute()

        let raw = String(data: response.data ?? Data(), encoding: .utf8)
        if let raw { print("[TodayDinnerRecipes] raw json:", raw) }

        do {
            let rows: [DBRecipeSummaryRow] = try decodeResponse(data: response.data)
            print("[TodayDinnerRecipes] count:", rows.count)
            return rows
        } catch {
            if let raw { print("[TodayDinnerRecipes] decode error raw:", raw) }
            throw error
        }
    }
}

private struct InventoryRow: Decodable {
    let id: UUID?
    let user_id: UUID?
    let ingredients_id: UUID?
    let quantity: Double?
    let unit: String?
    let location: String?
    let expires_at: String?
    let updated_at: String?
    let ingredients: IngredientRow?

    func toDomain() -> InventoryItem {
        let qtyLabel: String
        if let quantity, let unit, !unit.isEmpty {
            qtyLabel = "\(quantity)\(unit)"
        } else if let quantity {
            qtyLabel = "\(quantity)"
        } else {
            qtyLabel = unit ?? ""
        }
        let fill = min(max((quantity ?? 0) / 5.0, 0), 1) // placeholder gauge

        return InventoryItem(
            id: id ?? UUID(),
            ingredientId: ingredients_id ?? UUID(),
            name: ingredients?.name ?? "食材ID: \(ingredients_id?.uuidString.prefix(8) ?? "unknown")",
            quantityLabel: qtyLabel,
            fill: fill,
            emoji: emojiFor(category: ingredients?.category ?? "その他"),
            category: ingredients?.category ?? "その他",
            alert: false,
            expiresAt: expires_at,
            location: location
        )
    }
}

private struct IngredientRow: Decodable {
    let name: String?
    let category: String?
    let unit: String?
}

// MARK: - Decode helper

private func decodeResponse<T: Decodable>(data: Data?) throws -> T {
    let decoder = JSONDecoder()
    guard let data else {
        throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Empty response"))
    }
    return try decoder.decode(T.self, from: data)
}

private func emojiFor(category: String) -> String {
    if category.contains("肉") { return "🍗" }
    if category.contains("魚") { return "🐟" }
    if category.contains("野菜") { return "🥕" }
    if category.contains("果") { return "🍎" }
    return "🥫"
}
#endif
