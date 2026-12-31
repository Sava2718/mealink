import Foundation

protocol DataProvider {
    func fetchRecipeSummary() async throws -> [DBRecipeSummaryRow]
    func fetchRecipeRequirements(recipeId: UUID) async throws -> [DBRecipeRequirementRow]
    func fetchRecipesByIngredientId(ingredientId: UUID) async throws -> [DBRecipeSummaryRow]
    /// 指定した食材を使うレシピを、レシピID → 使う食材ID で返す（使い切り提案の並べ替え用）
    func fetchIngredientUsage(ingredientIds: [UUID]) async throws -> [UUID: Set<UUID>]
    func fetchInventory() async throws -> [InventoryItem]
    func fetchAggregatedInventory() async throws -> [AggregatedInventoryItem]
    func fetchTodayDinnerRecipes() async throws -> [DBRecipeSummaryRow]
}

struct DBRecipeSummaryRow: Identifiable, Decodable, Hashable {
    let recipe_id: UUID
    let recipe_name: String
    let name_kana: String?
    let cuisine: String?
    let category: String?
    let cook_time: Int?
    let servings: Int?
    let photo_url: String?
    let thumb_url: String?
    let shortage_items_count: Int
    let can_cook: Bool
    let sort_order: Int?
    /// 在庫に無いが、無くても作れる調味料の名前（味の決め手になる調味料は shortage_items_count 側に入る）
    let missing_seasonings: [String]

    var id: UUID { recipe_id }

    enum CodingKeys: String, CodingKey {
        case recipe_id
        case recipe_name
        case name_kana
        case cuisine
        case category
        case cook_time
        case servings
        case photo_url
        case thumb_url
        case shortage_items_count
        case can_cook
        case sort_order
        case missing_seasonings
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        recipe_id = try container.decode(UUID.self, forKey: .recipe_id)
        recipe_name = try container.decodeIfPresent(String.self, forKey: .recipe_name) ?? ""
        name_kana = try container.decodeIfPresent(String.self, forKey: .name_kana)
        cuisine = try container.decodeIfPresent(String.self, forKey: .cuisine)
        category = try container.decodeIfPresent(String.self, forKey: .category)
        cook_time = try container.decodeIfPresent(Int.self, forKey: .cook_time)
        servings = try container.decodeIfPresent(Int.self, forKey: .servings)
        photo_url = try container.decodeIfPresent(String.self, forKey: .photo_url)
        thumb_url = try container.decodeIfPresent(String.self, forKey: .thumb_url)
        shortage_items_count = try container.decodeIfPresent(Int.self, forKey: .shortage_items_count) ?? 0
        // RPCがnullを返すレシピがあるため、nullはfalseに寄せる
        can_cook = try container.decodeIfPresent(Bool.self, forKey: .can_cook) ?? false
        sort_order = try container.decodeIfPresent(Int.self, forKey: .sort_order)
        missing_seasonings = try container.decodeIfPresent([String].self, forKey: .missing_seasonings) ?? []
    }

    init(recipe_id: UUID, recipe_name: String, name_kana: String?, cuisine: String?, category: String?, cook_time: Int?, servings: Int?, photo_url: String?, thumb_url: String?, shortage_items_count: Int, can_cook: Bool, sort_order: Int?, missing_seasonings: [String] = []) {
        self.recipe_id = recipe_id
        self.recipe_name = recipe_name
        self.name_kana = name_kana
        self.cuisine = cuisine
        self.category = category
        self.cook_time = cook_time
        self.servings = servings
        self.photo_url = photo_url
        self.thumb_url = thumb_url
        self.shortage_items_count = shortage_items_count
        self.can_cook = can_cook
        self.sort_order = sort_order
        self.missing_seasonings = missing_seasonings
    }

    /// 作れるレシピで足りない調味料の表示文言（例:「オイスターソースなし」「すりごまほか1つなし」）。無ければ nil
    var missingSeasoningNote: String? {
        guard can_cook else { return nil }
        return SeasoningPolicy.missingNote(missing_seasonings)
    }
}

struct DBRecipeRequirementRow: Identifiable, Decodable, Hashable {
    let ingredientId: UUID?
    let ingredientName: String
    let requiredAmount: Double?
    let requiredUnit: String
    let inStockAmount: Double?
    let shortageAmount: Double?
    let recipeId: UUID?
    let recipeName: String?
    /// 食材カテゴリ。現行RPCは返さないため任意（SQL適用後は ingredient_category で返る想定）
    var ingredientCategory: String? = nil
    /// 無いと別の料理になる味の決め手（カレールー等）か。無ければ「作れない」扱いにする
    var isKeySeasoning: Bool = false

