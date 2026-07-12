import SwiftUI

struct FavoritesView: View {
    let dataProvider: any DataProvider
    let popToRootID: Int
    var showsBackButton = false
    var onBack: (() -> Void)?

    @State private var navigationPath = NavigationPath()
    @State private var allRecipes: [DBRecipeSummaryRow] = []
    @State private var favoritedIds: Set<UUID> = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    #if canImport(Supabase)
    private let favoriteRepo = FavoriteRepository()
    #endif

    private var favoriteRecipes: [DBRecipeSummaryRow] {
        allRecipes.filter { favoritedIds.contains($0.recipe_id) }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Header ────────────────────────────────────────
                    HStack(alignment: .center, spacing: 14) {
                        if showsBackButton {
                            Button {
                                if let onBack {
                                    onBack()
                                } else {
                                    dismiss()
                                }
                            } label: {
                                RoundedRectangle(cornerRadius: CornerRadius.v2)
                                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                                    .frame(width: 34, height: 34)
                                    .overlay(
                                        Image(systemName: "chevron.left")
                                            .font(.system(size: 15, weight: .light))
                                            .foregroundStyle(Color.ink)
                                    )
                            }
                            .buttonStyle(.plain)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            EyebrowText(text: "Favorites")
                            Text("お気に入り")
                                .font(.custom("HiraMinProN-W6", size: 24))
                                .foregroundStyle(Color.ink)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 20)
                    .padding(.bottom, 20)

                    HairlineView()

                    // ── Content ───────────────────────────────────────
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 60)
                    } else if let message = errorMessage {
                        Text(message)
                            .font(Typography.caption)
                            .foregroundStyle(Color.clay)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 22)
                            .padding(.top, 60)
                    } else if favoriteRecipes.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "heart")
                                .font(.system(size: 40, weight: .ultraLight))
                                .foregroundStyle(Color.muted)
                            Text("お気に入りはまだありません")
                                .font(Typography.bodySerif)
                                .foregroundStyle(Color.muted)
                            Text("レシピ詳細のハートをタップして\nお気に入りに追加できます")
                                .font(.system(size: 13))
                                .foregroundStyle(Color.muted)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 80)
                    } else {
                        EyebrowText(text: "\(favoriteRecipes.count) recipes")
                            .padding(.horizontal, 22)
                            .padding(.vertical, 14)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 14),
                                GridItem(.flexible(), spacing: 14)
                            ],
                            spacing: 24
                        ) {
                            ForEach(favoriteRecipes) { recipe in
                                NavigationLink(value: recipe) {
                                    FavoriteRecipeCard(
                                        recipe: recipe,
                                        isFavorited: favoritedIds.contains(recipe.recipe_id),
                                        onToggle: { toggleFavorite(recipe.recipe_id) }
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.bottom, 32)
                    }
                }
                .padding(.bottom, 80)
            }
            .background(Color.bg)
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
            .task { await load() }
            .navigationDestination(for: DBRecipeSummaryRow.self) { recipe in
                RecipeDetailView(recipeId: recipe.recipe_id)
            }
            .onChange(of: popToRootID) { _, _ in
                navigationPath = NavigationPath()
            }
        }
        .interactiveSwipeBack(isEnabled: navigationPath.isEmpty)
    }

    // MARK: - Data

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            async let recipes = dataProvider.fetchRecipeSummary()
            #if canImport(Supabase)
            async let ids = favoriteRepo.fetchFavoritedRecipeIds()
            allRecipes = try await recipes
            favoritedIds = try await ids
            #else
            allRecipes = try await recipes
            #endif
            isLoading = false
        } catch {
            errorMessage = "読み込みに失敗しました。\n\(error.localizedDescription)"
            isLoading = false
        }
    }

    private func toggleFavorite(_ recipeId: UUID) {
        Task {
            #if canImport(Supabase)
            do {
                if favoritedIds.contains(recipeId) {
                    favoritedIds.remove(recipeId)
                    try await favoriteRepo.removeFavorite(recipeId: recipeId)
                } else {
                    favoritedIds.insert(recipeId)
                    try await favoriteRepo.addFavorite(recipeId: recipeId)
                }
            } catch {
                // ロールバック
                if favoritedIds.contains(recipeId) {
                    favoritedIds.remove(recipeId)
                } else {
                    favoritedIds.insert(recipeId)
                }
            }
            #endif
        }
    }
}

// MARK: - Favorite Recipe Card

private struct FavoriteRecipeCard: View {
    let recipe: DBRecipeSummaryRow
    let isFavorited: Bool
    let onToggle: () -> Void

    @State private var heartScale: CGFloat = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            ZStack(alignment: .topTrailing) {
                Group {
                    if let urlString = recipe.thumb_url ?? recipe.photo_url, let url = URL(string: urlString) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let img):
                                img.resizable().aspectRatio(contentMode: .fill)
                            default:
                                Color.surfaceSunken
                                    .overlay(
                                        Image(systemName: "fork.knife")
                                            .font(.system(size: 24))
                                            .foregroundStyle(Color.muted)
                                    )
                            }
                        }
                    } else {
                        Color.surfaceSunken
                            .overlay(
                                Image(systemName: "fork.knife")
                                    .font(.system(size: 24))
                                    .foregroundStyle(Color.muted)
                            )
                    }
                }
                .frame(height: 140)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))

                // Heart button
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                        heartScale = 1.3
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                            heartScale = 1.0
                        }
                    }
                    onToggle()
                } label: {
                    Image(systemName: isFavorited ? "heart.fill" : "heart")
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(isFavorited ? Color.clay : Color.muted)
                        .scaleEffect(heartScale)
                        .padding(8)
                        .background(Color.bg.opacity(0.85))
                        .clipShape(Circle())
                        .padding(6)
                }
                .buttonStyle(.plain)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                EyebrowText(text: String.categoryLabel(recipe.category))
                    .padding(.top, 10)
                Text(recipe.recipe_name)
                    .font(.custom("HiraMinProN-W3", size: 14))
                    .foregroundStyle(Color.ink)
                    .lineSpacing(2)
                    .lineLimit(2)
                    .padding(.top, 2)
                HStack {
                    Text("\(recipe.cook_time ?? 0) min")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sub)
                    Spacer()
                    if recipe.can_cook {
                        Text("○ Ready")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(1)
                            .foregroundStyle(Color.sage)
                    }
                }
                .padding(.top, 6)
            }
        }
    }
}
