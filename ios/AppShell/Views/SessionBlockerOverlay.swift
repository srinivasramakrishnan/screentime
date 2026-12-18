import CoreDesignSystem
import SwiftUI

/// Full-screen Dim Cabin Calm Blocker Screen ("Animals Are Resting", PRD AC-7.4 & Design System §3.4).
/// Always rendered in Dim Cabin `#24211E` with zero interactive toys; unlockable ONLY via the 2.0s Parent Gate hold.
struct SessionBlockerOverlay: View {
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    let onOpenParentPanel: () -> Void

    private var isRegularWidth: Bool {
        #if os(iOS)
        return horizontalSizeClass == .regular
        #else
        return false
        #endif
    }

    var body: some View {
        ZStack {
            CalmColors.blockerBackground
                .ignoresSafeArea()

            // Quiet top-trailing Parent Gate trigger (only active control on screen)
            VStack {
                HStack {
                    Spacer()
                    ParentGateView(
                        iconColor: CalmColors.blockerMutedInk,
                        ringColor: CalmColors.blockerSecondaryInk,
                        accessibilityIdentifier: "sessionBlocker.parentGateTrigger",
                        onUnlock: onOpenParentPanel
                    )
                }
                .padding(
                    .horizontal,
                    isRegularWidth ? CalmSpacing.iPadSafeCornerInset : CalmSpacing.safeCornerInset
                )
                .padding(.top, 8)
                Spacer()
            }

            // Centered sleeping wooden-toy fox + calm copy (zero interactive response)
            VStack(spacing: 24) {
                RestingWoodenFoxIllustration()
                    .frame(
                        width: CalmSessionBoundaryTokens.blockerIllustrationMaxWidth,
                        height: 150
                    )
                    .accessibilityHidden(true)

                VStack(spacing: 8) {
                    Text(CalmSessionBoundaryTokens.blockerPrimaryCopy)
                        .calmTextStyle(CalmTypography.inGamePrompt, childFacing: true)
                        .foregroundStyle(CalmColors.blockerPrimaryInk)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("sessionBlocker.primaryText")

                    Text(CalmSessionBoundaryTokens.blockerSecondaryCopy)
                        .calmTextStyle(CalmTypography.blockerSecondary, childFacing: true)
                        .foregroundStyle(CalmColors.blockerSecondaryInk)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("sessionBlocker.secondaryText")
                }
            }
            .padding(.horizontal, 32)
            .allowsHitTesting(false)
        }
    }
}

/// Static curled-up resting wooden-toy fox illustration using exclusively Dim Cabin tokens (closed eyes, zero animation).
private struct RestingWoodenFoxIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Soft resting rug oval
                Ellipse()
                    .fill(CalmColors.blockerWarmDusk)
                    .frame(width: w * 0.92, height: h * 0.34)
                    .offset(y: h * 0.30)

                // Curled body
                RoundedRectangle(cornerRadius: h * 0.36, style: .continuous)
                    .fill(CalmColors.accentTerracotta.darkColor)
                    .frame(width: w * 0.68, height: h * 0.50)
                    .offset(y: h * 0.12)

                // Soft curled tail wrapping forward
                RoundedRectangle(cornerRadius: h * 0.24, style: .continuous)
                    .fill(CalmColors.accentTerracotta.darkColor.opacity(0.9))
                    .frame(width: w * 0.48, height: h * 0.26)
                    .offset(x: w * 0.12, y: h * 0.24)

                // Tail tip (Dim Cabin warm parchment ink)
                Circle()
                    .fill(CalmColors.blockerPrimaryInk.opacity(0.75))
                    .frame(width: w * 0.14, height: w * 0.14)
                    .offset(x: -w * 0.08, y: h * 0.25)

                // Resting head with calm closed eyes
                ZStack {
                    // Ears
                    HStack(spacing: w * 0.16) {
                        RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                            .fill(CalmColors.accentTerracotta.darkColor)
                            .frame(width: w * 0.11, height: h * 0.22)
                        RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                            .fill(CalmColors.accentTerracotta.darkColor)
                            .frame(width: w * 0.11, height: h * 0.22)
                    }
                    .offset(y: -h * 0.14)

                    RoundedRectangle(cornerRadius: h * 0.22, style: .continuous)
                        .fill(CalmColors.accentTerracotta.darkColor)
                        .frame(width: w * 0.36, height: h * 0.34)

                    // Closed sleeping eyes (two quiet curved lines)
                    HStack(spacing: w * 0.10) {
                        ClosedEyeArc()
                            .stroke(CalmColors.blockerBackground, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                            .frame(width: 12, height: 6)
                        ClosedEyeArc()
                            .stroke(CalmColors.blockerBackground, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                            .frame(width: 12, height: 6)
                    }
                    .offset(y: 2)
                }
                .offset(x: -w * 0.20, y: h * 0.06)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct ClosedEyeArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}
