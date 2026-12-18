import CoreDesignSystem
import SwiftUI

/// Adaptive layout classification supplied to mini-games by `MiniGameStageContainer`.
public enum CalmLayoutClass: Equatable, Sendable {
    case compact
    case regular
}

/// Safe-area stage metrics provided to mini-games so they never hardcode iPhone screen coordinates.
public struct CalmStageMetrics: Equatable, Sendable {
    public let stageSize: CGSize
    public let layoutClass: CalmLayoutClass
    public let isLandscape: Bool
    public let minimumControlSize: CGFloat

    public init(stageSize: CGSize, layoutClass: CalmLayoutClass) {
        self.stageSize = stageSize
        self.layoutClass = layoutClass
        self.isLandscape = stageSize.width > stageSize.height
        self.minimumControlSize = layoutClass == .regular
            ? CalmTouchTargets.iPadControlMin
            : CalmTouchTargets.iPhoneControlMin
    }
}

private struct CalmStageMetricsKey: EnvironmentKey {
    static let defaultValue = CalmStageMetrics(
        stageSize: CGSize(width: 393, height: 852),
        layoutClass: .compact
    )
}

public extension EnvironmentValues {
    var calmStageMetrics: CalmStageMetrics {
        get { self[CalmStageMetricsKey.self] }
        set { self[CalmStageMetricsKey.self] = newValue }
    }
}

/// Safe-area-aware adaptive container wrapping every active mini-game inside `GameHostView`.
public struct MiniGameStageContainer<Content: View>: View {
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    private let content: (CalmStageMetrics) -> Content

    public init(@ViewBuilder content: @escaping (CalmStageMetrics) -> Content) {
        self.content = content
    }

    public var body: some View {
        GeometryReader { proxy in
            let isRegular: Bool = {
                #if os(iOS)
                return horizontalSizeClass == .regular
                #else
                return proxy.size.width >= 700
                #endif
            }()
            let metrics = CalmStageMetrics(
                stageSize: proxy.size,
                layoutClass: isRegular ? .regular : .compact
            )

            ZStack {
                CalmCanvasBackground()
                content(metrics)
                    .environment(\.calmStageMetrics, metrics)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
