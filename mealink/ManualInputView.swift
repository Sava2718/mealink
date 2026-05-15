import SwiftUI
import Combine

/// 手入力で在庫登録する画面（Supabase連携版）
struct ManualInputView: View {
    @StateObject private var viewModel = ManualInputViewModel()

    var body: some View {
        Form {
            Section(header: Text("食材情報")) {
                TextField("食材名", text: $viewModel.name)
                    .onChange(of: viewModel.name) { viewModel.onNameChanged($0) }
                if !viewModel.suggestions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(viewModel.suggestions) { suggestion in
                            Button {
                                viewModel.selectSuggestion(suggestion)
                            } label: {
                                HStack {
                                    Text(suggestion.name)
                                    Spacer()
                                    if let unit = suggestion.unit, !unit.isEmpty {
                                        Text(unit).foregroundColor(.gray)
                                    }
                                }
                            }
                        }
                    }
                }
                TextField("数量 (例: 2)", text: $viewModel.quantity)
                    .keyboardType(.decimalPad)
                TextField("単位 (例: 個, g)", text: $viewModel.unit)
                Picker("保管場所", selection: $viewModel.location) {
                    ForEach(["冷蔵", "冷凍", "常温"], id: \.self) { Text($0) }
                }
                TextField("賞味期限 (任意 YYYY-MM-DD)", text: Binding(
                    get: { viewModel.expires ?? "" },
                    set: { viewModel.expires = $0.isEmpty ? nil : $0 }
                ))
            }

            if let error = viewModel.errorMessage {
                Section { Text(error).foregroundColor(.red) }
            }

            Section {
                Button {
                    Task { await viewModel.submit() }
                } label: {
                    HStack {
                        if viewModel.isLoading { ProgressView() }
                        Text("この内容で登録する")
                    }
                }
                .disabled(viewModel.isLoading || viewModel.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .navigationTitle("手入力で追加")
        .overlay(alignment: .top) {
            if viewModel.showToast {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                    Text("登録しました")
                        .font(Typography.bodyMedium)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.lg)
                .background(Color.primary)
                .cornerRadius(CornerRadius.lg)
                .shadow(radius: 8)
                .padding(.top, 16)
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showToast)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showToast)
    }
}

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

    private let repository: InventoryRepository? = SupabaseInventoryRepository()
    private var searchTask: Task<Void, Never>?

    func onNameChanged(_ text: String) {
        guard let repo = repository else { return }
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms debounce
            guard !Task.isCancelled else { return }
            let keyword = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !keyword.isEmpty else {
                await MainActor.run { self?.suggestions = [] }
                return
            }
            do {
                let results = try await repo.searchIngredients(keyword: keyword)
                await MainActor.run { self?.suggestions = results }
            } catch {
                await MainActor.run { self?.errorMessage = error.localizedDescription }
            }
        }
    }

    func selectSuggestion(_ suggestion: IngredientSuggestion) {
        name = suggestion.name
        // 選択された食材の単位で上書きする（入力値があっても優先して置き換え）
        unit = suggestion.unit ?? ""
        suggestions = []
    }

    func submit() async {
        errorMessage = nil
        guard let repo = repository else {
            errorMessage = "Supabaseが利用できません"
            return
        }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "食材名を入力してください"
            return
        }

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
            name = ""
            quantity = ""
            unit = ""
            location = "冷蔵"
            expires = nil
            suggestions = []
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
