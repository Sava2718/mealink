//
//  InventoryView.swift
//  mealink
//
//  Inventory/fridge screen with filtering and FAB
//

import SwiftUI

struct InventoryView: View {
    let dataProvider: any DataProvider

    @State private var aggregatedItems: [AggregatedInventoryItem] = []
    @State private var activeLocation: LocationFilter = .all
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var selectedIngredient: AggregatedInventoryItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Title
                    Text("冷蔵庫の中身")
                        .font(Typography.pageTitle)
                        .foregroundStyle(Color.textColor)
                        .padding(.top, Spacing.xl)

                    // Location filter tabs
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(LocationFilter.allCases, id: \.self) { location in
                                Button {
                                    activeLocation = location
                                } label: {
                                    HStack(spacing: 6) {
                                        Text(location.emoji)
                                        Text(location.label)
                                    }
                                    .font(Typography.smallMedium)
                                    .padding(.horizontal, Spacing.lg)
                                    .padding(.vertical, 10)
                                    .background(activeLocation == location ? Color.primary : Color.card)
                                    .foregroundStyle(activeLocation == location ? Color.white : Color.textLight)
                                    .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    // Inventory summary card
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, alignment: .center)
                    } else if let message = errorMessage {
                        Text(message)
                            .foregroundColor(.danger)
                            .font(Typography.bodyMedium)
                    } else if filteredItems.isEmpty {
                        Text("在庫がありません")
                            .font(Typography.body)
                            .foregroundStyle(Color.textLight)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, Spacing.xxxl)
                    } else {
                        InventorySummaryCard(
                            totalCount: filteredItems.count,
                            expiringCount: expiringItemsCount
                        )

                        // Inventory list (aggregated)
                        VStack(spacing: 10) {
                            ForEach(filteredItems) { aggregatedItem in
                                Button {
                                    selectedIngredient = aggregatedItem
                                } label: {
                                    AggregatedInventoryCardView(item: aggregatedItem)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.bottom, 80) // Space for tab bar
            }
            .background(Color.bg)
            .refreshable {
                await load()
            }
            .task { await load() }
            .sheet(item: $selectedIngredient) { ingredient in
                IngredientDetailView(ingredient: ingredient, dataProvider: dataProvider)
            }
            .onChange(of: selectedIngredient) { oldValue, newValue in
                // When sheet is dismissed (newValue becomes nil), refresh the list
                if oldValue != nil && newValue == nil {
                    Task {
                        await load()
                    }
                }
            }
        }
    }

    private var filteredItems: [AggregatedInventoryItem] {
        if activeLocation == .all {
            return aggregatedItems
        } else {
            return aggregatedItems.filter { aggregatedItem in
                // Filter based on any record matching the location
                aggregatedItem.records.contains { record in
                    let location = record.location ?? ""
                    switch activeLocation {
                    case .fridge:
                        return location == "冷蔵"
                    case .freezer:
                        return location == "冷凍"
                    case .pantry:
                        return location == "常温"
                    case .all:
                        return true
                    }
                }
            }
        }
    }

    private var expiringItemsCount: Int {
        filteredItems.filter { $0.alert }.count
    }

    // private func load() async {
    //     isLoading = true
    //     errorMessage = nil
    //     do {
    //         print("📦 [InventoryView] Fetching aggregated inventory...")
    //         aggregatedItems = try await dataProvider.fetchAggregatedInventory()
    //         print("✅ [InventoryView] Successfully loaded \(aggregatedItems.count) aggregated items")
    //         isLoading = false
    //     } catch {
    //         print("❌ [InventoryView] Failed to fetch inventory: \(error)")
    //         print("❌ [InventoryView] Error details: \(error.localizedDescription)")
    //         errorMessage = "在庫の取得に失敗しました。\n\(error.localizedDescription)"
    //         isLoading = false
    //     }
    // }
    @MainActor
    private func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            print("📦 [InventoryView] Fetching aggregated inventory...")
            let items = try await dataProvider.fetchAggregatedInventory()

            // ここでキャンセルされてたら何もしない
            guard !Task.isCancelled else { return }

            aggregatedItems = items
            print("✅ [InventoryView] Successfully loaded \(items.count) aggregated items")
        } catch {
            if isCancellation(error) {
                // refreshable / task / onChange の競合で起きる「正常なキャンセル」なので無視
                print("⚪️ [InventoryView] Load cancelled (normal)")
                return
            }
            print("❌ [InventoryView] Failed to fetch inventory:", error)
            errorMessage = "在庫の取得に失敗しました。\n\(error.localizedDescription)"
        }
    }

    private func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        if let urlError = error as? URLError, urlError.code == .cancelled { return true }
        let nsError = error as NSError
        return nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled
    }

}

