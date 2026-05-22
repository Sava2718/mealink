import SwiftUI

// MARK: - Record Input View

struct RecordInputView: View {
    let popToRootID: Int

    @State private var goToManual = false
    @State private var goToLeftovers = false
    @State private var selectedQuickItem: QuickIngredient?
    @State private var inventoryRepo: InventoryRepository?
    @State private var mealRecordRepo = MealRecordRepository()
    @State private var freeMealText = ""
    @State private var isRecordingMeal = false
    @State private var showSuccessToast = false
    @State private var successMessage = "在庫に追加しました"
    @State private var errorMessage: String?

    init(popToRootID: Int = 0) {
        self.popToRootID = popToRootID
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Header ────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    EyebrowText(text: "Record")
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)
                .padding(.bottom, 18)

                HairlineView()

                // ── Meal log ─────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Meal log")
                        Text("食べたものを記録")
                            .font(.custom("HiraMinProN-W6", size: 15))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.bottom, 4)

                    MethodRow(
                        icon: "checkmark.circle",
                        title: "今日作った料理を食べた",
                        description: "今日の献立をカレンダーに記録",
                        soon: false,
                        action: { Task { await recordTodaysDinner() } }
                    )
                    HairlineView()
                    MethodRow(
                        icon: "takeoutbag.and.cup.and.straw",
                        title: "作り置きから食べた",
                        description: "冷蔵庫に残っているご飯を減らす",
                        soon: false,
                        action: { goToLeftovers = true }
                    )
                    HairlineView()
                    freeTextMealRow
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)

                // ── Quick add ─────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Quick add")
                        Text("よく使う食材")
                            .font(.custom("HiraMinProN-W6", size: 15))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.bottom, 16)

                    // 4×2 grid — hairline table style
                    VStack(spacing: 0) {
                        ForEach(0..<2, id: \.self) { row in
                            HStack(spacing: 0) {
                                ForEach(0..<4, id: \.self) { col in
                                    let item = quickIngredients[row * 4 + col]
                                    Button { selectedQuickItem = item } label: {
                                        VStack(spacing: 4) {
                                            Text(item.name)
                                                .font(.custom("HiraMinProN-W3", size: 15))
                                                .foregroundStyle(Color.ink)
                                            Text(item.englishName.uppercased())
                                                .font(.system(size: 9))
                                                .tracking(0.5)
                                                .foregroundStyle(Color.muted)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .padding(.horizontal, 6)
                                        .overlay(alignment: .trailing) {
                                            Rectangle().fill(Color.hairline).frame(width: 0.5)
                                        }
                                        .overlay(alignment: .bottom) {
                                            Rectangle().fill(Color.hairline).frame(height: 0.5)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .overlay(alignment: .top) {
                        Rectangle().fill(Color.hairline).frame(height: 0.5)
                    }
                    .overlay(alignment: .leading) {
                        Rectangle().fill(Color.hairline).frame(width: 0.5)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)

                // ── Quick item inline form ────────────────────────
                if let item = selectedQuickItem {
                    ManualInputFormCard(
                        quickItem: item,
                        inventoryRepo: inventoryRepo,
                        onDismiss: { selectedQuickItem = nil },
                        onSuccess: {
                            successMessage = "在庫に追加しました"
                            showSuccessToast = true
                            selectedQuickItem = nil
                        },
                        onError: { error in errorMessage = error }
                    )
                    .padding(.horizontal, 22)
                    .padding(.top, 20)
                }

                // ── Methods ───────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        EyebrowText(text: "Methods")
                        Text("その他の追加方法")
                            .font(.custom("HiraMinProN-W6", size: 15))
                            .foregroundStyle(Color.ink)
                    }
                    .padding(.bottom, 4)

                    MethodRow(
                        icon: "camera",
                        title: "レシートを撮影",
                        description: "OCRで自動的に在庫を更新",
                        soon: true,
                        action: {}
                    )
                    HairlineView()
                    MethodRow(
                        icon: "square.and.pencil",
                        title: "食材を手入力",
                        description: "商品名と数量を直接入力",
                        soon: false,
                        action: { goToManual = true }
                    )
                    HairlineView()
                    MethodRow(
                        icon: "icloud.and.arrow.up",
                        title: "ネットスーパー履歴",
                        description: "CSVやスクショから取り込み",
                        soon: true,
                        action: {}
                    )
                }
                .padding(.horizontal, 22)
                .padding(.top, 32)
                .padding(.bottom, 40)
            }
        }
        .background(Color.bg)
        .navigationDestination(isPresented: $goToManual) {
            ManualInputView()
        }
        .navigationDestination(isPresented: $goToLeftovers) {
            LeftoverStockView()
        }
        .onAppear {
            inventoryRepo = SupabaseInventoryRepository()
        }
        .onChange(of: popToRootID) { _, _ in
            goToManual = false
            goToLeftovers = false
            selectedQuickItem = nil
            errorMessage = nil
        }
        .overlay(alignment: .top) {
            if showSuccessToast {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 14))
                    Text(successMessage)
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(0.5)
                }
                .foregroundStyle(Color.bg)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.ink)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                .padding(.top, 60)
                .transition(.move(edge: .top).combined(with: .opacity))
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation { showSuccessToast = false }
                    }
                }
            }
        }
        .alert("エラー", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            if let error = errorMessage { Text(error) }
        }
    }

    private var quickIngredients: [QuickIngredient] {
        [
            QuickIngredient(id: "1", name: "卵",       englishName: "Eggs",    emoji: "🥚", unit: "個"),
            QuickIngredient(id: "2", name: "牛乳",     englishName: "Milk",    emoji: "🥛", unit: "本"),
            QuickIngredient(id: "3", name: "米",       englishName: "Rice",    emoji: "🍚", unit: "合"),
            QuickIngredient(id: "4", name: "鶏肉",     englishName: "Chicken", emoji: "🍗", unit: "パック"),
            QuickIngredient(id: "5", name: "豚肉",     englishName: "Pork",    emoji: "🥩", unit: "パック"),
            QuickIngredient(id: "6", name: "玉ねぎ",   englishName: "Onion",   emoji: "🧅", unit: "個"),
            QuickIngredient(id: "7", name: "にんじん",  englishName: "Carrot",  emoji: "🥕", unit: "本"),
            QuickIngredient(id: "8", name: "キャベツ",  englishName: "Cabbage", emoji: "🥬", unit: "個"),
        ]
    }

    private var freeTextMealRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "pencil.line")
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(Color.ink)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text("外食・コンビニ・自由入力")
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .foregroundStyle(Color.ink)
                    Text("料理名やメモだけ記録")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sub)
                }
                Spacer()
            }
            .padding(.top, 18)

            HStack(alignment: .bottom, spacing: 10) {
                TextField("コンビニ弁当", text: $freeMealText)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .padding(.bottom, 8)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                    }
                Button {
                    Task { await recordFreeTextMeal() }
                } label: {
                    Image(systemName: isRecordingMeal ? "hourglass" : "plus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.bg)
                        .frame(width: 34, height: 34)
                        .background(Color.ink)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                }
                .buttonStyle(.plain)
                .disabled(isRecordingMeal || freeMealText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(freeMealText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.bottom, 18)
        }
    }

    private func recordTodaysDinner() async {
        guard let repo = mealRecordRepo else {
            errorMessage = "食事記録機能が利用できません"
            return
        }
        isRecordingMeal = true
        defer { isRecordingMeal = false }
        do {
            _ = try await repo.recordMeal(date: DateFormatterUtil.todayString(), mealSlot: "dinner")
            successMessage = "今日の献立を記録しました"
            showSuccessToast = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func recordFreeTextMeal() async {
        guard let repo = mealRecordRepo else {
            errorMessage = "食事記録機能が利用できません"
            return
        }
        let text = freeMealText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        isRecordingMeal = true
        defer { isRecordingMeal = false }
        do {
            _ = try await repo.recordFreeText(date: DateFormatterUtil.todayString(), mealSlot: "dinner", notes: text)
            freeMealText = ""
            successMessage = "食事を記録しました"
            showSuccessToast = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Method Row

private struct MethodRow: View {
    let icon: String
    let title: String
    let description: String
    let soon: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(Color.ink)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(title)
                            .font(.custom("HiraMinProN-W3", size: 15))
                            .foregroundStyle(Color.ink)
                        if soon {
                            Text("Soon")
                                .font(.system(size: 9, weight: .semibold))
                                .tracking(0.5)
                                .foregroundStyle(Color.muted)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                                        .stroke(Color.muted, lineWidth: 0.5)
                                )
                        }
                    }
                    Text(description)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sub)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .light))
                    .foregroundStyle(Color.muted)
            }
            .padding(.vertical, 18)
        }
        .buttonStyle(.plain)
        .disabled(soon)
        .opacity(soon ? 0.55 : 1)
    }
}

