import SwiftUI

struct RecipeStepCardView: View {
    let step: RecipeStep

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.sage)
                        .frame(width: 28, height: 28)
                    Text("\(step.stepNumber)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.bg)
                }

                Text(step.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.ink)

                Spacer()

                if let duration = step.durationSeconds {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                        Text(formatDuration(duration))
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(Color.sage)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    .background(Color.sage.opacity(0.12))
                    .clipShape(Capsule())
                }
            }

            Text(step.description)
                .font(.system(size: 14))
                .foregroundStyle(Color.ink)
                .lineSpacing(5)
                .padding(.top, 10)

            if let tips = step.tips {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.sage)
                    Text(tips)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.inkSoft)
                        .lineSpacing(4)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(Color.sage.opacity(0.12))
                .cornerRadius(8)
                .padding(.top, 12)
            }
        }
        .padding(16)
        .background(Color.surface)
        .cornerRadius(12)
    }

    private func formatDuration(_ seconds: Int) -> String {
        if seconds < 60 {
            return "\(seconds)秒"
        } else if seconds < 3600 {
            let minutes = Int(ceil(Double(seconds) / 60.0))
            return "\(minutes)分"
        } else {
            let hours = seconds / 3600
            let minutes = (seconds % 3600) / 60
            return "\(hours)時間\(minutes)分"
        }
    }
}
