import CoreGraphics
import Foundation
import MiniGameKit

@MainActor
@Observable
public final class WeatherDressUpClosetController: MiniGameLifecycle {
    public nonisolated static let minimumSnapRadius: CGFloat = 48

    private let context: MiniGameContext
    private let resourceBundle: Bundle?
    private let timings: WeatherClosetTimings

    private var windowTask: Task<Void, Never>?
    private var reactionTask: Task<Void, Never>?
    private var buddyWaveTask: Task<Void, Never>?
    private var doorTransitionTask: Task<Void, Never>?
    private var outdoorArrivalTask: Task<Void, Never>?
    private var outdoorHotspotTask: Task<Void, Never>?
    private var audioSequenceTask: Task<Void, Never>?

    public private(set) var isPaused = false
    public private(set) var sceneMode: WeatherSceneMode = .indoor
    public private(set) var currentRound: WeatherRound = .rain
    public private(set) var cycleIndex: Int = 1

    /// Currently worn items keyed by anatomical slot. Silly mismatches stay worn until swapped or tapped off.
    public private(set) var wornItems: [ClothingSlot: ClothingItem] = [:]

    /// Active drag state (cleared cleanly on pause, reset, exit, or drop).
    public private(set) var draggingItem: ClothingItem?
    public private(set) var dragOffset: CGSize = .zero

    /// Transient bounded visual animation states (all 100% still at rest).
    public private(set) var activeReaction: ClothingEvaluation?
    public private(set) var activeReactionItem: ClothingItem?
    /// Bounded oscillation phase for mismatch comedy (`-1`, `1`, or `0` at rest).
    public private(set) var reactionMotionPhase: Int = 0
    public private(set) var isUmbrellaFlippedInWind = false
    public private(set) var isWindowAnimating = false
    public private(set) var isBuddyWaving = false
    public private(set) var isDoorTransitioning = false
    public private(set) var isOutdoorArriving = false

    /// Outdoor scene interactive state.
    public private(set) var activeOutdoorHotspot: OutdoorHotspot?
    public private(set) var outdoorBuddyAnimation: OutdoorBuddyAnimation?
    /// 0 = resting, 1 = step 1 (ripple / puff / wiggle / leaf pile), 2 = step 2 (peeking duck / snowman / starfish / lifted leaves).
    public private(set) var outdoorDiscoveryStep: Int = 0

    public init(
        context: MiniGameContext,
        resourceBundle: Bundle? = nil,
        timings: WeatherClosetTimings = .standard
    ) {
        self.context = context
        self.resourceBundle = resourceBundle
        self.timings = timings
    }

    // MARK: - Derived State

    public var closetRows: [(slot: ClothingSlot, items: [ClothingItem])] {
        currentRound.closetRows(cycle: cycleIndex)
    }

    public var closetItems: [ClothingItem] {
        currentRound.closetItems(cycle: cycleIndex)
    }

    public var draggingSlotHighlight: ClothingSlot? {
        draggingItem?.slot
    }

    public var matchingCount: Int {
        ClothingSlot.allCases.reduce(0) { count, slot in
            guard let worn = wornItems[slot] else { return count }
            return count + (worn.evaluation(for: currentRound).isMatch ? 1 : 0)
        }
    }

    /// Door unlocks at 2 matching items (child may step outside early).
    public var isDoorUnlocked: Bool {
        matchingCount >= 2
    }

    /// Door cracks ajar calmly at 3/3 matching items — never auto-transitions.
    public var isDoorAjar: Bool {
        matchingCount == 3
    }

    public var firstWornMismatch: (slot: ClothingSlot, item: ClothingItem, evaluation: ClothingEvaluation)? {
        for slot in ClothingSlot.allCases {
            if let item = wornItems[slot] {
                let eval = item.evaluation(for: currentRound)
                if !eval.isMatch {
                    return (slot, item, eval)
                }
            }
        }
        return nil
    }

    public var hasPendingTasks: Bool {
        windowTask != nil
            || reactionTask != nil
            || buddyWaveTask != nil
            || doorTransitionTask != nil
            || outdoorArrivalTask != nil
            || outdoorHotspotTask != nil
            || audioSequenceTask != nil
    }

