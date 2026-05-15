import SwiftUI

// MARK: - Ingredient Detail Sheet

struct IngredientDetailView: View {
    let ingredient: AggregatedInventoryItem
    let dataProvider: any DataProvider

    @Environment(\.dismiss) private var dismiss
    @State private var records: [InventoryItem]
    @State private var editingRecord: InventoryItem?
    @State private var showingAddSheet = false

    init(ingredient: AggregatedInventoryItem, dataProvider: any DataProvider) {
        self.ingredient = ingredient
        self.dataProvider = dataProvider
        self._records = State(initialValue: ingredient.records)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Handle bar ────────────────────────────────────────
                Capsule()
                    .fill(Color.border)
                    .frame(width: 40, height: 4)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                    .padding(.bottom, Spacing.lg)

                // ── Header ────────────────────────────────────────────
                HStack(spacing: 14) {
                    Text(ingredient.emoji)
                        .font(.system(size: 36))
                        .frame(width: 64, height: 64)
                        .background(Color.bg)
                        .cornerRadius(14)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(ingredient.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.textColor)
                        Text("合計 \(QuantityFormatter.format(ingredient.totalQuantity))\(ingredient.unit) · \(ingredient.recordCount)箇所")
                            .font(Typography.caption)
                            .foregroundStyle(Color.textLight)
                    }

                    Spacer()

                    if ingredient.alert, let expiry = ingredient.earliestExpiry {
                        Text("⚠️ \(ExpiryDateFormatter.formatExpiry(expiry))")
                            .font(Typography.tiny)
                            .fontWeight(.bold)
                            .foregroundStyle(Color(hex: "#D84315"))
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, 6)
                            .background(Color(hex: "#FFE0B2"))
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, Spacing.xl)

                // ── Records section ───────────────────────────────────
                Text("記録")
                    .font(Typography.smallSemibold)
                    .foregroundStyle(Color.textLight)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.top, Spacing.xl)
                    .padding(.bottom, Spacing.sm)

                VStack(spacing: Spacing.sm) {
                    ForEach(sortedRecords) { record in
                        DetailRecordCard(
                            record: record,
                            onEdit: { editingRecord = record },
                            onDelete: { Task { await deleteRecord(record) } }
                        )
                        .padding(.horizontal, Spacing.xl)
                    }
                }

                // ── これを使うレシピ ───────────────────────────────────
                Text("これを使うレシピ")
                    .font(Typography.smallSemibold)
                    .foregroundStyle(Color.textLight)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.top, Spacing.xl)
                    .padding(.bottom, Spacing.sm)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.md) {
                        ForEach(0..<3, id: \.self) { _ in
                            VStack(alignment: .leading, spacing: 6) {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.bg)
                                    .frame(width: 130, height: 80)
                                Text("準備中")
                                    .font(Typography.captionSemibold)
                                    .foregroundStyle(Color.textLight)
                                    .frame(width: 130)
                            }
                        }
                    }
                    .padding(.horizontal, Spacing.xl)
                    .padding(.bottom, Spacing.xs)
                }

                // ── CTA ───────────────────────────────────────────────
                Button {
                    showingAddSheet = true
                } label: {
                    Text("+ この食材を追加")
                        .font(Typography.bodySemibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(Color.primary)
                        .cornerRadius(CornerRadius.md)
                        .shadow(
                            color: Color.primary.opacity(0.3),
                            radius: 8, x: 0, y: 4
                        )
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.xl)
                .padding(.bottom, 40)
            }
        }
        .background(Color.card)
        .sheet(item: $editingRecord) { record in
            EditInventoryRecordView(
                record: record,
                ingredient: ingredient,
                onSave: { qty, unit, loc, exp in
                    Task { await updateRecord(record, quantity: qty, unit: unit, location: loc, expiresAt: exp) }
                },
                onDelete: { Task { await deleteRecord(record) } }
            )
        }
        .sheet(isPresented: $showingAddSheet) {
            AddInventoryRecordView(ingredient: ingredient)
        }
    }

    // MARK: - Helpers

    private var sortedRecords: [InventoryItem] {
        records.sorted { r1, r2 in
            guard let e1 = r1.expiresAt, let e2 = r2.expiresAt else {
                return r1.expiresAt != nil
            }
            return e1 < e2
        }
    }

    private func updateRecord(_ record: InventoryItem, quantity: Double, unit: String, location: String, expiresAt: String?) async {
        guard let repo = SupabaseInventoryRepository() else { return }
        do {
            try await repo.updateInventory(id: record.id, quantity: quantity, unit: unit, location: location, expiresAt: expiresAt)
            await MainActor.run {
                if let index = records.firstIndex(where: { $0.id == record.id }) {
                    records[index] = InventoryItem(
                        id: record.id,
                        ingredientId: record.ingredientId,
                        name: record.name,
                        quantityLabel: "\(QuantityFormatter.format(quantity))\(unit)",
                        fill: min(max(quantity / 5.0, 0), 1),
                        emoji: record.emoji,
                        category: record.category,
                        alert: false,
                        expiresAt: expiresAt,
                        location: location
                    )
                }
                editingRecord = nil
            }
        } catch {
            print("❌ [IngredientDetail] Update failed:", error)
        }
    }

    private func deleteRecord(_ record: InventoryItem) async {
        guard let repo = SupabaseInventoryRepository() else { return }
        do {
            try await repo.deleteInventory(id: record.id)
            await MainActor.run {
                records.removeAll { $0.id == record.id }
                editingRecord = nil
                if records.isEmpty { dismiss() }
            }
        } catch {
            print("❌ [IngredientDetail] Delete failed:", error)
        }
    }
}

