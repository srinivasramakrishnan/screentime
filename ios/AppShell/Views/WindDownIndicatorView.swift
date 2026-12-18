import CoreDesignSystem
import SwiftUI

/// Subtle, static 2-minute gentle wind-down cue (PRD AC-7.3, Design System §3.4).
/// Single 500ms easeInOut opacity fade-in to 40% `inkMuted`, then 100% static (zero pulsing, zero sound).
struct WindDownIndicatorView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isVisible: Bool

    var body: some View {
        Image(systemName: CalmSessionBoundaryTokens.windDownSymbolName)
            .font(.system(size: CalmSessionBoundaryTokens.windDownSizePt, weight: .regular, design: .rounded))
            .foregroundStyle(CalmColors.inkMuted.color)
            .opacity(isVisible ? CalmSessionBoundaryTokens.windDownOpacity : 0)
            .animation(
                .easeInOut(
                    duration: reduceMotion
                        ? CalmMotion.reduceMotionDuration
                        : CalmMotion.windDownFadeInDuration
                ),
                value: isVisible
            )
            .allowsHitTesting(false)
            .accessibilityHidden(!isVisible)
            .accessibilityLabel("Quiet wind-down cue")
            .accessibilityIdentifier("shell.windDownIndicator")
    }
}
