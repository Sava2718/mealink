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
                        Text("しょうゆ・塩・砂糖などの基本の調味料は、はじめから入れてあります。家にないものは、あとで在庫から消してください。")
                            .font(Typography.caption)
                            .foregroundStyle(Color.muted)
                            .lineSpacing(3)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 30)
                    .padding(.bottom, 24)

                    HairlineView()

                    ForEach(viewModel.sections) { section in
                        VStack(alignment: .leading, spacing: 12) {
                            Text(section.title)
                                .font(Typography.smallMedium)
                                .foregroundStyle(Color.sub)
                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(section.ingredients) { ingredient in
                                    OnboardingIngredientCard(
                                        ingredient: ingredient,
                                        count: viewModel.count(for: ingredient),
                                        onIncrement: { viewModel.increment(ingredient) },
                                        onDecrement: { viewModel.decrement(ingredient) }
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 22)
                    }
                    Spacer().frame(height: 16)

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
                    Text(ingredient.tapLabel)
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

/// 名前は食材マスタと完全に一致させること。一致しないとユーザー固有食材になり、どのレシピとも結びつかない
struct OnboardingIngredient: Identifiable, Hashable {
    let id: String
    let name: String
    /// 在庫に登録する単位。レシピ分量と換算できるもの（マスタの unit / base_unit / sub_unit）を使う
    let unit: String
    /// 1タップで増える量（unit 換算）。肉1パック=200g など
    let amountPerTap: Double
    /// カードに出す1タップ分の説明（例:「1パック 約200g」）
    let tapLabel: String
    let location: String

    init(name: String, unit: String, amountPerTap: Double = 1, tapLabel: String? = nil, location: String = "冷蔵") {
        self.id = name
        self.name = name
        self.unit = unit
        self.amountPerTap = amountPerTap
        self.tapLabel = tapLabel ?? unit
        self.location = location
    }
}

struct OnboardingSection: Identifiable {
    let title: String
    let ingredients: [OnboardingIngredient]

    var id: String { title }
}

@MainActor
final class OnboardingInventoryViewModel: ObservableObject {
    @Published private var selectedCounts: [String: Int] = [:]
    @Published var isSubmitting = false
    @Published var errorMessage: String?

    // レシピでよく使う順を基準に選んだ26種（2026-12-31、349レシピの使用回数から）
    let sections: [OnboardingSection] = [
        OnboardingSection(title: "肉・魚", ingredients: [
            OnboardingIngredient(name: "鶏もも肉", unit: "g", amountPerTap: 200, tapLabel: "1パック 約200g"),
            OnboardingIngredient(name: "鶏むね肉", unit: "g", amountPerTap: 200, tapLabel: "1パック 約200g"),
            OnboardingIngredient(name: "豚こま切れ肉", unit: "g", amountPerTap: 200, tapLabel: "1パック 約200g"),
            OnboardingIngredient(name: "豚バラ肉", unit: "g", amountPerTap: 200, tapLabel: "1パック 約200g"),
            OnboardingIngredient(name: "合いびき肉", unit: "g", amountPerTap: 200, tapLabel: "1パック 約200g"),
            OnboardingIngredient(name: "ベーコン", unit: "枚", amountPerTap: 4, tapLabel: "1パック 約4枚"),
            OnboardingIngredient(name: "鮭", unit: "切れ")
        ]),
        OnboardingSection(title: "卵・乳製品・豆腐", ingredients: [
            OnboardingIngredient(name: "卵", unit: "個"),
            OnboardingIngredient(name: "牛乳", unit: "本"),
            OnboardingIngredient(name: "絹豆腐", unit: "丁")
        ]),
        OnboardingSection(title: "野菜・きのこ", ingredients: [
            OnboardingIngredient(name: "玉ねぎ", unit: "個"),
            OnboardingIngredient(name: "にんじん", unit: "本"),
            OnboardingIngredient(name: "じゃがいも", unit: "個", location: "常温"),
            OnboardingIngredient(name: "長ねぎ", unit: "本"),
            OnboardingIngredient(name: "キャベツ", unit: "玉"),
            OnboardingIngredient(name: "白菜", unit: "玉"),
            OnboardingIngredient(name: "もやし", unit: "袋"),
            OnboardingIngredient(name: "きゅうり", unit: "本"),
            OnboardingIngredient(name: "ピーマン", unit: "個"),
            OnboardingIngredient(name: "トマト", unit: "個"),
            OnboardingIngredient(name: "大根", unit: "本"),
            OnboardingIngredient(name: "しめじ", unit: "パック"),
            OnboardingIngredient(name: "にんにく", unit: "かけ", amountPerTap: 6, tapLabel: "1玉 約6かけ", location: "常温"),
            OnboardingIngredient(name: "しょうが", unit: "かけ", amountPerTap: 4, tapLabel: "1個 約4かけ")
        ]),
        OnboardingSection(title: "米・麺", ingredients: [
            OnboardingIngredient(name: "米", unit: "合", amountPerTap: 6.67, tapLabel: "1kg 約6.7合", location: "常温"),
            OnboardingIngredient(name: "パスタ", unit: "g", amountPerTap: 500, tapLabel: "1袋 約500g", location: "常温")
        ])
    ]

    var ingredients: [OnboardingIngredient] { sections.flatMap(\.ingredients) }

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
                requests.append(
                    InventoryInsertRequest(
                        ingredientId: suggestion.id,
                        quantity: Double(count) * ingredient.amountPerTap,
                        unit: ingredient.unit,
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
