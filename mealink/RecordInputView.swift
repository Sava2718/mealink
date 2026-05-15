//
//  RecordInputView.swift
//  mealink
//
//  Record/add ingredients screen with quick add and form
//

import SwiftUI

struct RecordInputView: View {
    @State private var goToManual = false
    @State private var selectedQuickItem: QuickIngredient?
    @State private var inventoryRepo: InventoryRepository?
    @State private var showSuccessToast = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xxl) {
                // Title
                Text("食材を追加")
                    .font(Typography.pageTitle)
                    .foregroundStyle(Color.textColor)
                    .padding(.top, Spacing.xl)

                // Quick add section
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("よく使う食材")
                        .font(Typography.sectionTitle)
                        .foregroundStyle(Color.textColor)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                        ForEach(quickIngredients) { item in
                            Button {
                                selectedQuickItem = item
                            } label: {
                                VStack(spacing: 6) {
                                    Text(item.emoji)
                                        .font(.system(size: 24))
                                    Text(item.name)
                                        .font(Typography.tiny)
                                        .foregroundStyle(Color.textColor)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .padding(.horizontal, 8)
                                .background(Color.card)
                                .cornerRadius(CornerRadius.lg)
                            }
                        }
                    }
                }

                // Action cards section
                VStack(spacing: Spacing.md) {
                    ActionCard(
                        color: Color(hex: "#56ACC7"),
                        icon: "camera",
                        title: "レシートを撮影",
                        description: "レシート画像から在庫を更新します",
                        actionLabel: "撮影する",
                        action: {
                            // TODO: Implement receipt capture
                        }
                    )

                    ActionCard(
                        color: Color(hex: "#68C29E"),
                        icon: "plus.rectangle.on.rectangle",
                        title: "食材を手入力",
                        description: "商品名と数量を入力して在庫に追加",
                        actionLabel: "追加する",
                        action: { goToManual = true }
                    )

                    ActionCard(
                        color: Color(hex: "#F3A16E"),
                        icon: "icloud.and.arrow.up",
                        title: "ネットスーパー履歴を取り込み",
                        description: "CSVやスクショをアップロード（デモ）",
                        actionLabel: "アップロード",
                        action: {
                            // TODO: Implement online shopping import
                        }
                    )
                }

                // Manual input form card (inline)
                if selectedQuickItem != nil {
                    ManualInputFormCard(
                        quickItem: selectedQuickItem,
                        inventoryRepo: inventoryRepo,
                        onDismiss: { selectedQuickItem = nil },
                        onSuccess: {
                            showSuccessToast = true
                            selectedQuickItem = nil
                        },
                        onError: { error in
                            errorMessage = error
                        }
                    )
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, 100) // Space for tab bar
        }
        .background(Color.bg)
        .navigationDestination(isPresented: $goToManual) {
            ManualInputView()
        }
        .onAppear {
            #if canImport(Supabase)
            inventoryRepo = SupabaseInventoryRepository()
            #else
            inventoryRepo = MockInventoryRepository()
            #endif
        }
        .overlay(alignment: .top) {
            if showSuccessToast {
                Text("在庫に追加しました")
                    .font(Typography.bodyMedium)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.vertical, Spacing.lg)
                    .background(Color.primary)
                    .cornerRadius(CornerRadius.lg)
                    .shadow(radius: 8)
                    .padding(.top, 50)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showSuccessToast = false
                            }
                        }
                    }
            }
        }
        .alert("エラー", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            if let error = errorMessage {
                Text(error)
            }
        }
    }

    // Quick ingredients data
    private var quickIngredients: [QuickIngredient] {
        [
            QuickIngredient(id: "1", name: "卵", emoji: "🥚", unit: "個"),
            QuickIngredient(id: "2", name: "牛乳", emoji: "🥛", unit: "ml"),
            QuickIngredient(id: "3", name: "米", emoji: "🍚", unit: "g"),
            QuickIngredient(id: "4", name: "鶏肉", emoji: "🍗", unit: "g"),
            QuickIngredient(id: "5", name: "豚肉", emoji: "🥩", unit: "g"),
            QuickIngredient(id: "6", name: "玉ねぎ", emoji: "🧅", unit: "個"),
            QuickIngredient(id: "7", name: "にんじん", emoji: "🥕", unit: "本"),
            QuickIngredient(id: "8", name: "キャベツ", emoji: "🥬", unit: "個"),
        ]
    }
}

