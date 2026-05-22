import SwiftUI

// MARK: - Ingredient Detail Sheet

struct IngredientDetailView: View {
    let ingredient: AggregatedInventoryItem
    let dataProvider: any DataProvider

    @Environment(\.dismiss) private var dismiss
    @State private var records: [InventoryItem]
    @State private var editingRecord: InventoryItem?
    @State private var showingAddSheet = false
    @State private var relatedRecipes: [DBRecipeSummaryRow] = []
    @State private var isLoadingRelatedRecipes = false
    @State private var relatedRecipeError: String?

    init(ingredient: AggregatedInventoryItem, dataProvider: any DataProvider) {
        self.ingredient = ingredient
        self.dataProvider = dataProvider
        self._records = State(initialValue: ingredient.records)
    }

    var body: some View {
        NavigationStack {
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
                        if isLoadingRelatedRecipes {
                            ForEach(0..<3, id: \.self) { _ in
                                RelatedRecipeSkeletonCard()
                            }
                        } else if let relatedRecipeError {
                            Text(relatedRecipeError)
                                .font(Typography.caption)
                                .foregroundStyle(Color.clay)
                                .frame(width: 220, alignment: .leading)
                                .padding(.vertical, 22)
                        } else if relatedRecipes.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                RoundedRectangle(cornerRadius: CornerRadius.v2)
                                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                                    .frame(width: 52, height: 52)
                                    .overlay(
                                        Image(systemName: "fork.knife")
                                            .font(.system(size: 20, weight: .light))
                                            .foregroundStyle(Color.muted)
                                    )
                                Text("この食材を使うレシピはありません")
                                    .font(.custom("HiraMinProN-W3", size: 13))
                                    .foregroundStyle(Color.sub)
                            }
                            .frame(width: 220, alignment: .leading)
                            .padding(.vertical, 12)
                        } else {
                            ForEach(relatedRecipes.prefix(8)) { recipe in
                                NavigationLink(value: recipe.recipe_id) {
                                    RelatedRecipeCard(recipe: recipe)
                                }
                                .buttonStyle(.plain)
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
                    HStack(spacing: 12) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .light))
                            .frame(width: 30, height: 30)
                            .background(Color.ink)
                            .foregroundStyle(Color.bg)
                            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))

                        VStack(alignment: .leading, spacing: 3) {
                            Text("この食材を追加")
                                .font(.custom("HiraMinProN-W6", size: 15))
                                .foregroundStyle(Color.ink)
                            Text("同じ食材の在庫記録を増やす")
                                .font(Typography.caption)
                                .foregroundStyle(Color.sub)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .light))
                            .foregroundStyle(Color.muted)
                    }
                    .padding(14)
                    .background(Color.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)
                .padding(.top, 28)
                    .padding(.bottom, 40)
                }
            }
            .background(Color.bg)
            .navigationDestination(for: UUID.self) { recipeId in
                RecipeDetailView(recipeId: recipeId)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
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
            AddInventoryRecordView(
                ingredient: ingredient,
                onSave: { qty, unit, loc, exp in
                    Task { await addRecord(quantity: qty, unit: unit, location: loc, expiresAt: exp) }
                }
            )
            .presentationDragIndicator(.hidden)
        }
        .task(id: ingredient.id) {
            await loadRelatedRecipes()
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

    private func addRecord(quantity: Double, unit: String, location: String, expiresAt: String?) async {
        guard let repo = SupabaseInventoryRepository() else { return }
        let request = InventoryInsertRequest(
            ingredientId: ingredient.id,
            quantity: quantity,
            unit: unit,
            location: location,
            expiresAt: expiresAt
        )

        do {
            try await repo.insertInventory(items: [request])
            await MainActor.run {
                records.append(
                    InventoryItem(
                        id: UUID(),
                        ingredientId: ingredient.id,
                        name: ingredient.name,
                        quantityLabel: "\(QuantityFormatter.format(quantity))\(unit)",
                        fill: min(max(quantity / 5.0, 0), 1),
                        emoji: ingredient.emoji,
                        category: ingredient.category,
                        alert: false,
                        expiresAt: expiresAt,
                        location: location
                    )
                )
            }
        } catch {
            print("❌ [IngredientDetail] Add failed:", error)
        }
    }

    private func loadRelatedRecipes() async {
        isLoadingRelatedRecipes = true
        relatedRecipeError = nil

        do {
            let recipes = try await dataProvider.fetchRecipeSummary()
            var matches: [DBRecipeSummaryRow] = []

            for recipe in recipes {
                let requirements = try await dataProvider.fetchRecipeRequirements(recipeId: recipe.recipe_id)
                if requirements.contains(where: { matchesIngredientName($0.ingredientName) }) {
                    matches.append(recipe)
                }
            }

            relatedRecipes = matches.sorted {
                if $0.can_cook != $1.can_cook {
                    return $0.can_cook && !$1.can_cook
                }
                return ($0.shortage_items_count, $0.recipe_name) < ($1.shortage_items_count, $1.recipe_name)
            }
        } catch {
            relatedRecipeError = "レシピを読み込めませんでした"
            print("❌ [IngredientDetail] Related recipes load failed:", error)
        }

        isLoadingRelatedRecipes = false
    }

    private func matchesIngredientName(_ recipeIngredientName: String) -> Bool {
        let stockName = normalizedIngredientName(ingredient.name)
        let requirementName = normalizedIngredientName(recipeIngredientName)
        return stockName == requirementName
            || stockName.localizedCaseInsensitiveContains(requirementName)
            || requirementName.localizedCaseInsensitiveContains(stockName)
    }

    private func normalizedIngredientName(_ value: String) -> String {
        value
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "　", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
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

// MARK: - Related Recipe Card

private struct RelatedRecipeCard: View {
    let recipe: DBRecipeSummaryRow

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            recipeImage
                .frame(width: 148, height: 96)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))

            VStack(alignment: .leading, spacing: 5) {
                EyebrowText(text: String.categoryLabel(recipe.category))

                Text(recipe.recipe_name)
                    .font(.custom("HiraMinProN-W3", size: 13))
                    .foregroundStyle(Color.ink)
                    .lineLimit(2)
                    .lineSpacing(2)

                HStack(spacing: 8) {
                    Text("\(recipe.cook_time ?? 0) min")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sub)

                    Spacer(minLength: 0)

                    Text(recipe.can_cook ? "○ Ready" : "- \(recipe.shortage_items_count) items")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(recipe.can_cook ? Color.sage : Color.ochre)
                }
            }
            .padding(.top, 10)
        }
        .frame(width: 148, alignment: .leading)
    }

    private var recipeImage: some View {
        Group {
            if let urlString = recipe.thumb_url ?? recipe.photo_url, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
    }

    private var placeholder: some View {
        Color.surfaceSunken
            .overlay(
                Image(systemName: "fork.knife")
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(Color.muted)
            )
    }
}

private struct RelatedRecipeSkeletonCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .fill(Color.surfaceSunken)
                .frame(width: 148, height: 96)
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.hairline)
                .frame(width: 88, height: 8)
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.hairline)
                .frame(width: 128, height: 10)
        }
        .frame(width: 148, alignment: .leading)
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
    @State private var expiresAt: String?
    @State private var showingDeleteAlert = false

    private let locations = [("冷蔵", "Fridge"), ("冷凍", "Freezer"), ("常温", "Pantry")]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Capsule()
                    .fill(Color.hairlineStrong)
                    .frame(width: 32, height: 3)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)
                    .padding(.bottom, 18)

                HStack(alignment: .top, spacing: 14) {
                    Text(ingredient.emoji)
                        .font(.system(size: 32))
                        .frame(width: 48, height: 48)
                        .background(Color.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.v2)
                                .stroke(Color.hairline, lineWidth: 0.5)
                        )

                    VStack(alignment: .leading, spacing: 6) {
                        EyebrowText(text: "Edit stock")
                        Text(ingredient.name)
                            .font(.custom("HiraMinProN-W6", size: 24))
                            .foregroundStyle(Color.ink)
                    }

                    Spacer()

                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .light))
                            .foregroundStyle(Color.muted)
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 22)

                HairlineView()

                VStack(alignment: .leading, spacing: 30) {
                    HStack(alignment: .top, spacing: 28) {
                        VStack(alignment: .leading, spacing: 6) {
                            EyebrowText(text: "数量")
                            TextField("1", text: $quantity)
                                .keyboardType(.decimalPad)
                                .font(.custom("HiraMinProN-W3", size: 22))
                                .foregroundStyle(Color.ink)
                                .padding(.bottom, 10)
                                .overlay(alignment: .bottom) {
                                    Rectangle().fill(Color.ink).frame(height: 0.5)
                                }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            EyebrowText(text: "単位")
                            Menu {
                                ForEach(["個", "本", "袋", "パック", "合", "丁", "切", "枚", "g", "ml"], id: \.self) { option in
                                    Button(option) { unit = option }
                                }
                            } label: {
                                HStack {
                                    Text(unit.isEmpty ? ingredient.unit : unit)
                                        .font(.custom("HiraMinProN-W3", size: 22))
                                        .foregroundStyle(Color.ink)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 14, weight: .light))
                                        .foregroundStyle(Color.muted)
                                }
                                .padding(.bottom, 10)
                                .overlay(alignment: .bottom) {
                                    Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                                }
                            }
                        }
                        .frame(width: 100)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        EyebrowText(text: "保管場所")
                        HStack(spacing: 8) {
                            ForEach(locations, id: \.0) { loc in
                                let isSelected = normalizedLocation == loc.0
                                Button { location = loc.0 } label: {
                                    VStack(spacing: 3) {
                                        Text(loc.0)
                                            .font(.custom("HiraMinProN-W3", size: 15))
                                            .foregroundStyle(isSelected ? Color.bg : Color.ink)
                                        Text(loc.1.uppercased())
                                            .font(.system(size: 9))
                                            .tracking(0.8)
                                            .foregroundStyle(isSelected ? Color.bg.opacity(0.7) : Color.muted)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(isSelected ? Color.ink : Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                                            .stroke(isSelected ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    ExpiryDateSelectionField(
                        title: "賞味期限 (任意)",
                        selectedDateString: $expiresAt
                    )

                    VStack(spacing: 12) {
                        Button { saveChanges() } label: {
                            Text("変更を保存")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(quantity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .opacity(quantity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)

                        Button {
                            showingDeleteAlert = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "trash")
                                    .font(.system(size: 14, weight: .light))
                                Text("この記録を削除")
                                    .font(.custom("HiraMinProN-W3", size: 15))
                            }
                            .foregroundStyle(Color.clay)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .overlay(
                                RoundedRectangle(cornerRadius: CornerRadius.v2)
                                    .stroke(Color.clay.opacity(0.35), lineWidth: 0.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)
                .padding(.bottom, 44)
            }
        }
        .background(Color.bg)
        .alert("記録を削除", isPresented: $showingDeleteAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("削除", role: .destructive) {
                onDelete()
                dismiss()
            }
        } message: {
            Text("この在庫記録を削除してもよろしいですか？")
        }
        .onAppear {
            if let parsedQuantity = QuantityFormatter.parseQuantity(from: record.quantityLabel) {
                quantity = QuantityFormatter.format(parsedQuantity)
            }
            unit = UnitExtractor.extract(from: record.quantityLabel)
            location = normalized(record.location ?? "冷蔵")
            expiresAt = record.expiresAt
        }
    }

    private var normalizedLocation: String {
        normalized(location)
    }

    private func normalized(_ rawValue: String) -> String {
        switch rawValue {
        case "冷蔵庫", "野菜室":
            return "冷蔵"
        case "冷凍庫":
            return "冷凍"
        default:
            return rawValue
        }
    }

    private func saveChanges() {
        guard let quantityValue = Double(quantity), !unit.isEmpty else { return }
        onSave(quantityValue, unit, normalizedLocation, expiresAt)
        dismiss()
    }
}

// MARK: - Add Inventory Record View

struct AddInventoryRecordView: View {
    let ingredient: AggregatedInventoryItem
    let onSave: (Double, String, String, String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var quantity: String = ""
    @State private var unit: String = ""
    @State private var location: String = "冷蔵"
    @State private var expiresAt: String?

    private let locations = [("冷蔵", "Fridge"), ("冷凍", "Freezer"), ("常温", "Pantry")]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Capsule()
                    .fill(Color.hairlineStrong)
                    .frame(width: 32, height: 3)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)
                    .padding(.bottom, 18)

                HStack(alignment: .top, spacing: 14) {
                    Text(ingredient.emoji)
                        .font(.system(size: 32))
                        .frame(width: 48, height: 48)
                        .background(Color.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.v2)
                                .stroke(Color.hairline, lineWidth: 0.5)
                        )

                    VStack(alignment: .leading, spacing: 6) {
                        EyebrowText(text: "Add stock")
                        Text(ingredient.name)
                            .font(.custom("HiraMinProN-W6", size: 24))
                            .foregroundStyle(Color.ink)
                    }

                    Spacer()

                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .light))
                            .foregroundStyle(Color.muted)
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 22)

                HairlineView()

                VStack(alignment: .leading, spacing: 30) {
                    HStack(alignment: .top, spacing: 28) {
                        VStack(alignment: .leading, spacing: 6) {
                            EyebrowText(text: "数量")
                            TextField("1", text: $quantity)
                                .keyboardType(.decimalPad)
                                .font(.custom("HiraMinProN-W3", size: 22))
                                .foregroundStyle(Color.ink)
                                .padding(.bottom, 10)
                                .overlay(alignment: .bottom) {
                                    Rectangle().fill(Color.ink).frame(height: 0.5)
                                }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            EyebrowText(text: "単位")
                            Menu {
                                ForEach(["個", "本", "袋", "パック", "合", "丁", "切", "枚", "g", "ml"], id: \.self) { option in
                                    Button(option) { unit = option }
                                }
                            } label: {
                                HStack {
                                    Text(unit.isEmpty ? ingredient.unit : unit)
                                        .font(.custom("HiraMinProN-W3", size: 22))
                                        .foregroundStyle(Color.ink)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 14, weight: .light))
                                        .foregroundStyle(Color.muted)
                                }
                                .padding(.bottom, 10)
                                .overlay(alignment: .bottom) {
                                    Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                                }
                            }
                        }
                        .frame(width: 100)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        EyebrowText(text: "保管場所")
                        HStack(spacing: 8) {
                            ForEach(locations, id: \.0) { loc in
                                let isSelected = location == loc.0
                                Button { location = loc.0 } label: {
                                    VStack(spacing: 3) {
                                        Text(loc.0)
                                            .font(.custom("HiraMinProN-W3", size: 15))
                                            .foregroundStyle(isSelected ? Color.bg : Color.ink)
                                        Text(loc.1.uppercased())
                                            .font(.system(size: 9))
                                            .tracking(0.8)
                                            .foregroundStyle(isSelected ? Color.bg.opacity(0.7) : Color.muted)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(isSelected ? Color.ink : Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                                            .stroke(isSelected ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    ExpiryDateSelectionField(
                        title: "賞味期限 (任意)",
                        selectedDateString: $expiresAt
                    )

                    Button { save() } label: {
                        Text("在庫に追加する")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(quantity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(quantity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)
                .padding(.bottom, 44)
            }
        }
        .background(Color.bg)
        .onAppear {
            if unit.isEmpty { unit = ingredient.unit }
        }
    }

    private func save() {
        guard let quantityValue = Double(quantity), quantityValue > 0 else { return }
        onSave(quantityValue, unit.isEmpty ? ingredient.unit : unit, location, expiresAt)
        dismiss()
    }
}