// MARK: - Location Filter

enum LocationFilter: String, CaseIterable {
    case all = "すべて"
    case fridge = "冷蔵"
    case freezer = "冷凍"
    case pantry = "常温"

    var label: String {
        return self.rawValue
    }

    var emoji: String {
        switch self {
        case .all: return "🦴"
        case .fridge: return "❄️"
        case .freezer: return "🧊"
        case .pantry: return "🏠"
        }
    }
}

// MARK: - Inventory Summary Card

struct InventorySummaryCard: View {
    let totalCount: Int
    let expiringCount: Int

    var body: some View {
        HStack(spacing: Spacing.xxl) {
            VStack(spacing: Spacing.xs) {
                Text("\(totalCount)")
                    .font(Typography.summaryNumber)
                    .foregroundStyle(Color.textColor)
                Text("アイテム")
                    .font(Typography.caption)
                    .foregroundStyle(Color.textLight)
            }
            .frame(maxWidth: .infinity)

            Rectangle()
                .fill(Color.border)
                .frame(width: 1, height: 40)

            VStack(spacing: Spacing.xs) {
                Text("\(expiringCount)")
                    .font(Typography.summaryNumber)
                    .foregroundStyle(Color.warning)
                Text("期限間近")
                    .font(Typography.caption)
                    .foregroundStyle(Color.textLight)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(Spacing.lg)
        .background(Color.card)
        .cornerRadius(CornerRadius.xl)
        .shadow(
            color: ShadowStyle.elevated.color,
            radius: ShadowStyle.elevated.radius,
            x: ShadowStyle.elevated.x,
            y: ShadowStyle.elevated.y
        )
    }
}

// MARK: - Aggregated Inventory Card View

struct AggregatedInventoryCardView: View {
    let item: AggregatedInventoryItem

    var body: some View {
        HStack(spacing: Spacing.md) {
            // Emoji icon
            Text(item.emoji)
                .font(.system(size: 40))
                .frame(width: 60, height: 60)
                .background(Color.bg)
                .cornerRadius(CornerRadius.md)

            // Item details
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: Spacing.xs) {
                    Text(item.name)
                        .font(Typography.bodyMedium)
                        .foregroundStyle(Color.textColor)

                    if item.recordCount > 1 {
                        Text("\(item.recordCount)箇所")
                            .font(Typography.caption)
                            .foregroundStyle(Color.textLight)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.bg)
                            .cornerRadius(CornerRadius.sm)
                    }

                    if item.alert {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundStyle(Color.warning)
                            .font(.system(size: 14))
                    }
                }

                Text("\(formatQuantity(item.totalQuantity))\(item.unit)")
                    .font(Typography.body)
                    .foregroundStyle(Color.textLight)

                if let expiry = item.earliestExpiry {
                    Text("期限: \(formatExpiryDate(expiry))")
                        .font(Typography.caption)
                        .foregroundStyle(item.alert ? Color.warning : Color.textLight)
                }
            }

            Spacer()

            // Chevron
            Image(systemName: "chevron.right")
                .foregroundStyle(Color.textLight)
                .font(.system(size: 14))
        }
        .padding(Spacing.md)
        .background(Color.card)
        .cornerRadius(CornerRadius.lg)
        .shadow(
            color: ShadowStyle.standard.color,
            radius: ShadowStyle.standard.radius,
            x: ShadowStyle.standard.x,
            y: ShadowStyle.standard.y
        )
    }

    private func formatQuantity(_ quantity: Double) -> String {
        if quantity.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(quantity))
        } else {
            return String(format: "%.1f", quantity)
        }
    }

    private func formatExpiryDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateString) else { return dateString }

        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: date)

        if let days = components.day {
            if days == 0 {
                return "今日"
            } else if days == 1 {
                return "明日"
            } else if days < 0 {
                return "期限切れ"
            } else {
                return "あと\(days)日"
            }
        }
        return dateString
    }
}
