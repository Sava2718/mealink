//
//  IngredientDetailView.swift
//  mealink
//
//  Detail view showing all inventory records for a specific ingredient
//

import SwiftUI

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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Header with total quantity
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        HStack {
                            Text(ingredient.emoji)
                                .font(.system(size: 60))
                            Spacer()
                        }

                        Text(ingredient.name)
                            .font(Typography.pageTitle)
                            .foregroundStyle(Color.textColor)

                        Text("合計: \(formatQuantity(ingredient.totalQuantity))\(ingredient.unit)")
                            .font(Typography.heading)
                            .foregroundStyle(Color.primary)
                    }
                    .padding(Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.card)
                    .cornerRadius(CornerRadius.xl)

                    // Records list
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("保管場所別")
                            .font(Typography.bodyMedium)
                            .foregroundStyle(Color.textLight)

                        ForEach(sortedRecords) { record in
                            InventoryRecordCard(record: record) {
                                editingRecord = record
                            }
                        }
                    }
                }
                .padding(Spacing.lg)
            }
            .background(Color.bg)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(Color.textColor)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(Color.primary)
                    }
                }
            }
        }
        .sheet(item: $editingRecord) { record in
            EditInventoryRecordView(
                record: record,
                ingredient: ingredient,
                onSave: { updatedQuantity, updatedUnit, updatedLocation, updatedExpiresAt in
                    Task {
                        await updateRecord(record, quantity: updatedQuantity, unit: updatedUnit, location: updatedLocation, expiresAt: updatedExpiresAt)
                    }
                },
                onDelete: {
                    Task {
                        await deleteRecord(record)
                    }
                }
            )
        }
        .sheet(isPresented: $showingAddSheet) {
            AddInventoryRecordView(ingredient: ingredient)
        }
    }

    private func updateRecord(_ record: InventoryItem, quantity: Double, unit: String, location: String, expiresAt: String?) async {
        guard let repo = SupabaseInventoryRepository() else {
            print("❌ Failed to create SupabaseInventoryRepository")
            return
        }

        do {
            print("✏️ Attempting to update record with id: \(record.id)")
            try await repo.updateInventory(id: record.id, quantity: quantity, unit: unit, location: location, expiresAt: expiresAt)
            print("✅ Successfully updated record in database")

            // Update local state
            await MainActor.run {
                // Find and update the record in the local array
                if let index = records.firstIndex(where: { $0.id == record.id }) {
                    records[index] = InventoryItem(
                        id: record.id,
                        ingredientId: record.ingredientId,
                        name: record.name,
                        quantityLabel: "\(formatQuantity(quantity))\(unit)",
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
            print("❌ Failed to update inventory record: \(error)")
            print("❌ Error details: \(error.localizedDescription)")

            // Show error to user
            await MainActor.run {
                // TODO: Show error alert to user
            }
        }
    }

    private func deleteRecord(_ record: InventoryItem) async {
        guard let repo = SupabaseInventoryRepository() else {
            print("❌ Failed to create SupabaseInventoryRepository")
            return
        }

        do {
            print("🗑️ Attempting to delete record with id: \(record.id)")
            try await repo.deleteInventory(id: record.id)
            print("✅ Successfully deleted record from database")

            // Update local state and close views
            await MainActor.run {
                records.removeAll { $0.id == record.id }
                editingRecord = nil

                // Close detail view if no records left
                // The parent InventoryView will refresh automatically when this sheet dismisses
                if records.isEmpty {
                    dismiss()
                }
            }
        } catch {
            print("❌ Failed to delete inventory record: \(error)")
            print("❌ Error details: \(error.localizedDescription)")

            // Show error to user
            await MainActor.run {
                // TODO: Show error alert to user
            }
        }
    }

    private var sortedRecords: [InventoryItem] {
        records.sorted { r1, r2 in
            // Sort by expiration date (earliest first)
            guard let e1 = r1.expiresAt, let e2 = r2.expiresAt else {
                return r1.expiresAt != nil
            }
            return e1 < e2
        }
    }

    private func formatQuantity(_ quantity: Double) -> String {
        if quantity.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(quantity))
        } else {
            return String(format: "%.1f", quantity)
        }
    }
}

