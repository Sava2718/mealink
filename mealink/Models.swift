import Foundation

struct Recipe: Identifiable {
    let id: UUID
    let name: String
    let description: String?
    let cookTimeMin: Int?
    let servings: Int?
    let cuisine: String?
    let ingredients: [RecipeIngredient]
    let imageURL: URL?

    init(
        id: UUID = UUID(),
        name: String,
        description: String? = nil,
        cookTimeMin: Int? = nil,
        servings: Int? = nil,
        cuisine: String? = nil,
        ingredients: [RecipeIngredient] = [],
        imageURL: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.cookTimeMin = cookTimeMin
        self.servings = servings
        self.cuisine = cuisine
        self.ingredients = ingredients
        self.imageURL = imageURL
    }
}

struct RecipeIngredient: Identifiable {
    let id: UUID
    let name: String
    let amount: String
    let isAlert: Bool

    init(id: UUID = UUID(), name: String, amount: String, isAlert: Bool = false) {
        self.id = id
        self.name = name
        self.amount = amount
        self.isAlert = isAlert
    }
}

struct InventoryItem: Identifiable, Equatable {
    let id: UUID
    let ingredientId: UUID
    let name: String
    let quantityLabel: String
    let unit: String
    let fill: Double
    let emoji: String
    let category: String
    let alert: Bool
    let expiresAt: String?
    let location: String?
    let purchasedAt: String?
    let defaultShelfDays: Int?

    init(
        id: UUID = UUID(),
        ingredientId: UUID = UUID(),
        name: String,
        quantityLabel: String,
        unit: String = "",
        fill: Double,
        emoji: String,
        category: String,
        alert: Bool = false,
        expiresAt: String? = nil,
        location: String? = nil,
        purchasedAt: String? = nil,
        defaultShelfDays: Int? = nil
    ) {
        self.id = id
        self.ingredientId = ingredientId
        self.name = name
        self.quantityLabel = quantityLabel
        self.unit = unit
        self.fill = fill
        self.emoji = emoji
        self.category = category
        self.alert = alert
        self.expiresAt = expiresAt
        self.location = location
        self.purchasedAt = purchasedAt
        self.defaultShelfDays = defaultShelfDays
    }

    /// この在庫行の鮮度。期限判定は行単位が正で、食材単位に混ぜない
    var freshnessLevel: FreshnessLevel {
        FreshnessEstimator.level(purchasedAt: purchasedAt, defaultShelfDays: defaultShelfDays, expiresAt: expiresAt)
    }

    /// この在庫行の期限目安日（expires_at 優先、無ければ購入日 + 標準日持ち日数）
    var useByDate: Date? {
        FreshnessEstimator.useByDate(purchasedAt: purchasedAt, defaultShelfDays: defaultShelfDays, expiresAt: expiresAt)
    }
}

/// Aggregated view of inventory grouped by ingredient
struct AggregatedInventoryItem: Identifiable, Equatable {
    let id: UUID                    // ingredients_id
    let name: String
    let totalQuantity: Double
    let unit: String
    let emoji: String
    let category: String
    let recordCount: Int            // Number of individual records
    let earliestExpiry: String?     // Soonest expiration date (手入力 expires_at)
    let alert: Bool                 // True if expiring/freshness is soon or worse
    let records: [InventoryItem]    // Individual records for detail view
    let purchasedAt: String?        // 最も古い購入日（表示・参考用。判定には使わない）
    let defaultShelfDays: Int?      // 食材マスタの標準日持ち日数

    /// 行ごとに判定した最悪値。追加で買った新しい行に古い行のアラートは付かない
    /// （アラート表示・通知は alertRecords 単位で行う）
    var freshnessLevel: FreshnessLevel {
        records.map(\.freshnessLevel).min { $0.severityRank < $1.severityRank } ?? .unknown
    }

