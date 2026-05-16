import SwiftUI

struct TodayMenuView: View {
    let dataProvider: any DataProvider
    let popToRootID: Int

    @State private var navigationPath = NavigationPath()
    @State private var recipes: [DBRecipeSummaryRow] = []
    @State private var selectedCategory: String = "すべて"
    @State private var searchText: String = ""
    @State private var debouncedSearchText: String = ""
    @State private var showCanMakeOnly: Bool = false
    @State private var isLoading = true
    @State private var errorMessage: String?
    @FocusState private var searchFocused: Bool

    private let categories = ["すべて", "主菜", "副菜", "汁物", "ごはん", "麺類"]

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Header ────────────────────────────────────────
                    VStack(alignment: .leading, spacing: 0) {
                        EyebrowText(text: "Browse")

                        // Search bar — underline style
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 16, weight: .light))
                                .foregroundStyle(searchFocused ? Color.ink : Color.muted)
                            TextField("レシピを検索...", text: $searchText)
                                .font(.system(size: 13))
                                .foregroundStyle(Color.ink)
                                .focused($searchFocused)
                            if !searchText.isEmpty {
                                Button { searchText = "" } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 12, weight: .light))
                                        .foregroundStyle(Color.muted)
                                }
                            }
                        }
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(searchFocused ? Color.ink : Color.hairlineStrong)
                                .frame(height: 0.5)
                        }
                        .padding(.top, 22)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 20)
                    .padding(.bottom, 0)

                    // ── Category tabs ─────────────────────────────────
                    HStack(spacing: 0) {
                        ForEach(categories, id: \.self) { cat in
                            let isActive = selectedCategory == cat
                            Button { selectedCategory = cat } label: {
                                Text(cat)
                                    .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                                    .foregroundStyle(isActive ? Color.ink : Color.muted)
                                    .padding(.vertical, 12)
                                    .padding(.trailing, 18)
                                    .overlay(alignment: .bottom) {
                                        Rectangle()
                                            .fill(isActive ? Color.ink : Color.clear)
                                            .frame(height: 1.5)
                                            .offset(y: 0.5)
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                    .padding(.leading, 22)
                    .padding(.top, 18)
                    .overlay(alignment: .bottom) { HairlineView() }

                    // ── Filter bar ────────────────────────────────────
                    HStack {
                        EyebrowText(text: "\(filteredRecipes.count) recipes")
                        Spacer()
                        HStack(spacing: 8) {
                            Text("作れるものだけ")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.sub)
                            Toggle("", isOn: $showCanMakeOnly)
                                .labelsHidden()
                                .scaleEffect(0.75)
                                .tint(Color.ink)
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.vertical, 14)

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
                    } else if filteredRecipes.isEmpty {
                        Text("該当するレシピがありません")
                            .font(Typography.bodySerif)
                            .foregroundStyle(Color.muted)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 60)
                    } else {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 14),
                                GridItem(.flexible(), spacing: 14)
                            ],
                            spacing: 24
                        ) {
                            ForEach(filteredRecipes) { recipe in
                                NavigationLink(value: recipe) {
                                    SearchRecipeCard(recipe: recipe)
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
            .task { await load() }
            .navigationDestination(for: DBRecipeSummaryRow.self) { recipe in
                RecipeDetailView(recipeId: recipe.recipe_id)
            }
            .onChange(of: popToRootID) { _, _ in
                navigationPath = NavigationPath()
                searchFocused = false
            }
            .onChange(of: searchText) { _, newValue in
                Task {
                    try? await Task.sleep(for: .milliseconds(300))
                    if newValue == searchText {
                        debouncedSearchText = newValue
                    }
                }
            }
        }
    }

    // MARK: - Data

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            recipes = try await dataProvider.fetchRecipeSummary()
            isLoading = false
        } catch {
            errorMessage = "レシピの取得に失敗しました。\n\(error.localizedDescription)"
            isLoading = false
        }
    }

    // MARK: - Computed

    private var filteredRecipes: [DBRecipeSummaryRow] {
        let trimmed = debouncedSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let searchFiltered = trimmed.isEmpty
            ? recipes
            : recipes.filter { $0.recipe_name.localizedCaseInsensitiveContains(trimmed) }

        let categoryFiltered = selectedCategory == "すべて"
            ? searchFiltered
            : searchFiltered.filter { String.categoryLabel($0.category) == selectedCategory }

        return showCanMakeOnly ? categoryFiltered.filter { $0.can_cook } : categoryFiltered
    }
}

// MARK: - Search Recipe Card (v2)

private struct SearchRecipeCard: View {
    let recipe: DBRecipeSummaryRow

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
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
                    } else {
                        Text("− \(recipe.shortage_items_count) items")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(1)
                            .foregroundStyle(Color.ochre)
                    }
                }
                .padding(.top, 6)
            }
        }
    }
}