    public func isItemWorn(_ item: ClothingItem) -> Bool {
        wornItems[item.slot] == item
    }

    // MARK: - Loop 1: Drag-to-Dress, Tap-to-Dress & Tap-Worn-to-Return

    public func beginItemDrag(_ item: ClothingItem) {
        guard !isPaused, sceneMode == .indoor, !isDoorTransitioning else { return }
        guard closetItems.contains(item) else { return }
        if draggingItem != item {
            draggingItem = item
            dragOffset = .zero
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func updateItemDrag(offset: CGSize) {
        guard !isPaused, sceneMode == .indoor, draggingItem != nil else { return }
        dragOffset = offset
    }

    @discardableResult
    public func endItemDrag(
        _ item: ClothingItem,
        dropPoint: CGPoint,
        buddyDropFrame: CGRect,
        snapMargin: CGFloat = WeatherDressUpClosetController.minimumSnapRadius
    ) -> Bool {
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        defer {
            draggingItem = nil
            dragOffset = .zero
        }

        guard !isPaused, sceneMode == .indoor, !isDoorTransitioning else { return false }
        guard closetItems.contains(item) else { return false }

        let expanded = buddyDropFrame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin)
        if !buddyDropFrame.isEmpty && expanded.contains(dropPoint) {
            wearItem(item)
            return true
        } else {
            context.audio.playAcousticCue(.gentleGlideBack)
            return false
        }
    }

    @discardableResult
    public func tapClosetItem(_ item: ClothingItem) -> Bool {
        guard !isPaused, sceneMode == .indoor, !isDoorTransitioning else { return false }
        guard closetItems.contains(item) else { return false }
        draggingItem = nil
        dragOffset = .zero

        if isItemWorn(item) {
            return tapWornSlot(item.slot)
        }
        wearItem(item)
        return true
    }

    @discardableResult
    public func tapWornSlot(_ slot: ClothingSlot) -> Bool {
        guard !isPaused, sceneMode == .indoor, !isDoorTransitioning else { return false }
        guard wornItems.removeValue(forKey: slot) != nil else { return false }
        if activeReactionItem?.slot == slot {
            clearReactionState()
        }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.gentleGlideBack)
        return true
    }

    private func wearItem(_ item: ClothingItem) {
        let previousMatchCount = matchingCount
        wornItems[item.slot] = item
        let evaluation = item.evaluation(for: currentRound)

        if evaluation.isMatch {
            clearReactionState()
            context.audio.playAcousticCue(.matchSnap)
            context.haptics.playSoftImpact(intensity: 0.55)

            let newMatchCount = matchingCount
            switch newMatchCount {
            case 1:
                context.audio.playAcousticCue(.marimbaC4)
            case 2:
                context.audio.playAcousticCue(.marimbaE4)
            case 3:
                if previousMatchCount < 3 {
                    playStaggeredCues([(.marimbaG4, 0), (.boardCompleteChime, 110_000_000)])
                    playOptionalVoiceClip(named: "ready_outside")
                    triggerBuddyWave()
                } else {
                    context.audio.playAcousticCue(.marimbaG4)
                }
            default:
                break
            }
        } else {
            triggerMismatchReaction(item: item, evaluation: evaluation)
        }
    }

    // MARK: - Loop 2: Silly Mismatch Reactions