    /// アラート対象の在庫行（そろそろ期限／今日使いたい／要確認）
    var alertRecords: [InventoryItem] {
        records.filter { $0.freshnessLevel.isAlert }
    }
}

struct MealLog: Identifiable {
    let id: UUID
    let time: String
    let menu: String
    let icon: String

    init(id: UUID = UUID(), time: String, menu: String, icon: String) {
        self.id = id
        self.time = time
        self.menu = menu
        self.icon = icon
    }
}

// MARK: - Recipe Detail Models

/// Recipe detail for UI display (from rpc_recipe_requirements)
struct RecipeDetail {
    let id: UUID
    let name: String
    let cuisine: String?
    let cookTime: Int?
    let servings: Int?
    let photoUrl: String?
    let canCook: Bool
    let shortageCount: Int
    let ingredients: [RecipeIngredientDetail]
}

/// Ingredient detail with stock status
struct RecipeIngredientDetail: Identifiable {
    let id = UUID()
    let ingredientId: UUID?
    let name: String
    let requiredAmount: Double?
    let requiredUnit: String
    let inStockAmount: Double?
    let shortageAmount: Double?
    /// 食材マスタのカテゴリ（RPCが返さない場合は在庫側から補完。nilなら名前で推定）
    var category: String? = nil
    /// 在庫に1行でもあるか（調味料の存在判定用。量は見ない）
    var existsInStock: Bool = false

    /// 調味料かどうか。カテゴリが分かればそれが正で、無い場合だけ名前で推定する
    var isSeasoning: Bool {
        SeasoningPolicy.isSeasoning(category: category, name: name)
    }

    var status: IngredientStatus {
        // 調味料は残量管理しない: 在庫にあれば量によらず充足、無ければ不足
        if isSeasoning {
            return existsInStock ? .seasoning : .missing
        }
        // Missing ingredients
        if let shortage = shortageAmount, shortage > 0 {
            return .missing
        }
        // In stock
        if let inStock = inStockAmount, let required = requiredAmount, inStock >= required {
            return .inStock
        }
        if existsInStock && shortageAmount == nil {
            return .inStock
        }
        // Unknown (shouldn't happen but handle gracefully)
        return .unknown
    }
}

/// 調味料の判定方針（2026-12-31決定）:
/// 調味料は残量管理せず、在庫に存在すれば量の比較なしで充足、無ければ不足。
/// レシピ側の必要量表示はそのまま残す。
enum SeasoningPolicy {
    static func isSeasoning(category: String?, name: String) -> Bool {
        if category == "調味料" {
            return true
        }
        // カテゴリが調味料以外でも、名前が調味料なら調味料扱い
        // （酒=飲み物、油=その他などマスタの分類ゆれを吸収する）
        let keywords = ["醤油", "しょうゆ", "塩", "こしょう", "胡椒", "砂糖", "みりん",
                        "酒", "酢", "味噌", "みそ", "油", "ソース", "ケチャップ",
                        "マヨネーズ", "豆板醤", "甜麺醤", "コチュジャン", "だし", "出汁",
                        "コンソメ", "鶏ガラ", "カレー粉", "カレールー", "シチュールー",
                        "片栗粉", "小麦粉", "薄力粉", "パン粉", "ごま", "胡麻",
                        "七味", "一味", "山椒", "わさび", "からし", "マスタード",
                        "はちみつ", "蜂蜜", "バター", "マーガリン", "ドレッシング",
                        "ポン酢", "めんつゆ", "白だし", "焼肉のたれ", "たれ", "タレ"]
        return keywords.contains { name.contains($0) }
    }
}

/// Ingredient status for UI display
enum IngredientStatus {
    case inStock    // ✓ green - have enough
    case missing    // ✗ red - need to buy
    case seasoning  // 調 gray - seasoning/condiment
    case unknown    // default state
}

// MARK: - Favorite Model

