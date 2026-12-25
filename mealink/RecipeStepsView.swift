import SwiftUI

struct RecipeStepsView: View {
    let recipeId: UUID
    /// マイレシピに保存済みの編集済み手順。nil ならマスタ手順を取得する
    let customSteps: [SavedMyRecipeStep]?
    let onEditSteps: (() -> Void)?
    let onComplete: () -> Void

    @State private var steps: [RecipeStep] = []
    @State private var isLoading = false
    @State private var activeStepIndex = 0

    init(
        recipeId: UUID,
        customSteps: [SavedMyRecipeStep]? = nil,
        onEditSteps: (() -> Void)? = nil,
        onComplete: @escaping () -> Void = {}
    ) {
        self.recipeId = recipeId
        self.customSteps = customSteps
        self.onEditSteps = onEditSteps
        self.onComplete = onComplete
    }

    private var totalDurationMinutes: Int {
        let totalSeconds = steps.reduce(0) { $0 + ($1.durationSeconds ?? 0) }
        return Int(ceil(Double(totalSeconds) / 60.0))
    }

    private var activeStep: RecipeStep? {
        guard steps.indices.contains(activeStepIndex) else { return nil }
        return steps[activeStepIndex]
    }

    private var remainingDurationMinutes: Int {
        guard !steps.isEmpty else { return 0 }
        let remainingSeconds = steps.dropFirst(activeStepIndex).reduce(0) { $0 + ($1.durationSeconds ?? 0) }
        return Int(ceil(Double(remainingSeconds) / 60.0))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 56)
            } else if steps.isEmpty {
                emptyState
            } else if let step = activeStep {
                progressHeader(step: step)
                HairlineView()
                activeStepContent(step)
                upcomingSection
                navigationControls
            }
        }
        .background(Color.bg)
        .task(id: customSteps) {
            await loadSteps()
        }
    }

    private var header: some View {
        HStack {
            EyebrowText(text: steps.isEmpty ? "Recipe steps" : "Step \(activeStepIndex + 1) of \(steps.count)")

            Spacer()

            if !steps.isEmpty {
                Text(customSteps == nil ? "作り方" : "作り方（自分用）")
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.sub)
            }

            if let onEditSteps {
                Button("手順を編集", action: onEditSteps)
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.ink)
                    .padding(.leading, 14)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    private func progressHeader(step: RecipeStep) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                ForEach(steps.indices, id: \.self) { index in
                    Rectangle()
                        .fill(index <= activeStepIndex ? Color.ink : Color.hairline)
                        .frame(height: 2)
                }
            }

            HStack {
                Text("\(formattedNumber(step.stepNumber)) / \(step.title.uppercased())")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.sub)

                Spacer()

                if remainingDurationMinutes > 0 {
                    Text("約 \(remainingDurationMinutes) 分")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.sub)
                }
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 24)
    }

    private func activeStepContent(_ step: RecipeStep) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(formattedNumber(step.stepNumber))
                .font(.custom("HiraMinProN-W6", size: 64))
                .foregroundStyle(Color.ink)
                .lineSpacing(0)

            Text(step.title)
                .font(.custom("HiraMinProN-W6", size: 26))
                .foregroundStyle(Color.ink)
                .lineSpacing(4)
                .padding(.top, 12)

            stepImagePlaceholder(stepNumber: step.stepNumber)
                .padding(.top, 20)

            Text(step.description)
                .font(.custom("HiraMinProN-W3", size: 16))
                .foregroundStyle(Color.ink)
                .lineSpacing(7)
                .padding(.top, 18)

            if let tips = step.tips, !tips.isEmpty {
                tipBlock(tips)
                    .padding(.top, 20)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 24)
    }

    private func stepImagePlaceholder(stepNumber: Int) -> some View {
        RoundedRectangle(cornerRadius: CornerRadius.v2)
            .fill(Color.surfaceSunken)
            .frame(height: 180)
            .overlay {
                VStack(spacing: 8) {
                    Image(systemName: "fork.knife")
                        .font(.system(size: 24, weight: .light))
                    EyebrowText(text: "Step \(formattedNumber(stepNumber))")
                }
                .foregroundStyle(Color.muted)
            }
    }

    private func tipBlock(_ tips: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Rectangle()
                .fill(Color.ink)
                .frame(width: 2)

            VStack(alignment: .leading, spacing: 4) {
                EyebrowText(text: "Tip")
                Text(tips)
                    .font(Typography.small)
                    .foregroundStyle(Color.ink)
                    .lineSpacing(5)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(Color.surface)
    }

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            EyebrowText(text: activeStepIndex == steps.count - 1 ? "Complete" : "Coming up")
                .padding(.bottom, 14)

            let upcoming = steps.dropFirst(activeStepIndex + 1)
            if upcoming.isEmpty {
                Text("最後のステップです。仕上げたら完了してください。")
                    .font(.custom("HiraMinProN-W3", size: 14))
                    .foregroundStyle(Color.sub)
                    .lineSpacing(5)
                    .padding(.vertical, 14)
                    .overlay(alignment: .top) { HairlineView() }
                    .overlay(alignment: .bottom) { HairlineView() }
            } else {
                ForEach(Array(upcoming.enumerated()), id: \.element.id) { index, step in
                    upcomingRow(step)
                    if index == upcoming.count - 1 {
                        HairlineView()
                    }
                }
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 28)
    }

    private func upcomingRow(_ step: RecipeStep) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text(formattedNumber(step.stepNumber))
                .font(.custom("HiraMinProN-W6", size: 18))
                .foregroundStyle(Color.muted)
                .frame(width: 24, alignment: .leading)

            VStack(alignment: .leading, spacing: 5) {
                EyebrowText(text: step.title)
                Text(step.description)
                    .font(.custom("HiraMinProN-W3", size: 14))
                    .foregroundStyle(Color.sub)
                    .lineSpacing(5)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 14)
        .overlay(alignment: .top) { HairlineView() }
    }

    private var navigationControls: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                    activeStepIndex = max(activeStepIndex - 1, 0)
                }
            } label: {
                Text("戻る")
            }
            .buttonStyle(GhostButtonStyle())
            .frame(width: 86)
            .disabled(activeStepIndex == 0)
            .opacity(activeStepIndex == 0 ? 0.45 : 1)

            Button {
                if activeStepIndex == steps.count - 1 {
                    onComplete()
                } else {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                        activeStepIndex = min(activeStepIndex + 1, max(steps.count - 1, 0))
                    }
                }
            } label: {
                Text(activeStepIndex == steps.count - 1 ? "完了" : "次のステップ →")
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding(.horizontal, 22)
        .padding(.top, 24)
        .padding(.bottom, 30)
        .background(Color.bg)
        .overlay(alignment: .top) { HairlineView() }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("作り方")
                .font(.custom("HiraMinProN-W6", size: 26))
                .foregroundStyle(Color.ink)

            VStack(alignment: .leading, spacing: 10) {
                EyebrowText(text: "Recipe steps")
                Text("作り方は準備中です")
                    .font(.custom("HiraMinProN-W3", size: 16))
                    .foregroundStyle(Color.sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, style: StrokeStyle(lineWidth: 0.5, dash: [6, 4]))
            )
            .padding(.top, 16)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 36)
    }

    private func formattedNumber(_ number: Int) -> String {
        String(format: "%02d", number)
    }

    private func loadSteps() async {
        if let customSteps {
            steps = customSteps.enumerated().map { index, step in
                RecipeStep(
                    id: UUID(),
                    recipeId: recipeId,
                    stepNumber: index + 1,
                    title: step.title,
                    description: step.description,
                    durationSeconds: nil,
                    tips: step.tips
                )
            }
            activeStepIndex = 0
            return
        }
        guard let repo = RecipeStepRepository() else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            steps = try await repo.fetchRecipeSteps(recipeId: recipeId)
            activeStepIndex = 0
        } catch {
            print("❌ [RecipeStepsView] Failed to load steps: \(error.localizedDescription)")
        }
    }
}