    private func triggerMismatchReaction(item: ClothingItem, evaluation: ClothingEvaluation) {
        activeReaction = evaluation
        activeReactionItem = item
        let shouldFlipUmbrella = (item == .umbrella && currentRound == .wind)
        isUmbrellaFlippedInWind = shouldFlipUmbrella

        context.haptics.playSoftImpact(intensity: 0.52)
        switch evaluation {
        case .tooHot:
            context.audio.playAcousticCue(.woolFluff)
            context.audio.playAcousticCue(.marimbaC4)
            playOptionalVoiceClip(named: "too_hot_\(item.rawValue)")
        case .tooCold:
            playStaggeredCues([
                (.marimbaE4, 0),
                (.marimbaC4, 90_000_000),
                (.marimbaE4, 90_000_000)
            ])
            playOptionalVoiceClip(named: "brr_\(item.rawValue)")
        case .sillyWeather:
            playStaggeredCues([
                (.marimbaG4, 0),
                (.marimbaC4, 90_000_000)
            ])
            let clip = shouldFlipUmbrella ? "silly_umbrella_wind" : "silly_\(item.rawValue)"
            playOptionalVoiceClip(named: clip)
        case .match:
            break
        }

        reactionMotionPhase = -1
        reactionTask?.cancel()
        let reactionNs = timings.reactionDurationNs
        let flipNs = timings.umbrellaFlipNs
        reactionTask = Task { @MainActor [weak self] in
            if shouldFlipUmbrella && flipNs > 0 {
                try? await Task.sleep(nanoseconds: flipNs)
                guard let self, !Task.isCancelled else { return }
                self.isUmbrellaFlippedInWind = false
                self.reactionMotionPhase = 1
                let remaining = reactionNs > flipNs ? (reactionNs - flipNs) : 0
                if remaining > 0 {
                    try? await Task.sleep(nanoseconds: remaining)
                }
            } else if reactionNs > 0 {
                let half = reactionNs / 2
                if half > 0 {
                    try? await Task.sleep(nanoseconds: half)
                    guard let self, !Task.isCancelled else { return }
                    self.reactionMotionPhase = 1
                }
                let rest = reactionNs > half ? (reactionNs - half) : 0
                if rest > 0 {
                    try? await Task.sleep(nanoseconds: rest)
                }
            }
            guard let self, !Task.isCancelled else { return }
            self.activeReaction = nil
            self.activeReactionItem = nil
            self.reactionMotionPhase = 0
            self.isUmbrellaFlippedInWind = false
            self.reactionTask = nil
        }
    }

