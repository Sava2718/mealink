//
//  MealRecordDetailView.swift
//  mealink
//
//  Detail view for a specific meal record
//

import SwiftUI
import Combine

struct MealRecordDetailView: View {
    let date: String
    @StateObject private var viewModel = MealRecordDetailViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Date display
                    if let dateObj = DateFormatterUtil.toDate(date) {
                        Text(DateFormatterUtil.jpMonthDayWeekday.string(from: dateObj))
                            .font(Typography.sectionTitle)
                            .foregroundStyle(Color.textColor)
                            .padding(.horizontal, Spacing.lg)
                    }

                    // Recipes
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.danger)
                            .font(Typography.body)
                            .padding()
                    } else if viewModel.recipes.isEmpty {
                        VStack(spacing: Spacing.md) {
                            Image(systemName: "fork.knife.circle")
                                .font(.system(size: 48))
                                .foregroundStyle(Color.textLight)
                            Text("この日の記録はありません")
                                .font(Typography.body)
                                .foregroundStyle(Color.textLight)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.xxxl)
                    } else {
                        VStack(spacing: Spacing.md) {
                            ForEach(viewModel.recipes, id: \.recipeId) { recipe in
                                RecipeDetailCard(recipe: recipe)
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                }
                .padding(.top, Spacing.xl)
                .padding(.bottom, 100)
            }
            .background(Color.bg)
            .navigationTitle("食事の記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadRecord(date: date)
            }
        }
    }
}

// MARK: - ViewModel

@MainActor
final class MealRecordDetailViewModel: ObservableObject {
    @Published var recipes: [MealRecordDetail] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let repository = MealRecordRepository()

    func loadRecord(date: String) async {
        isLoading = true
        errorMessage = nil

        do {
            guard let repo = repository else {
                throw NSError(domain: "MealRecord", code: -1, userInfo: [NSLocalizedDescriptionKey: "Repository not available"])
            }
            recipes = try await repo.fetchMealRecordDetail(date: date, mealSlot: "dinner")
        } catch {
            errorMessage = "記録の読み込みに失敗しました: \(error.localizedDescription)"
        }

        isLoading = false
    }
}

// MARK: - Recipe Detail Card

private struct RecipeDetailCard: View {
    let recipe: MealRecordDetail

    var body: some View {
        HStack(spacing: Spacing.md) {
            // Image
            if let photoUrl = recipe.recipePhotoUrl, let url = URL(string: photoUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .empty, .failure:
                        placeholderGradient
                    @unknown default:
                        placeholderGradient
                    }
                }
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
            } else {
                placeholderGradient
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
            }

            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.recipeName)
                    .font(Typography.bodySemibold)
                    .foregroundStyle(Color.textColor)

                HStack(spacing: 12) {
                    if let cookTime = recipe.cookTime {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                            Text("\(cookTime)分")
                        }
                        .font(Typography.small)
                        .foregroundStyle(Color.textLight)
                    }

                    if let servings = recipe.servings {
                        HStack(spacing: 4) {
                            Image(systemName: "person.2")
                            Text("\(servings)人分")
                        }
                        .font(Typography.small)
                        .foregroundStyle(Color.textLight)
                    }
                }
            }

            Spacer()
        }
        .padding(Spacing.lg)
        .background(Color.card)
        .cornerRadius(CornerRadius.xl)
        .shadow(
            color: ShadowStyle.standard.color,
            radius: ShadowStyle.standard.radius,
            x: ShadowStyle.standard.x,
            y: ShadowStyle.standard.y
        )
    }

    private var placeholderGradient: some View {
        LinearGradient(
            colors: [Color.primaryLight, Color(hex: "#FFD4C4")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            Image(systemName: "fork.knife")
                .font(.system(size: 32))
                .foregroundStyle(Color.primary.opacity(0.5))
        )
    }
}
