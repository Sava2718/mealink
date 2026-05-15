import SwiftUI

struct RecipeStepCardView: View {
    let step: RecipeStep

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "#7CB342"))
                        .frame(width: 28, height: 28)
                    Text("\(step.stepNumber)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white)
                }

                Text(step.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color(hex: "#2C3E50"))

                Spacer()

                if let duration = step.durationSeconds {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                        Text(formatDuration(duration))
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(Color(hex: "#3B6D11"))
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    .background(Color(hex: "#EAF3DE"))
                    .clipShape(Capsule())
                }
            }

            Text(step.description)
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: "#2C3E50"))
                .lineSpacing(5)
                .padding(.top, 10)

            if let tips = step.tips {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(hex: "#3B6D11"))
                    Text(tips)
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: "#27500A"))
                        .lineSpacing(4)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(Color(hex: "#EAF3DE"))
                .cornerRadius(8)
                .padding(.top, 12)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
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
