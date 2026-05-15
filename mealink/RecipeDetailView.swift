//
//  RecipeDetailView.swift
//  mealink
//
//  Polished recipe detail screen based on HTML mockup
//

import SwiftUI

struct RecipeDetailView: View, Hashable {
    let recipeId: UUID

    @StateObject private var viewModel = RecipeDetailViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            if viewModel.isLoading {
                LoadingView()
            } else if let errorMessage = viewModel.errorMessage {
                ErrorView(message: errorMessage) {
                    Task {
                        await viewModel.loadRecipeDetail(recipeId: recipeId)
                    }
                }
            } else if let recipe = viewModel.recipe {
                ScrollView {
                    VStack(spacing: 0) {
                        HeroSection(recipe: recipe, onBack: { dismiss() })
                        RecipeHeaderCard(recipe: recipe, viewModel: viewModel)
                        IngredientsSection(recipe: recipe)
                        RecipeStepsView(recipeId: recipe.id)
                    }
                    .padding(.bottom, 40)
                }
                .background(Color(hex: "#F5F5F5"))
                .ignoresSafeArea(edges: .top)
            }

            // Success toast overlay
            if viewModel.showSuccessToast {
                SuccessToast(message: "今日の献立に追加しました")
            }
        }
        .navigationBarHidden(true)
        .alert("機能は準備中です", isPresented: $viewModel.showFeatureComingSoon) {
            Button("OK") {}
        }
        .task {
            await viewModel.loadRecipeDetail(recipeId: recipeId)
        }
    }

    // Hashable conformance
    static func == (lhs: RecipeDetailView, rhs: RecipeDetailView) -> Bool {
        lhs.recipeId == rhs.recipeId
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(recipeId)
    }
}

// MARK: - Hero Section

struct HeroSection: View {
    let recipe: RecipeDetail
    let onBack: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Background - Emoji or Photo
            if let photoUrl = recipe.photoUrl, let url = URL(string: photoUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    LinearGradient(
                        colors: [Color(hex: "#7CB342"), Color(hex: "#558B2F")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .frame(height: 280)
                .clipped()
            } else {
                // Fallback emoji background
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: "#E8F5E9"), Color(hex: "#C5E1A5")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Text("🍽️")
                        .font(.system(size: 100))
                }
                .frame(height: 280)
            }

            // Overlay buttons
            HStack {
                // Back button
                Button {
                    onBack()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(.black.opacity(0.3))
                        .clipShape(Circle())
                }

                Spacer()

                // Status badge
                HStack(spacing: 6) {
                    Text(recipe.canCook ? "✓" : "⚠️")
                        .font(.system(size: 14))
                    Text(recipe.canCook ? "今すぐ作れる" : "不足 \(recipe.shortageCount)品")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(recipe.canCook ? Color(hex: "#7CB342") : Color(hex: "#F57C00"))
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
            }
            .padding(.horizontal, 16)
            .padding(.top, 50)
        }
    }
}

// MARK: - Recipe Header Card

struct RecipeHeaderCard: View {
    let recipe: RecipeDetail
    @ObservedObject var viewModel: RecipeDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Title + Favorite
            HStack(alignment: .top) {
                Text(recipe.name)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color(hex: "#2C3E50"))
                    .lineLimit(2)

                Spacer()

                Button {
                    // Favorite feature - coming soon
                    viewModel.showComingSoonAlert()
                } label: {
                    Image(systemName: "heart")
                        .font(.system(size: 24))
                        .foregroundStyle(Color(hex: "#E0E0E0"))
                }
                .disabled(true)
            }

            // Meta tags
            HStack(spacing: 12) {
                if let cookTime = recipe.cookTime {
                    MetaTag(icon: "⏱️", label: "\(cookTime)分")
                }
                if let servings = recipe.servings {
                    MetaTag(icon: "👥", label: "\(servings)人分")
                }
                MetaTag(icon: "🔥", label: "カロリー情報なし")
                if let cuisine = recipe.cuisine {
                    MetaTag(icon: "🍚", label: cuisine)
                }
            }

            // CTA Buttons
            HStack(spacing: 12) {
                // Primary button - 今日作る
                Button {
                    Task {
                        await viewModel.addToTodayDinner()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text("🍳")
                            .font(.system(size: 18))
                        Text("今日作る")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(hex: "#7CB342"))
                    .cornerRadius(12)
                    .shadow(color: Color(hex: "#7CB342").opacity(0.3), radius: 8, x: 0, y: 4)
                }

                // Secondary button - 献立に追加
                Button {
                    viewModel.showComingSoonAlert()
                } label: {
                    HStack(spacing: 8) {
                        Text("📅")
                            .font(.system(size: 18))
                        Text("献立に追加")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundStyle(Color(hex: "#7CB342"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#7CB342"), lineWidth: 2)
                    )
                }
            }
        }
        .padding(24)
        .background(.white)
        .cornerRadius(radius: 24, corners: [.topLeft, .topRight])
        .offset(y: -20)
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: -4)
    }
}

// MARK: - Ingredients Section

struct IngredientsSection: View {
    let recipe: RecipeDetail

