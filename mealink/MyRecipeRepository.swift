import Foundation

struct EditableRecipeIngredient: Identifiable, Hashable {
    let id: UUID
    var ingredientId: UUID?
    var name: String
    var amountText: String
    var unit: String

    init(
        id: UUID = UUID(),
        ingredientId: UUID?,
        name: String,
        amountText: String,
        unit: String
    ) {
        self.id = id
        self.ingredientId = ingredientId
        self.name = name
        self.amountText = amountText
        self.unit = unit
    }

    var amount: Double? {
        QuantityFormatter.parseQuantity(from: amountText)
    }
}

struct EditableRecipeStep: Identifiable, Hashable {
    let id: UUID
    var title: String
    var description: String
    var tips: String

    init(id: UUID = UUID(), title: String, description: String, tips: String = "") {
        self.id = id
        self.title = title
        self.description = description
        self.tips = tips
    }
}

struct SavedMyRecipeStep: Hashable, Codable {
    let title: String
    let description: String
    let tips: String?
}

struct SavedMyRecipeItem: Identifiable, Hashable, Decodable {
    let id: UUID
    let sourceRecipeId: UUID?
    let title: String
    let servings: Double
    let ingredients: [SavedMyRecipeIngredient]
    let notes: String?
    var steps: [SavedMyRecipeStep]? = nil
    let createdAt: String

    var ingredientSummary: String {
        let names = ingredients.map(\.name).filter { !$0.isEmpty }
        guard !names.isEmpty else { return "材料の記録なし" }
        return names.prefix(4).joined(separator: "、")
    }

    enum CodingKeys: String, CodingKey {
        case id
        case sourceRecipeId = "source_recipe_id"
        case title
        case servings
        case ingredients
        case notes
        case steps
        case createdAt = "created_at"
    }
}

struct SavedMyRecipeIngredient: Hashable, Decodable {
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

#if canImport(Supabase)
import Supabase

final class MyRecipeRepository {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    func saveEditedRecipe(recipe: RecipeDetail, ingredients: [EditableRecipeIngredient], notes: String? = nil, steps: [EditableRecipeStep]? = nil) async throws -> UUID {
        let uid = try requireUserId()
        let rows = ingredients
            .map { ingredient in
                MyRecipeIngredientPayload(
                    ingredient_id: ingredient.ingredientId,
                    name: ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines),
                    amount: ingredient.amount,
                    unit: ingredient.unit.trimmingCharacters(in: .whitespacesAndNewlines),
                    note: nil
                )
            }
            .filter { !$0.name.isEmpty }

        struct Payload: Encodable {
            let user_id: UUID
            let source_recipe_id: UUID
            let title: String
            let servings: Double
            let ingredients: [MyRecipeIngredientPayload]
            let notes: String?
            // nil のときは送らない（既存の編集済み手順を消さない／カラム未追加でも材料・メモ保存を壊さない）
            let steps: [SavedMyRecipeStep]?
        }

        let payload = Payload(
            user_id: uid,
            source_recipe_id: recipe.id,
            title: recipe.name,
            servings: Double(recipe.servings ?? AppSettings.currentDefaultServings),
            ingredients: rows,
            notes: notes?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty,
            steps: steps?.map {
                SavedMyRecipeStep(
                    title: $0.title.trimmingCharacters(in: .whitespacesAndNewlines),
                    description: $0.description.trimmingCharacters(in: .whitespacesAndNewlines),
                    tips: $0.tips.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
                )
            }.filter { !$0.title.isEmpty || !$0.description.isEmpty }
        )

        // すでに同じレシピが保存済みの場合は上書き更新する
        let response = try await client
            .from("my_recipes")
            .upsert(payload, onConflict: "user_id,source_recipe_id", returning: .representation)
            .select("id")
            .single()
            .execute()

        let row: MyRecipeIdRow = try JSONDecoderUtil.decode(MyRecipeIdRow.self, from: response.data)
        return row.id
    }

    func deleteRecipe(id: UUID) async throws {
        let uid = try requireUserId()
        try await client
            .from("my_recipes")
            .delete()
            .eq("id", value: id.uuidString)
            .eq("user_id", value: uid.uuidString)
            .execute()
    }

    func fetchSavedRecipe(sourceRecipeId: UUID) async throws -> SavedMyRecipeItem? {
        let uid = try requireUserId()
        do {
            let response = try await client
                .from("my_recipes")
                .select("id,source_recipe_id,title,servings,ingredients,notes,steps,created_at")
                .eq("user_id", value: uid.uuidString)
                .eq("source_recipe_id", value: sourceRecipeId.uuidString)
                .limit(1)
                .execute()
            return try JSONDecoderUtil.decode([SavedMyRecipeItem].self, from: response.data).first
        } catch {
            // steps カラム未追加（マイグレーション未適用）の環境では手順なしで読む
            let response = try await client
                .from("my_recipes")
                .select("id,source_recipe_id,title,servings,ingredients,notes,created_at")
                .eq("user_id", value: uid.uuidString)
                .eq("source_recipe_id", value: sourceRecipeId.uuidString)
                .limit(1)
                .execute()
            return try JSONDecoderUtil.decode([SavedMyRecipeItem].self, from: response.data).first
        }
    }

    func fetchSavedRecipes(limit: Int = 80) async throws -> [SavedMyRecipeItem] {
        let uid = try requireUserId()
        do {
            let response = try await client
                .from("my_recipes")
                .select("id,source_recipe_id,title,servings,ingredients,notes,steps,created_at")
                .eq("user_id", value: uid.uuidString)
                .order("created_at", ascending: false)
                .limit(limit)
                .execute()
            return try JSONDecoderUtil.decode([SavedMyRecipeItem].self, from: response.data)
        } catch {
            // steps カラム未追加（マイグレーション未適用）の環境では手順なしで読む
            let response = try await client
                .from("my_recipes")
                .select("id,source_recipe_id,title,servings,ingredients,notes,created_at")
                .eq("user_id", value: uid.uuidString)
                .order("created_at", ascending: false)
                .limit(limit)
                .execute()
            return try JSONDecoderUtil.decode([SavedMyRecipeItem].self, from: response.data)
        }
    }

    private func requireUserId() throws -> UUID {
        guard let uid = client.auth.currentSession?.user.id else {
            throw AuthRequiredError()
        }
        return uid
    }
}

private struct MyRecipeIngredientPayload: Encodable, Hashable {
    let ingredient_id: UUID?
    let name: String
    let amount: Double?
    let unit: String
    let note: String?
}

private struct MyRecipeIdRow: Decodable {
    let id: UUID
}
#endif

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
