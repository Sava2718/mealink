import SwiftUI

struct RecipeStepsView: View {
    let recipeId: UUID

    @State private var steps: [RecipeStep] = []
    @State private var isLoading = false

    private var totalDurationMinutes: Int {
        let totalSeconds = steps.reduce(0) { $0 + ($1.durationSeconds ?? 0) }
        return Int(ceil(Double(totalSeconds) / 60.0))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("作り方")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(Color(hex: "#2C3E50"))

                if !steps.isEmpty {
                    Text("全 \(steps.count) ステップ・約 \(totalDurationMinutes) 分")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: "#7F8C8D"))
                }
            }

            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            } else if steps.isEmpty {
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
            } else {
                VStack(spacing: 12) {
                    ForEach(steps) { step in
                        RecipeStepCardView(step: step)
                    }
                }
            }
        }
        .padding(24)
        .background(.white)
        .cornerRadius(20)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        .task {
            await loadSteps()
        }
    }

    private func loadSteps() async {
        guard let repo = RecipeStepRepository() else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            steps = try await repo.fetchRecipeSteps(recipeId: recipeId)
        } catch {
            print("❌ [RecipeStepsView] Failed to load steps: \(error.localizedDescription)")
        }
    }
}
