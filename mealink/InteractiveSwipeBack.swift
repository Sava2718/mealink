import SwiftUI
import UIKit

// MARK: - Interactive Swipe Back

struct InteractiveSwipeBackModifier: ViewModifier {
    var prevSnapshot: UIImage? = nil
    var edgeWidth: CGFloat = UIScreen.main.bounds.width
    var thresholdRatio: CGFloat = 0.40
    var isEnabled: Bool = true
    var onDismiss: (() -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var dragOffset: CGFloat = 0
    @State private var screenWidth: CGFloat = UIScreen.main.bounds.width
    // dismiss開始後にジェスチャーを無効化してpop遷移中の再発火を防ぐ
    @State private var isDismissing = false

    func body(content: Content) -> some View {
        ZStack {
            // 前の画面：スワイプ量の 1/4 速度でスライドイン
            if dragOffset > 0, let snapshot = prevSnapshot {
                Image(uiImage: snapshot)
                    .resizable()
                    .frame(width: screenWidth, height: UIScreen.main.bounds.height)
                    .offset(x: (dragOffset - screenWidth) / 4)
                    .overlay(
                        Color.black.opacity(0.2 * max(0, 1.0 - dragOffset / max(1, screenWidth)))
                    )
                    .allowsHitTesting(false)
            }

            // 現在の画面
            content
                .offset(x: dragOffset)
                .shadow(
                    color: dragOffset > 0 ? Color.black.opacity(0.25) : .clear,
                    radius: 10, x: -3, y: 0
                )
        }
        .clipped()
        .background(
            GeometryReader { geo in
                Color.clear.onAppear { screenWidth = geo.size.width }
            }
        )
        .background(
            SwipeBackDetector(
                isEnabled: isEnabled && !isDismissing,
                edgeWidth: edgeWidth,
                onChanged: { tx in dragOffset = tx },
                onEnded: { tx, vx in
                    let threshold = screenWidth * thresholdRatio
                    if tx >= threshold || vx > 600 {
                        // ジェスチャーを即無効化（popアニメーション中の再トリガー防止）
                        isDismissing = true
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            dragOffset = screenWidth
                        } completion: {
                            // disablesAnimations=true でSwiftUIにアニメーション無しのpopを指示する。
                            // これによりNavigationStackのデフォルトpopアニメーションが抑制され
                            // 独自アニメーション後に再度スワイプされる二重アニメーションを防ぐ。
                            var t = Transaction()
                            t.disablesAnimations = true
                            withTransaction(t) {
                                if let onDismiss {
                                    onDismiss()
                                } else {
                                    dismiss()
                                }
                            }
                        }
                    } else {
                        // dampingFraction: 1.0 = 完全減衰（オーバーシュートなし）でジャークを防ぐ
                        withAnimation(.spring(response: 0.28, dampingFraction: 1.0)) {
                            dragOffset = 0
                        }
                    }
                },
                onCancelled: {
                    withAnimation(.spring(response: 0.28, dampingFraction: 1.0)) {
                        dragOffset = 0
                    }
                }
            )
        )
    }
}

// MARK: - Swipe Anchor View

