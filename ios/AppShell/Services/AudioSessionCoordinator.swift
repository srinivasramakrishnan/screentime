import AVFoundation
import Foundation
import MiniGameKit

/// Manages `AVAudioSession`, Master Audio Modes, headphone-unplug safety stop, and smooth calm fade-outs.
@MainActor
public final class AudioSessionCoordinator: CalmAudioService {
    public private(set) var masterMode: MasterAudioMode
    public private(set) var headphonePlaybackOverride: Bool
    public private(set) var isSessionConfigured = false
    public private(set) var lastStopReason: String?

    public var onInterruptionBegan: (() -> Void)?
    public var onInterruptionEnded: ((Bool) -> Void)?

    private let synthesizer = CalmAcousticSynthesizer()
    private var activePlayers: [AVAudioPlayer] = []
    private var fadeTask: Task<Void, Never>?
    private var routeObserver: NSObjectProtocol?
    private var interruptionObserver: NSObjectProtocol?

    public init(
        masterMode: MasterAudioMode = .normalSoft,
        headphonePlaybackOverride: Bool = false
    ) {
        self.masterMode = masterMode
        self.headphonePlaybackOverride = headphonePlaybackOverride
        registerNotifications()
    }

    deinit {
        if let routeObserver {
            NotificationCenter.default.removeObserver(routeObserver)
        }
        if let interruptionObserver {
            NotificationCenter.default.removeObserver(interruptionObserver)
        }
    }

    /// Configures `AVAudioSession` post-first-frame (off the cold-start critical path).
    public func prepareSessionAsync() async {
        configureAudioSession()
    }

    public func updateMasterMode(_ mode: MasterAudioMode) {
        masterMode = mode
        if mode == .muted {
            fadeOutAndStop(duration: 0.15)
        } else {
            for player in activePlayers {
                player.volume = min(player.volume, mode.gainMultiplier)
            }
        }
        configureAudioSession()
    }

    public func updateHeadphonePlaybackOverride(_ enabled: Bool) {
        headphonePlaybackOverride = enabled
        configureAudioSession()
    }

    public func effectiveGain(for requestedVolume: Float) -> Float {
        let clamped = min(max(requestedVolume, 0.0), 1.0)
        return clamped * masterMode.gainMultiplier
    }

