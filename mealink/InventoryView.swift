//
//  InventoryView.swift
//  mealink
//
//  Inventory/fridge screen with filtering and FAB
//

import SwiftUI

struct InventoryView: View {
    let dataProvider: any DataProvider

    @State private var items: [InventoryItem] = []
    @State private var activeLocation: LocationFilter = .all
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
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

                            // Inventory list
                            VStack(spacing: 10) {
                                ForEach(filteredItems) { item in
                                    InventoryCardView(item: item)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.bottom, 120) // Space for tab bar + FAB
                }
                .background(Color.bg)

                // FAB (Floating Action Button)
                Button {
                    Task { await load() }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.primary)
                        .clipShape(Circle())
                        .shadow(
                            color: ShadowStyle.fab.color,
                            radius: ShadowStyle.fab.radius,
                            x: ShadowStyle.fab.x,
                            y: ShadowStyle.fab.y
                        )
                }
                .padding(.trailing, Spacing.xl)
                .padding(.bottom, 100) // Above tab bar
            }
            .task { await load() }
        }
    }

    private var filteredItems: [InventoryItem] {
        if activeLocation == .all {
            return items
        } else {
            return items.filter { item in
                let location = item.location ?? ""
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

    private var expiringItemsCount: Int {
        filteredItems.filter { item in
            guard let expires = item.expiresAt, !expires.isEmpty else { return false }
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            guard let expiryDate = formatter.date(from: expires) else { return false }
            let calendar = Calendar.current
            let components = calendar.dateComponents([.day], from: Date(), to: expiryDate)
            if let days = components.day {
                return days <= 3
            }
            return false
        }.count
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            items = try await dataProvider.fetchInventory()
            isLoading = false
        } catch {
            errorMessage = "在庫の取得に失敗しました。\n\(error.localizedDescription)"
            isLoading = false
        }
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
