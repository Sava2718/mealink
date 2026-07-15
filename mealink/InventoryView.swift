import SwiftUI

// MARK: - Inventory View

struct InventoryView: View {
    let dataProvider: any DataProvider
    var popToRootID: Int = 0

    @State private var aggregatedItems: [AggregatedInventoryItem] = []
    @State private var activeLocation: LocationFilter = .all
    @State private var activeCategory = "すべて"
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var selectedIngredient: AggregatedInventoryItem?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Header ────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Inventory")
                }
                .padding(.top, 20)
                .padding(.horizontal, 22)

                // ── Summary metrics ───────────────────────────────
                HStack(spacing: 0) {
                    InventoryMetric(value: filteredItems.count, label: "Items")

                    Rectangle()
                        .fill(Color.hairline)
                        .frame(width: 0.5, height: 32)
                        .padding(.horizontal, 14)

                    InventoryMetric(value: expiringItemsCount, label: "Expiring")

                    Spacer()

                    if expiringItemsCount > 0 {
                        EyebrowText(text: "\(expiringItemsCount) alerts", color: .ochre)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 16)
                .overlay(alignment: .top) { HairlineView() }
                .overlay(alignment: .bottom) { HairlineView() }
                .padding(.top, 22)

                // ── Filter tabs ───────────────────────────────────
                HStack(spacing: 0) {
                    ForEach(LocationFilter.allCases, id: \.self) { location in
                        let isActive = activeLocation == location
                        Button {
                            activeLocation = location
                            if !availableCategories.contains(activeCategory) {
                                activeCategory = "すべて"
                            }
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 5) {
                                Text(location.label)
                                    .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                                    .foregroundStyle(isActive ? Color.ink : Color.muted)
                                Text("\(itemCount(for: location))")
                                    .font(.system(size: 10))
                                    .foregroundStyle(isActive ? Color.sub : Color.muted)
                            }
                            .padding(.vertical, 14)
                            .overlay(alignment: .bottom) {
                                Rectangle()
                                    .fill(isActive ? Color.ink : Color.clear)
                                    .frame(height: 1.5)
                            }
                            .padding(.trailing, 28)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.leading, 22)
                .overlay(alignment: .bottom) { HairlineView() }

                // ── Category tabs ──────────────────────────────────
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        ForEach(availableCategories, id: \.self) { category in
                            let isActive = activeCategory == category
                            Button {
                                activeCategory = category
                            } label: {
                                HStack(alignment: .firstTextBaseline, spacing: 5) {
                                    Text(category)
                                        .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                                        .foregroundStyle(isActive ? Color.ink : Color.muted)
                                    Text("\(itemCount(forCategory: category))")
                                        .font(.system(size: 10))
                                        .foregroundStyle(isActive ? Color.sub : Color.muted)
                                }
                                .padding(.vertical, 14)
                                .overlay(alignment: .bottom) {
                                    Rectangle()
                                        .fill(isActive ? Color.ink : Color.clear)
                                        .frame(height: 1.5)
                                }
                                .padding(.trailing, 28)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.leading, 22)
                }
                .overlay(alignment: .bottom) { HairlineView() }

                // ── Content ───────────────────────────────────────
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 60)
                } else if let message = errorMessage {
                    Text(message)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                        .padding(.horizontal, 22)
                } else if visibleItems.isEmpty {
                    Text("在庫がありません")
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.muted)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 60)
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(visibleItems.enumerated()), id: \.element.id) { index, item in
                            Button {
                                selectedIngredient = item
                            } label: {
                                InventoryRowView(item: item)
                                    .padding(.horizontal, 22)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < visibleItems.count - 1 {
                                HairlineView()
                                    .padding(.leading, 22)
                            }
                        }
                    }
                }
            }
            .padding(.bottom, 80)
        }
        .background(Color.bg)
        .simultaneousGesture(
            DragGesture(minimumDistance: 40)
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height) * 1.5,
                          abs(value.translation.width) > 60 else { return }
                    switchCategory(by: value.translation.width < 0 ? 1 : -1)
                }
        )
        .refreshable { await load() }
        .task { await load() }
        .sheet(item: $selectedIngredient) { ingredient in
            IngredientDetailView(ingredient: ingredient, dataProvider: dataProvider)
                .presentationDragIndicator(.hidden)
        }
        .onChange(of: selectedIngredient) { oldValue, newValue in
            if oldValue != nil && newValue == nil {
                Task { await load() }
            }
        }
        .onChange(of: popToRootID) { _, _ in
            selectedIngredient = nil
        }
    }

    // MARK: - Computed

    private var availableCategories: [String] {
        let categories = Set(locationFilteredItems.map(\.category))
        return ["すべて"] + categories.sorted {
            let leftRank = categoryRank($0)
            let rightRank = categoryRank($1)
            if leftRank != rightRank { return leftRank < rightRank }
            return $0.localizedStandardCompare($1) == .orderedAscending
        }
    }

    private var visibleItems: [AggregatedInventoryItem] {
        filteredItems.sorted {
            if $0.alert != $1.alert { return $0.alert && !$1.alert }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    private var filteredItems: [AggregatedInventoryItem] {
        let items = locationFilteredItems
        guard activeCategory != "すべて" else { return items }
        return items.filter { $0.category == activeCategory }
    }

    private var locationFilteredItems: [AggregatedInventoryItem] {
        guard activeLocation != .all else { return aggregatedItems }
        return aggregatedItems.filter { item in
            item.records.contains { record in
                let loc = record.location ?? ""
                switch activeLocation {
                case .fridge:  return loc == "冷蔵"
                case .freezer: return loc == "冷凍"
                case .pantry:  return loc == "常温"
                case .all:     return true
                }
            }
        }
    }

    private var expiringItemsCount: Int {
        filteredItems.filter(isExpiringItem).count
    }

    private func isExpiringItem(_ item: AggregatedInventoryItem) -> Bool {
        let f = item.freshnessLevel
        return item.alert || f == .soon || f == .today || f == .check
    }

    private func itemCount(for location: LocationFilter) -> Int {
        guard location != .all else { return aggregatedItems.count }
        return aggregatedItems.filter { item in
            item.records.contains { record in
                let loc = record.location ?? ""
                switch location {
                case .fridge:  return loc == "冷蔵"
                case .freezer: return loc == "冷凍"
                case .pantry:  return loc == "常温"
                case .all:     return true
                }
            }
        }.count
    }

    private func itemCount(forCategory category: String) -> Int {
        let items = locationFilteredItems
        guard category != "すべて" else { return items.count }
        return items.filter { $0.category == category }.count
    }

    private func categoryRank(_ category: String) -> Int {
        if category.contains("野菜") { return 0 }
        if category.contains("肉") || category.contains("魚") { return 1 }
        if category.contains("卵") || category.contains("乳") { return 2 }
        if category.contains("米") || category.contains("穀") || category.contains("麺") { return 3 }
        if category.contains("豆") { return 4 }
        if category.contains("果") { return 5 }
        if category.contains("調味") { return 6 }
        return 99
    }

    // MARK: - Data

    @MainActor
    private func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let items = try await dataProvider.fetchAggregatedInventory()
            guard !Task.isCancelled else { return }
            aggregatedItems = items
            if !availableCategories.contains(activeCategory) {
                activeCategory = "すべて"
            }
        } catch {
            if isCancellation(error) { return }
            errorMessage = "在庫の取得に失敗しました。\n\(error.localizedDescription)"
        }
    }

    private func switchCategory(by offset: Int) {
        let categories = availableCategories
        guard let currentIndex = categories.firstIndex(of: activeCategory) else { return }
        let newIndex = max(0, min(currentIndex + offset, categories.count - 1))
        guard newIndex != currentIndex else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            activeCategory = categories[newIndex]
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
    case all     = "All"
    case fridge  = "冷蔵"
    case freezer = "冷凍"
    case pantry  = "常温"

    var label: String { rawValue }
}

