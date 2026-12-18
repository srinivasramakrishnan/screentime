import CoreDesignSystem
import MiniGameKit
import SwiftUI

@main
struct CalmPlayApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var settingsStore: AppSettingsStore
    @State private var audioCoordinator: AudioSessionCoordinator
    @State private var timerCoordinator: SessionTimerCoordinator
    @State private var activeModuleID: String?
    @State private var isParentPanelPresented = false

    private let hapticService = SystemCalmHapticService()
    private let registeredModules: [any MiniGameModule] = GameRegistry.enabledModules

    init() {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-UITestResetDefaults") {
            let defaults = UserDefaults.standard
            defaults.removeObject(forKey: AppSettingsStore.Keys.gameOrder)
            defaults.removeObject(forKey: AppSettingsStore.Keys.hiddenGames)
            defaults.removeObject(forKey: AppSettingsStore.Keys.masterAudioMode)
            defaults.removeObject(forKey: AppSettingsStore.Keys.headphonePlaybackOverride)
            defaults.removeObject(forKey: SessionTimerCoordinator.Keys.endEpochSeconds)
            defaults.removeObject(forKey: SessionTimerCoordinator.Keys.isLockedByTimer)
            defaults.removeObject(forKey: SessionTimerCoordinator.Keys.windDownEnabled)
        }
        #endif

        let settings = AppSettingsStore()
        let audio = AudioSessionCoordinator(
            masterMode: settings.masterAudioMode,
            headphonePlaybackOverride: settings.headphonePlaybackOverride
        )
        let timer = SessionTimerCoordinator()
        #if DEBUG
        if args.contains("-UITestForceBlocker") {
            timer.forceSessionEndedForTesting()
        }
        #endif

        _settingsStore = State(initialValue: settings)
        _audioCoordinator = State(initialValue: audio)
        _timerCoordinator = State(initialValue: timer)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if let activeModule = activeModule {
                    GameHostView(
                        module: activeModule,
                        audioCoordinator: audioCoordinator,
                        hapticService: hapticService,
                        timerState: timerCoordinator.state,
                        isSessionPausedByOverlay: isGameplayPaused,
                        onExit: {
                            withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                                activeModuleID = nil
                            }
                        }
                    )
                    .transition(.opacity)
                } else {
                    HomeGridView(
                        modules: settingsStore.visibleModules(from: registeredModules),
                        timerState: timerCoordinator.state,
                        onSelectModule: { module in
                            hapticService.playSoftImpact(intensity: 0.55)
                            withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                                activeModuleID = module.descriptor.id
                            }
                        },
                        onOpenParentPanel: {
                            isParentPanelPresented = true
                        }
                    )
                    .transition(.opacity)
                }

                if timerCoordinator.state == .sessionEnded {
                    SessionBlockerOverlay(
                        onOpenParentPanel: {
                            isParentPanelPresented = true
                        }
                    )
                    .transition(.opacity)
                    .zIndex(10)
                }
            }
            .animation(
                .easeInOut(duration: CalmMotion.blockerTransitionDuration(reduceMotion: reduceMotion)),
                value: timerCoordinator.state == .sessionEnded
            )
            .sheet(isPresented: $isParentPanelPresented) {
                ParentPanelView(
                    settings: settingsStore,
                    audioCoordinator: audioCoordinator,
                    timerCoordinator: timerCoordinator,
                    registeredModules: registeredModules
                )
            }
            .task {
                // Deferred post-first-frame audio session preparation (keeps cold start < 400ms).
                wireCallbacks()
                await audioCoordinator.prepareSessionAsync()
            }
            .onChange(of: scenePhase) { _, newPhase in
                switch newPhase {
                case .active:
                    timerCoordinator.evaluateNow()
                case .inactive, .background:
                    audioCoordinator.fadeOutAndStop(duration: 0.15)
                @unknown default:
                    break
                }
            }
        }
    }

    private var activeModule: (any MiniGameModule)? {
        guard let activeModuleID else { return nil }
        return registeredModules.first { $0.descriptor.id == activeModuleID }
    }

    private var isGameplayPaused: Bool {
        scenePhase != .active || timerCoordinator.state == .sessionEnded || isParentPanelPresented
    }

    private func wireCallbacks() {
        timerCoordinator.onSessionEnded = { [audioCoordinator] in
            let fadeDuration = CalmMotion.blockerTransitionDuration(reduceMotion: reduceMotion)
            audioCoordinator.fadeOutAndStop(duration: fadeDuration)
        }
    }
}
