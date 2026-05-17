import Foundation

/// InventoryRepository のモック実装（テスト用）
final class MockInventoryRepository: InventoryRepository {

    // MARK: - Mock Data Storage

    private var mockIngredients: [IngredientSuggestion] = []
    private var mockInventoryItems: [UUID: InventoryItemData] = [:]

    // MARK: - Configuration

    var shouldThrowError = false
    var errorToThrow: Error = NSError(domain: "MockError", code: -1, userInfo: nil)

    // MARK: - Mock Data Structures

    struct InventoryItemData {
        let id: UUID
        let ingredientId: UUID
        let quantity: Double
        let unit: String
        let location: String
        let expiresAt: String?
    }

    // MARK: - Initialization

    init() {
        setupDefaultMockData()
    }

    // MARK: - InventoryRepository

    func fetchRecentIngredients(limit: Int) async throws -> [IngredientSuggestion] {
        if shouldThrowError { throw errorToThrow }
        return Array(mockIngredients.prefix(limit))
    }

    func searchIngredients(keyword: String) async throws -> [IngredientSuggestion] {
        if shouldThrowError {
            throw errorToThrow
        }

        let normalized = keyword.lowercased()
        return mockIngredients.filter {
            $0.name.lowercased().contains(normalized)
        }
    }

    func insertUserIngredient(name: String) async throws -> IngredientSuggestion {
        if shouldThrowError {
            throw errorToThrow
        }

        let ingredient = IngredientSuggestion(
            id: UUID(),
            name: name,
            category: "その他",
            unit: "個"
        )
        mockIngredients.append(ingredient)
        return ingredient
    }

    func insertInventory(items: [InventoryInsertRequest]) async throws {
        if shouldThrowError {
            throw errorToThrow
        }

        for request in items {
            let id = UUID()
            let item = InventoryItemData(
                id: id,
                ingredientId: request.ingredientId,
                quantity: request.quantity,
                unit: request.unit,
                location: request.location,
                expiresAt: request.expiresAt
            )
            mockInventoryItems[id] = item
        }
    }

    func updateInventory(
        id: UUID,
        quantity: Double,
        unit: String,
        location: String,
        expiresAt: String?
    ) async throws {
        if shouldThrowError {
            throw errorToThrow
        }

        guard let existing = mockInventoryItems[id] else {
            throw NSError(domain: "MockError", code: 404, userInfo: [NSLocalizedDescriptionKey: "Item not found"])
        }

        mockInventoryItems[id] = InventoryItemData(
            id: id,
            ingredientId: existing.ingredientId,
            quantity: quantity,
            unit: unit,
            location: location,
            expiresAt: expiresAt
        )
    }

    func deleteInventory(id: UUID) async throws {
        if shouldThrowError {
            throw errorToThrow
        }

        mockInventoryItems.removeValue(forKey: id)
    }

    // MARK: - Test Helpers

    private func setupDefaultMockData() {
        mockIngredients = [
            IngredientSuggestion(
                id: UUID(),
                name: "にんじん",
                category: "野菜",
                unit: "本"
            ),
            IngredientSuggestion(
                id: UUID(),
                name: "じゃがいも",
                category: "野菜",
                unit: "個"
            ),
            IngredientSuggestion(
                id: UUID(),
                name: "牛肉",
                category: "肉",
                unit: "g"
            )
        ]
    }

    /// モックデータをリセット
    func reset() {
        mockIngredients = []
        mockInventoryItems = [:]
        shouldThrowError = false
        setupDefaultMockData()
    }

    /// 在庫アイテム数を取得
    func getInventoryCount() -> Int {
        return mockInventoryItems.count
    }

    /// 食材数を取得
    func getIngredientCount() -> Int {
        return mockIngredients.count
    }
}
