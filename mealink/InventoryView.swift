import SwiftUI

// MARK: - Inventory View

struct InventoryView: View {
    let dataProvider: any DataProvider
    var popToRootID: Int = 0

    @State private var aggregatedItems: [AggregatedInventoryItem] = []
    @State private var activeLocation: LocationFilter = .all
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
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 5) {
                                Text(location.label)
                                    .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                                    .foregroundStyle(isActive ? Color.ink : Color.muted)
                                Text("\(itemCount(for: location))")
                                    .font(.system(size: 10))
                                    .foregroundStyle(isActive ? Color.sub : Color.muted)
                            }
                            .padding(.vertical, 12)
                            .padding(.trailing, 22)
                            .overlay(alignment: .bottom) {
                                Rectangle()
                                    .fill(isActive ? Color.ink : Color.clear)
                                    .frame(height: 1.5)
                                    .offset(y: 0.5)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.leading, 22)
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
                } else if filteredItems.isEmpty {
                    Text("在庫がありません")
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.muted)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 60)
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(filteredItems.enumerated()), id: \.element.id) { index, item in
                            Button {
                                selectedIngredient = item
                            } label: {
                                InventoryRowView(item: item, index: index)
                                    .padding(.horizontal, 22)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < filteredItems.count - 1 {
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

    private var filteredItems: [AggregatedInventoryItem] {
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
        item.alert || item.earliestExpiry.map(ExpiryDateFormatter.isExpiringSoon) == true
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
        } catch {
            if isCancellation(error) { return }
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
    case all     = "All"
    case fridge  = "冷蔵"
    case freezer = "冷凍"
    case pantry  = "常温"

    var label: String { rawValue }
}

// MARK: - Inventory Row

private struct InventoryRowView: View {
    let item: AggregatedInventoryItem
    let index: Int

    private var isExpiring: Bool {
        item.alert || item.earliestExpiry.map(ExpiryDateFormatter.isExpiringSoon) == true
    }

    var body: some View {
        HStack(spacing: 16) {
            // Index number
            Text(String(format: "%02d", index + 1))
                .font(.custom("HiraMinProN-W6", size: 22))
                .foregroundStyle(Color.muted)
                .frame(width: 28, alignment: .leading)
                .kerning(-0.4)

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

                HStack(spacing: 10) {
                    HStack(spacing: 3) {
                        Text(QuantityFormatter.format(item.totalQuantity))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.ink)
                        Text(item.unit)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sub)
                    }

                    Text("·")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.hairlineStrong)

                    if let expiry = item.earliestExpiry {
                        Text(ExpiryDateFormatter.formatExpiry(expiry))
                            .font(.system(size: 11, weight: isExpiring ? .semibold : .regular))
                            .foregroundStyle(isExpiring ? Color.ochre : Color.sub)
                    } else {
                        Text("—")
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
