import SwiftUI

struct LeftoverStockView: View {
    var onBack: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppSettings.leftoverDefaultDaysKey) private var leftoverDefaultDays = AppSettings.defaultLeftoverDays

    @State private var items: [LeftoverStockItem] = []
    @State private var name = ""
    @State private var quantity = "1"
    @State private var unit = "食"
    @State private var isLoading = false
    @State private var consumeTarget: LeftoverStockItem?
    @State private var consumeRatio = 0.25
    @State private var isRecordingConsumption = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    private let repository = SupabaseLeftoverStockRepository()
    private let mealRecordRepository = MealRecordRepository()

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
                                onEat: { openConsumeSheet(item) }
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
        .interactiveSwipeBack(onDismiss: close)
        .task { await load() }
        .sheet(item: $consumeTarget) { item in
            LeftoverConsumeSheet(
                item: item,
                consumeRatio: $consumeRatio,
                isRecording: isRecordingConsumption,
                onCancel: {
                    consumeTarget = nil
                },
                onConfirm: {
                    Task { await recordConsumption(item) }
                }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        HStack {
            Button(action: close) {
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

    private func close() {
        if let onBack {
            onBack()
        } else {
            dismiss()
        }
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
                    .keyboardDoneButton()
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

    private func openConsumeSheet(_ item: LeftoverStockItem) {
        consumeRatio = min(0.25, max(item.remainingRatio, 0.01))
        consumeTarget = item
    }

    private func recordConsumption(_ item: LeftoverStockItem) async {
        guard let repository else { return }
        guard let mealRecordRepository else {
            errorMessage = "食事記録機能が利用できません"
            return
        }

        isRecordingConsumption = true
        defer { isRecordingConsumption = false }

        do {
            let consumed = min(max(consumeRatio, 0), item.remainingRatio)
            try await repository.updateRemainingRatio(id: item.id, remainingRatio: item.remainingRatio - consumed)
            _ = try await mealRecordRepository.recordCookingEvent(
                date: DateFormatterUtil.todayString(),
                mealSlot: currentMealSlot,
                cookingEventId: item.cookingEventId,
                recipeId: item.sourceRecipeId,
                consumedPercent: consumed * 100
            )
            consumeTarget = nil
            successMessage = "食事を記録しました"
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private var currentMealSlot: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11:
            return "breakfast"
        case 11..<16:
            return "lunch"
        case 16..<22:
            return "dinner"
        default:
            return "snack"
        }
    }

    private var defaultBestBefore: String {
        let date = Calendar.current.date(byAdding: .day, value: leftoverDefaultDays, to: Date()) ?? Date()
        return DateFormatterUtil.toString(date)
    }
}

private struct LeftoverStockRow: View {
    let item: LeftoverStockItem
    let onEat: () -> Void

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
                Text(item.statusText)
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.hairline)
                            .frame(height: 2)
                        Rectangle()
                            .fill(item.remainingRatio > 0.5 ? Color.sage : Color.ochre)
                            .frame(width: geo.size.width * CGFloat(max(min(item.remainingRatio, 1), 0)), height: 2)
                    }
                }
                .frame(height: 2)
                HStack(spacing: 8) {
                    if let bestBefore = item.bestBefore {
                        Text(ExpiryDateFormatter.formatExpiry(bestBefore))
                    }
                    if let storageLocation = item.storageLocation {
                        Text("· \(storageLocation)")
                    }
                }
                .font(Typography.caption)
                .foregroundStyle(Color.sub)
            }
            Spacer()
            Button(action: onEat) {
                Text("食べた")
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.ink)
                    .frame(width: 58, height: 34)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 14)
    }
}

private struct LeftoverConsumeSheet: View {
    let item: LeftoverStockItem
    @Binding var consumeRatio: Double
    let isRecording: Bool
    let onCancel: () -> Void
    let onConfirm: () -> Void

    private var clampedRatio: Double {
        min(max(consumeRatio, lowerBound), item.remainingRatio)
    }

    private var lowerBound: Double {
        min(0.1, max(item.remainingRatio, 0.01))
    }

    private var consumedText: String {
        "\(Int((clampedRatio * 100).rounded()))%"
    }

    private var remainingText: String {
        "\(Int(((item.remainingRatio - clampedRatio) * 100).rounded()))%"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                EyebrowText(text: "Meal record")
                Text(item.name)
                    .font(.custom("HiraMinProN-W6", size: 22))
                    .foregroundStyle(Color.ink)
            }
            .padding(.bottom, 18)

            Text("今回食べた量")
                .font(Typography.captionSemibold)
                .foregroundStyle(Color.sub)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(consumedText)
                    .font(.custom("HiraMinProN-W6", size: 42))
                    .foregroundStyle(Color.ink)
                Text("食べた")
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
                Spacer()
                Text("残り \(remainingText)")
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.sage)
            }
            .padding(.top, 8)

            Slider(
                value: Binding(
                    get: { clampedRatio },
                    set: { consumeRatio = min(max($0, lowerBound), item.remainingRatio) }
                ),
                in: lowerBound...max(item.remainingRatio, lowerBound),
                step: 0.1
            )
            .tint(Color.ink)
            .padding(.top, 8)

            HStack {
                Text("\(Int((lowerBound * 100).rounded()))%")
                Spacer()
                Text(item.quantityText)
            }
            .font(Typography.caption)
            .foregroundStyle(Color.muted)

            HairlineView()
                .padding(.vertical, 22)

            HStack(spacing: 10) {
                Button("キャンセル", action: onCancel)
                    .buttonStyle(GhostButtonStyle())
                    .disabled(isRecording)

                Button {
                    onConfirm()
                } label: {
                    if isRecording {
                        ProgressView().tint(Color.bg)
                    } else {
                        Text("記録する")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isRecording)
            }
        }
        .padding(22)
        .background(Color.bg)
    }
}
