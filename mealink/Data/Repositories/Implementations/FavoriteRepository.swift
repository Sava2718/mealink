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
        guard let client else { throw FavoriteRepositoryError.clientUnavailable }
        guard let userId = client.auth.currentUser?.id else { throw FavoriteRepositoryError.userNotAuthenticated }
        struct Payload: Encodable {
            let user_id: UUID
            let source_recipe_id: UUID
        }
        try await client
            .from("favorites")
            .upsert(
                Payload(user_id: userId, source_recipe_id: recipeId),
                onConflict: "user_id,source_recipe_id",
                returning: .minimal
            )
            .execute()
        print("✅ [FavoriteRepository] Added favorite: \(recipeId)")
    }

    func removeFavorite(recipeId: UUID) async throws {
        guard let client else { throw FavoriteRepositoryError.clientUnavailable }
        guard let userId = client.auth.currentUser?.id else { throw FavoriteRepositoryError.userNotAuthenticated }
        try await client
            .from("favorites")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("source_recipe_id", value: recipeId.uuidString)
            .execute()
        print("✅ [FavoriteRepository] Removed favorite: \(recipeId)")
    }

    func fetchFavoritedRecipeIds() async throws -> Set<UUID> {
        guard let client else { throw FavoriteRepositoryError.clientUnavailable }
        guard let userId = client.auth.currentUser?.id else { return [] }
        let response = try await client
            .from("favorites")
            .select("source_recipe_id")
            .eq("user_id", value: userId.uuidString)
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

enum FavoriteRepositoryError: LocalizedError {
    case clientUnavailable
    case userNotAuthenticated

    var errorDescription: String? {
        switch self {
        case .clientUnavailable:
            return "Supabaseクライアントが利用できません"
        case .userNotAuthenticated:
            return "ログインが必要です"
        }
    }
}
#endif
