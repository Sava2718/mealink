import SwiftUI
import UIKit

// MARK: - Interactive Swipe Back

struct InteractiveSwipeBackModifier: ViewModifier {
    var edgeWidth: CGFloat = 10
    var thresholdRatio: CGFloat = 0.40
    var isEnabled: Bool = true

    @Environment(\.dismiss) private var dismiss
    @State private var dragOffset: CGFloat = 0
    @State private var screenWidth: CGFloat = UIScreen.main.bounds.width

    func body(content: Content) -> some View {
        content
            .offset(x: dragOffset)
            .background(
                GeometryReader { geo in
                    Color.clear.onAppear { screenWidth = geo.size.width }
                }
            )
            .background(
                SwipeBackDetector(
                    isEnabled: isEnabled,
                    edgeWidth: edgeWidth,
                    onChanged: { tx in
                        dragOffset = tx
                    },
                    onEnded: { tx, vx in
                        let threshold = screenWidth * thresholdRatio
                        if tx >= threshold || vx > 600 {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                dragOffset = screenWidth
                            } completion: {
                                dismiss()
                            }
                        } else {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                dragOffset = 0
                            }
                        }
                    },
                    onCancelled: {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            dragOffset = 0
                        }
                    }
                )
            )
    }
}

// MARK: - UIKit Swipe Detector

private struct SwipeBackDetector: UIViewRepresentable {
    let isEnabled: Bool
    let edgeWidth: CGFloat
    let onChanged: (CGFloat) -> Void
    let onEnded: (CGFloat, CGFloat) -> Void
    let onCancelled: () -> Void

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        // タッチを横取りしない — ジェスチャーは親 ViewController の view に追加する
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.update(
            isEnabled: isEnabled,
            edgeWidth: edgeWidth,
            onChanged: onChanged,
            onEnded: onEnded,
            onCancelled: onCancelled
        )
        DispatchQueue.main.async {
            context.coordinator.installIfNeeded(relativeTo: uiView)
        }
    }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.removeGesture()
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        private var isEnabled: Bool = true
        private var edgeWidth: CGFloat = 10
        private var onChanged: ((CGFloat) -> Void)?
        private var onEnded: ((CGFloat, CGFloat) -> Void)?
        private var onCancelled: (() -> Void)?
        private var isDragging = false

        lazy var pan: UIPanGestureRecognizer = {
            let g = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            g.delegate = self
            g.cancelsTouchesInView = false
            g.delaysTouchesBegan = false
            return g
        }()

        func update(
            isEnabled: Bool,
            edgeWidth: CGFloat,
            onChanged: @escaping (CGFloat) -> Void,
            onEnded: @escaping (CGFloat, CGFloat) -> Void,
            onCancelled: @escaping () -> Void
        ) {
            self.isEnabled = isEnabled
            self.edgeWidth = edgeWidth
            self.onChanged = onChanged
            self.onEnded = onEnded
            self.onCancelled = onCancelled
        }

        // UIViewController の root view を探してジェスチャーを追加する。
        // これにより ScrollView はタッチを受け取り続け縦スクロールが機能する。
        func installIfNeeded(relativeTo anchorView: UIView) {
            guard pan.view == nil else { return }
            var candidate: UIView? = anchorView.superview
            while let view = candidate {
                if view.next is UIViewController {
                    view.addGestureRecognizer(pan)
                    return
                }
                candidate = view.superview
            }
            // フォールバック: UIWindow に追加
            if let window = anchorView.window {
                window.addGestureRecognizer(pan)
            }
        }

        func removeGesture() {
            pan.view?.removeGestureRecognizer(pan)
        }

        @objc func handlePan(_ g: UIPanGestureRecognizer) {
            let tx = g.translation(in: g.view).x
            let vx = g.velocity(in: g.view).x

            switch g.state {
            case .began:
                let startX = g.location(in: g.view).x - tx
                isDragging = startX <= edgeWidth
            case .changed:
                guard isDragging else { return }
                onChanged?(max(0, tx))
            case .ended:
                guard isDragging else { return }
                isDragging = false
                onEnded?(max(0, tx), vx)
            default:
                if isDragging {
                    isDragging = false
                    onCancelled?()
                }
            }
        }

        // 右方向 + 水平優勢 のみジェスチャーを開始させる
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard isEnabled, let pan = g as? UIPanGestureRecognizer else { return false }
            let vel = pan.velocity(in: pan.view)
            guard vel.x > 0 else { return false }
            return abs(vel.x) > abs(vel.y) * 1.5
        }

        // ScrollView など他のジェスチャーと同時認識を許可
        func gestureRecognizer(_ g: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            return true
        }
    }
}

// MARK: - View Extension

extension View {
    func interactiveSwipeBack(
        edgeWidth: CGFloat = 10,
        thresholdRatio: CGFloat = 0.40,
        isEnabled: Bool = true
    ) -> some View {
        modifier(InteractiveSwipeBackModifier(
            edgeWidth: edgeWidth,
            thresholdRatio: thresholdRatio,
            isEnabled: isEnabled
        ))
    }
}
