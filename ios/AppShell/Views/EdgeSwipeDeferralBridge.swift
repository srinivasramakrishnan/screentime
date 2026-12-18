import SwiftUI

#if os(iOS)
import UIKit

/// Defers system edge gestures (e.g., bottom Home Indicator) so stray toddler edge swipes
/// require a second deliberate swipe (PRD FR-6 / AC-6.2, ADR-002).
struct EdgeSwipeDeferralBridge: UIViewControllerRepresentable {
    let deferredEdges: UIRectEdge

    func makeUIViewController(context: Context) -> EdgeDeferringViewController {
        let controller = EdgeDeferringViewController()
        controller.deferredEdges = deferredEdges
        return controller
    }

    func updateUIViewController(_ uiViewController: EdgeDeferringViewController, context: Context) {
        if uiViewController.deferredEdges != deferredEdges {
            uiViewController.deferredEdges = deferredEdges
            uiViewController.setNeedsUpdateOfScreenEdgesDeferringSystemGestures()
        }
    }
}

final class EdgeDeferringViewController: UIViewController {
    var deferredEdges: UIRectEdge = .bottom

    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge {
        deferredEdges
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
    }
}
#else
struct EdgeSwipeDeferralBridge: View {
    init(deferredEdges: Int = 0) {}
    var body: some View { EmptyView() }
}
#endif