    public func playLocalSound(
        named resourceName: String,
        extension ext: String,
        in bundle: Bundle,
        volume: Float
    ) {
        guard masterMode != .muted else { return }
        guard let url = bundle.url(forResource: resourceName, withExtension: ext) else { return }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            let targetVolume = effectiveGain(for: volume)
            player.volume = 0
            player.prepareToPlay()
            player.play()
            player.setVolume(targetVolume, fadeDuration: 0.12)
            activePlayers.removeAll { !$0.isPlaying }
            activePlayers.append(player)
        } catch {
            // Silently ignore malformed local clip rather than crashing toddler play.
        }
    }

    public func playAcousticCue(_ cue: CalmAcousticCue) {
        guard masterMode != .muted else { return }
        if !isSessionConfigured {
            configureAudioSession()
        }

        do {
            let player: AVAudioPlayer
            if let bundledURL = bundledClipURL(for: cue),
               let bundledPlayer = try? AVAudioPlayer(contentsOf: bundledURL) {
                player = bundledPlayer
            } else {
                let data = synthesizer.wavData(for: cue)
                player = try AVAudioPlayer(data: data)
            }

            let targetVolume = effectiveGain(for: 1.0)
            player.volume = targetVolume
            player.prepareToPlay()
            player.play()

            // Prune finished players and cap polyphony so rapid toddler taps never stack loud audio.
            activePlayers.removeAll { !$0.isPlaying }
            while activePlayers.count >= 4 {
                let oldest = activePlayers.removeFirst()
                oldest.stop()
            }
            activePlayers.append(player)
        } catch {
            // Keep play resilient if audio hardware is unavailable.
        }
    }

    /// Checks `bundle` for a drop-in `.m4a` or `.wav` clip matching `cue.rawValue`.
    /// Allows real CC0 or parent-recorded clips to override synthesized cues with zero code changes.
    public func bundledClipURL(for cue: CalmAcousticCue, in bundle: Bundle = .main) -> URL? {
        for ext in ["m4a", "wav"] {
            if let url = bundle.url(forResource: cue.rawValue, withExtension: ext) {
                return url
            }
        }
        return nil
    }

    public func fadeOutAndStop(duration: TimeInterval) {
        fadeTask?.cancel()
        let clampedDuration = max(0, duration)
        guard !activePlayers.isEmpty else {
            lastStopReason = "fadeOutAndStop"
            return
        }

        for player in activePlayers {
            player.setVolume(0, fadeDuration: clampedDuration)
        }

        let playersToStop = activePlayers
        let delayNs = UInt64(clampedDuration * 1_000_000_000)
        fadeTask = Task { @MainActor in
            if delayNs > 0 {
                try? await Task.sleep(nanoseconds: delayNs)
            }
            for player in playersToStop {
                player.stop()
            }
            self.activePlayers.removeAll { !$0.isPlaying }
            self.lastStopReason = "fadeOutAndStop"
        }
    }

    public func stopAllForCurrentGame() {
        fadeTask?.cancel()
        fadeTask = nil
        for player in activePlayers {
            player.stop()
        }
        activePlayers.removeAll()
        lastStopReason = "stopAllForCurrentGame"
    }

    /// Testable route-change handler: `.oldDeviceUnavailable` immediately stops playback to prevent cabin speaker blasts.
    public func handleRouteChange(reason: AVAudioSession.RouteChangeReason) {
        if reason == .oldDeviceUnavailable {
            stopAllForCurrentGame()
            lastStopReason = "headphoneUnplugged"
            configureAudioSession(forceAmbient: true)
        }
    }

    /// Testable interruption handler: pauses active game cleanly on system interruptions.
    public func handleInterruption(
        type: AVAudioSession.InterruptionType,
        options: AVAudioSession.InterruptionOptions = []
    ) {
        switch type {
        case .began:
            stopAllForCurrentGame()
            lastStopReason = "interruptionBegan"
            onInterruptionBegan?()
        case .ended:
            let shouldResume = options.contains(.shouldResume)
            if shouldResume {
                configureAudioSession()
            }
            onInterruptionEnded?(shouldResume)
        @unknown default:
            break
        }
    }

    private func configureAudioSession(forceAmbient: Bool = false) {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        let hasExternalRoute = !forceAmbient && isExternalAudioRouteActive(session: session)
        let shouldUsePlayback = headphonePlaybackOverride && hasExternalRoute && masterMode != .muted

        do {
            if shouldUsePlayback {
                try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            } else {
                try session.setCategory(.ambient, mode: .default, options: [])
            }
            try session.setActive(true, options: [])
            isSessionConfigured = true
        } catch {
            // Keep shell resilient even if audio hardware is unavailable.
        }
        #else
        isSessionConfigured = true
        #endif
    }

    #if os(iOS)
    private func isExternalAudioRouteActive(session: AVAudioSession) -> Bool {
        let externalPorts: Set<AVAudioSession.Port> = [
            .headphones,
            .bluetoothA2DP,
            .bluetoothHFP,
            .bluetoothLE,
            .usbAudio
        ]
        return session.currentRoute.outputs.contains { externalPorts.contains($0.portType) }
    }
    #endif

    private func registerNotifications() {
        #if os(iOS)
        routeObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let rawValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
                  let reason = AVAudioSession.RouteChangeReason(rawValue: rawValue) else {
                return
            }
            Task { @MainActor [weak self] in
                self?.handleRouteChange(reason: reason)
            }
        }

        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: rawType) else {
                return
            }
            let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
            Task { @MainActor [weak self] in
                self?.handleInterruption(type: type, options: options)
            }
        }
        #endif
    }
}
