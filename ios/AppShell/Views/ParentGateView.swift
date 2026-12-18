import CoreDesignSystem
import SwiftUI

/// Quiet top-trailing Parent Gate trigger requiring a 2.0-second continuous press-and-hold (PRD AC-4.1, Design System §3.3).
struct ParentGateView: View {
    let iconColor: Color
    let ringColor: Color
    let accessibilityIdentifier: String
    let onUnlock: () -> Void

    init(
        iconColor: Color = CalmColors.inkMuted.color,
        ringColor: Color = CalmColors.inkSecondary.color,
        accessibilityIdentifier: String = "shell.parentGateTrigger",
        onUnlock: @escaping () -> Void
    ) {
        self.iconColor = iconColor
        self.ringColor = ringColor
        self.accessibilityIdentifier = accessibilityIdentifier
        self.onUnlock = onUnlock
    }

    var body: some View {
        CalmHoldRing(
            holdDuration: CalmMotion.parentGateHoldSeconds,
            hitTargetSize: CalmTouchTargets.parentGateHit,
            ringDiameter: 36,
            ringColor: ringColor,
            accessibilityLabel: "Parent Controls. Hold for 2 seconds to open.",
            accessibilityIdentifier: accessibilityIdentifier,
            onComplete: onUnlock
        ) {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: CalmTouchTargets.parentGateIcon, weight: .medium, design: .rounded))
                .foregroundStyle(iconColor)
        }
    }
}
