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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .light))
                                    .foregroundStyle(Color.ink)
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    EyebrowText(text: "Meal record")

                    Spacer()

                    Color.clear.frame(width: 32, height: 32)
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 4)

                HairlineView()

                VStack(alignment: .leading, spacing: 6) {
                    EyebrowText(text: "Daily log")
                    Text("食べた記録")
                        .font(.custom("HiraMinProN-W6", size: 22))
                        .foregroundStyle(Color.ink)
                    if let dateObj = DateFormatterUtil.toDate(date) {
                        Text(DateFormatterUtil.jpMonthDayWeekday.string(from: dateObj))
                            .font(Typography.small)
                            .foregroundStyle(Color.sub)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)
                .padding(.bottom, 22)

                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.xxxl)
                } else if let error = viewModel.errorMessage {
                    ErrorRecordBlock(message: error)
                        .padding(.horizontal, 22)
                } else if viewModel.recipes.isEmpty {
                    EmptyRecordBlock()
                        .padding(.horizontal, 22)
                } else {
                    VStack(spacing: 12) {
                        ForEach(viewModel.recipes) { recipe in
                            RecipeDetailCard(recipe: recipe)
                        }
                    }
                    .padding(.horizontal, 22)
                }
            }
            .padding(.top, Spacing.xl)
            .padding(.bottom, 100)
        }
        .background(Color.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadRecord(date: date)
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
            recipes = try await repo.fetchMealRecordDetail(date: date, mealSlot: "all")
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
        HStack(spacing: 14) {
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
                .frame(width: 76, height: 76)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
            } else {
                placeholderGradient
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
            }

            // Info
            VStack(alignment: .leading, spacing: 6) {
                EyebrowText(text: slotLabel)

                Text(recipe.displayName)
                    .font(.custom("HiraMinProN-W6", size: 16))
                    .foregroundStyle(Color.ink)
                    .lineLimit(2)

                HStack(spacing: 10) {
                    if let consumedPercent = recipe.consumedPercentLabel {
                        HStack(spacing: 4) {
                            Image(systemName: "chart.pie")
                            Text(consumedPercent)
                        }
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Color.sub)
                    }

                    if let cookTime = recipe.cookTime {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                            Text("\(cookTime)分")
                        }
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Color.sub)
                    }

                    if let servings = recipe.servings {
                        HStack(spacing: 4) {
                            Image(systemName: "person.2")
                            Text("\(servings)人分")
                        }
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Color.sub)
                    }
                }
            }

            Spacer()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
    }

    private var slotLabel: String {
        switch recipe.mealSlot {
        case "breakfast": return "Breakfast"
        case "lunch": return "Lunch"
        case "snack": return "Snack"
        default: return "Dinner"
        }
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

private struct EmptyRecordBlock: View {
    var body: some View {
        VStack(spacing: 14) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: "fork.knife")
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(Color.ink)
                )

            Text("この日の記録はありません")
                .font(.custom("HiraMinProN-W3", size: 15))
                .foregroundStyle(Color.sub)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .background(Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
    }
}

private struct ErrorRecordBlock: View {
    let message: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(Color.danger)

            Text(message)
                .font(.custom("HiraMinProN-W3", size: 14))
                .foregroundStyle(Color.danger)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.danger.opacity(0.25), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
    }
}
