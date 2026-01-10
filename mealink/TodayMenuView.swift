//
//  TodayMenuView.swift
//  mealink
//
//  Recipe search/browse screen with category filtering
//

import SwiftUI

struct TodayMenuView: View {
    let dataProvider: any DataProvider

    @State private var recipes: [DBRecipeSummaryRow] = []
    @State private var selectedCuisine: String = "すべて"
    @State private var searchText: String = ""
    @State private var showCanMakeOnly: Bool = false
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Search bar
                    HStack(spacing: Spacing.md) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(Color.textLight)
                        TextField("レシピ検索...", text: $searchText)
                            .font(Typography.body)
                            .foregroundStyle(Color.textColor)
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, 14)
                    .background(Color.card)
                    .cornerRadius(CornerRadius.lg)

                    // Category chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(categories, id: \.self) { category in
                                CategoryChip(
                                    label: category,
                                    selected: category == selectedCuisine
                                )
                                .onTapGesture {
                                    selectedCuisine = category
                                }
                            }
                        }
                    }

                    // Filter info bar
                    HStack {
                        Text("\(filteredRecipes.count)件")
                            .font(Typography.small)
                            .foregroundStyle(Color.textLight)

                        Spacer()

                        HStack(spacing: Spacing.sm) {
                            Text("作れるものだけ")
                                .font(Typography.small)
                                .foregroundStyle(Color.textLight)

                            Toggle("", isOn: $showCanMakeOnly)
                                .labelsHidden()
                                .scaleEffect(0.8)
                        }
                    }

                    // Recipe grid
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, Spacing.xxxl)
                    } else if let message = errorMessage {
                        Text(message)
                            .foregroundColor(.danger)
                            .font(Typography.bodyMedium)
                    } else {
                        let list = filteredRecipes
                        if list.isEmpty {
                            VStack(spacing: Spacing.lg) {
                                Text("🔍")
                                    .font(.system(size: 48))
                                Text("該当するレシピがありません")
                                    .font(Typography.body)
                                    .foregroundStyle(Color.textLight)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.xxxl)
                        } else {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible(), spacing: 12),
                                    GridItem(.flexible(), spacing: 12)
                                ],
                                spacing: 12
                            ) {
                                ForEach(list) { recipe in
                                    NavigationLink(value: recipe) {
                                        RecipeCard(recipe: recipe) {
                                            // TODO: Add to today's menu
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.top, Spacing.xl)
                .padding(.bottom, 100) // Space for tab bar
            }
            .background(Color.bg)
            .task { await load() }
            .navigationDestination(for: DBRecipeSummaryRow.self) { recipe in
                RecipeDetailView(recipeId: recipe.recipe_id)
            }
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            recipes = try await dataProvider.fetchRecipeSummary()
            print("[TodayMenu] fetched summaries count:", recipes.count)
            if !categories.contains(selectedCuisine) { selectedCuisine = "すべて" }
            isLoading = false
        } catch {
            errorMessage = "レシピの取得に失敗しました。\n\(error.localizedDescription)"
            isLoading = false
        }
    }

    // Categories
    private var categories: [String] {
        let allCategories = ["すべて", "主菜", "副菜", "汁物", "ごはん", "麺類"]
        return allCategories
    }

    // Filtered recipes
    private var filteredRecipes: [DBRecipeSummaryRow] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        // Search filter
        let searchFiltered: [DBRecipeSummaryRow]
        if trimmed.isEmpty {
            searchFiltered = recipes
        } else {
            searchFiltered = recipes.filter { $0.recipe_name.localizedCaseInsensitiveContains(trimmed) }
        }

        // Category filter
        let categoryFiltered: [DBRecipeSummaryRow]
        if selectedCuisine == "すべて" {
            categoryFiltered = searchFiltered
        } else {
            categoryFiltered = searchFiltered.filter {
                normalizedCuisine($0.cuisine) == selectedCuisine
            }
        }

        // Can make filter
        if showCanMakeOnly {
            return categoryFiltered.filter { $0.can_cook }
        } else {
            return categoryFiltered
        }
    }

    // Normalize cuisine (nil/empty -> "未分類")
    private func normalizedCuisine(_ cuisine: String?) -> String {
        guard let c = cuisine?.trimmingCharacters(in: .whitespacesAndNewlines), !c.isEmpty else {
            return "未分類"
        }
        return c
    }
}
