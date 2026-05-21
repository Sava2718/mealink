import SwiftUI
import Combine

struct OnboardingInventoryView: View {
    @StateObject private var viewModel: OnboardingInventoryViewModel
    let onComplete: () -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    init(
        userId: UUID,
        onComplete: @escaping () -> Void,
        profileRepository: ProfileRepositoryProtocol? = nil,
        inventoryRepository: InventoryRepository? = nil
    ) {
        var resolvedProfileRepository = profileRepository
        var resolvedInventoryRepository = inventoryRepository
#if canImport(Supabase)
        if resolvedProfileRepository == nil {
            resolvedProfileRepository = ProfileRepository()
        }
        if resolvedInventoryRepository == nil {
            resolvedInventoryRepository = SupabaseInventoryRepository()
        }
#endif
        _viewModel = StateObject(
            wrappedValue: OnboardingInventoryViewModel(
                userId: userId,
                profileRepository: resolvedProfileRepository,
                inventoryRepository: resolvedInventoryRepository
            )
        )
        self.onComplete = onComplete
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 10) {
                        EyebrowText(text: "First setup")
                        Text("今の冷蔵庫の在庫を\nざっくり教えてね")
                            .font(.custom("HiraMinProN-W6", size: 28))
                            .foregroundStyle(Color.ink)
                            .lineSpacing(4)
                        Text("正確じゃなくて大丈夫。ある食材をタップするだけで始められます。")
                            .font(Typography.body)
                            .foregroundStyle(Color.sub)
                            .lineSpacing(3)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 30)
                    .padding(.bottom, 24)

                    HairlineView()

                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(viewModel.ingredients) { ingredient in
                            OnboardingIngredientCard(
                                ingredient: ingredient,
                                count: viewModel.count(for: ingredient),
                                onIncrement: { viewModel.increment(ingredient) },
                                onDecrement: { viewModel.decrement(ingredient) }
                            )
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 22)
                    .padding(.bottom, 16)

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(Typography.caption)
                            .foregroundStyle(Color.clay)
                            .padding(.horizontal, 22)
                            .padding(.bottom, 18)
                    }
                }
            }

            HairlineView()

            VStack(spacing: 10) {
                HStack {
                    Text("\(viewModel.selectedItemCount)種類を選択中")
                        .font(Typography.smallMedium)
                        .foregroundStyle(Color.sub)
                    Spacer()
                    Text("\(viewModel.selectedQuantityCount) items")
                        .font(Typography.eyebrow)
                        .tracking(1.2)
                        .foregroundStyle(Color.muted)
                }

                Button {
                    Task {
                        if await viewModel.submit() {
                            onComplete()
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        if viewModel.isSubmitting {
                            ProgressView()
                                .tint(Color.bg)
                                .scaleEffect(0.8)
                        }
                        Text(viewModel.isSubmitting ? "登録中..." : "OK")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!viewModel.canSubmit)
                .opacity(viewModel.canSubmit ? 1 : 0.45)
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 22)
            .background(Color.bg.ignoresSafeArea(edges: .bottom))
        }
        .background(Color.bg)
    }
}

private struct OnboardingIngredientCard: View {
    let ingredient: OnboardingIngredient
    let count: Int
    let onIncrement: () -> Void
    let onDecrement: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(ingredient.name)
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.ink)
                    Text(ingredient.unit)
                        .font(Typography.caption)
                        .foregroundStyle(Color.muted)
                }
                Spacer()
                if count > 0 {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.bg)
                        .frame(width: 24, height: 24)
                        .background(Color.ink)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                }
            }

            HStack(spacing: 0) {
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(count > 0 ? Color.ink : Color.muted)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(count == 0)

                Text("\(count)")
                    .font(.custom("HiraMinProN-W6", size: 20))
                    .foregroundStyle(count > 0 ? Color.ink : Color.muted)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .overlay(alignment: .leading) {
                        Rectangle().fill(Color.hairlineStrong).frame(width: 0.5)
                    }
                    .overlay(alignment: .trailing) {
                        Rectangle().fill(Color.hairlineStrong).frame(width: 0.5)
                    }

                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(count > 0 ? Color.bg : Color.ink)
                        .frame(width: 44, height: 44)
                        .background(count > 0 ? Color.ink : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(count > 0 ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(count > 0 ? Color.surface : Color.bg)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(count > 0 ? Color.ink : Color.hairlineStrong, lineWidth: 0.5)
        )
    }
}

struct OnboardingIngredient: Identifiable, Hashable {
    let id: String
    let name: String
    let unit: String
    let location: String

