import Foundation

#if canImport(Supabase)
import Supabase

@MainActor
final class FavoriteRepository {
    private let client: SupabaseClient?

    init() {
        self.client = SupabaseClients.shared.client
    }

    // MARK: - Public Methods

    func addFavorite(recipeId: UUID) async throws {
        guard let client else { return }
        struct Payload: Encodable {
            let source_recipe_id: UUID
        }
        try await client
            .from("favorites")
            .insert(Payload(source_recipe_id: recipeId))
            .execute()
        print("✅ [FavoriteRepository] Added favorite: \(recipeId)")
    }

    func removeFavorite(recipeId: UUID) async throws {
        guard let client else { return }
        guard let userId = client.auth.currentUser?.id else { return }
        try await client
            .from("favorites")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("source_recipe_id", value: recipeId.uuidString)
            .execute()
        print("✅ [FavoriteRepository] Removed favorite: \(recipeId)")
    }

    func fetchFavoritedRecipeIds() async throws -> Set<UUID> {
        guard let client, client.auth.currentUser != nil else { return [] }
        let response = try await client
            .from("favorites")
            .select("source_recipe_id")
            .not("source_recipe_id", operator: .is, value: "null")
            .execute()

        struct Row: Decodable {
            let source_recipe_id: UUID?
        }
        let rows: [Row] = try JSONDecoderUtil.decode([Row].self, from: response.data)
        return Set(rows.compactMap { $0.source_recipe_id })
    }

    func fetchFavoriteRecipes(allRecipes: [DBRecipeSummaryRow]) async throws -> [DBRecipeSummaryRow] {
        let ids = try await fetchFavoritedRecipeIds()
        return allRecipes.filter { ids.contains($0.recipe_id) }
    }
}
#endif