private final class SwipeAnchorView: UIView {
    var onWindow: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        onWindow?()
    }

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
        private var edgeWidth: CGFloat = UIScreen.main.bounds.width
        private var onChanged: ((CGFloat) -> Void)?
        private var onEnded: ((CGFloat, CGFloat) -> Void)?
        private var onCancelled: (() -> Void)?
        private var isDragging = false
        private var scrollRestoreList: [UIScrollView] = []
        private weak var navigationController: UINavigationController?
        private var previousInteractivePopEnabled: Bool?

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

        func installIfNeeded(relativeTo anchorView: UIView) {
            guard pan.view == nil else {
                disableNativeInteractivePop(from: anchorView)
                return
            }
            var candidate: UIView? = anchorView.superview
            while let view = candidate {
                if view.next is UIViewController {
                    view.addGestureRecognizer(pan)
                    disableNativeInteractivePop(from: view)
                    return
                }
                candidate = view.superview
            }
            anchorView.window?.addGestureRecognizer(pan)
            disableNativeInteractivePop(from: anchorView)
        }

        func removeGesture() {
            restoreNativeInteractivePop()
            pan.view?.removeGestureRecognizer(pan)
        }

        deinit {
            removeGesture()
        }

        private func disableNativeInteractivePop(from view: UIView) {
            guard navigationController == nil else { return }
            guard let nav = enclosingViewController(from: view)?.navigationController else { return }
            navigationController = nav
            previousInteractivePopEnabled = nav.interactivePopGestureRecognizer?.isEnabled
            nav.interactivePopGestureRecognizer?.isEnabled = false
        }

        private func restoreNativeInteractivePop() {
            guard let nav = navigationController else { return }
            if let previousInteractivePopEnabled {
                nav.interactivePopGestureRecognizer?.isEnabled = previousInteractivePopEnabled
            }
            navigationController = nil
            previousInteractivePopEnabled = nil
        }

        private func enclosingViewController(from view: UIView) -> UIViewController? {
            var responder: UIResponder? = view
            while let current = responder {
                if let viewController = current as? UIViewController {
                    return viewController
                }
                responder = current.next
            }
            return nil
        }

        @objc func handlePan(_ g: UIPanGestureRecognizer) {
            let tx = g.translation(in: g.view).x
            let vx = g.velocity(in: g.view).x

            switch g.state {
            case .began:
                let startX = g.location(in: g.view).x - tx
                isDragging = startX <= edgeWidth
                if isDragging { disableScrolling(in: g.view) }
            case .changed:
                guard isDragging else { return }
                onChanged?(max(0, tx))
            case .ended:
                guard isDragging else { return }
                isDragging = false
                onEnded?(max(0, tx), vx)
                // スナップバックアニメーション（~0.28s）完了後にスクロール復元
                scheduleScrollRestore()
            default:
                if isDragging {
                    isDragging = false
                    onCancelled?()
                    scheduleScrollRestore()
                }
            }
        }

        // MARK: - Scroll suppression

        private func disableScrolling(in view: UIView?) {
            guard let view else { return }
            if let sv = view as? UIScrollView, sv.isScrollEnabled {
                let offset = sv.contentOffset
                sv.isScrollEnabled = false
                // 即座にオフセットを固定してゴムバンドのスナップ戻りを防ぐ
                sv.setContentOffset(offset, animated: false)
                scrollRestoreList.append(sv)
            }
            view.subviews.forEach { disableScrolling(in: $0) }
        }

        private func scheduleScrollRestore() {
            let list = scrollRestoreList
            scrollRestoreList.removeAll()
            // アニメーション完了後に復元（即時復元だとアニメーション中に再スクロールが発生する）
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                list.forEach { sv in
                    guard sv.window != nil else { return }
                    // 有効範囲内にクランプしてから再有効化（範囲外オフセットによるスナップを防ぐ）
                    let minY = -sv.adjustedContentInset.top
                    let maxY = max(minY, sv.contentSize.height - sv.bounds.height + sv.adjustedContentInset.bottom)
                    let clampedY = min(max(minY, sv.contentOffset.y), maxY)
                    sv.setContentOffset(CGPoint(x: sv.contentOffset.x, y: clampedY), animated: false)
                    sv.isScrollEnabled = true
                }
            }
        }

        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard isEnabled, let pan = g as? UIPanGestureRecognizer else { return false }
            let vel = pan.velocity(in: pan.view)
            guard vel.x > 0 else { return false }
            return abs(vel.x) > abs(vel.y) * 1.5
        }

        // ネイティブ pop（UIScreenEdgePanGestureRecognizer）とは同時認識しない。
        // 同時認識すると独自アニメーション + ネイティブ pop が二重発火する。
        // ScrollView などとは引き続き同時認識を許可する。
        func gestureRecognizer(_ g: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            if other is UIScreenEdgePanGestureRecognizer { return false }
            return true
        }
    }
}

// MARK: - View Extension

extension View {
    func interactiveSwipeBack(
        prevSnapshot: UIImage? = nil,
        edgeWidth: CGFloat = UIScreen.main.bounds.width,
        thresholdRatio: CGFloat = 0.40,
        isEnabled: Bool = true,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        modifier(InteractiveSwipeBackModifier(
            prevSnapshot: prevSnapshot,
            edgeWidth: edgeWidth,
            thresholdRatio: thresholdRatio,
            isEnabled: isEnabled,
            onDismiss: onDismiss
        ))
    }
}
