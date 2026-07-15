import Foundation
import Combine
import SwiftUI

/// IngredientDetailView の状態管理とビジネスロジックを担当する ViewModel
@MainActor
class IngredientDetailViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var ingredient: AggregatedInventoryItem
    @Published var records: [InventoryItem]
    @Published var editingRecord: InventoryItem?
    @Published var showingAddSheet = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let dataProvider: DataProvider
    private let inventoryRepository: InventoryRepository

    // MARK: - Initialization

    init(
        ingredient: AggregatedInventoryItem,
        dataProvider: DataProvider,
        inventoryRepository: InventoryRepository
    ) {
        self.ingredient = ingredient
        self.records = ingredient.records
        self.dataProvider = dataProvider
        self.inventoryRepository = inventoryRepository
    }

    convenience init(ingredient: AggregatedInventoryItem) {
        guard let client = SupabaseClients.shared.client else {
            fatalError("Supabase client not initialized")
        }
        guard let repo = SupabaseInventoryRepository() else {
            fatalError("Failed to initialize SupabaseInventoryRepository")
        }
        self.init(
            ingredient: ingredient,
            dataProvider: SupabaseDataProvider(client: client),
            inventoryRepository: repo
        )
    }

    // MARK: - Public Methods

    /// レコードを更新
    func updateRecord(
        _ record: InventoryItem,
        quantity: Double,
        unit: String,
        location: String,
        expiresAt: String?
    ) async {
        do {
            Logger.info(module: "IngredientDetailViewModel", "Updating record with id: \(record.id)")
            try await inventoryRepository.updateInventory(
                id: record.id,
                quantity: quantity,
                unit: unit,
                location: location,
                expiresAt: expiresAt
            )
            Logger.success(module: "IngredientDetailViewModel", "Successfully updated record in database")

            // Update local state
            if let index = records.firstIndex(where: { $0.id == record.id }) {
                records[index] = InventoryItem(
                    id: record.id,
                    ingredientId: record.ingredientId,
                    name: record.name,
                    quantityLabel: QuantityFormatter.formatWithUnit(quantity, unit: unit),
                    unit: unit,
                    fill: min(max(quantity / 5.0, 0), 1),
                    emoji: record.emoji,
                    category: record.category,
                    alert: false,
                    expiresAt: expiresAt,
                    location: location
                )
            }
            editingRecord = nil
        } catch {
            Logger.error(module: "IngredientDetailViewModel", "Failed to update inventory record: \(error.localizedDescription)")
            errorMessage = "在庫の更新に失敗しました"
        }
    }

    /// レコードを削除
    func deleteRecord(_ record: InventoryItem, dismiss: DismissAction) async {
        do {
            Logger.info(module: "IngredientDetailViewModel", "Attempting to delete record with id: \(record.id)")
            try await inventoryRepository.deleteInventory(id: record.id)
            Logger.success(module: "IngredientDetailViewModel", "Successfully deleted record from database")

            // Update local state
            records.removeAll { $0.id == record.id }
            editingRecord = nil

            // Close detail view if no records left
            if records.isEmpty {
                dismiss()
            }
        } catch {
            Logger.error(module: "IngredientDetailViewModel", "Failed to delete inventory record: \(error.localizedDescription)")
            errorMessage = "在庫の削除に失敗しました"
        }
    }

    /// ソート済みレコードを取得
    var sortedRecords: [InventoryItem] {
        records.sorted { r1, r2 in
            // Sort by expiration date (earliest first)
            guard let e1Str = r1.expiresAt, let e2Str = r2.expiresAt else {
                return r1.expiresAt != nil // nil is last
            }
            guard let e1 = DateFormatterUtil.toDate(e1Str),
                  let e2 = DateFormatterUtil.toDate(e2Str) else {
                return e1Str < e2Str
            }
            return e1 < e2
        }
    }
}
