import CoreDesignSystem
import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import PathLetterTracer

@MainActor
final class PathLetterTracerTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: PathLetterTracerController!

    private let iPhoneMat = CGSize(width: 340, height: 340)
    private let iPadMat = CGSize(width: 680, height: 540)

    private static let fastTimings = PathLetterTracerTimings(
        loopArcDurationNs: 16_000_000,
        bloomStartDelayNs: 4_000_000,
        petalFloatStartDelayNs: 8_000_000,
        phonemeDelayNs: 10_000_000,
        totalSettleDurationNs: 28_000_000,
        nodDurationNs: 10_000_000,
        replayResetDurationNs: 8_000_000
    )

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.pathlettertracer.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "path-letter-tracer", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = PathLetterTracerController(
            context: context,
            resourceBundle: nil,
            timings: Self.fastTimings
        )
    }

    override func tearDown() {
        controller.onExit()
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testModuleDescriptorMetadata() {
        let module = PathLetterTracerModule()
        XCTAssertEqual(module.descriptor.id, "path-letter-tracer")
        XCTAssertEqual(module.descriptor.title, "Path Tracer")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Path & Letter Tracer")
        XCTAssertEqual(module.descriptor.tileTint, .sage)
        XCTAssertEqual(module.descriptor.tileArtworkName, "path-letter-tracer-tile")
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.spatialAndFineMotor, .causeAndEffect, .calmImagination]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
    }

    func testCatalogContainsSixPreWritingAndSixEarlyLettersWithValidSampling() {
        XCTAssertEqual(TracerPathCatalog.preWritingPaths.count, 6)
        XCTAssertEqual(TracerPathCatalog.earlyLetterPaths.count, 6)
        XCTAssertEqual(TracerPathCatalog.allPaths.count, 12)

        for path in TracerPathCatalog.allPaths {
            XCTAssertGreaterThanOrEqual(path.samples.count, 24, "Path \(path.id) should have dense samples")
            XCTAssertGreaterThan(path.totalLength, 0.2, "Path \(path.id) length should be non-trivial")

            let start = path.point(at: 0.0)
            let mid = path.point(at: 0.5)
            let end = path.point(at: 1.0)
            XCTAssertTrue((0.0...1.0).contains(start.x) && (0.0...1.0).contains(start.y))
            XCTAssertTrue((0.0...1.0).contains(mid.x) && (0.0...1.0).contains(mid.y))
            XCTAssertTrue((0.0...1.0).contains(end.x) && (0.0...1.0).contains(end.y))

            let angle = path.tangentAngle(at: 0.5)
            XCTAssertTrue(angle.isFinite, "Tangent angle for \(path.id) must be finite")
        }

        // Verify lowercase `a` uses single-story handwritten glyph `ɑ`
        let letterA = TracerPathCatalog.earlyLetterPaths.first { $0.id == "letter-a" }
        XCTAssertEqual(letterA?.letterAnchor?.glyph, "ɑ")

        // Verify Letter O has explicit ~24° angular gap between Start and End
        let letterO = TracerPathCatalog.earlyLetterPaths.first { $0.id == "letter-o" }!
        let oStart = letterO.point(at: 0.0)
        let oEnd = letterO.point(at: 1.0)
        let gapDistance = hypot(oEnd.x - oStart.x, oEnd.y - oStart.y)
        XCTAssertGreaterThan(gapDistance, 0.09, "Letter O must have a clearly visible ~24° angular gap")
    }

    func testMonotonicWindowPreventsSkippingClosedOrCurvedLetters() {
        for id in ["letter-o", "letter-s", "letter-a", "letter-m"] {
            let path = TracerPathCatalog.earlyLetterPaths.first { $0.id == id }!
            let endPt = path.pointInView(at: 1.0, size: iPhoneMat)

            // Trying to jump directly from 0.0 to 1.0 must either return nil or stay within window
            if let projected = path.project(
                point: endPt,
                in: iPhoneMat,
                fromProgress: 0.0,
                windowLength: PathLetterTracerController.forwardWindowLength,
                maxLateralDistance: PathLetterTracerController.iPhoneTargetCorridorRadius
            ) {
                XCTAssertLessThanOrEqual(
                    projected,
                    PathLetterTracerController.forwardWindowLength + 0.001,
                    "Path \(id) must never skip past monotonic window"
                )
            }
        }
    }

    func testSpiralCorridorClampPreventsRingJumpingAndOpenPathsStayForgiving() {
        let straight = TracerPathCatalog.preWritingPaths.first { $0.id == "gentle-straight" }!
        let spiral = TracerPathCatalog.preWritingPaths.first { $0.id == "garden-spiral" }!

        let straightCorridorIPhone = straight.effectiveCorridorRadius(
            forMatSize: iPhoneMat,
            targetRadius: PathLetterTracerController.iPhoneTargetCorridorRadius
        )
        let straightCorridorIPad = straight.effectiveCorridorRadius(
            forMatSize: iPadMat,
            targetRadius: PathLetterTracerController.iPadTargetCorridorRadius
        )
        XCTAssertEqual(straightCorridorIPhone, 56, accuracy: 0.01)
        XCTAssertEqual(straightCorridorIPad, 64, accuracy: 0.01)

        let spiralCorridorIPhone = spiral.effectiveCorridorRadius(
            forMatSize: iPhoneMat,
            targetRadius: PathLetterTracerController.iPhoneTargetCorridorRadius
        )
        XCTAssertLessThan(
            spiralCorridorIPhone,
            PathLetterTracerController.iPhoneTargetCorridorRadius,
            "Spiral corridor must clamp below target radius on compact iPhone mats to avoid ring jumping"
        )
    }

    func testLiftToPausePreservesExactProgress() {
        let startPt = controller.currentPath.pointInView(at: 0.0, size: iPhoneMat)
        XCTAssertTrue(controller.beginTrace(at: startPt, matSize: iPhoneMat, isRegular: false))

        // Drag monotonically forward to ~0.42
        for step: CGFloat in [0.10, 0.18, 0.26, 0.34, 0.42] {
            let pt = controller.currentPath.pointInView(at: step, size: iPhoneMat)
            controller.updateTrace(to: pt, matSize: iPhoneMat, isRegular: false)
        }
        let progressBeforeLift = controller.currentProgress
        XCTAssertGreaterThan(progressBeforeLift, 0.35)
        XCTAssertLessThan(progressBeforeLift, 0.50)

        // Lift finger -> exact progress preserved, zero reset
        controller.endTrace()
        XCTAssertFalse(controller.isDraggingGuide)
        XCTAssertEqual(controller.currentProgress, progressBeforeLift, accuracy: 0.0001)
    }

    func testCompletionSnapAt096TriggersLoopArcBloomAndSettlesOnce() async throws {
        let startPt = controller.currentPath.pointInView(at: 0.0, size: iPhoneMat)
        XCTAssertTrue(controller.beginTrace(at: startPt, matSize: iPhoneMat, isRegular: false))

        for step in stride(from: CGFloat(0.10), through: 0.90, by: 0.10) {
            let pt = controller.currentPath.pointInView(at: step, size: iPhoneMat)
            controller.updateTrace(to: pt, matSize: iPhoneMat, isRegular: false)
        }
        XCTAssertEqual(controller.completionPhase, .tracing)

        // Cross >= 0.96 -> snaps cleanly to 1.0 and triggers completion once
        let snapPt = controller.currentPath.pointInView(at: 0.97, size: iPhoneMat)
        controller.updateTrace(to: snapPt, matSize: iPhoneMat, isRegular: false)
        XCTAssertEqual(controller.currentProgress, 1.0, accuracy: 0.0001)
        XCTAssertEqual(controller.completionPhase, .loopArc)
        XCTAssertTrue(controller.isLoopArcActive)
        XCTAssertEqual(controller.completedPathsCount, 1)
        XCTAssertTrue(audio.playedCues.contains(.boardCompleteChime))

        // Extra drag updates after completion must not increment completedPathsCount
        controller.updateTrace(to: snapPt, matSize: iPhoneMat, isRegular: false)
        XCTAssertEqual(controller.completedPathsCount, 1)

        try await Task.sleep(nanoseconds: 60_000_000)

        XCTAssertEqual(controller.completionPhase, .completed)
        XCTAssertFalse(controller.isLoopArcActive)
        XCTAssertTrue(controller.isBlooming)
        XCTAssertFalse(controller.showFloatingPetals)
        XCTAssertTrue(controller.isReadyForNext)

        // Tapping Start Medallion replays current path immediately
        controller.tapStartMedallion()
        XCTAssertEqual(controller.currentProgress, 0.0, accuracy: 0.0001)
        XCTAssertEqual(controller.completionPhase, .tracing)
        XCTAssertFalse(controller.isBlooming)
    }

    func testGuideSwapAndTrailTogglePreserveProgress() {
        let step1 = controller.currentPath.pointInView(at: 0.15, size: iPhoneMat)
        XCTAssertTrue(controller.tapTrack(at: step1, matSize: iPhoneMat, isRegular: false))
        let savedProgress = controller.currentProgress
        XCTAssertGreaterThan(savedProgress, 0.10)

        let initialGuide = controller.activeGuide
        XCTAssertEqual(initialGuide, .bee)
        XCTAssertEqual(initialGuide.pentatonicScale.first, .marimbaE4)
        XCTAssertEqual(initialGuide.pentatonicScale.last, .marimbaE5)

        controller.cycleGuide()
        XCTAssertEqual(controller.activeGuide, .snail)
        XCTAssertEqual(controller.activeGuide.pentatonicScale.first, .marimbaC4)
        XCTAssertEqual(controller.activeGuide.pentatonicScale.last, .marimbaC5)
        XCTAssertEqual(audio.playedCues.last, .marimbaC4)
        XCTAssertEqual(controller.currentProgress, savedProgress, accuracy: 0.0001)

        controller.cycleGuide()
        XCTAssertEqual(controller.activeGuide, .ladybug)
        XCTAssertEqual(controller.activeGuide.pentatonicScale.first, .marimbaD4)
        XCTAssertEqual(controller.activeGuide.pentatonicScale.last, .marimbaD5)
        XCTAssertEqual(audio.playedCues.last, .marimbaD4)
        XCTAssertEqual(controller.currentProgress, savedProgress, accuracy: 0.0001)

        XCTAssertEqual(controller.trailMode, .ribbon)
        controller.toggleTrailMode()
        XCTAssertEqual(controller.trailMode, .blossom)
        XCTAssertEqual(controller.currentProgress, savedProgress, accuracy: 0.0001)
    }

    func testLifecyclePausePreservesProgressAndCancelsTasks() {
        controller.onEnter()
        XCTAssertFalse(controller.isPaused)

        let stepPt = controller.currentPath.pointInView(at: 0.16, size: iPhoneMat)
        XCTAssertTrue(controller.tapTrack(at: stepPt, matSize: iPhoneMat, isRegular: false))
        let savedProgress = controller.currentProgress
        controller.tapDestination()
        XCTAssertTrue(controller.hasPendingTasks)

        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertEqual(controller.currentProgress, savedProgress, accuracy: 0.0001)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        controller.onResume()
        XCTAssertFalse(controller.isPaused)
        XCTAssertEqual(controller.currentProgress, savedProgress, accuracy: 0.0001)

        controller.onReset()
        XCTAssertEqual(controller.pathSet, .preWriting)
        XCTAssertEqual(controller.pathIndexInSet, 0)
        XCTAssertEqual(controller.currentProgress, 0.0, accuracy: 0.0001)

        controller.onExit()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 2)
    }

    func testMutedParityAndStorageIsolation() async throws {
        audio.masterMode = .muted
        let siblingStorage = MiniGameStorage(gameID: "color-mixing-cauldron", userDefaults: defaults)
        siblingStorage.set("intact", forKey: "sentinel")

        controller.togglePathSet()
        XCTAssertEqual(controller.pathSet, .earlyLetters)

        let startPt = controller.currentPath.pointInView(at: 0.0, size: iPhoneMat)
        XCTAssertTrue(controller.beginTrace(at: startPt, matSize: iPhoneMat, isRegular: false))
        for step in stride(from: CGFloat(0.10), through: 1.0, by: 0.10) {
            let pt = controller.currentPath.pointInView(at: step, size: iPhoneMat)
            controller.updateTrace(to: pt, matSize: iPhoneMat, isRegular: false)
        }
        try await Task.sleep(nanoseconds: 60_000_000)

        XCTAssertEqual(controller.completionPhase, .completed)
        XCTAssertTrue(controller.isBlooming)
        XCTAssertTrue(audio.playedCues.isEmpty)
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "intact")
    }

    func testAllTwelvePathsAreContinuousWithZeroTeleportJumps() {
        for path in TracerPathCatalog.allPaths {
            for i in 1..<path.samples.count {
                let prev = path.samples[i - 1]
                let curr = path.samples[i]
                let step = hypot(curr.x - prev.x, curr.y - prev.y)
                XCTAssertLessThan(
                    step,
                    0.05,
                    "Path \(path.id) has discontinuous jump (\(step)) between sample \(i - 1) and \(i)"
                )
            }
        }
    }

    func testTapAheadStepBoundaryAndBackwardRejection() {
        // Jump too far ahead (0.50 > 0.18 max step, beyond corridor) -> rejected
        let farAhead = controller.currentPath.pointInView(at: 0.50, size: iPhoneMat)
        XCTAssertFalse(controller.tapTrack(at: farAhead, matSize: iPhoneMat, isRegular: false))
        XCTAssertEqual(controller.currentProgress, 0.0, accuracy: 0.0001)

        // Tap within <= 0.18 -> accepted
        let withinStep = controller.currentPath.pointInView(at: 0.16, size: iPhoneMat)
        XCTAssertTrue(controller.tapTrack(at: withinStep, matSize: iPhoneMat, isRegular: false))
        let advanced = controller.currentProgress
        XCTAssertGreaterThan(advanced, 0.12)
        XCTAssertLessThanOrEqual(advanced, PathLetterTracerController.tapAheadMaxStep + 0.001)

        // Tap backward (0.04 < advanced) -> rejected, progress preserved
        let backward = controller.currentPath.pointInView(at: 0.04, size: iPhoneMat)
        XCTAssertFalse(controller.tapTrack(at: backward, matSize: iPhoneMat, isRegular: false))
        XCTAssertEqual(controller.currentProgress, advanced, accuracy: 0.0001)
    }

    func testTapNextPathGuardAndWrapAround() async throws {
        // Pre-completion guard: must stay on index 0
        controller.tapNextPath()
        XCTAssertEqual(controller.pathIndexInSet, 0)

        // Jump to index 5 (last path in pre-writing set)
        controller.selectPath(set: .preWriting, index: 5)
        XCTAssertEqual(controller.pathIndexInSet, 5)

        // Complete path #5 monotonically
        let startPt = controller.currentPath.pointInView(at: 0.0, size: iPhoneMat)
        XCTAssertTrue(controller.beginTrace(at: startPt, matSize: iPhoneMat, isRegular: false))
        for step in stride(from: CGFloat(0.08), through: 1.0, by: 0.08) {
            let pt = controller.currentPath.pointInView(at: step, size: iPhoneMat)
            controller.updateTrace(to: pt, matSize: iPhoneMat, isRegular: false)
        }
        let endPt = controller.currentPath.pointInView(at: 1.0, size: iPhoneMat)
        controller.updateTrace(to: endPt, matSize: iPhoneMat, isRegular: false)
        try await Task.sleep(nanoseconds: 60_000_000)

        XCTAssertEqual(controller.completionPhase, .completed)
        controller.tapNextPath()
        XCTAssertEqual(controller.pathIndexInSet, 0, "tapNextPath must wrap around cleanly from index 5 to 0")
    }

    func testEffectiveCorridorRadiusAcrossAllTwelvePaths() {
        for path in TracerPathCatalog.allPaths {
            let rPhone = path.effectiveCorridorRadius(
                forMatSize: iPhoneMat,
                targetRadius: PathLetterTracerController.iPhoneTargetCorridorRadius
            )
            let rPad = path.effectiveCorridorRadius(
                forMatSize: iPadMat,
                targetRadius: PathLetterTracerController.iPadTargetCorridorRadius
            )
            XCTAssertTrue(rPhone.isFinite && rPhone >= 16 && rPhone <= PathLetterTracerController.iPhoneTargetCorridorRadius)
            XCTAssertTrue(rPad.isFinite && rPad >= 16 && rPad <= PathLetterTracerController.iPadTargetCorridorRadius)
            if path.id == "garden-spiral" {
                XCTAssertLessThan(rPhone, PathLetterTracerController.iPhoneTargetCorridorRadius)
            }
        }
    }
}

@MainActor
private final class MockCalmAudioService: CalmAudioService {
    var masterMode: MasterAudioMode = .normalSoft
    var playedCues: [CalmAcousticCue] = []
    var stopAllCallCount = 0

    func playLocalSound(named resourceName: String, extension ext: String, in bundle: Bundle, volume: Float) {}

    func playAcousticCue(_ cue: CalmAcousticCue) {
        guard masterMode != .muted else { return }
        playedCues.append(cue)
    }

    func fadeOutAndStop(duration: TimeInterval) {
        stopAllCallCount += 1
    }

    func stopAllForCurrentGame() {
        stopAllCallCount += 1
    }
}

@MainActor
private final class MockCalmHapticService: CalmHapticService {
    var impactCount = 0
    func playSoftImpact(intensity: CGFloat) {
        impactCount += 1
    }
}
