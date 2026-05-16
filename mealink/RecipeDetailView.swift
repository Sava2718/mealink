import SwiftUI

// MARK: - Recipe Detail View

struct RecipeDetailView: View, Hashable {
    let recipeId: UUID

    @StateObject private var viewModel = RecipeDetailViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.bg.ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let message = viewModel.errorMessage {
                VStack(spacing: 20) {
                    Text(message)
                        .font(Typography.bodySerif)
                        .foregroundStyle(Color.clay)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    Button("再試行") {
                        Task { await viewModel.loadRecipeDetail(recipeId: recipeId) }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 60)
                }
            } else if let recipe = viewModel.recipe {
                ScrollView {
                    VStack(spacing: 0) {
                        HeroSection(recipe: recipe, onBack: { dismiss() })
                        TitleSection(recipe: recipe)
                        IngredientsSection(recipe: recipe)
                        CTASection(viewModel: viewModel)
                        RecipeStepsView(
                            recipeId: recipe.id,
                            onComplete: {
                                Task { await viewModel.recordTodaysDinner() }
                            }
                        )
                            .padding(.bottom, 80)
                    }
                }
                .background(Color.bg)
                .ignoresSafeArea(edges: .top)
            }

            // Toast
            if viewModel.showSuccessToast || viewModel.showMealRecordedToast {
                VStack {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 14))
                        Text(viewModel.showMealRecordedToast ? "今日作ったご飯に追加しました" : "今日の献立に追加しました")
                            .font(.system(size: 13, weight: .semibold))
                            .tracking(0.5)
                    }
                    .foregroundStyle(Color.bg)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.ink)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                    .padding(.top, 60)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showSuccessToast)
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showMealRecordedToast)
            }
        }
        .navigationBarHidden(true)
        .task { await viewModel.loadRecipeDetail(recipeId: recipeId) }
    }

    static func == (lhs: RecipeDetailView, rhs: RecipeDetailView) -> Bool { lhs.recipeId == rhs.recipeId }
    func hash(into hasher: inout Hasher) { hasher.combine(recipeId) }
}

// MARK: - Hero Section

private struct HeroSection: View {
    let recipe: RecipeDetail
    let onBack: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            // Image
            Group {
                if let urlStr = recipe.photoUrl, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().aspectRatio(contentMode: .fill)
                        default:
                            Color.surfaceSunken
                                .overlay(
                                    Image(systemName: "fork.knife")
                                        .font(.system(size: 48))
                                        .foregroundStyle(Color.muted)
                                )
                        }
                    }
                } else {
                    Color.surfaceSunken
                        .overlay(
                            Image(systemName: "fork.knife")
                                .font(.system(size: 48))
                                .foregroundStyle(Color.muted)
                        )
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 360)
            .clipped()

            // Nav buttons
            HStack {
                Button { onBack() } label: {
                    Circle()
                        .fill(Color.ink.opacity(0.55))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .light))
                                .foregroundStyle(Color.bg)
                        )
                }
                .buttonStyle(.plain)

                Spacer()

                Circle()
                    .fill(Color.ink.opacity(0.55))
                    .frame(width: 36, height: 36)
                    .overlay(
                        Image(systemName: "heart")
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(Color.bg)
                    )
            }
            .padding(.horizontal, 22)
            .padding(.top, 56)
        }
    }
}

// MARK: - Title Section

private struct TitleSection: View {
    let recipe: RecipeDetail

    private var categoryEyebrow: String {
        let jp = String.categoryLabel(recipe.cuisine)
        let en = categoryEnglish(jp)
        return "\(en) · \(jp)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Eyebrow + Title
            EyebrowText(text: categoryEyebrow)
                .padding(.top, 24)

            Text(recipe.name)
                .font(.custom("HiraMinProN-W6", size: 32))
                .foregroundStyle(Color.ink)
                .lineSpacing(4)
                .kerning(-0.5)
                .padding(.top, 10)

            // Metrics row
            HStack(spacing: 0) {
                RecipeMetric(value: "\(recipe.cookTime ?? 0)", label: "Minutes")
                Rectangle().fill(Color.hairline).frame(width: 0.5)
                RecipeMetric(value: "\(recipe.servings ?? 0)", label: "Servings")
                Rectangle().fill(Color.hairline).frame(width: 0.5)
                RecipeMetric(value: "—", label: "kcal")
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
            .overlay(alignment: .top) { HairlineView() }
            .overlay(alignment: .bottom) { HairlineView() }

            // Status
            HStack(spacing: 10) {
                Circle()
                    .fill(recipe.canCook ? Color.sage : Color.ochre)
                    .frame(width: 8, height: 8)
                EyebrowText(
                    text: recipe.canCook
                        ? "○ 今すぐ作れる · Ready to cook"
                        : "− \(recipe.shortageCount) items missing",
                    color: recipe.canCook ? .sage : .ochre
                )
            }
            .padding(.top, 20)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 0)
    }