// MARK: - Quick Ingredient Model

struct QuickIngredient: Identifiable, Equatable {
    let id: String
    let name: String
    let englishName: String
    let emoji: String
    let unit: String
}

// MARK: - Expiry Date Selection Field

struct ExpiryDateSelectionField: View {
    let title: String
    @Binding var selectedDateString: String?
    @State private var isExpanded = false

    private var selectedDate: Binding<Date> {
        Binding(
            get: {
                guard let s = selectedDateString, let d = DateFormatterUtil.toDate(s) else { return Date() }
                return d
            },
            set: { date in
                selectedDateString = DateFormatterUtil.toString(date)
                withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                    isExpanded = false
                }
            }
        )
    }

    private var displayText: String {
        guard let s = selectedDateString, let d = DateFormatterUtil.toDate(s) else { return "設定なし" }
        return DateFormatterUtil.jpMonthDayWeekday.string(from: d)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !title.isEmpty {
                EyebrowText(text: title)
            }

            Button {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                    if selectedDateString == nil { selectedDateString = DateFormatterUtil.todayString() }
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Text(displayText)
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .foregroundStyle(selectedDateString == nil ? Color.muted : Color.ink)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .light))
                        .foregroundStyle(Color.muted)
                }
                .padding(.bottom, 10)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(isExpanded ? Color.ink : Color.hairlineStrong)
                        .frame(height: 0.5)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 8) {
                    DatePicker("", selection: selectedDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .tint(Color.ink)

                    if selectedDateString != nil {
                        Button {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                selectedDateString = nil
                                isExpanded = false
                            }
                        } label: {
                            Text("日付をクリア")
                                .font(Typography.caption)
                                .foregroundStyle(Color.sub)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Manual Input Form Card (quick add inline)

struct ManualInputFormCard: View {
    let quickItem: QuickIngredient?
    let inventoryRepo: InventoryRepository?
    let onDismiss: () -> Void
    let onSuccess: () -> Void
    let onError: (String) -> Void

    @State private var ingredientName: String = ""
    @State private var quantity: String = ""
    @State private var unit: String = "個"
    @State private var location: String = "冷蔵"
    @State private var expiry: String = ""
    @State private var isSubmitting: Bool = false

    private let locations = [("冷蔵", "Fridge"), ("冷凍", "Freezer"), ("常温", "Pantry")]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header row
            HStack {
                Text(ingredientName.isEmpty ? "食材情報" : ingredientName)
                    .font(.custom("HiraMinProN-W6", size: 15))
                    .foregroundStyle(Color.ink)
                Spacer()
                Button { onDismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(Color.muted)
                }
            }
            .padding(.vertical, 16)

            HairlineView()

            VStack(alignment: .leading, spacing: 24) {
                // Food name
                VStack(alignment: .leading, spacing: 6) {
                    EyebrowText(text: "食材名")
                    TextField("例: 鶏もも肉", text: $ingredientName)
                        .font(.custom("HiraMinProN-W3", size: 18))
                        .foregroundStyle(Color.ink)
                        .padding(.bottom, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.ink).frame(height: 0.5)
                        }
                }

                // Quantity + Unit
                HStack(alignment: .top, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        EyebrowText(text: "数量")
                        TextField("10", text: $quantity)
                            .font(.custom("HiraMinProN-W3", size: 18))
                            .foregroundStyle(Color.ink)
                            .keyboardType(.decimalPad)
                            .padding(.bottom, 8)
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(Color.ink).frame(height: 0.5)
                            }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        EyebrowText(text: "単位")
                        Menu {
                            ForEach(["個", "本", "袋", "パック", "合", "丁", "切", "枚", "g", "ml"], id: \.self) { u in
                                Button(u) { unit = u }
                            }
                        } label: {
                            HStack {
                                Text(unit)
                                    .font(.custom("HiraMinProN-W3", size: 18))
                                    .foregroundStyle(Color.ink)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundStyle(Color.muted)
                            }
                            .padding(.bottom, 8)
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(Color.hairlineStrong).frame(height: 0.5)
                            }
                        }
                    }
                    .frame(width: 80)
                }

                // Location
                VStack(alignment: .leading, spacing: 10) {
                    EyebrowText(text: "保管場所")
                    HStack(spacing: 8) {
                        ForEach(locations, id: \.0) { loc in
                            let isSelected = location == loc.0
                            Button { location = loc.0 } label: {
                                VStack(spacing: 3) {
                                    Text(loc.0)
                                        .font(.custom("HiraMinProN-W3", size: 14))
                                        .foregroundStyle(isSelected ? Color.bg : Color.ink)
                                    Text(loc.1.uppercased())
                                        .font(.system(size: 8))
                                        .tracking(0.8)
                                        .foregroundStyle(isSelected ? Color.bg.opacity(0.7) : Color.muted)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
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

                // Expiry
                ExpiryDateSelectionField(
                    title: "賞味期限 (任意)",
                    selectedDateString: Binding(
                        get: { expiry.isEmpty ? nil : expiry },
                        set: { expiry = $0 ?? "" }
                    )
                )

                // CTA
                Button { submitIngredient() } label: {
                    HStack(spacing: Spacing.sm) {
                        if isSubmitting { ProgressView().tint(Color.bg).scaleEffect(0.8) }
                        Text(isSubmitting ? "追加中..." : "在庫に追加する")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isSubmitting || ingredientName.isEmpty || quantity.isEmpty)
                .opacity(ingredientName.isEmpty || quantity.isEmpty ? 0.45 : 1)
            }
            .padding(.top, 20)
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 18)
        .background(Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairline, lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
        .onAppear {
            applyQuickItem(quickItem)
        }
        .onChange(of: quickItem) { _, newItem in
            applyQuickItem(newItem)
        }
    }

    private func applyQuickItem(_ item: QuickIngredient?) {
        guard let item else { return }
        ingredientName = item.name
        unit = item.unit
    }

    private func submitIngredient() {
        guard let repo = inventoryRepo else { onError("リポジトリが初期化されていません"); return }
        guard !ingredientName.isEmpty else { onError("食材名を入力してください"); return }
        guard let qty = Double(quantity), qty > 0 else { onError("有効な数量を入力してください"); return }

        let expiryDate: String? = expiry.isEmpty ? nil : expiry

        isSubmitting = true
        Task {
            do {
                let suggestions = try await repo.searchIngredients(keyword: ingredientName)
                let ingredient: IngredientSuggestion
                if let existing = suggestions.first(where: { $0.name == ingredientName }) {
                    ingredient = existing
                } else {
                    ingredient = try await repo.insertUserIngredient(name: ingredientName)
                }
                let request = InventoryInsertRequest(
                    ingredientId: ingredient.id,
                    quantity: qty,
                    unit: unit,
                    location: location,
                    expiresAt: expiryDate
                )
                try await repo.insertInventory(items: [request])
                await MainActor.run { isSubmitting = false; onSuccess() }
            } catch {
                await MainActor.run { isSubmitting = false; onError("在庫の追加に失敗しました。\n\(error.localizedDescription)") }
            }
        }
    }
}