    private func triggerBuddyWave() {
        isBuddyWaving = true
        buddyWaveTask?.cancel()
        let duration = timings.buddyWaveNs
        buddyWaveTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isBuddyWaving = false
            self.buddyWaveTask = nil
        }
    }

    // MARK: - Window Peek (Indoors)

    public func tapWindow() {
        guard !isPaused, sceneMode == .indoor else { return }
        isWindowAnimating = true
        context.haptics.playSoftImpact(intensity: 0.50)
        playWeatherAmbientCue()

        windowTask?.cancel()
        let duration = timings.windowPeekNs
        windowTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isWindowAnimating = false
            self.windowTask = nil
        }
    }

    // MARK: - Loop 3: Child-Initiated Door & Outdoor Weather Play

    @discardableResult
    public func tapDoor() -> Bool {
        guard !isPaused, sceneMode == .indoor, isDoorUnlocked, !isDoorTransitioning else {
            return false
        }
        draggingItem = nil
        dragOffset = .zero
        clearReactionState()
        isDoorTransitioning = true
        context.haptics.playSoftImpact(intensity: 0.58)
        context.audio.playAcousticCue(.barnDoor)

        doorTransitionTask?.cancel()
        let doorNs = timings.doorTransitionNs
        let arrivalNs = timings.outdoorArrivalNs
        doorTransitionTask = Task { @MainActor [weak self] in
            if doorNs > 0 {
                try? await Task.sleep(nanoseconds: doorNs)
            }
            guard let self, !Task.isCancelled else { return }
            self.isDoorTransitioning = false
            self.sceneMode = .outdoor
            self.isOutdoorArriving = true
            self.outdoorDiscoveryStep = 0
            self.playWeatherAmbientCue()
            self.doorTransitionTask = nil

            self.outdoorArrivalTask?.cancel()
            self.outdoorArrivalTask = Task { @MainActor [weak self] in
                if arrivalNs > 0 {
                    try? await Task.sleep(nanoseconds: arrivalNs)
                }
                guard let self, !Task.isCancelled else { return }
                self.isOutdoorArriving = false
                self.outdoorArrivalTask = nil
            }
        }
        return true
    }

    public func tapBackToCloset() {
        guard !isPaused else { return }
        cancelOutdoorTasks()
        sceneMode = .indoor
        isDoorTransitioning = false
        isOutdoorArriving = false
        activeOutdoorHotspot = nil
        outdoorBuddyAnimation = nil
        outdoorDiscoveryStep = 0
        clearReactionState()
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)
    }

    public func tapNextWeather() {
        guard !isPaused else { return }
        cancelPendingTasks()
        if currentRound == .wind {
            cycleIndex += 1
        }
        currentRound = currentRound.next
        sceneMode = .indoor
        wornItems = [:]
        draggingItem = nil
        dragOffset = .zero
        isDoorTransitioning = false
        isOutdoorArriving = false
        isWindowAnimating = false
        isBuddyWaving = false
        activeOutdoorHotspot = nil
        outdoorBuddyAnimation = nil
        outdoorDiscoveryStep = 0
        clearReactionState()
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.dayTwilightShift)
    }

    /// Strictly wear-aware outdoor Buddy tap:
    /// - If wearing a silly mismatch, plays that mismatch's playful outdoor payoff.
    /// - Otherwise, celebrates the actually worn `topOrHeld` item (umbrella/pinwheel/sunHat)
    ///   or gives a cozy happy wave if that slot is empty or holds another item.
    public func tapOutdoorBuddy() {
        guard !isPaused, sceneMode == .outdoor else { return }
        activeOutdoorHotspot = .buddy
        context.haptics.playSoftImpact(intensity: 0.55)

        if let mismatch = firstWornMismatch {
            outdoorBuddyAnimation = .mismatch(mismatch.evaluation)
            isUmbrellaFlippedInWind = (mismatch.item == .umbrella && currentRound == .wind)
            activeReaction = mismatch.evaluation
            activeReactionItem = mismatch.item
            switch mismatch.evaluation {
            case .tooHot:
                context.audio.playAcousticCue(.woolFluff)
            case .tooCold:
                context.audio.playAcousticCue(.marimbaE4)
            case .sillyWeather:
                context.audio.playAcousticCue(.marimbaG4)
            case .match:
                break
            }
        } else {
            clearReactionState()
            switch wornItems[.topOrHeld] {
            case .umbrella:
                outdoorBuddyAnimation = .umbrellaTwirl
                context.audio.playAcousticCue(.waterSplash)
            case .pinwheel:
                outdoorBuddyAnimation = .pinwheelSpin
                context.audio.playAcousticCue(.leafRustle)
            case .sunHat:
                outdoorBuddyAnimation = .sunHatTip
                context.audio.playAcousticCue(.marimbaG4)
            default:
                outdoorBuddyAnimation = .cozyWave
                context.audio.playAcousticCue(.marimbaE4)
            }
        }

        scheduleOutdoorHotspotReset()
    }

    public func tapOutdoorWeatherFeature() {
        guard !isPaused, sceneMode == .outdoor else { return }
        activeOutdoorHotspot = .weatherFeature
        context.haptics.playSoftImpact(intensity: 0.52)
        playWeatherAmbientCue()
        scheduleOutdoorHotspotReset()
    }

    /// 2-step calm outdoor discovery:
    /// - Rain (Puddle): 1 = ripple splash, 2 = rubber duck peeks, 3 = dives back under (0)
    /// - Snow (Snow Bank): 1 = snow puff, 2 = mini-snowman peeks, 3 = tucks down (0)
    /// - Beach (Shell): 1 = sand wiggle, 2 = starfish peeks, 3 = tucks in (0)
    /// - Wind (Birch Tree): 1 = 3 leaves flutter into pile, 2 = leaves swirl back up (0)
    public func tapOutdoorDiscovery() {
        guard !isPaused, sceneMode == .outdoor else { return }
        activeOutdoorHotspot = .discovery
        context.haptics.playSoftImpact(intensity: 0.55)

        switch currentRound {
        case .rain:
            outdoorDiscoveryStep = (outdoorDiscoveryStep + 1) % 3
            if outdoorDiscoveryStep == 2 {
                context.audio.playAcousticCue(.duckQuack)
            } else {
                context.audio.playAcousticCue(.waterSplash)
            }
        case .snow:
            outdoorDiscoveryStep = (outdoorDiscoveryStep + 1) % 3
            if outdoorDiscoveryStep == 2 {
                context.audio.playAcousticCue(.fireflyChime)
            } else {
                context.audio.playAcousticCue(.woolFluff)
            }
        case .beach:
            outdoorDiscoveryStep = (outdoorDiscoveryStep + 1) % 3
            if outdoorDiscoveryStep == 2 {
                context.audio.playAcousticCue(.deerChime)
            } else {
                context.audio.playAcousticCue(.leafRustle)
            }
        case .wind:
            outdoorDiscoveryStep = (outdoorDiscoveryStep + 1) % 2
            context.audio.playAcousticCue(.leafRustle)
        }

        scheduleOutdoorHotspotReset()
    }

    private func scheduleOutdoorHotspotReset() {
        outdoorHotspotTask?.cancel()
        let duration = timings.outdoorHotspotNs
        outdoorHotspotTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.activeOutdoorHotspot = nil
            self.outdoorBuddyAnimation = nil
            self.isUmbrellaFlippedInWind = false
            self.activeReaction = nil
            self.activeReactionItem = nil
            self.outdoorHotspotTask = nil
        }
    }

    private func playOptionalVoiceClip(named name: String) {
        guard let bundle = resourceBundle,
              bundle.url(forResource: name, withExtension: "caf") != nil else {
            return
        }
        context.audio.playLocalSound(named: name, extension: "caf", in: bundle)
    }

    private func playWeatherAmbientCue() {
        if currentRound == .beach {
            playStaggeredCues([
                (.waterSplash, 0),
                (.marimbaC4, 110_000_000),
                (.marimbaG4, 100_000_000)
            ])
        } else {
            context.audio.playAcousticCue(currentRound.ambientCue)
        }
    }

    private func playStaggeredCues(_ steps: [(cue: CalmAcousticCue, delayNs: UInt64)]) {
        audioSequenceTask?.cancel()
        audioSequenceTask = nil
        guard let first = steps.first else { return }
        context.audio.playAcousticCue(first.cue)
        let remaining = Array(steps.dropFirst())
        guard !remaining.isEmpty else { return }

        audioSequenceTask = Task { @MainActor [weak self] in
            for step in remaining {
                if step.delayNs > 0 {
                    try? await Task.sleep(nanoseconds: step.delayNs)
                }
                guard let self, !Task.isCancelled else { return }
                self.context.audio.playAcousticCue(step.cue)
            }
            guard let self, !Task.isCancelled else { return }
            self.audioSequenceTask = nil
        }
    }

    private func clearReactionState() {
        activeReaction = nil
        activeReactionItem = nil
        reactionMotionPhase = 0
        isUmbrellaFlippedInWind = false
    }

    private func cancelOutdoorTasks() {
        doorTransitionTask?.cancel()
        doorTransitionTask = nil
        outdoorArrivalTask?.cancel()
        outdoorArrivalTask = nil
        outdoorHotspotTask?.cancel()
        outdoorHotspotTask = nil
    }

    private func cancelPendingTasks() {
        windowTask?.cancel()
        windowTask = nil
        reactionTask?.cancel()
        reactionTask = nil
        buddyWaveTask?.cancel()
        buddyWaveTask = nil
        audioSequenceTask?.cancel()
        audioSequenceTask = nil
        cancelOutdoorTasks()
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        draggingItem = nil
        dragOffset = .zero
        isWindowAnimating = false
        isBuddyWaving = false
        activeOutdoorHotspot = nil
        outdoorBuddyAnimation = nil
        clearReactionState()

        // Settle deterministically if paused mid-door-transition.
        if isDoorTransitioning {
            isDoorTransitioning = false
            sceneMode = .outdoor
            isOutdoorArriving = false
        } else {
            isOutdoorArriving = false
        }

        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelPendingTasks()
        currentRound = .rain
        cycleIndex = 1
        sceneMode = .indoor
        wornItems = [:]
        draggingItem = nil
        dragOffset = .zero
        isWindowAnimating = false
        isBuddyWaving = false
        isDoorTransitioning = false
        isOutdoorArriving = false
        activeOutdoorHotspot = nil
        outdoorBuddyAnimation = nil
        outdoorDiscoveryStep = 0
        clearReactionState()
        context.audio.stopAllForCurrentGame()
    }

    public func onExit() {
        isPaused = true
        cancelPendingTasks()
        draggingItem = nil
        dragOffset = .zero
        isWindowAnimating = false
        isBuddyWaving = false
        isDoorTransitioning = false
        isOutdoorArriving = false
        activeOutdoorHotspot = nil
        outdoorBuddyAnimation = nil
        clearReactionState()
        context.audio.stopAllForCurrentGame()
    }
}