    var missingIngredients: [RecipeIngredientDetail] {
        recipe.ingredients.filter { $0.status == .missing }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section title
            HStack {
                Text("材料")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color(hex: "#2C3E50"))
                if let servings = recipe.servings {
                    Text("(\(servings)人分)")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(hex: "#7F8C8D"))
                }
            }

            // Ingredients list
            VStack(spacing: 12) {
                ForEach(recipe.ingredients) { ingredient in
                    RecipeIngredientRow(ingredient: ingredient)
                }
            }

            // Missing ingredients alert
            if !missingIngredients.isEmpty {
                MissingIngredientsAlert(missingCount: missingIngredients.count) {
                    // TODO: Navigate to shopping list
                }
            }
        }
        .padding(24)
        .background(.white)
        .cornerRadius(20)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Recipe Ingredient Row

struct RecipeIngredientRow: View {
    let ingredient: RecipeIngredientDetail

    var body: some View {
        HStack(spacing: 14) {
            // Emoji icon
            Text(ingredient.name.ingredientEmoji)
                .font(.system(size: 28))
                .frame(width: 44, height: 44)
                .background(Color(hex: "#F5F5F5"))
                .cornerRadius(10)

            // Name & Amount
            VStack(alignment: .leading, spacing: 4) {
                Text(ingredient.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color(hex: "#2C3E50"))

                if let amount = ingredient.requiredAmount {
                    Text("\(Int(amount)) \(ingredient.requiredUnit)")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: "#7F8C8D"))
                } else {
                    Text(ingredient.requiredUnit)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: "#7F8C8D"))
                }
            }

            Spacer()

            // Status badge
            StatusBadge(status: ingredient.status)
        }
        .padding(14)
        .background(statusBackgroundColor(ingredient.status))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(statusBorderColor(ingredient.status), lineWidth: 1)
        )
    }

    private func statusBackgroundColor(_ status: IngredientStatus) -> Color {
        switch status {
        case .inStock: return Color(hex: "#E8F5E9")
        case .missing: return Color(hex: "#FFEBEE")
        case .seasoning: return Color(hex: "#F5F5F5")
        case .unknown: return .white
        }
    }

    private func statusBorderColor(_ status: IngredientStatus) -> Color {
        switch status {
        case .inStock: return Color(hex: "#C8E6C9")
        case .missing: return Color(hex: "#FFCDD2")
        case .seasoning: return Color(hex: "#E0E0E0")
        case .unknown: return Color(hex: "#E0E0E0")
        }
    }
}

// MARK: - Status Badge

struct StatusBadge: View {
    let status: IngredientStatus

    var body: some View {
        HStack(spacing: 4) {
            Text(statusIcon)
                .font(.system(size: 14, weight: .bold))
            Text(statusLabel)
                .font(.system(size: 13, weight: .semibold))
        }
        .foregroundStyle(statusColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(statusColor.opacity(0.15))
        .cornerRadius(8)
    }

    private var statusIcon: String {
        switch status {
        case .inStock: return "✓"
        case .missing: return "✗"
        case .seasoning: return "調"
        case .unknown: return "?"
        }
    }

    private var statusLabel: String {
        switch status {
        case .inStock: return "在庫"
        case .missing: return "不足"
        case .seasoning: return "調味料"
        case .unknown: return "不明"
        }
    }

    private var statusColor: Color {
        switch status {
        case .inStock: return Color(hex: "#7CB342")
        case .missing: return Color(hex: "#E53935")
        case .seasoning: return Color(hex: "#9E9E9E")
        case .unknown: return Color(hex: "#757575")
        }
    }
}

// MARK: - Missing Ingredients Alert

struct MissingIngredientsAlert: View {
    let missingCount: Int
    let onShoppingList: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Text("⚠️")
                .font(.system(size: 24))

            VStack(alignment: .leading, spacing: 4) {
                Text("\(missingCount)品の材料が不足しています")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(hex: "#D84315"))
                Text("買い物リストに追加して購入しましょう")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: "#6D4C41"))
            }

            Spacer()

            Button {
                onShoppingList()
            } label: {
                HStack(spacing: 4) {
                    Text("🛒")
                        .font(.system(size: 14))
                    Text("リストへ")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(hex: "#F57C00"))
                .cornerRadius(8)
            }
        }
        .padding(16)
        .background(Color(hex: "#FFE0B2"))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "#FFB74D"), lineWidth: 1.5)
        )
    }
}

// MARK: - Cooking Steps Placeholder

struct CookingStepsPlaceholder: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("作り方")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color(hex: "#2C3E50"))

            VStack(spacing: 12) {
                Text("📝")
                    .font(.system(size: 40))
                Text("作り方は準備中です")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color(hex: "#7F8C8D"))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
            .background(Color(hex: "#FAFAFA"))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#E0E0E0"), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
            )
        }
        .padding(24)
        .background(.white)
        .cornerRadius(20)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Helper Views

struct MetaTag: View {
    let icon: String
    let label: String

    var body: some View {
        HStack(spacing: 4) {
            Text(icon)
                .font(.system(size: 14))
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(hex: "#5D4037"))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(hex: "#F5F5F5"))
        .cornerRadius(8)
    }
}

struct SuccessToast: View {
    let message: String

    var body: some View {
        VStack {
            HStack(spacing: 12) {
                Text("✓")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                Text(message)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Color(hex: "#7CB342"))
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 4)
            .padding(.top, 60)

            Spacer()
        }
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: true)
    }
}

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text("読み込み中...")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(hex: "#7F8C8D"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "#F5F5F5"))
    }
}

struct ErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("⚠️")
                .font(.system(size: 60))
            Text(message)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(hex: "#E53935"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button {
                retry()
            } label: {
                Text("再試行")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#7CB342"))
                    .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "#F5F5F5"))
    }
}

// MARK: - Helper Extensions

extension View {
    func cornerRadius(radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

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
