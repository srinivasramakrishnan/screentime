import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct SquirrelTargetFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if next != .zero {
            value = next
        }
    }
}

struct ForestFriendsView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: ForestFriendsController

    @State private var squirrelTargetFrame: CGRect = .zero
    @State private var dragOffsets: [Int: CGSize] = [:]
    @State private var isHoveringBasket = false

    private static let clearingSpaceName = "forestFriendsClearing"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let topClearance: CGFloat = isRegular ? 88 : (isLandscape ? 64 : 76)
        let bottomBuffer: CGFloat = isRegular ? 32 : (isLandscape ? 16 : 24)
        let horizontalPadding: CGFloat = isRegular ? 40 : (isLandscape ? 24 : 18)
        let habitatSize: CGFloat = isRegular ? 132 : (isLandscape ? 92 : 108)
        let acornVisualWidth: CGFloat = isRegular ? 52 : 44
        let acornVisualHeight: CGFloat = isRegular ? 60 : 54
        let acornHitTarget: CGFloat = isRegular ? 72 : 64
        let skyToggleSize: CGFloat = isRegular ? 84 : 68
        let snapTolerance: CGFloat = isRegular ? 44 : ForestFriendsController.acornSnapTolerance

        let skyTransitionAnimation: Animation = reduceMotion
            ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
            : .easeInOut(duration: 0.50)

        ZStack {
            // Layer 1: Canopy sky wash + canvas (cross-dissolves smoothly to Dim-Cabin Twilight)
            VStack(spacing: 0) {
                (controller.isTwilight
                    ? CalmColors.accentDustySkyTint.darkColor
                    : CalmColors.accentSageTint.color)
                    .frame(height: metrics.stageSize.height * 0.38)
                (controller.isTwilight
                    ? CalmColors.canvasPrimary.darkColor
                    : CalmColors.canvasPrimary.color)
            }
            .ignoresSafeArea()
            .animation(skyTransitionAnimation, value: controller.isTwilight)

            // Layer 2 & 3: Soft woodland ridge + mossy clearing path
            GeometryReader { geo in
                Ellipse()
                    .fill(
                        controller.isTwilight
                            ? CalmColors.accentSageTint.darkColor
                            : CalmColors.accentSage.color.opacity(0.26)
                    )
                    .frame(width: geo.size.width * 1.45, height: geo.size.height * 0.44)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.48)

                RoundedRectangle(cornerRadius: 44, style: .continuous)
                    .fill(
                        controller.isTwilight
                            ? CalmColors.surfaceSubtle.darkColor.opacity(0.85)
                            : CalmColors.surfaceSubtle.color.opacity(0.75)
                    )
                    .frame(width: geo.size.width * 0.90, height: geo.size.height * 0.25)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.83)
            }
            .ignoresSafeArea()
            .animation(skyTransitionAnimation, value: controller.isTwilight)

            // Twilight tap-only calm fireflies (100% static until tapped — zero idle pulsing!)
            if controller.isTwilight {
                GeometryReader { geo in
                    let positions: [CGPoint] = [
                        CGPoint(x: geo.size.width * 0.20, y: geo.size.height * 0.28),
                        CGPoint(x: geo.size.width * 0.52, y: geo.size.height * 0.22),
                        CGPoint(x: geo.size.width * 0.82, y: geo.size.height * 0.34)
                    ]
                    ForEach(ForestFriendsController.fireflyIDs, id: \.self) { fireflyID in
                        fireflyButton(id: fireflyID)
                            .position(positions[fireflyID])
                    }
                }
                .transition(.opacity)
                .animation(skyTransitionAnimation, value: controller.isTwilight)
            }

            // Interactive woodland clearing (<= 960pt centered on iPad)
            VStack(spacing: isRegular ? 26 : (isLandscape ? 10 : 16)) {
                if isLandscape || isRegular {
                    // Wide posture: 3 upper habitats (Bear Oak Hollow, Owl Pine Tree, Deer Mossy Boulder)
                    HStack(alignment: .bottom, spacing: isRegular ? 44 : 24) {
                        bearOakButton(size: habitatSize)
                        owlPineButton(size: habitatSize * 1.12)
                        deerBoulderButton(size: habitatSize)
                    }

                    // Lower clearing: Fox Fern Bush + Squirrel Woven Basket + 3 Chunky Draggable Acorns
                    HStack(alignment: .bottom, spacing: isRegular ? 36 : 20) {
                        foxFernButton(size: habitatSize)
                        squirrelAcornStation(
                            size: habitatSize,
                            acornVisualWidth: acornVisualWidth,
                            acornVisualHeight: acornVisualHeight,
                            acornHitTarget: acornHitTarget,
                            snapTolerance: snapTolerance
                        )
                    }
                } else {
                    // iPhone Portrait: calm balanced clearing
                    HStack(alignment: .bottom, spacing: 24) {
                        bearOakButton(size: habitatSize)
                        owlPineButton(size: habitatSize * 1.08)
                    }

                    HStack(alignment: .bottom, spacing: 24) {
                        foxFernButton(size: habitatSize)
                        deerBoulderButton(size: habitatSize)
                    }

                    squirrelAcornStation(
                        size: habitatSize,
                        acornVisualWidth: acornVisualWidth,
                        acornVisualHeight: acornVisualHeight,
                        acornHitTarget: acornHitTarget,
                        snapTolerance: snapTolerance
                    )
                }
            }
            .frame(maxWidth: CalmSpacing.iPadMaxContentWidth)
            .padding(.horizontal, horizontalPadding)
            .padding(.top, topClearance)
            .padding(.bottom, bottomBuffer)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            // Upper-right Sun ↔ Moon Sky Toggle (clear of top-leading Back button & top-center wind-down moon)
            VStack {
                HStack {
                    Spacer()
                    skyToggleButton(size: skyToggleSize)
                }
                Spacer()
            }
            .padding(.top, isRegular ? 20 : 12)
            .padding(.trailing, horizontalPadding)
        }
        .coordinateSpace(name: Self.clearingSpaceName)
        .onPreferenceChange(SquirrelTargetFramePreferenceKey.self) { frame in
            squirrelTargetFrame = frame
        }
        .onChange(of: controller.draggingAcornID) { _, activeID in
            if activeID == nil {
                dragOffsets.removeAll()
                isHoveringBasket = false
            }
        }
    }

    // MARK: - Sun ↔ Moon Sky Toggle

    private func skyToggleButton(size: CGFloat) -> some View {
        Button {
            controller.toggleSkyMode()
        } label: {
            SunMoonSkyToggleIllustration(
                isTwilight: controller.isTwilight,
                reduceMotion: reduceMotion
            )
            .frame(width: size * 0.78, height: size * 0.78)
            .frame(minWidth: size, minHeight: size)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            controller.isTwilight
                ? "Crescent moon in twilight sky. Tap for morning daylight."
                : "Warm sun in morning sky. Tap for cozy twilight."
        )
        .accessibilityIdentifier("forestFriends.skyToggle")
    }

    // MARK: - Peek-a-Boo Woodland Habitats

    private func owlPineButton(size: CGFloat) -> some View {
        let minTarget = max(size, metrics.minimumControlSize)
        return Button {
            controller.tapOwl()
        } label: {
            ZStack {
                if controller.isOwlAwake {
                    Circle()
                        .fill(CalmColors.feedbackGentle.color.opacity(0.14))
                        .frame(width: size * 1.10, height: size * 1.10)
                        .transition(.opacity)
                }
                OwlPineTreeIllustration(
                    isAwake: controller.isOwlAwake,
                    isSpreadingWings: controller.isOwlSpreadingWings,
                    isTwilight: controller.isTwilight,
                    reduceMotion: reduceMotion
                )
                .frame(width: size, height: size * 1.06)
            }
            .frame(minWidth: minTarget, minHeight: minTarget)
            .contentShape(Rectangle())
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isOwlAwake)
            .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: controller.isOwlSpreadingWings)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isTwilight)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            controller.isTwilight
                ? "Wide-awake owl in pine tree"
                : (controller.isOwlAwake ? "Sleepy owl blinking in pine tree" : "Sleepy owl resting in pine tree")
        )
        .accessibilityIdentifier("forestFriends.owl")
    }

    private func foxFernButton(size: CGFloat) -> some View {
        let minTarget = max(size, metrics.minimumControlSize)
        return Button {
            controller.tapFoxBush()
        } label: {
            ZStack {
                if controller.isFoxRevealed && !controller.isTwilight {
                    Circle()
                        .fill(CalmColors.feedbackGentle.color.opacity(0.12))
                        .frame(width: size * 1.10, height: size * 1.10)
                        .transition(.opacity)
                }
                FoxFernBushIllustration(
                    isRevealed: controller.isFoxRevealed,
                    isTwitching: controller.isFoxTwitching,
                    isTwilight: controller.isTwilight,
                    reduceMotion: reduceMotion
                )
                .frame(width: size, height: size * 0.92)
            }
            .frame(minWidth: minTarget, minHeight: minTarget)
            .contentShape(Rectangle())
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isFoxRevealed)
            .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: controller.isFoxTwitching)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isTwilight)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            controller.isTwilight
                ? "Fox curled up asleep beside ferns"
                : (controller.isFoxRevealed ? "Friendly fox peeking from ferns" : "Bushy fox tail peeking behind ferns")
        )
        .accessibilityIdentifier("forestFriends.fox")
    }

    private func bearOakButton(size: CGFloat) -> some View {
        let minTarget = max(size, metrics.minimumControlSize)
        return Button {
            controller.tapBearTrunk()
        } label: {
            ZStack {
                if controller.isBearRevealed && !controller.isTwilight {
                    Circle()
                        .fill(CalmColors.feedbackGentle.color.opacity(0.12))
                        .frame(width: size * 1.10, height: size * 1.10)
                        .transition(.opacity)
                }
                BearOakHollowIllustration(
                    isRevealed: controller.isBearRevealed,
                    isWaving: controller.isBearWaving,
                    isTwilight: controller.isTwilight,
                    reduceMotion: reduceMotion
                )
                .frame(width: size, height: size * 0.98)
            }
            .frame(minWidth: minTarget, minHeight: minTarget)
            .contentShape(Rectangle())
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isBearRevealed)
            .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: controller.isBearWaving)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isTwilight)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            controller.isTwilight
                ? "Bear sleeping inside oak tree hollow"
                : (controller.isBearRevealed ? "Friendly bear peeking from oak tree hollow" : "Bear ears and paws peeking from oak tree hollow")
        )
        .accessibilityIdentifier("forestFriends.bear")
    }

    private func deerBoulderButton(size: CGFloat) -> some View {
        let minTarget = max(size, metrics.minimumControlSize)
        return Button {
            controller.tapDeerRock()
        } label: {
            ZStack {
                if controller.isDeerRevealed && !controller.isTwilight {
                    Circle()
                        .fill(CalmColors.feedbackGentle.color.opacity(0.12))
                        .frame(width: size * 1.10, height: size * 1.10)
                        .transition(.opacity)
                }
                DeerMossyBoulderIllustration(
                    isRevealed: controller.isDeerRevealed,
                    isBowing: controller.isDeerBowing,
                    isTwilight: controller.isTwilight,
                    reduceMotion: reduceMotion
                )
                .frame(width: size, height: size * 0.96)
            }
            .frame(minWidth: minTarget, minHeight: minTarget)
            .contentShape(Rectangle())
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isDeerRevealed)
            .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: controller.isDeerBowing)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isTwilight)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            controller.isTwilight
                ? "Deer resting asleep beside mossy boulder"
                : (controller.isDeerRevealed ? "Gentle deer beside mossy boulder" : "Deer antlers and ear peeking above mossy boulder")
        )
        .accessibilityIdentifier("forestFriends.deer")
    }

    // MARK: - Chunky Draggable & Tappable Acorn Foraging Station

    private func squirrelAcornStation(
        size: CGFloat,
        acornVisualWidth: CGFloat,
        acornVisualHeight: CGFloat,
        acornHitTarget: CGFloat,
        snapTolerance: CGFloat
    ) -> some View {
        HStack(alignment: .bottom, spacing: metrics.layoutClass == .regular ? 18 : 10) {
            // Squirrel + woven basket (manual reset tap when all 3 acorns are collected)
            Button {
                controller.tapSquirrelOrBasket()
            } label: {
                ZStack {
                    if controller.allAcornsCollected && !controller.isTwilight {
                        Circle()
                            .fill(CalmColors.feedbackGentle.color.opacity(0.14))
                            .frame(width: size * 1.06, height: size * 1.06)
                            .transition(.opacity)
                    }

                    SquirrelBasketIllustration(
                        collectedCount: controller.collectedAcorns.count,
                        isNibbling: controller.isSquirrelNibbling,
                        isTwilight: controller.isTwilight,
                        isDropTargetHighlighted: isHoveringBasket,
                        reduceMotion: reduceMotion
                    )
                    .frame(width: size * 1.06, height: size * 0.88)
                }
                .frame(
                    minWidth: max(size * 1.06, metrics.minimumControlSize),
                    minHeight: max(size * 0.88, metrics.minimumControlSize)
                )
                .contentShape(Rectangle())
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: SquirrelTargetFramePreferenceKey.self,
                            value: geo.frame(in: .named(Self.clearingSpaceName))
                        )
                    }
                )
                .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: controller.isSquirrelNibbling)
                .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.collectedAcorns.count)
                .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isTwilight)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                controller.isTwilight
                    ? "Squirrel curled up asleep beside acorn basket"
                    : (controller.allAcornsCollected
                        ? "Squirrel with full acorn basket. Tap to drop three fresh acorns."
                        : "Squirrel with woven acorn basket, \(controller.collectedAcorns.count) of 3 acorns")
            )
            .accessibilityIdentifier("forestFriends.squirrelBasket")

            // 3 Chunky Draggable & Tappable Acorns (>= 52-60pt visual, >= 64-72pt hitbox)
            HStack(spacing: metrics.layoutClass == .regular ? 14 : 6) {
                ForEach(ForestFriendsController.acornIDs, id: \.self) { acornID in
                    draggableAcornView(
                        acornID: acornID,
                        visualWidth: acornVisualWidth,
                        visualHeight: acornVisualHeight,
                        hitTarget: acornHitTarget,
                        snapTolerance: snapTolerance
                    )
                }
            }
            .opacity(controller.isTwilight ? 0.55 : 1.0)
        }
    }

    private func draggableAcornView(
        acornID: Int,
        visualWidth: CGFloat,
        visualHeight: CGFloat,
        hitTarget: CGFloat,
        snapTolerance: CGFloat
    ) -> some View {
        let isCollected = controller.collectedAcorns.contains(acornID)
        let isDragging = controller.draggingAcornID == acornID
        let offset = dragOffsets[acornID] ?? .zero
        let isInteractive = !isCollected && !controller.isTwilight

        return Button {
            controller.tapAcorn(id: acornID)
        } label: {
            ChunkyAcornIllustration()
                .frame(width: visualWidth, height: visualHeight)
                .scaleEffect(isDragging && !reduceMotion ? 1.08 : 1.0)
                .opacity(isCollected ? 0.0 : 1.0)
                .offset(
                    x: reduceMotion ? 0 : offset.width,
                    y: reduceMotion ? 0 : (isCollected ? -16 : offset.height)
                )
                .frame(minWidth: hitTarget, minHeight: hitTarget)
                .contentShape(Rectangle())
                .animation(
                    isDragging ? nil : CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: offset
                )
                .animation(
                    CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: isCollected
                )
                .animation(
                    CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion),
                    value: isDragging
                )
        }
        .buttonStyle(.plain)
        .disabled(!isInteractive)
        .zIndex(isDragging ? 10 : 0)
        .simultaneousGesture(
            DragGesture(minimumDistance: 12, coordinateSpace: .named(Self.clearingSpaceName))
                .onChanged { value in
                    guard isInteractive else { return }
                    if controller.draggingAcornID != acornID {
                        controller.beginDraggingAcorn(id: acornID)
                    }
                    dragOffsets[acornID] = value.translation
                    isHoveringBasket = isLocationWithinBasket(value.location, snapTolerance: snapTolerance)
                }
                .onEnded { value in
                    guard controller.draggingAcornID == acornID else { return }
                    let hitBasket = isLocationWithinBasket(value.location, snapTolerance: snapTolerance)
                    isHoveringBasket = false
                    dragOffsets[acornID] = .zero
                    controller.endDraggingAcorn(id: acornID, withinBasketTarget: hitBasket)
                }
        )
        .accessibilityLabel("Chunky wooden acorn \(acornID + 1)")
        .accessibilityIdentifier("forestFriends.acorn.\(acornID)")
    }

    private func isLocationWithinBasket(_ point: CGPoint, snapTolerance: CGFloat) -> Bool {
        guard squirrelTargetFrame != .zero else { return false }
        return squirrelTargetFrame.insetBy(dx: -snapTolerance, dy: -snapTolerance).contains(point)
    }

    // MARK: - Twilight Tap-Only Firefly

    private func fireflyButton(id: Int) -> some View {
        let isGlowing = controller.glowingFireflies.contains(id)
        return Button {
            controller.tapFirefly(id: id)
        } label: {
            CalmFireflyIllustration(isGlowing: isGlowing, reduceMotion: reduceMotion)
                .frame(minWidth: metrics.minimumControlSize, minHeight: metrics.minimumControlSize)
                .contentShape(Rectangle())
                .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: isGlowing)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isGlowing ? "Glowing calm firefly \(id + 1)" : "Resting calm firefly \(id + 1)")
        .accessibilityIdentifier("forestFriends.firefly.\(id)")
    }
}
