import Foundation
#if canImport(Supabase)
import Supabase
#endif

#if canImport(Supabase)
final class RecipeStepRepository {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    func fetchRecipeSteps(recipeId: UUID) async throws -> [RecipeStep] {
        print("📋 [RecipeSteps] Fetching steps for recipe: \(recipeId)")

        let response = try await client
            .from("recipe_steps")
            .select()
            .eq("recipe_id", value: recipeId.uuidString)
            .order("step_number", ascending: true)
            .execute()

        if let raw = String(data: response.data, encoding: .utf8) {
            print("📦 [RecipeSteps] Raw response: \(raw)")
        }

        do {
            let steps: [RecipeStep] = try JSONDecoderUtil.decode([RecipeStep].self, from: response.data)
            print("✅ [RecipeSteps] Fetched \(steps.count) steps")
            return steps
        } catch {
            print("❌ [RecipeSteps] Decode error: \(error)")
            throw error
        }
    }
}
#endif
