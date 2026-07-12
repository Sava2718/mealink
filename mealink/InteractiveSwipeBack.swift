import SwiftUI
import UIKit

// MARK: - Interactive Swipe Back

struct InteractiveSwipeBackModifier: ViewModifier {
    var edgeWidth: CGFloat = UIScreen.main.bounds.width / 2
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
                    onChanged: { tx in dragOffset = tx },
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

// MARK: - Swipe Anchor View

// タッチを横取りせず、ウィンドウに追加されたタイミングをフックするだけのビュー
private final class SwipeAnchorView: UIView {
    var onWindow: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        onWindow?()
    }

    // タッチをすべてパス → ScrollView が正常にタッチを受け取る
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
}

// MARK: - UIKit Swipe Detector

private struct SwipeBackDetector: UIViewRepresentable {
    let isEnabled: Bool
    let edgeWidth: CGFloat
    let onChanged: (CGFloat) -> Void
    let onEnded: (CGFloat, CGFloat) -> Void
    let onCancelled: () -> Void

    func makeUIView(context: Context) -> SwipeAnchorView {
        let v = SwipeAnchorView()
        v.backgroundColor = .clear
        v.onWindow = { [weak v] in
            guard let v else { return }
            context.coordinator.installIfNeeded(relativeTo: v)
        }
        return v
    }

    func updateUIView(_ uiView: SwipeAnchorView, context: Context) {
        context.coordinator.update(
            isEnabled: isEnabled,
            edgeWidth: edgeWidth,
            onChanged: onChanged,
            onEnded: onEnded,
            onCancelled: onCancelled
        )
        // ウィンドウに入っていれば即時インストール試行（再表示時の保険）
        if uiView.window != nil {
            context.coordinator.installIfNeeded(relativeTo: uiView)
        }
    }

    static func dismantleUIView(_ uiView: SwipeAnchorView, coordinator: Coordinator) {
        coordinator.removeGesture()
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        private var isEnabled: Bool = true
        private var edgeWidth: CGFloat = UIScreen.main.bounds.width / 2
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
            pan.isEnabled = isEnabled
        }

        // UIViewController の root view を探してジェスチャーを1回だけ追加する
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
            anchorView.window?.addGestureRecognizer(pan)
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

        // 右方向 + 水平優勢 のみジェスチャーを開始
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard isEnabled, let pan = g as? UIPanGestureRecognizer else { return false }
            let vel = pan.velocity(in: pan.view)
            guard vel.x > 0 else { return false }
            return abs(vel.x) > abs(vel.y) * 1.5
        }

        // ScrollView など他のジェスチャーと同時認識を許可
        func gestureRecognizer(_ g: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            true
        }
    }
}

// MARK: - View Extension

extension View {
    func interactiveSwipeBack(
        edgeWidth: CGFloat = UIScreen.main.bounds.width / 2,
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
