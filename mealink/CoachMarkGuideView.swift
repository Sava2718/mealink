import SwiftUI

extension Notification.Name {
    static let startCoachMarkGuide = Notification.Name("startCoachMarkGuide")
}

struct CoachMarkStep {
    let tab: Int
    let bubbles: [(text: String, yRatio: CGFloat, arrowDown: Bool)]
}

enum CoachMarkGuide {
    static let steps: [CoachMarkStep] = [
        CoachMarkStep(tab: 0, bubbles: [
            ("今日作れるレシピを提案します", 0.30, true),
            ("期限が近い食材がここに出ます", 0.58, true)
        ]),
        CoachMarkStep(tab: 0, bubbles: [
            ("買うものをメモするだけ。食品と日用品を分けられます", 0.24, true),
            ("買い終わったら削除時に在庫へ自動で入ります", 0.62, false)
        ]),
        CoachMarkStep(tab: 1, bubbles: [
            ("鮮度の目安を色で表示します", 0.30, true),
            ("期限切れでも勝手に消えません", 0.58, true)
        ]),
        CoachMarkStep(tab: 3, bubbles: [
            ("冷蔵庫にある食材で作れる順に並びます", 0.30, true),
            ("足りない材料は買い物リストへ", 0.58, true)
        ]),
        CoachMarkStep(tab: 4, bubbles: [
            ("作ったレシピはここに残ります", 0.30, true),
            ("記録は任意。しなくても使えます", 0.58, true)
        ])
    ]
}

struct CoachMarkGuideOverlay: View {
    let stepIndex: Int
    let onAdvance: () -> Void
    let onSkip: () -> Void

    private var step: CoachMarkStep { CoachMarkGuide.steps[stepIndex] }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()

                ForEach(Array(step.bubbles.enumerated()), id: \.offset) { _, bubble in
                    bubbleView(text: bubble.text, arrowDown: bubble.arrowDown)
                        .frame(width: geo.size.width - 64)
                        .position(x: geo.size.width / 2, y: geo.size.height * bubble.yRatio)
                }

                VStack {
                    Text("STEP \(stepIndex + 1) / \(CoachMarkGuide.steps.count)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 9)
                        .background(Color(hex: "#222222"), in: Capsule())
                        .padding(.top, 12)

                    Spacer()

                    HStack {
                        Button("スキップ") { onSkip() }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white)
                        Spacer()
                        Text(stepIndex == CoachMarkGuide.steps.count - 1 ? "タップで完了" : "タップで次へ")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 72)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { onAdvance() }
        }
    }

    private func bubbleView(text: String, arrowDown: Bool) -> some View {
        VStack(spacing: 0) {
            if !arrowDown {
                arrowShape(pointingDown: false)
            }
            Text(text)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
            if arrowDown {
                arrowShape(pointingDown: true)
            }
        }
    }

    private func arrowShape(pointingDown: Bool) -> some View {
        VStack(spacing: 0) {
            if pointingDown {
                Rectangle().fill(Color.primary).frame(width: 4, height: 26)
                Triangle().fill(Color.primary).frame(width: 18, height: 14)
            } else {
                Triangle().fill(Color.primary).frame(width: 18, height: 14)
                    .rotationEffect(.degrees(180))
                Rectangle().fill(Color.primary).frame(width: 4, height: 26)
            }
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
