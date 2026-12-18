import CoreDesignSystem
import MiniGameKit
import SwiftUI

/// Wordless, adaptive toddler Tile Grid supporting iPhone (Portrait/Landscape) and iPad (Portrait/Landscape tray-table posture).
struct HomeGridView: View {
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    let modules: [any MiniGameModule]
    let timerState: SessionTimerState
    let onSelectModule: (any MiniGameModule) -> Void
    let onOpenParentPanel: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let isLandscape = proxy.size.width > proxy.size.height
            let isRegularWidth: Bool = {
                #if os(iOS)
                return horizontalSizeClass == .regular
                #else
                return proxy.size.width >= 700
                #endif
            }()

            let columnsCount = CalmLayout.resolvedColumnCount(
                isRegularWidth: isRegularWidth,
                isLandscape: isLandscape,
                tileCount: modules.count
            )
            let horizontalMargin: CGFloat = {
                if isRegularWidth {
                    return isLandscape ? CalmSpacing.iPadOuterMarginLandscape : CalmSpacing.iPadOuterMarginPortrait
                } else if isLandscape {
                    return CalmSpacing.outerMarginLandscape
                } else {
                    return proxy.size.width >= 414 ? CalmSpacing.outerMarginPortraitLarge : CalmSpacing.outerMarginPortrait
                }
            }()
            let gutter: CGFloat = {
                if isRegularWidth {
                    return isLandscape ? CalmSpacing.iPadGridGutterLandscape : CalmSpacing.iPadGridGutterPortrait
                }
                return CalmSpacing.gridGutter
            }()
            let headerHeight: CGFloat = {
                if isRegularWidth { return CalmSpacing.iPadShellHeaderHeight }
                return isLandscape ? CalmSpacing.shellHeaderHeightLandscape : CalmSpacing.shellHeaderHeightPortrait
            }()
            let tileAspectRatio: CGFloat = {
                if isRegularWidth {
                    return isLandscape ? CalmLayout.iPadTileAspectRatioLandscape : CalmLayout.iPadTileAspectRatioPortrait
                }
                return isLandscape ? CalmLayout.tileAspectRatioLandscape : CalmLayout.tileAspectRatioPortrait
            }()
            let columns = Array(
                repeating: GridItem(.flexible(), spacing: gutter, alignment: .top),
                count: columnsCount
            )

            ZStack {
                CalmCanvasBackground()

                #if os(iOS)
                EdgeSwipeDeferralBridge(deferredEdges: .bottom)
                    .allowsHitTesting(false)
                #endif

                VStack(spacing: 0) {
                    // Quiet top header housing optional wind-down moon cue and understated Parent Gate
                    ZStack {
                        WindDownIndicatorView(isVisible: timerState == .windingDown)

                        HStack {
                            Spacer()
                            ParentGateView(
                                accessibilityIdentifier: "homeGrid.parentGateTrigger",
                                onUnlock: onOpenParentPanel
                            )
                        }
                    }
                    .frame(height: headerHeight)
                    .padding(.horizontal, isRegularWidth ? CalmSpacing.iPadSafeCornerInset : CalmSpacing.safeCornerInset)

                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVGrid(columns: columns, spacing: gutter) {
                            ForEach(modules, id: \.descriptor.id) { module in
                                CalmTileCard(
                                    title: module.descriptor.title,
                                    accentToken: module.descriptor.tileTint,
                                    isRegularWidth: isRegularWidth,
                                    aspectRatio: tileAspectRatio,
                                    action: { onSelectModule(module) }
                                ) {
                                    module.tileArtwork()
                                }
                                .accessibilityLabel(module.descriptor.accessibilityLabel)
                                .accessibilityIdentifier("homeGrid.tile.\(module.descriptor.id)")
                            }
                        }
                        .frame(maxWidth: isRegularWidth && isLandscape ? CalmSpacing.iPadMaxContentWidth : .infinity)
                        .padding(.horizontal, horizontalMargin)
                        .padding(.top, 8)
                        .padding(.bottom, horizontalMargin)
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
}