// MARK: - Detail Record Card

struct DetailRecordCard: View {
    let record: InventoryItem
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteAlert = false

    var body: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.quantityLabel)
                    .font(Typography.bodySemibold)
                    .foregroundStyle(Color.textColor)

                Text(locationDateText)
                    .font(Typography.tinyRegular)
                    .foregroundStyle(Color.textLight)
            }

            Spacer()

            HStack(spacing: Spacing.sm) {
                Button(action: onEdit) {
                    Text("編集")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.textColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.bg)
                        .cornerRadius(CornerRadius.xs)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.xs)
                                .stroke(Color.border, lineWidth: 1)
                        )
                }

                Button { showDeleteAlert = true } label: {
                    Text("削除")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.danger)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .cornerRadius(CornerRadius.xs)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.xs)
                                .stroke(Color.danger, lineWidth: 1)
                        )
                }
            }
        }
        .padding(14)
        .background(Color.card)
        .cornerRadius(CornerRadius.lg)
        .shadow(
            color: ShadowStyle.standard.color,
            radius: ShadowStyle.standard.radius,
            x: ShadowStyle.standard.x,
            y: ShadowStyle.standard.y
        )
        .alert("記録を削除", isPresented: $showDeleteAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("削除", role: .destructive) { onDelete() }
        } message: {
            Text("この在庫記録を削除してもよろしいですか？")
        }
    }

    private var locationDateText: String {
        let emoji = locationEmoji(record.location ?? "")
        let loc = record.location ?? ""
        if let expiry = record.expiresAt, let dateStr = formatDate(expiry) {
            return "\(emoji) \(loc) · \(dateStr) まで"
        }
        return "\(emoji) \(loc)"
    }

    private func locationEmoji(_ location: String) -> String {
        switch location {
        case "冷蔵庫", "冷蔵": return "❄️"
        case "冷凍庫", "冷凍": return "🧊"
        case "野菜室": return "🥕"
        case "常温": return "🏠"
        default: return "📦"
        }
    }

    private func formatDate(_ dateString: String) -> String? {
        let inFmt = DateFormatter()
        inFmt.dateFormat = "yyyy-MM-dd"
        guard let date = inFmt.date(from: dateString) else { return nil }
        let outFmt = DateFormatter()
        outFmt.dateFormat = "yyyy/MM/dd"
        return outFmt.string(from: date)
    }
}

// MARK: - Edit Inventory Record View

struct EditInventoryRecordView: View {
    let record: InventoryItem
    let ingredient: AggregatedInventoryItem
    let onSave: (Double, String, String, String?) -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var quantity: String = ""
    @State private var unit: String = ""
    @State private var location: String = ""
    @State private var expiresAt: Date = Date()
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("数量") {
                    TextField("数量", text: $quantity)
                        .keyboardType(.decimalPad)
                    TextField("単位", text: $unit)
                }
                Section("保管場所") {
                    Picker("場所", selection: $location) {
                        Text("冷蔵庫").tag("冷蔵庫")
                        Text("冷凍庫").tag("冷凍庫")
                        Text("野菜室").tag("野菜室")
                        Text("常温").tag("常温")
                    }
                }
                Section("賞味期限") {
                    DatePicker("期限", selection: $expiresAt, displayedComponents: .date)
                }
                Section {
                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Text("この記録を削除")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .alert("記録を削除", isPresented: $showingDeleteAlert) {
                Button("キャンセル", role: .cancel) {}
                Button("削除", role: .destructive) {
                    onDelete()
                    dismiss()
                }
            } message: {
                Text("この在庫記録を削除してもよろしいですか？")
            }
            .navigationTitle("在庫を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") { saveChanges() }
                        .fontWeight(.semibold)
                        .disabled(quantity.isEmpty)
                }
            }
            .onAppear {
                let numericString = record.quantityLabel.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                quantity = numericString
                unit = UnitExtractor.extract(from: record.quantityLabel)
                location = record.location ?? "冷蔵庫"
                if let expiryString = record.expiresAt,
                   let date = DateFormatterUtil.toDate(expiryString) {
                    expiresAt = date
                }
            }
        }
    }

    private func saveChanges() {
        guard let quantityValue = Double(quantity), !unit.isEmpty else { return }
        onSave(quantityValue, unit, location, DateFormatterUtil.toString(expiresAt))
        dismiss()
    }
}

// MARK: - Add Inventory Record View

struct AddInventoryRecordView: View {
    let ingredient: AggregatedInventoryItem

    @Environment(\.dismiss) private var dismiss
    @State private var quantity: String = ""
    @State private var unit: String = ""
    @State private var location: String = "冷蔵庫"
    @State private var expiresAt: Date = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section("食材") {
                    HStack {
                        Text(ingredient.emoji).font(.system(size: 30))
                        Text(ingredient.name).font(Typography.bodyMedium)
                    }
                }
                Section("数量") {
                    TextField("数量", text: $quantity)
                        .keyboardType(.decimalPad)
                    TextField("単位", text: $unit)
                        .onAppear { unit = ingredient.unit }
                }
                Section("保管場所") {
                    Picker("場所", selection: $location) {
                        Text("冷蔵庫").tag("冷蔵庫")
                        Text("冷凍庫").tag("冷凍庫")
                        Text("野菜室").tag("野菜室")
                        Text("常温").tag("常温")
                    }
                }
                Section("賞味期限") {
                    DatePicker("期限", selection: $expiresAt, displayedComponents: .date)
                }
            }
            .navigationTitle("在庫を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("追加") { dismiss() }
                        .fontWeight(.semibold)
                        .disabled(quantity.isEmpty)
                }
            }
        }
    }
}
