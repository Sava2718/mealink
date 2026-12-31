import SwiftUI

extension Notification.Name {
    static let startOnboardingGuide = Notification.Name("startOnboardingGuide")
}

// MARK: - Guide Content

struct OnboardingGuideStep {
    /// 開くタブ（AppTabBar の tag）。同じ番号のタブボタンを光らせる
    let tab: Int
    let title: String
    let message: String
}

enum OnboardingGuide {
    static let steps: [OnboardingGuideStep] = [
        OnboardingGuideStep(
            tab: 0,
            title: "今ある食材で作れるものが出ます",
            message: "期限が近い食材を使うレシピを優先して出します。調味料が足りないだけなら「ポン酢なし」のように添えて出します。"
        ),
        OnboardingGuideStep(
            tab: 1,
            title: "在庫はざっくりで大丈夫",
            message: "基本の調味料は最初から入れてあります。家にないものは消してください。期限が近い食材には印がつきます。"
        ),
        OnboardingGuideStep(
            tab: 2,
            title: "食材はここから追加",
            message: "よく使う食材はタップですぐ選べます。食べたものの記録は、しなくても使えます。"
        ),
        OnboardingGuideStep(
            tab: 3,
            title: "作れるものだけに絞れます",
            message: "「作れるものだけ」をオンにすると、今の在庫で作れるレシピだけが並びます。足りない材料は、レシピの画面から買い物リストに入れられます。"
        ),
        OnboardingGuideStep(
            tab: 0,
            title: "買い物のあとは、リストから在庫へ",
            message: "買い物リストはホームの右上にあります。買ったものにチェックして左下のゴミ箱を押すと、リストから消えて、食品は在庫に入ります。"
        )
    ]
}

// MARK: - Guide Overlay

/// 実際の画面を暗くし、該当するタブだけを明るく残して説明カードを出す
struct OnboardingGuideOverlay: View {
    let stepIndex: Int
    let onNext: () -> Void
    let onBack: () -> Void
    let onSkip: () -> Void

    /// AppTabBar の寸法（上余白9 + ボタン34 + 下余白7）に合わせる
    private let tabCount: CGFloat = 5
    private let tabBarHeight: CGFloat = 50
    private let tabCenterFromBottom: CGFloat = 24
    private let highlightSize = CGSize(width: 58, height: 44)

    private var step: OnboardingGuideStep { OnboardingGuide.steps[stepIndex] }
    private var isLast: Bool { stepIndex == OnboardingGuide.steps.count - 1 }

    var body: some View {
        GeometryReader { geo in
            let tabX = geo.size.width * (CGFloat(step.tab) + 0.5) / tabCount
            let tabY = geo.size.height - tabCenterFromBottom

            ZStack(alignment: .topLeading) {
                dimming(size: geo.size, hole: CGPoint(x: tabX, y: tabY))

                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white, lineWidth: 2)
                    .frame(width: highlightSize.width, height: highlightSize.height)
                    .position(x: tabX, y: tabY)

                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    card
                        .padding(.horizontal, 20)
                    GuidePointer()
                        .fill(Color.bg)
                        .frame(width: 22, height: 11)
                        .position(x: tabX, y: 5.5)
                        .frame(height: 11)
                }
                .padding(.bottom, tabBarHeight + 8)
            }
        }
        .accessibilityAddTraits(.isModal)
    }

    /// タブの位置だけ穴を開けた暗幕。後ろの画面は触れないようにする
    private func dimming(size: CGSize, hole: CGPoint) -> some View {
        Path { path in
            // 安全領域の外まで覆うため、上下左右に広げておく
            path.addRect(CGRect(x: -200, y: -200, width: size.width + 400, height: size.height + 400))
            path.addRoundedRect(
                in: CGRect(
                    x: hole.x - highlightSize.width / 2,
                    y: hole.y - highlightSize.height / 2,
                    width: highlightSize.width,
                    height: highlightSize.height
                ),
                cornerSize: CGSize(width: 10, height: 10)
            )
        }
        .fill(Color.black.opacity(0.55), style: FillStyle(eoFill: true))
        .contentShape(Rectangle())
        .onTapGesture {}
        .accessibilityHidden(true)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                EyebrowText(text: "\(stepIndex + 1) / \(OnboardingGuide.steps.count)")
                Spacer()
                if !isLast {
                    Button("スキップ", action: onSkip)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.sub)
                        .buttonStyle(.plain)
                }
            }

            Text(step.title)
                .font(.custom("HiraMinProN-W6", size: 19))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text(step.message)
                .font(.system(size: 14))
                .foregroundStyle(Color.ink)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            if isLast {
                Text("この説明は、マイページの「使い方ガイド」でいつでも見返せます。")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                if stepIndex > 0 {
                    Button("戻る", action: onBack)
                        .buttonStyle(GhostButtonStyle())
                }
                Button(isLast ? "はじめる" : "次へ", action: onNext)
                    .buttonStyle(PrimaryButtonStyle())
            }
            .padding(.top, 4)
        }
        .padding(20)
        .background(Color.bg)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// カードから光らせたタブを指す下向きの三角
private struct GuidePointer: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    OnboardingGuideOverlay(stepIndex: 1, onNext: {}, onBack: {}, onSkip: {})
}
