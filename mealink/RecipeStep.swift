import Foundation

struct RecipeStep: Identifiable, Decodable {
    let id: UUID
    let recipeId: UUID
    let stepNumber: Int
    let title: String
    let description: String
    let durationSeconds: Int?
    let tips: String?

    enum CodingKeys: String, CodingKey {
        case id
        case recipeId = "recipe_id"
        case stepNumber = "step_number"
        case title
        case description
        case durationSeconds = "duration_seconds"
        case tips
    }
}