// MARK: - Inventory Row

private struct InventoryRowView: View {
    let item: AggregatedInventoryItem

    private var freshness: FreshnessLevel { item.freshnessLevel }

    private var isExpiring: Bool {
        freshness == .soon || freshness == .today || freshness == .check || item.alert
    }

    var body: some View {
        HStack(spacing: 16) {
            // Name + meta
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(item.name)
                        .font(.custom("HiraMinProN-W3", size: 16))
                        .foregroundStyle(Color.ink)

                    Text(item.category.uppercased())
                        .font(.system(size: 10))
                        .foregroundStyle(Color.muted)
                        .tracking(0.4)

                    if item.recordCount > 1 {
                        Text("· \(item.recordCount) spots")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.muted)
                    }
                }

                HStack(spacing: 8) {
                    HStack(spacing: 3) {
                        Text(QuantityFormatter.format(item.totalQuantity))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.ink)
                        Text(item.unit)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sub)
                    }

                    if freshness != .unknown {
                        FreshnessChipView(level: freshness)
                    } else if let expiry = item.earliestExpiry {
                        Text(ExpiryDateFormatter.formatExpiry(expiry))
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sub)
                    }

                    if let expiry = item.earliestExpiry, freshness != .unknown {
                        Text(ExpiryDateFormatter.formatExpiry(expiry))
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sub)
                    }
                }
            }

            Spacer()

            if isExpiring {
                Circle()
                    .fill(Color.ochre)
                    .frame(width: 6, height: 6)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .light))
                .foregroundStyle(Color.muted)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

// MARK: - Inventory Metric

private struct InventoryMetric: View {
    let value: Int
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(value)")
                .font(.custom("HiraMinProN-W6", size: 28))
                .foregroundStyle(Color.ink)
            EyebrowText(text: label)
        }
    }
}
