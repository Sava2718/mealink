import SwiftUI
import Combine

// MARK: - Manual Input View

struct ManualInputView: View {
    @StateObject private var viewModel = ManualInputViewModel()
    @Environment(\.dismiss) private var dismiss

    private let locations = [("冷蔵", "Fridge"), ("冷凍", "Freezer"), ("常温", "Pantry")]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // ── Header ────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 10) {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .light))
                                .foregroundStyle(Color.ink)
                        }
                        EyebrowText(text: "Manual entry")
                    }
                    Text("食材情報を\n入力。")
                        .font(.custom("HiraMinProN-W6", size: 26))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(4)
                        .padding(.top, 10)
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)
                .padding(.bottom, 22)

                HairlineView()

                VStack(alignment: .leading, spacing: 32) {

                    // ── 最近追加した食材 ──────────────────────────
                    if viewModel.name.isEmpty && !viewModel.recentIngredients.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            EyebrowText(text: "最近追加した食材")
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(viewModel.recentIngredients) { ing in
                                        Button { viewModel.selectSuggestion(ing) } label: {
                                            Text(ing.name)
                                                .font(.system(size: 13))
                                                .foregroundStyle(Color.ink)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 8)
                                                .background(Color.surfaceSunken)
                                                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }

                    // ── 食材名 ────────────────────────────────────
                    VStack(alignment: .leading, spacing: 6) {
                        EyebrowText(text: "食材名")
                        TextField("卵", text: $viewModel.name)
                            .onChange(of: viewModel.name) { viewModel.onNameChanged($0) }
                            .font(.custom("HiraMinProN-W3", size: 22))
                            .foregroundStyle(Color.ink)
                            .padding(.bottom, 10)
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(Color.ink).frame(height: 0.5)
                            }

                        // Suggestions
                        if !viewModel.suggestions.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(Array(viewModel.suggestions.prefix(4))) { suggestion in
                                    Button { viewModel.selectSuggestion(suggestion) } label: {
                                        HStack {
                                            Text(suggestion.name)
                                                .font(Typography.bodySerif)
                                                .foregroundStyle(Color.ink)
                                            Spacer()
                                            if let unit = suggestion.unit, !unit.isEmpty {
                                                Text(unit)
                                                    .font(Typography.caption)
                                                    .foregroundStyle(Color.muted)
                                            }
                                        }
                                        .padding(.vertical, 12)
                                    }
                                    .buttonStyle(.plain)
                                    HairlineView()
                                }
                            }
                        }
                    }

                    // ── 数量 + 単位 ───────────────────────────────
                    HStack(alignment: .top, spacing: 28) {
                        VStack(alignment: .leading, spacing: 6) {
                            EyebrowText(text: "数量")
                            TextField("10", text: $viewModel.quantity)
                                .keyboardType(.decimalPad)
                                .keyboardDoneButton()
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
                                ForEach(["個", "本", "袋", "パック", "合", "丁", "切", "枚", "g", "ml"], id: \.self) { u in
                                    Button(u) { viewModel.unit = u }
                                }
                            } label: {
                                HStack {
                                    Text(viewModel.unit.isEmpty ? "個" : viewModel.unit)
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

                    // ── 保管場所 ──────────────────────────────────
                    VStack(alignment: .leading, spacing: 10) {
                        EyebrowText(text: "保管場所")
                        HStack(spacing: 8) {
                            ForEach(locations, id: \.0) { loc in
                                let isSelected = viewModel.location == loc.0
                                Button { viewModel.location = loc.0 } label: {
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

                    // ── 賞味期限 ──────────────────────────────────
                    ExpiryDateSelectionField(
                        title: "賞味期限 (任意)",
                        selectedDateString: $viewModel.expires
                    )

                    // ── Error ─────────────────────────────────────
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(Typography.caption)
                            .foregroundStyle(Color.clay)
                    }

                    // ── CTA ───────────────────────────────────────
                    Button {
                        Task { await viewModel.submit() }
                    } label: {
                        HStack(spacing: Spacing.sm) {
                            if viewModel.isLoading {
                                ProgressView().tint(Color.bg).scaleEffect(0.8)
                            }
                            Text(viewModel.isLoading ? "追加中..." : "在庫に追加する")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(viewModel.isLoading || viewModel.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(viewModel.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)
                .padding(.bottom, 60)
            }
        }
        .background(Color.bg)
        .navigationBarBackButtonHidden(true)
        .overlay(alignment: .top) {
            if viewModel.showToast {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 14))
                    Text("登録しました")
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
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showToast)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showToast)
        .task { await viewModel.loadRecentIngredients() }
    }
}

// MARK: - View Model

@MainActor
final class ManualInputViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var quantity: String = ""
    @Published var unit: String = ""
    @Published var location: String = "冷蔵"
    @Published var expires: String? = nil
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showToast = false
    @Published var suggestions: [IngredientSuggestion] = []
    @Published var recentIngredients: [IngredientSuggestion] = []

    private let repository: InventoryRepository? = SupabaseInventoryRepository()
    private var searchTask: Task<Void, Never>?
    private var skipNextNameChange = false

    func loadRecentIngredients() async {
        guard let repo = repository else { return }
        let items = (try? await repo.fetchRecentIngredients(limit: 8)) ?? []
        await MainActor.run { recentIngredients = items }
    }

    func onNameChanged(_ text: String) {
        if skipNextNameChange { skipNextNameChange = false; return }
        guard let repo = repository else { return }
        searchTask?.cancel()
        suggestions = []
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            let keyword = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !keyword.isEmpty else { await MainActor.run { self?.suggestions = [] }; return }
            do {
                let results = try await repo.searchIngredients(keyword: keyword)
                await MainActor.run { self?.suggestions = results }
            } catch {
                await MainActor.run { self?.errorMessage = error.localizedDescription }
            }
        }
    }

    func selectSuggestion(_ suggestion: IngredientSuggestion) {
        searchTask?.cancel()
        skipNextNameChange = true
        name = suggestion.name
        unit = suggestion.unit ?? ""
        suggestions = []
    }

    func submit() async {
        errorMessage = nil
        guard let repo = repository else { errorMessage = "Supabaseが利用できません"; return }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { errorMessage = "食材名を入力してください"; return }

        isLoading = true
        defer { isLoading = false }

        do {
            let candidates = try await repo.searchIngredients(keyword: trimmedName)
            let matched = candidates.first { $0.name.lowercased() == trimmedName.lowercased() }
            let ingredient: IngredientSuggestion
            if let matched {
                ingredient = matched
            } else {
                ingredient = try await repo.insertUserIngredient(name: trimmedName)
            }
            let qty = Double(quantity) ?? 0
            let req = InventoryInsertRequest(
                ingredientId: ingredient.id,
                quantity: qty,
                unit: unit.isEmpty ? (ingredient.unit ?? "") : unit,
                location: location,
                expiresAt: expires
            )
            try await repo.insertInventory(items: [req])
            name = ""; quantity = ""; unit = ""; location = "冷蔵"; expires = nil; suggestions = []
            showToast = true
            Task {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                showToast = false
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