// MARK: - Inventory Record Card

struct InventoryRecordCard: View {
    let record: InventoryItem
    let onEdit: () -> Void

    var body: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.sm) {
                    if let location = record.location {
                        Text(locationEmoji(location))
                            .font(.system(size: 16))
                        Text(location)
                            .font(Typography.bodyMedium)
                            .foregroundStyle(Color.textColor)
                    }

                    if record.alert {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundStyle(Color.warning)
                            .font(.system(size: 14))
                    }
                }

                Text(record.quantityLabel)
                    .font(Typography.body)
                    .foregroundStyle(Color.textLight)

                if let expiry = record.expiresAt {
                    Text("期限: \(formatExpiryDate(expiry))")
                        .font(Typography.caption)
                        .foregroundStyle(isExpiringSoon(expiry) ? Color.warning : Color.textLight)
                }
            }

            Spacer()

            Button {
                onEdit()
            } label: {
                Text("編集")
                    .font(Typography.caption)
                    .foregroundStyle(Color.primary)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.xs)
                    .background(Color.primary.opacity(0.1))
                    .cornerRadius(CornerRadius.sm)
            }
        }
        .padding(Spacing.md)
        .background(Color.card)
        .cornerRadius(CornerRadius.lg)
    }

    private func locationEmoji(_ location: String) -> String {
        switch location {
        case "冷蔵庫", "冷蔵":
            return "❄️"
        case "冷凍庫", "冷凍":
            return "🧊"
        case "野菜室":
            return "🥕"
        case "常温":
            return "🏠"
        default:
            return "📦"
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

    private func isExpiringSoon(_ dateString: String) -> Bool {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateString) else { return false }

        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: date)

        if let days = components.day {
            return days <= 3
        }
        return false
    }
}

// MARK: - Edit Inventory Record View (Placeholder)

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
                Button("キャンセル", role: .cancel) { }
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
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .disabled(quantity.isEmpty)
                }
            }
            .onAppear {
                // Parse quantity from quantityLabel
                let numericString = record.quantityLabel.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                quantity = numericString
                unit = extractUnit(from: record.quantityLabel)
                location = record.location ?? "冷蔵庫"
                if let expiryString = record.expiresAt {
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy-MM-dd"
                    if let date = formatter.date(from: expiryString) {
                        expiresAt = date
                    }
                }
            }
        }
    }

    private func extractUnit(from label: String) -> String {
        if label.contains("本") { return "本" }
        if label.contains("個") { return "個" }
        if label.contains("g") { return "g" }
        if label.contains("kg") { return "kg" }
        if label.contains("玉") { return "玉" }
        if label.contains("ml") { return "ml" }
        if label.contains("L") { return "L" }
        if label.contains("枚") { return "枚" }
        if label.contains("パック") { return "パック" }
        return ""
    }

    private func saveChanges() {
        guard let quantityValue = Double(quantity), !unit.isEmpty else {
            print("❌ Invalid quantity or unit")
            return
        }

        // Format expiresAt as ISO8601 string (yyyy-MM-dd format)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let expiresAtString = formatter.string(from: expiresAt)

        // Call the onSave callback
        onSave(quantityValue, unit, location, expiresAtString)
        dismiss()
    }
}

// MARK: - Add Inventory Record View (Placeholder)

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
                        Text(ingredient.emoji)
                            .font(.system(size: 30))
                        Text(ingredient.name)
                            .font(Typography.bodyMedium)
                    }
                }

                Section("数量") {
                    TextField("数量", text: $quantity)
                        .keyboardType(.decimalPad)
                    TextField("単位", text: $unit)
                        .onAppear {
                            unit = ingredient.unit
                        }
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
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("追加") {
                        // TODO: Add new record
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(quantity.isEmpty)
                }
            }
        }
    }
}