    private func categoryEnglish(_ jp: String) -> String {
        switch jp {
        case "主菜": return "Main"
        case "副菜": return "Side"
        case "汁物": return "Soup"
        case "ごはん": return "Rice"
        case "麺類": return "Noodles"
        default: return "Recipe"
        }
    }
}

private struct RecipeMetric: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.custom("HiraMinProN-W6", size: 28))
                .foregroundStyle(Color.ink)
            EyebrowText(text: label)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}

// MARK: - Ingredients Section

private struct IngredientsSection: View {
    let recipe: RecipeDetail

    private var missingIngredients: [RecipeIngredientDetail] {
        recipe.ingredients.filter { $0.status == .missing }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Section head
            VStack(alignment: .leading, spacing: 4) {
                EyebrowText(text: "Ingredients")
                Text("材料 (\(recipe.servings.map { "\($0)人分" } ?? ""))")
                    .font(.custom("HiraMinProN-W6", size: 15))
                    .foregroundStyle(Color.ink)
            }
            .padding(.top, 28)
            .padding(.bottom, 0)

            // Ingredient rows
            VStack(spacing: 0) {
                ForEach(Array(recipe.ingredients.enumerated()), id: \.element.id) { i, ingredient in
                    HStack(alignment: .center, spacing: 12) {
                        // Name
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ingredient.name)
                                .font(.custom("HiraMinProN-W3", size: 16))
                                .foregroundStyle(Color.ink)
                        }

                        Spacer()

                        // Quantity
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            if let amt = ingredient.requiredAmount {
                                Text(QuantityFormatter.format(amt))
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(Color.ink)
                            }
                            Text(ingredient.requiredUnit)
                                .font(.system(size: 11))
                                .foregroundStyle(Color.sub)
                        }
                        .frame(minWidth: 48, alignment: .trailing)

                        // Status
                        Text(statusLabel(ingredient.status))
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(0.6)
                            .foregroundStyle(statusColor(ingredient.status))
                            .frame(minWidth: 56, alignment: .trailing)
                    }
                    .padding(.vertical, 14)
                    .overlay(alignment: .top) { HairlineView() }
                    .overlay(alignment: .bottom) {
                        if i == recipe.ingredients.count - 1 { HairlineView() }
                    }
                }
            }
            .padding(.top, 16)

            // Missing alert
            if !missingIngredients.isEmpty {
                HStack(spacing: 14) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 18, weight: .light))
                        .foregroundStyle(Color.ochre)
                    VStack(alignment: .leading, spacing: 3) {
                        EyebrowText(text: "\(missingIngredients.count) missing item\(missingIngredients.count > 1 ? "s" : "")", color: .ochre)
                        Text(missingIngredients.map { $0.name }.joined(separator: "、") + "を買い物リストに追加")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.ink)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(Color.ochre)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.v2)
                        .stroke(Color.ochre, lineWidth: 0.5)
                )
                .padding(.top, 18)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 4)
    }

    private func statusLabel(_ status: IngredientStatus) -> String {
        switch status {
        case .inStock:   return "○ 在庫あり"
        case .missing:   return "✕ 不足"
        case .seasoning: return "◇ 調味料"
        case .unknown:   return "— 不明"
        }
    }

    private func statusColor(_ status: IngredientStatus) -> Color {
        switch status {
        case .inStock:   return Color.sage
        case .missing:   return Color.clay
        case .seasoning: return Color.muted
        case .unknown:   return Color.muted
        }
    }
}

// MARK: - CTA Section

private struct CTASection: View {
    @ObservedObject var viewModel: RecipeDetailViewModel

    var body: some View {
        VStack(spacing: 12) {
            Button {
                Task { await viewModel.addToTodayDinner() }
            } label: {
                Text("今日作る · Add to tonight")
            }
            .buttonStyle(PrimaryButtonStyle())

            Button {
                viewModel.showComingSoonAlert()
            } label: {
                Text("作り方を見る ↓")
            }
            .buttonStyle(GhostButtonStyle())
        }
        .padding(.horizontal, 22)
        .padding(.top, 28)
        .padding(.bottom, 36)
        .alert("機能は準備中です", isPresented: $viewModel.showFeatureComingSoon) {
            Button("OK") {}
        }
    }
}

// MARK: - Helpers (kept for backward compat)

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

extension View {
    func cornerRadius(radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}
