import SwiftUI

struct LeftoverStockView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("leftover_default_days") private var leftoverDefaultDays = 3

    @State private var items: [LeftoverStockItem] = []
    @State private var name = ""
    @State private var quantity = "1"
    @State private var unit = "食"
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    private let repository = SupabaseLeftoverStockRepository()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                HairlineView()
                titleSection
                addSection

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .padding(.horizontal, 22)
                        .padding(.bottom, 14)
                }

                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                } else if items.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                            if index > 0 { HairlineView() }
                            LeftoverStockRow(
                                item: item,
                                onEatOne: { Task { await consumeOne(item) } },
                                onEatAll: { Task { await consumeAll(item) } }
                            )
                        }
                    }
                    .padding(.horizontal, 22)
                }
            }
            .padding(.top, Spacing.xl)
            .padding(.bottom, 100)
        }
        .background(Color.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task { await load() }
    }

    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(Color.ink)
                    )
            }
            .buttonStyle(.plain)
            Spacer()
            EyebrowText(text: "Leftovers")
            Spacer()
            Color.clear.frame(width: 32, height: 32)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 4)
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("冷蔵庫に残っているご飯")
                .font(.custom("HiraMinProN-W6", size: 26))
                .foregroundStyle(Color.ink)
            Text(items.isEmpty ? "作り置きを追加できます" : "\(items.count) leftovers")
                .font(Typography.small)
                .foregroundStyle(Color.sub)
        }
        .padding(.horizontal, 22)
        .padding(.top, 28)
        .padding(.bottom, 18)
    }

    private var addSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            EyebrowText(text: "Add leftover")
            HStack(alignment: .bottom, spacing: 10) {
                TextField("肉じゃが", text: $name)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .padding(.bottom, 8)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                    }
                TextField("1", text: $quantity)
                    .keyboardType(.decimalPad)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .frame(width: 48)
                    .padding(.bottom, 8)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                    }
                TextField("食", text: $unit)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .frame(width: 42)
                    .padding(.bottom, 8)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                    }
                Button {
                    Task { await add() }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.bg)
                        .frame(width: 34, height: 34)
                        .background(Color.ink)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                }
                .buttonStyle(.plain)
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }

            if let successMessage {
                Text(successMessage)
                    .font(Typography.caption)
                    .foregroundStyle(Color.sage)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 20)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: "takeoutbag.and.cup.and.straw")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(Color.ink)
                )
            Text("作り置きはありません")
                .font(Typography.bodySerif)
                .foregroundStyle(Color.sub)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .padding(.horizontal, 22)
    }

    private func load() async {
        guard let repository else {
            errorMessage = "作り置き機能が利用できません"
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            items = try await repository.fetchActiveItems()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func add() async {
        guard let repository else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        do {
            try await repository.addItem(
                LeftoverStockInsertRequest(
                    name: trimmed,
                    quantity: Double(quantity) ?? 1,
                    unit: unit.isEmpty ? "食" : unit,
                    sourceRecipeId: nil,
                    bestBefore: defaultBestBefore
                )
            )
            name = ""
            quantity = "1"
            unit = "食"
            successMessage = "作り置きに追加しました"
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func consumeOne(_ item: LeftoverStockItem) async {
        guard let repository else { return }
        do {
            try await repository.consume(id: item.id, remainingQuantity: item.quantity - 25)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func consumeAll(_ item: LeftoverStockItem) async {
        guard let repository else { return }
        do {
            try await repository.consume(id: item.id, remainingQuantity: 0)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private var defaultBestBefore: String {
        let date = Calendar.current.date(byAdding: .day, value: leftoverDefaultDays, to: Date()) ?? Date()
        return DateFormatterUtil.toString(date)
    }
}

private struct LeftoverStockRow: View {
    let item: LeftoverStockItem
    let onEatOne: () -> Void
    let onEatAll: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                .frame(width: 42, height: 42)
                .overlay(
                    Image(systemName: "takeoutbag.and.cup.and.straw")
                        .font(.system(size: 18, weight: .light))
                        .foregroundStyle(Color.ink)
                )
            VStack(alignment: .leading, spacing: 5) {
                Text(item.name)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                HStack(spacing: 8) {
                    Text(item.quantityText)
                    if let bestBefore = item.bestBefore {
                        Text("· \(ExpiryDateFormatter.formatExpiry(bestBefore))")
                    }
                }
                .font(Typography.caption)
                .foregroundStyle(Color.sub)
            }
            Spacer()
            VStack(spacing: 8) {
                Button("食べた", action: onEatOne)
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.ink)
                Button("全部", action: onEatAll)
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.clay)
            }
        }
        .padding(.vertical, 14)
    }
}