    var id: String { "\(ingredientName)|\(requiredUnit)" }

    enum CodingKeys: String, CodingKey {
        case ingredientId = "ingredient_id"
        case ingredientName = "ingredient_name"
        case requiredAmount = "required_amount"
        case requiredUnit = "required_unit"
        case inStockAmount = "in_stock_amount"
        case shortageAmount = "shortage_amount"
        case recipeId = "recipe_id"
        case recipeName = "recipe_name"
        case ingredientCategory = "ingredient_category"
        case isKeySeasoning = "is_key_seasoning"
        case category
    }
}

extension DBRecipeRequirementRow {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        ingredientId = try container.decodeIfPresent(UUID.self, forKey: .ingredientId)
        ingredientName = try container.decodeIfPresent(String.self, forKey: .ingredientName) ?? ""
        requiredAmount = try container.decodeIfPresent(Double.self, forKey: .requiredAmount)
        // 適量表記など unit が null の材料があるため、デコード失敗にせず「適量」に寄せる
        requiredUnit = try container.decodeIfPresent(String.self, forKey: .requiredUnit) ?? "適量"
        inStockAmount = try container.decodeIfPresent(Double.self, forKey: .inStockAmount)
        shortageAmount = try container.decodeIfPresent(Double.self, forKey: .shortageAmount)
        recipeId = try container.decodeIfPresent(UUID.self, forKey: .recipeId)
        recipeName = try container.decodeIfPresent(String.self, forKey: .recipeName)
        ingredientCategory = try container.decodeIfPresent(String.self, forKey: .ingredientCategory)
            ?? container.decodeIfPresent(String.self, forKey: .category)
        isKeySeasoning = try container.decodeIfPresent(Bool.self, forKey: .isKeySeasoning) ?? false
    }
}