// MARK: - Quick Ingredient Model

struct QuickIngredient: Identifiable {
    let id: String
    let name: String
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
                guard let selectedDateString,
                      let date = DateFormatterUtil.toDate(selectedDateString) else {
                    return Date()
                }
                return date
            },
            set: { date in
                selectedDateString = DateFormatterUtil.toString(date)
            }
        )
    }

    private var displayText: String {
        guard let selectedDateString,
              let date = DateFormatterUtil.toDate(selectedDateString) else {
            return "日付を選択"
        }
        return DateFormatterUtil.jpMonthDayWeekday.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .font(Typography.smallSemibold)
                .foregroundStyle(Color.textColor)

            Button {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                    if selectedDateString == nil {
                        selectedDateString = DateFormatterUtil.todayString()
                    }
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.primary)

                    Text(displayText)
                        .font(Typography.body)
                        .foregroundStyle(selectedDateString == nil ? Color.textLight : Color.textColor)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.textLight)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(Spacing.lg)
                .background(Color.bg)
                .cornerRadius(CornerRadius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.md)
                        .stroke(isExpanded ? Color.primary : Color.border, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: Spacing.sm) {
                    DatePicker(
                        "",
                        selection: selectedDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .labelsHidden()

                    if selectedDateString != nil {
                        Button {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                selectedDateString = nil
                            }
                        } label: {
                            HStack {
                                Image(systemName: "xmark.circle")
                                Text("日付をクリア")
                            }
                            .font(Typography.smallSemibold)
                            .foregroundStyle(Color.textLight)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.sm)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(Spacing.sm)
                .background(Color.card)
                .cornerRadius(CornerRadius.lg)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.lg)
                        .stroke(Color.border, lineWidth: 1)
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Manual Input Form Card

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

    private let units = ["個", "g", "ml", "本", "枚", "パック"]
    private let locations = [
        ("冷蔵", "❄️"),
        ("冷凍", "🧊"),
        ("常温", "🏠")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            // Header
            HStack {
                Text("食材情報")
                    .font(Typography.sectionTitle)
                    .foregroundStyle(Color.textColor)
                Spacer()
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(Color.textLight)
                }
            }

            // Food name
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("食材名")
                    .font(Typography.smallSemibold)
                    .foregroundStyle(Color.textColor)
                TextField("例: 鶏もも肉", text: $ingredientName)
                    .font(Typography.body)
                    .padding(Spacing.lg)
                    .background(Color.bg)
                    .cornerRadius(CornerRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.md)
                            .stroke(Color.border, lineWidth: 1)
                    )
            }

            // Quantity and unit
            HStack(spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("数量")
                        .font(Typography.smallSemibold)
                        .foregroundStyle(Color.textColor)
                    TextField("例: 300", text: $quantity)
                        .font(Typography.body)
                        .keyboardType(.decimalPad)
                        .padding(Spacing.lg)
                        .background(Color.bg)
                        .cornerRadius(CornerRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.md)
                                .stroke(Color.border, lineWidth: 1)
                        )
                }

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("単位")
                        .font(Typography.smallSemibold)
                        .foregroundStyle(Color.textColor)
                    Menu {
                        ForEach(units, id: \.self) { u in
                            Button(u) { unit = u }
                        }
                    } label: {
                        HStack {
                            Text(unit)
                                .foregroundStyle(Color.textColor)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.textLight)
                        }
                        .font(Typography.body)
                        .padding(Spacing.lg)
                        .background(Color.bg)
                        .cornerRadius(CornerRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.md)
                                .stroke(Color.border, lineWidth: 1)
                        )
                    }
                }
                .frame(width: 100)
            }

            // Location buttons
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("保管場所")
                    .font(Typography.smallSemibold)
                    .foregroundStyle(Color.textColor)

                HStack(spacing: 10) {
                    ForEach(locations, id: \.0) { loc in
                        Button {
                            location = loc.0
                        } label: {
                            VStack(spacing: 6) {
                                Text(loc.1)
                                    .font(.system(size: 20))
                                Text(loc.0)
                                    .font(Typography.smallMedium)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 12)
                            .background(location == loc.0 ? Color.primaryLight : Color.clear)
                            .foregroundStyle(location == loc.0 ? Color.primary : Color.textLight)
                            .cornerRadius(CornerRadius.md)
                            .overlay(
                                RoundedRectangle(cornerRadius: CornerRadius.md)
                                    .stroke(location == loc.0 ? Color.primary : Color.border, lineWidth: 1)
                            )
                        }
                    }
                }
            }

            // Expiry date
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ExpiryDateSelectionField(
                    title: "賞味期限（任意）",
                    selectedDateString: Binding(
                        get: { expiry.isEmpty ? nil : expiry },
                        set: { expiry = $0 ?? "" }
                    )
                )
            }

            // Submit button
            Button {
                submitIngredient()
            } label: {
                HStack {
                    if isSubmitting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    }
                    Text(isSubmitting ? "追加中..." : "追加する")
                        .font(Typography.sectionTitle)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.lg)
                .background(isSubmitting ? Color.primary.opacity(0.7) : Color.primary)
                .cornerRadius(CornerRadius.lg)
                .shadow(
                    color: Color.primary.opacity(0.3),
                    radius: 8,
                    x: 0,
                    y: 4
                )
            }
            .disabled(isSubmitting || ingredientName.isEmpty || quantity.isEmpty)
        }
        .padding(Spacing.xl)
        .background(Color.card)
        .cornerRadius(CornerRadius.xxxl)
        .shadow(
            color: ShadowStyle.elevated.color,
            radius: ShadowStyle.elevated.radius,
            x: ShadowStyle.elevated.x,
            y: ShadowStyle.elevated.y
        )
        .onAppear {
            if let item = quickItem {
                ingredientName = item.name
                unit = item.unit
            }
        }
    }

    // MARK: - Methods

    private func submitIngredient() {
        print("🔍 [ManualInputFormCard] Submitting ingredient: \(ingredientName)")

        guard let repo = inventoryRepo else {
            onError("リポジトリが初期化されていません")
            return
        }

        guard !ingredientName.isEmpty else {
            onError("食材名を入力してください")
            return
        }

        guard let qty = Double(quantity), qty > 0 else {
            onError("有効な数量を入力してください")
            return
        }

        // Validate expiry date format if provided
        let expiryDate: String? = expiry.isEmpty ? nil : expiry
        if let exp = expiryDate, !isValidDateFormat(exp) {
            onError("賞味期限は YYYY-MM-DD 形式で入力してください")
            return
        }

        isSubmitting = true

        Task {
            do {
                // First, search or create ingredient
                print("🔍 [ManualInputFormCard] Searching for ingredient: \(ingredientName)")
                var suggestions = try await repo.searchIngredients(keyword: ingredientName)

                let ingredient: IngredientSuggestion
                if let existing = suggestions.first(where: { $0.name == ingredientName }) {
                    print("✅ [ManualInputFormCard] Found existing ingredient: \(existing.id)")
                    ingredient = existing
                } else {
                    print("➕ [ManualInputFormCard] Creating new ingredient: \(ingredientName)")
                    ingredient = try await repo.insertUserIngredient(name: ingredientName)
                }

                // Then, insert inventory
                print("📦 [ManualInputFormCard] Inserting inventory: \(ingredient.name) x \(qty) \(unit)")
                let request = InventoryInsertRequest(
                    ingredientId: ingredient.id,
                    quantity: qty,
                    unit: unit,
                    location: location,
                    expiresAt: expiryDate
                )

                try await repo.insertInventory(items: [request])

                print("✅ [ManualInputFormCard] Successfully added to inventory")

                await MainActor.run {
                    isSubmitting = false
                    onSuccess()
                }
            } catch {
                print("❌ [ManualInputFormCard] Error: \(error.localizedDescription)")
                await MainActor.run {
                    isSubmitting = false
                    onError("在庫の追加に失敗しました。\n\(error.localizedDescription)")
                }
            }
        }
    }

    private func isValidDateFormat(_ dateString: String) -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        return dateFormatter.date(from: dateString) != nil
    }
}
