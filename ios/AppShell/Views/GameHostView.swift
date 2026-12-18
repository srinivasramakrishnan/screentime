import CoreDesignSystem
import MiniGameKit
import SwiftUI

/// Hosts a single active `MiniGameSession` inside `MiniGameStageContainer`,
/// providing the accidental-tap-resistant 600ms hold Back-to-Tiles control and deterministic lifecycle teardown.
struct GameHostView: View {
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    let module: any MiniGameModule
    let audioCoordinator: AudioSessionCoordinator
    let hapticService: any CalmHapticService
    let timerState: SessionTimerState
    let isSessionPausedByOverlay: Bool
    let onExit: () -> Void

    @State private var session: MiniGameSession?

    private var isRegularWidth: Bool {
        #if os(iOS)
        return horizontalSizeClass == .regular
        #else
        return false
        #endif
    }

    var body: some View {
        ZStack(alignment: .top) {
            MiniGameStageContainer { _ in
                if let session {
                    session.rootView
                }
            }

            #if os(iOS)
            EdgeSwipeDeferralBridge(deferredEdges: .all)
                .allowsHitTesting(false)
            #endif

            // Top safe-area chrome: 600ms calm-hold Back-to-Tiles button + optional static moon wind-down cue
            ZStack {
                WindDownIndicatorView(isVisible: timerState == .windingDown)

                HStack {
                    backToTilesButton
                    Spacer()
                }
            }
            .padding(
                .horizontal,
                isRegularWidth ? CalmSpacing.iPadSafeCornerInset : CalmSpacing.safeCornerInset
            )
            .padding(.top, 8)
        }
        .onAppear {
            if session == nil {
                let context = MiniGameContext(
                    audio: audioCoordinator,
                    haptics: hapticService,
                    storage: MiniGameStorage(gameID: module.descriptor.id),
                    requestExit: { performCleanExit() }
                )
                let created = module.makeSession(context: context)
                session = created
                created.lifecycle?.onEnter()
            }
        }
        .onChange(of: isSessionPausedByOverlay) { _, isPaused in
            if isPaused {
                session?.lifecycle?.onPause()
            } else {
                session?.lifecycle?.onResume()
            }
        }
        .onDisappear {
            tearDownSession()
        }
    }

    private var backToTilesButton: some View {
        let visualSize = isRegularWidth ? CalmTouchTargets.iPadHomeVisual : CalmTouchTargets.iPhoneHomeVisual
        let hitSize = isRegularWidth ? CalmTouchTargets.iPadHomeHit : CalmTouchTargets.iPhoneHomeHit

        return CalmHoldRing(
            holdDuration: CalmMotion.accidentalExitHomeHoldSeconds,
            hitTargetSize: hitSize,
            ringDiameter: visualSize - 4,
            ringColor: CalmColors.inkSecondary.color,
            accessibilityLabel: "Back to games. Hold briefly to return.",
            accessibilityIdentifier: "gameHost.backToTilesButton",
            onComplete: {
                hapticService.playSoftImpact(intensity: 0.55)
                performCleanExit()
            }
        ) {
            ZStack {
                Circle()
                    .fill(CalmColors.surfaceSubtle.color.opacity(0.85))
                    .frame(width: visualSize, height: visualSize)
                    .overlay(
                        Circle()
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
                    )

                Image(systemName: "square.grid.2x2")
                    .font(.system(size: isRegularWidth ? 24 : 20, weight: .medium, design: .rounded))
                    .foregroundStyle(CalmColors.inkSecondary.color)
            }
        }
    }

    private func performCleanExit() {
        tearDownSession()
        onExit()
    }

    private func tearDownSession() {
        guard let active = session else { return }
        active.lifecycle?.onExit()
        audioCoordinator.stopAllForCurrentGame()
        session = nil
    }
}
