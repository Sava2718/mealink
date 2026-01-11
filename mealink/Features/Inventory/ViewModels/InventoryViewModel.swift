import Foundation
import SwiftUI
import Combine

/// InventoryView の状態管理とビジネスロジックを担当する ViewModel
@MainActor
class InventoryViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var aggregatedItems: [AggregatedInventoryItem] = []
    @Published var activeLocation: InventoryLocation = .all
    @Published var selectedIngredient: AggregatedInventoryItem?
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let dataProvider: DataProvider

    // MARK: - Initialization

    init(dataProvider: DataProvider) {
        self.dataProvider = dataProvider
    }

    convenience init() {
        guard let client = SupabaseClients.shared.client else {
            fatalError("Supabase client not initialized")
        }
        self.init(dataProvider: SupabaseDataProvider(client: client))
    }

    // MARK: - Public Methods

    /// 在庫データを読み込み
    func loadInventory() async {
        isLoading = true
        errorMessage = nil

        do {
            Logger.info(module: "InventoryViewModel", "Fetching aggregated inventory...")
            aggregatedItems = try await dataProvider.fetchAggregatedInventory()
            Logger.success(module: "InventoryViewModel", "Successfully loaded \(aggregatedItems.count) aggregated items")
            isLoading = false
        } catch {
            Logger.error(module: "InventoryViewModel", "Failed to fetch inventory: \(error.localizedDescription)")
            errorMessage = "在庫の取得に失敗しました。\n\(error.localizedDescription)"
            isLoading = false
        }
    }

    /// ロケーションでフィルタリング
    func filterByLocation(_ location: InventoryLocation) {
        Logger.debug(module: "InventoryViewModel", "Filtering by location: \(location.rawValue)")
        activeLocation = location
    }

    /// フィルタリングされた在庫アイテムを取得
    var filteredItems: [AggregatedInventoryItem] {
        if activeLocation == .all {
            return aggregatedItems
        } else {
            return aggregatedItems.filter { item in
                item.records.contains { record in
                    if let loc = record.location {
                        return InventoryLocation.from(string: loc) == activeLocation
                    }
                    return false
                }
            }
        }
    }
}

// MARK: - Inventory Location Enum

enum InventoryLocation: String, CaseIterable {
    case all = "すべて"
    case fridge = "冷蔵庫"
    case freezer = "冷凍庫"
    case pantry = "常温"

    static func from(string: String) -> InventoryLocation {
        switch string {
        case "冷蔵庫": return .fridge
        case "冷凍庫": return .freezer
        case "常温": return .pantry
        default: return .fridge
        }
    }
}