    init(name: String, unit: String, location: String = "冷蔵") {
        self.id = name
        self.name = name
        self.unit = unit
        self.location = location
    }
}

@MainActor
final class OnboardingInventoryViewModel: ObservableObject {
    @Published private var selectedCounts: [String: Int] = [:]
    @Published var isSubmitting = false
    @Published var errorMessage: String?

    let ingredients: [OnboardingIngredient] = [
        OnboardingIngredient(name: "卵", unit: "個"),
        OnboardingIngredient(name: "牛乳", unit: "本"),
        OnboardingIngredient(name: "米", unit: "合", location: "常温"),
        OnboardingIngredient(name: "玉ねぎ", unit: "個"),
        OnboardingIngredient(name: "にんじん", unit: "本"),
        OnboardingIngredient(name: "じゃがいも", unit: "個", location: "常温"),
        OnboardingIngredient(name: "キャベツ", unit: "個"),
        OnboardingIngredient(name: "白菜", unit: "個"),
        OnboardingIngredient(name: "もやし", unit: "袋"),
        OnboardingIngredient(name: "豆腐", unit: "丁"),
        OnboardingIngredient(name: "豚肉", unit: "パック"),
        OnboardingIngredient(name: "鶏肉", unit: "パック"),
        OnboardingIngredient(name: "ひき肉", unit: "パック"),
        OnboardingIngredient(name: "鮭", unit: "切"),
        OnboardingIngredient(name: "きのこ", unit: "パック"),
        OnboardingIngredient(name: "トマト", unit: "個")
    ]

    private let userId: UUID
    private let profileRepository: ProfileRepositoryProtocol?
    private let inventoryRepository: InventoryRepository?
    private let onboardingVersion = "v0.4"

    init(
        userId: UUID,
        profileRepository: ProfileRepositoryProtocol?,
        inventoryRepository: InventoryRepository?
    ) {
        self.userId = userId
        self.profileRepository = profileRepository
        self.inventoryRepository = inventoryRepository
    }

    var selectedItemCount: Int {
        selectedCounts.values.filter { $0 > 0 }.count
    }

    var selectedQuantityCount: Int {
        selectedCounts.values.reduce(0, +)
    }

    var canSubmit: Bool {
        selectedItemCount > 0 && !isSubmitting
    }

    func count(for ingredient: OnboardingIngredient) -> Int {
        selectedCounts[ingredient.id, default: 0]
    }

    func increment(_ ingredient: OnboardingIngredient) {
        selectedCounts[ingredient.id, default: 0] += 1
        errorMessage = nil
    }

    func decrement(_ ingredient: OnboardingIngredient) {
        let next = max(0, count(for: ingredient) - 1)
        if next == 0 {
            selectedCounts.removeValue(forKey: ingredient.id)
        } else {
            selectedCounts[ingredient.id] = next
        }
    }

    func submit() async -> Bool {
        guard let inventoryRepository, let profileRepository else {
            errorMessage = "Supabaseが利用できません"
            return false
        }

        let selectedIngredients = ingredients.compactMap { ingredient -> (OnboardingIngredient, Int)? in
            let count = count(for: ingredient)
            return count > 0 ? (ingredient, count) : nil
        }
        guard !selectedIngredients.isEmpty else { return false }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            var requests: [InventoryInsertRequest] = []
            for (ingredient, count) in selectedIngredients {
                let suggestion = try await resolveIngredient(ingredient, repository: inventoryRepository)
                let unit = suggestion.unit.flatMap { $0.isEmpty ? nil : $0 } ?? ingredient.unit
                requests.append(
                    InventoryInsertRequest(
                        ingredientId: suggestion.id,
                        quantity: Double(count),
                        unit: unit,
                        location: ingredient.location,
                        expiresAt: nil
                    )
                )
            }

            try await inventoryRepository.insertInventory(items: requests)
            _ = try await profileRepository.markOnboarded(userId: userId, version: onboardingVersion)
            return true
        } catch {
            errorMessage = "在庫の登録に失敗しました。\n\(error.localizedDescription)"
            return false
        }
    }

    private func resolveIngredient(
        _ ingredient: OnboardingIngredient,
        repository: InventoryRepository
    ) async throws -> IngredientSuggestion {
        let candidates = try await repository.searchIngredients(keyword: ingredient.name)
        if let exact = candidates.first(where: { $0.name == ingredient.name }) {
            return exact
        }
        if let first = candidates.first {
            return first
        }
        return try await repository.insertUserIngredient(name: ingredient.name)
    }
}

#Preview {
    OnboardingInventoryView(userId: UUID(), onComplete: {})
}
