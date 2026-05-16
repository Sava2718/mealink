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

                // ── Handle bar ─────────────────────────────────────
                Capsule()
                    .fill(Color.hairlineStrong)
                    .frame(width: 32, height: 3)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)
                    .padding(.bottom, 18)

                // ── Hero ──────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: ingredient.category)

                    Text(ingredient.name)
                        .font(.custom("HiraMinProN-W6", size: 26))
                        .foregroundStyle(Color.ink)
                        .padding(.top, 8)

                    HStack(alignment: .center, spacing: 16) {
                        Text("\(QuantityFormatter.format(ingredient.totalQuantity))\(ingredient.unit) · \(ingredient.recordCount) spot\(ingredient.recordCount > 1 ? "s" : "")")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.sub)

                        if ingredient.alert, let expiry = ingredient.earliestExpiry {
                            Text(ExpiryDateFormatter.formatExpiry(expiry))
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Color.ochre)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                                        .stroke(Color.ochre, lineWidth: 0.5)
                                )
                        }
                    }
                    .padding(.top, 12)
                }
                .padding(.horizontal, 22)

                // ── Records ────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Record")
                        .padding(.bottom, 12)

                    HairlineView()

                    ForEach(sortedRecords) { record in
                        DetailRecordRow(
                            record: record,
                            onEdit: { editingRecord = record },
                            onDelete: { Task { await deleteRecord(record) } }
                        )
                        HairlineView()
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)

                // ── これを使うレシピ ────────────────────────────────
                VStack(alignment: .leading, spacing: 4) {
                    EyebrowText(text: "Use it in")
                    Text("作れるレシピ")
                        .font(.custom("HiraMinProN-W6", size: 15))
                        .foregroundStyle(Color.ink)
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<3, id: \.self) { _ in
                            VStack(alignment: .leading, spacing: 8) {
                                RoundedRectangle(cornerRadius: CornerRadius.v2)
                                    .fill(Color.surfaceSunken)
                                    .frame(width: 130, height: 88)
                                Text("準備中")
                                    .font(Typography.bodySerifSm)
                                    .foregroundStyle(Color.sub)
                            }
                        }
                    }
                    .padding(.horizontal, 22)
                }
                .padding(.top, 12)

                // ── CTA ───────────────────────────────────────────
                Button {
                    showingAddSheet = true
                } label: {
                    Text("この食材を追加")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 22)
                .padding(.top, 28)
                .padding(.bottom, 40)
            }
        }
        .background(Color.bg)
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

// MARK: - Detail Record Row

private struct DetailRecordRow: View {
    let record: InventoryItem
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteAlert = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(rowTitle)
                    .font(.custom("HiraMinProN-W3", size: 15))
                    .foregroundStyle(Color.ink)

                if let dateText = rowDate {
                    Text(dateText)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sub)
                }
            }

            Spacer()

            HStack(spacing: 14) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 16, weight: .light))
                        .foregroundStyle(Color.ink)
                }

                Button { showDeleteAlert = true } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .light))
                        .foregroundStyle(Color.clay)
                }
            }
            .padding(.top, 2)
        }
        .padding(.vertical, 18)
        .alert("記録を削除", isPresented: $showDeleteAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("削除", role: .destructive) { onDelete() }
        } message: {
            Text("この在庫記録を削除してもよろしいですか？")
        }
    }

    private var rowTitle: String {
        let loc = record.location ?? ""
        return "\(record.quantityLabel) · \(loc)"
    }

    private var rowDate: String? {
        guard let expiry = record.expiresAt else { return nil }
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        guard let date = fmt.date(from: expiry) else { return nil }
        let out = DateFormatter()
        out.dateFormat = "yyyy / MM / dd"
        return "Expires \(out.string(from: date))"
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