struct Favorite: Identifiable, Decodable {
    let id: UUID
    let userId: UUID
    let sourceRecipeId: UUID?
    let favoritedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case sourceRecipeId = "source_recipe_id"
        case favoritedAt = "favorited_at"
    }
}

// MARK: - Meal Record Models

/// Meal record entry for a specific date and meal slot
struct MealRecord: Identifiable, Decodable, Hashable {
    let id: UUID
    let userId: UUID
    let recordDate: String  // "YYYY-MM-DD" format
    let mealSlot: String
    let dailyPlanId: UUID?
    let cookingEventId: UUID?
    let consumedPercent: Double?
    let freeText: String?
    let notes: String?
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id, notes
        case userId = "user_id"
        case recordDate = "record_date"
        case mealSlot = "meal_slot"
        case dailyPlanId = "daily_plan_id"
        case cookingEventId = "cooking_event_id"
        case consumedPercent = "consumed_percent"
        case freeText = "free_text"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// Calendar item for grid display (aggregated view)
struct CalendarMealItem: Identifiable, Decodable, Hashable {
    let recordId: UUID
    let recordDate: String  // "YYYY-MM-DD"
    let mealSlot: String
    let recipeCount: Int
    let firstRecipeId: UUID?
    let firstRecipeName: String?
    let firstRecipePhotoUrl: String?
    let recipeIds: [UUID]
    let recipeNames: [String]
    let cookingEventId: UUID?
    let consumedPercent: Double?
    let freeText: String?
    let displayTitle: String?
    let sourceType: String?

    var id: UUID { recordId }
    var title: String {
        displayTitle ?? firstRecipeName ?? freeText ?? "食事記録"
    }

    var consumedPercentLabel: String? {
        guard let consumedPercent else { return nil }
        return "\(QuantityFormatter.format(consumedPercent))%"
    }

    enum CodingKeys: String, CodingKey {
        case recordId = "record_id"
        case recordDate = "record_date"
        case mealSlot = "meal_slot"
        case recipeCount = "recipe_count"
        case firstRecipeId = "first_recipe_id"
        case firstRecipeName = "first_recipe_name"
        case firstRecipePhotoUrl = "first_recipe_photo_url"
        case recipeIds = "recipe_ids"
        case recipeNames = "recipe_names"
        case cookingEventId = "cooking_event_id"
        case consumedPercent = "consumed_percent"
        case freeText = "free_text"
        case displayTitle = "display_title"
        case sourceType = "source_type"
    }
}

/// Detailed meal record with all recipes
struct MealRecordDetail: Identifiable, Decodable, Hashable {
    let recordId: UUID
    let recordDate: String
    let mealSlot: String
    let notes: String?
    let cookingEventId: UUID?
    let consumedPercent: Double?
    let freeText: String?
    let displayTitle: String?
    let sourceType: String?
    let recipeId: UUID?
    let recipeName: String?
    let recipePhotoUrl: String?
    let cookTime: Int?
    let servings: Int?
    let sortOrder: Int

    var id: String {
        if let recipeId {
            return "\(recordId)-\(recipeId)"
        }
        return "\(recordId)-\(sortOrder)-\(displayName)"
    }

    var displayName: String {
        displayTitle ?? recipeName ?? freeText ?? notes ?? "食事記録"
    }

    var consumedPercentLabel: String? {
        guard let consumedPercent else { return nil }
        return "\(QuantityFormatter.format(consumedPercent))%"
    }

    enum CodingKeys: String, CodingKey {
        case recordId = "record_id"
        case recordDate = "record_date"
        case mealSlot = "meal_slot"
        case notes
        case cookingEventId = "cooking_event_id"
        case consumedPercent = "consumed_percent"
        case freeText = "free_text"
        case displayTitle = "display_title"
        case sourceType = "source_type"
        case recipeId = "recipe_id"
        case recipeName = "recipe_name"
        case recipePhotoUrl = "recipe_photo_url"
        case cookTime = "cook_time"
        case servings
        case sortOrder = "sort_order"
    }
}