/// Mock implementation to unblock UI until DB is wired.
final class MockDataProvider: DataProvider {
    func fetchRecipeSummary() async throws -> [DBRecipeSummaryRow] {
        [
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "鶏肉と野菜のパステルグリル",
                name_kana: nil,
                cuisine: "洋食",
                category: "main",
                cook_time: 15,
                servings: 2,
                photo_url: nil,
                thumb_url: nil,
                shortage_items_count: 1,
                can_cook: false,
                sort_order: nil
            )
        ]
    }

    func fetchRecipeRequirements(recipeId: UUID) async throws -> [DBRecipeRequirementRow] {
        [
            DBRecipeRequirementRow(
                ingredientId: nil,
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

    func fetchRecipesByIngredientId(ingredientId: UUID) async throws -> [DBRecipeSummaryRow] {
        try await fetchRecipeSummary()
    }

    func fetchIngredientUsage(ingredientIds: [UUID]) async throws -> [UUID: Set<UUID>] {
        [:]
    }

    func fetchInventory() async throws -> [InventoryItem] {
        let carrotId = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let tomatoId = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
        let cabbageId = UUID(uuidString: "00000000-0000-0000-0000-000000000003")!
        let chickenId = UUID(uuidString: "00000000-0000-0000-0000-000000000004")!

        return [
            InventoryItem(id: UUID(), ingredientId: carrotId, name: "にんじん", quantityLabel: "1本", unit: "本", fill: 0.4, emoji: "🥕", category: "野菜", alert: false, expiresAt: "2026-01-15", location: "冷蔵庫"),
            InventoryItem(id: UUID(), ingredientId: carrotId, name: "にんじん", quantityLabel: "2本", unit: "本", fill: 0.8, emoji: "🥕", category: "野菜", alert: false, expiresAt: "2026-01-20", location: "野菜室"),
            InventoryItem(id: UUID(), ingredientId: tomatoId, name: "トマト", quantityLabel: "2個", unit: "個", fill: 0.25, emoji: "🍅", category: "野菜", alert: true, expiresAt: "2026-01-12", location: "冷蔵庫"),
            InventoryItem(id: UUID(), ingredientId: tomatoId, name: "トマト", quantityLabel: "1個", unit: "個", fill: 0.12, emoji: "🍅", category: "野菜", alert: false, expiresAt: "2026-01-18", location: "冷蔵庫"),
            InventoryItem(id: UUID(), ingredientId: cabbageId, name: "キャベツ", quantityLabel: "半玉", unit: "玉", fill: 0.6, emoji: "🥬", category: "野菜", alert: false, expiresAt: "2026-01-16", location: "野菜室"),
            InventoryItem(id: UUID(), ingredientId: chickenId, name: "鶏むね肉", quantityLabel: "300g", unit: "g", fill: 0.75, emoji: "🍗", category: "肉・魚", alert: true, expiresAt: "2026-01-13", location: "冷蔵庫"),
        ]
    }

    func fetchAggregatedInventory() async throws -> [AggregatedInventoryItem] {
        let items = try await fetchInventory()
        return aggregateInventory(items: items)
    }

    private func aggregateInventory(items: [InventoryItem]) -> [AggregatedInventoryItem] {
        let grouped = Dictionary(grouping: items, by: { $0.ingredientId })

        return grouped.map { ingredientId, records in
            let totalQuantity = records
                .compactMap { QuantityFormatter.parseQuantity(from: $0.quantityLabel) }
                .reduce(0, +)
            let unit = extractUnit(from: records.first?.quantityLabel ?? "")
            let earliestExpiry = records.compactMap { $0.expiresAt }.sorted().first
            let oldestPurchasedAt = records.compactMap { $0.purchasedAt }.sorted().first
            let shelfDays = records.first?.defaultShelfDays

            // 期限判定は在庫行単位。最古購入日と最早期限を別行から混ぜない
            let alert = records.contains { $0.alert || $0.freshnessLevel.isAlert }
            let sortedRecords = records.sorted {
                ($0.useByDate ?? .distantFuture) < ($1.useByDate ?? .distantFuture)
            }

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
                records: sortedRecords,
                purchasedAt: oldestPurchasedAt,
                defaultShelfDays: shelfDays
            )
        }.sorted { $0.name < $1.name }
    }

    private func extractUnit(from label: String) -> String {
        return UnitExtractor.extract(from: label)
    }

    func fetchTodayDinnerRecipes() async throws -> [DBRecipeSummaryRow] {
        [
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "鶏肉と野菜のパステルグリル",
                name_kana: nil,
                cuisine: "洋食",
                category: "main",
                cook_time: 15,
                servings: 2,
                photo_url: nil,
                thumb_url: nil,
                shortage_items_count: 1,
                can_cook: false,
                sort_order: 0
            ),
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "味噌汁",
                name_kana: nil,
                cuisine: nil,
                category: "soup",
                cook_time: 10,
                servings: 2,
                photo_url: nil,
                thumb_url: nil,
                shortage_items_count: 0,
                can_cook: true,
                sort_order: 1
            ),
            DBRecipeSummaryRow(
                recipe_id: UUID(),
                recipe_name: "サラダ",
                name_kana: nil,
                cuisine: nil,
                category: "side",
                cook_time: 5,
                servings: 2,
                photo_url: nil,
                thumb_url: nil,
                shortage_items_count: 0,
                can_cook: true,
                sort_order: 2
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

    func fetchRecipesByIngredientId(ingredientId: UUID) async throws -> [DBRecipeSummaryRow] {
        // Run both queries in parallel: full summary + ingredient→recipe_id lookup (uses idx_recipe_ingredients_ingredient_id)
        async let summariesTask: [DBRecipeSummaryRow] = fetchRecipeSummary()
        async let idResponseTask = client
            .from("recipe_ingredients")
            .select("recipe_id")
            .eq("ingredient_id", value: ingredientId.uuidString)
            .execute()

        let (summaries, idResponse) = try await (summariesTask, idResponseTask)

        struct RecipeIdRow: Decodable { let recipe_id: UUID }
        let idRows: [RecipeIdRow] = try decodeResponse(data: idResponse.data)
        let matchingIds = Set(idRows.map { $0.recipe_id })

        return summaries.filter { matchingIds.contains($0.recipe_id) }
    }

    func fetchIngredientUsage(ingredientIds: [UUID]) async throws -> [UUID: Set<UUID>] {
        guard !ingredientIds.isEmpty else { return [:] }
        let response = try await client
            .from("recipe_ingredients")
            .select("recipe_id,ingredient_id")
            .in("ingredient_id", values: ingredientIds.map(\.uuidString))
            .execute()

        struct UsageRow: Decodable {
            let recipe_id: UUID
            let ingredient_id: UUID
        }
        let rows: [UsageRow] = try decodeResponse(data: response.data)
        return Dictionary(grouping: rows, by: \.recipe_id)
            .mapValues { Set($0.map(\.ingredient_id)) }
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
purchased_at,
updated_at,
ingredients:ingredients_id(
  name,
  category,
  unit,
  default_shelf_days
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
            let totalQuantity = records.compactMap { record -> Double? in
                QuantityFormatter.parseQuantity(from: record.quantityLabel)
            }.reduce(0, +)

            let unit = extractUnit(from: records.first?.quantityLabel ?? "")
            let earliestExpiry = records.compactMap { $0.expiresAt }.sorted().first
            let oldestPurchasedAt = records.compactMap { $0.purchasedAt }.sorted().first
            let shelfDays = records.first?.defaultShelfDays

            // 期限判定は在庫行単位。最古購入日と最早期限を別行から混ぜない
            let alert = records.contains { $0.alert || $0.freshnessLevel.isAlert }
            let sortedRecords = records.sorted {
                ($0.useByDate ?? .distantFuture) < ($1.useByDate ?? .distantFuture)
            }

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
                records: sortedRecords,
                purchasedAt: oldestPurchasedAt,
                defaultShelfDays: shelfDays
            )
        }.sorted { $0.name < $1.name }
    }

    private func extractUnit(from label: String) -> String {
        return UnitExtractor.extract(from: label)
    }

    func fetchTodayDinnerRecipes() async throws -> [DBRecipeSummaryRow] {
        // Use DateFormatterUtil for consistent date formatting
        let todayString = DateFormatterUtil.todayString()
        print("🔍 [TodayDinnerRecipes] Calling RPC with date:", todayString)

        do {
            let response = try await client
                .rpc(
                    "rpc_today_dinner_recipes",
                    params: ["p_plan_date": todayString]
                )
                .execute()

            let raw = String(data: response.data ?? Data(), encoding: .utf8)
            print("📦 [TodayDinnerRecipes] Raw response:", raw ?? "nil")

            let rows: [DBRecipeSummaryRow] = try decodeResponse(data: response.data)
            print("✅ [TodayDinnerRecipes] Successfully decoded \(rows.count) recipes")
            return rows
        } catch {
            print("❌ [TodayDinnerRecipes] Error:", error.localizedDescription)
            if let error = error as? DecodingError {
                print("❌ [TodayDinnerRecipes] Decoding error details:", error)
            }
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
    let purchased_at: String?
    let updated_at: String?
    let ingredients: IngredientRow?

    func toDomain() -> InventoryItem {
        let qtyLabel: String
        if let quantity, let unit, !unit.isEmpty {
            qtyLabel = QuantityFormatter.formatWithUnit(quantity, unit: unit)
        } else if let quantity {
            qtyLabel = QuantityFormatter.format(quantity)
        } else {
            qtyLabel = unit ?? ""
        }
        let fill = min(max((quantity ?? 0) / 5.0, 0), 1) // placeholder gauge

        return InventoryItem(
            id: id ?? UUID(),
            ingredientId: ingredients_id ?? UUID(),
            name: ingredients?.name ?? "食材ID: \(ingredients_id?.uuidString.prefix(8) ?? "unknown")",
            quantityLabel: qtyLabel,
            unit: unit ?? ingredients?.unit ?? "",
            fill: fill,
            emoji: emojiFor(category: ingredients?.category ?? "その他"),
            category: ingredients?.category ?? "その他",
            alert: false,
            expiresAt: expires_at,
            location: location,
            purchasedAt: purchased_at,
            defaultShelfDays: ingredients?.default_shelf_days
        )
    }
}

private struct IngredientRow: Decodable {
    let name: String?
    let category: String?
    let unit: String?
    let default_shelf_days: Int?
}

// MARK: - Decode helper

private func decodeResponse<T: Decodable>(data: Data?) throws -> T {
    return try JSONDecoderUtil.decode(T.self, from: data)
}

private func emojiFor(category: String) -> String {
    if category.contains("肉") { return "🍗" }
    if category.contains("魚") { return "🐟" }
    if category.contains("野菜") { return "🥕" }
    if category.contains("果") { return "🍎" }
    return "🥫"
}
#endif
