import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct ActiveSlotFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if !next.isEmpty {
            value = next
        }
    }
}

private struct TrayBeadOriginPreferenceKey: PreferenceKey {
    static var defaultValue: [Int: CGPoint] = [:]
    static func reduce(value: inout [Int: CGPoint], nextValue: () -> [Int: CGPoint]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct CaterpillarPatternTrainView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: CaterpillarPatternTrainController

    @State private var activeSlotFrame: CGRect = .zero
    @State private var trayBeadOrigins: [Int: CGPoint] = [:]

    private let stageSpaceName = "caterpillarPatternTrain.stageSpace"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let topClearance: CGFloat = isRegular ? 84 : (isLandscape ? 64 : 74)
        let bottomBuffer: CGFloat = isRegular ? 32 : (isLandscape ? 16 : 24)
        let horizontalPadding: CGFloat = isRegular ? 36 : (isLandscape ? 24 : 20)
        let snapMargin: CGFloat = isRegular ? 68 : CaterpillarPatternTrainController.minimumSnapRadius

        ZStack {
            // Layer 1: Soft paper/meadow backdrop (canvasPrimary + accentSageTint upper wash)
            VStack(spacing: 0) {
                CalmColors.accentSageTint.color.opacity(0.65)
                    .frame(height: metrics.stageSize.height * 0.44)
                CalmColors.canvasPrimary.color
            }
            .ignoresSafeArea()

            // Main adaptive Montessori stage
            VStack(spacing: isRegular ? 28 : (isLandscape ? 18 : 24)) {
                caterpillarRailStage(
                    isRegular: isRegular,
                    isLandscape: isLandscape
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                lowerTrayOrNextPanel(
                    isRegular: isRegular,
                    isLandscape: isLandscape,
                    snapMargin: snapMargin
                )
            }
            .frame(maxWidth: CalmSpacing.iPadMaxContentWidth)
            .padding(.horizontal, horizontalPadding)
            .padding(.top, topClearance)
            .padding(.bottom, bottomBuffer)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .coordinateSpace(name: stageSpaceName)
            .onPreferenceChange(ActiveSlotFramePreferenceKey.self) { frame in
                activeSlotFrame = frame
            }
            .onPreferenceChange(TrayBeadOriginPreferenceKey.self) { origins in
                trayBeadOrigins = origins
            }
            .onChange(of: controller.currentRound) { _, _ in
                trayBeadOrigins.removeAll()
                activeSlotFrame = .zero
            }
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.currentRound
            )
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.isRoundComplete
            )
        }
    }

    // MARK: - Mid Stage: Meadow Horizon, Twig Rail, Caterpillar Train & Payoffs

    private func caterpillarRailStage(isRegular: Bool, isLandscape: Bool) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            let totalBeads = controller.totalSegmentCount
            let isCompactPortrait = !isRegular && !isLandscape

            // Reserve extra leading clearance in iPhone Landscape so the head never touches the 80x80 Back safe corner.
            let leadingSafeMargin: CGFloat = isRegular ? 24 : (isLandscape ? 48 : 8)
            let stationSpace: CGFloat = isCompactPortrait ? 18 : (isRegular ? 104 : 74)
            let usableRailWidth = max(240, w - leadingSafeMargin - stationSpace)

            let beadDiameter: CGFloat = {
                let overlapFactor: CGFloat = 0.90
                let countFactor = 1.12 + CGFloat(totalBeads) * overlapFactor
                let fitted = usableRailWidth / countFactor
                if isRegular {
                    return min(max(fitted, 66), 84)
                } else if isLandscape {
                    return min(max(fitted, 52), 64)
                } else {
                    return min(max(fitted, 44), 54)
                }
            }()

            let segmentSpacing: CGFloat = -beadDiameter * 0.08
            let railY: CGFloat = h * 0.62
            let chugShiftX: CGFloat = {
                guard controller.isTrainChugged else { return 0 }
                if reduceMotion { return 0 }
                return isRegular ? 84 : (isLandscape ? 72 : 62)
            }()
            let butterflyLiftY: CGFloat = {
                guard controller.isButterflyUnfolded else { return 0 }
                return reduceMotion ? 0 : -20
            }()

            let stationSize: CGFloat = isRegular ? 84 : (isLandscape ? 64 : 58)
            let chugAnimation: Animation = reduceMotion
                ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                : .easeInOut(duration: 0.78)
            let butterflyAnimation: Animation = reduceMotion
                ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                : .easeInOut(duration: 0.60)
            let wheelAnimation: Animation = .easeInOut(duration: 0.25)

            ZStack {
                // Layer 2: Gentle rolling meadow hill (static, zero idle loops)
                meadowHillBackdrop(width: w, height: h, railY: railY)

                // Layer 3: Curved wooden twig-rail track with static leaf accents
                twigRailTrack(width: w, railY: railY, beadDiameter: beadDiameter)

                // Destination garden station prop on the right (Rounds 1, 3, 5)
                if case .gardenTrainChug(let station) = controller.currentRound.payoff {
                    let stationX: CGFloat = {
                        if isCompactPortrait {
                            // Keep station static in Reduce Motion so it purely cross-dissolves opacity;
                            // otherwise slide subtly into frame on Train Chug for generous travel.
                            return (reduceMotion || controller.isTrainChugged)
                                ? (w - stationSize * 0.44)
                                : (w + stationSize * 0.22)
                        }
                        return w - stationSize * 0.50
                    }()

                    GardenStationPropView(station: station, size: stationSize)
                        .position(x: stationX, y: railY - stationSize * 0.44)
                        .opacity(isCompactPortrait && !controller.isTrainChugged ? 0.35 : 1.0)
                        .animation(chugAnimation, value: controller.isTrainChugged)
                }

                // Center Stage: Caterpillar + Butterfly Wings group
                ZStack {
                    // Symmetrical painted-wood butterfly wings behind body (Rounds 2 & 4)
                    if case .butterflyUnfold = controller.currentRound.payoff {
                        let wingPair = controller.currentRound.butterflyWingPair
                        let wingSpanW = beadDiameter * CGFloat(totalBeads) * 0.72
                        let wingSpanH = beadDiameter * 2.55

                        PatternedButterflyWingsView(
                            primary: wingPair.primary,
                            secondary: wingPair.secondary,
                            spanWidth: wingSpanW,
                            spanHeight: wingSpanH,
                            isFluttering: controller.isPostCompletionGreeting,
                            reduceMotion: reduceMotion
                        )
                        .scaleEffect(
                            x: controller.isButterflyUnfolded ? 1.0 : (reduceMotion ? 1.0 : 0.18),
                            y: controller.isButterflyUnfolded ? 1.0 : (reduceMotion ? 1.0 : 0.25)
                        )
                        .opacity(controller.isButterflyUnfolded ? 1.0 : 0.0)
                        .animation(butterflyAnimation, value: controller.isButterflyUnfolded)
                        .animation(
                            reduceMotion
                                ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                                : .easeInOut(duration: 0.42),
                            value: controller.isPostCompletionGreeting
                        )
                    }

                    // Horizontal caterpillar chain (Head + Filled Segments + Missing Tail Slots)
                    HStack(alignment: .bottom, spacing: segmentSpacing) {
                        caterpillarHeadButton(
                            beadDiameter: beadDiameter,
                            isRegular: isRegular,
                            wheelAnimation: wheelAnimation
                        )

                        // Filled body segments (prompt + placed tail beads)
                        ForEach(Array(controller.allFilledSegments.enumerated()), id: \.offset) { index, kind in
                            filledSegmentButton(
                                index: index,
                                kind: kind,
                                beadDiameter: beadDiameter,
                                isRegular: isRegular,
                                wheelAnimation: wheelAnimation
                            )
                        }

                        // Remaining missing tail slots
                        if let activeIndex = controller.activeSlotIndex {
                            ForEach(activeIndex..<controller.currentRound.expectedTailSlots.count, id: \.self) { slotIdx in
                                missingTailSlotView(
                                    isActive: slotIdx == activeIndex,
                                    beadDiameter: beadDiameter,
                                    isRegular: isRegular
                                )
                            }
                        }
                    }
                }
                .offset(
                    x: (isCompactPortrait && !reduceMotion
                        ? (controller.isTrainChugged ? chugShiftX * 0.58 : -10)
                        : chugShiftX)
                        + (!isRegular && isLandscape ? 16 : 0),
                    y: butterflyLiftY
                )
                .rotationEffect(
                    .degrees(
                        !reduceMotion
                            && controller.isPostCompletionGreeting
                            && controller.isTrainChugged
                            ? -2.0 : 0.0
                    ),
                    anchor: .bottom
                )
                .position(
                    x: leadingSafeMargin + usableRailWidth * 0.50,
                    y: railY - beadDiameter * 0.52
                )
                .animation(chugAnimation, value: controller.isTrainChugged)
                .animation(butterflyAnimation, value: controller.isButterflyUnfolded)
                .animation(
                    reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeInOut(duration: 0.30),
                    value: controller.isPostCompletionGreeting
                )
            }
        }
    }

    // MARK: - Caterpillar Interactive Pieces

    private func caterpillarHeadButton(
        beadDiameter: CGFloat,
        isRegular: Bool,
        wheelAnimation: Animation
    ) -> some View {
        let hitSize = max(beadDiameter * 1.14, isRegular ? CalmTouchTargets.iPadControlMin : CalmTouchTargets.iPhoneControlMin)
        return Button {
            controller.tapCaterpillarHead()
        } label: {
            ZStack(alignment: .topTrailing) {
                CaterpillarHeadView(
                    diameter: beadDiameter,
                    showWheel: !controller.areWheelsHidden,
                    isHappy: controller.isRoundComplete,
                    isNodding: controller.isHeadNodding,
                    reduceMotion: reduceMotion
                )
                .animation(wheelAnimation, value: controller.areWheelsHidden)
                .animation(
                    CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                    value: controller.isHeadNodding
                )

                // Three quiet matte-linen cloud puffs during Train Chug payoff
                CloudPuffClusterView(
                    isVisible: controller.showCloudPuffs,
                    reduceMotion: reduceMotion
                )
                .offset(x: beadDiameter * 0.08, y: -beadDiameter * 0.62)
            }
            .frame(width: beadDiameter * 1.08, height: beadDiameter * 1.14)
            .frame(minWidth: hitSize, minHeight: hitSize, alignment: .bottom)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Smiling wooden caterpillar head")
        .accessibilityHint(controller.isRoundComplete ? "Tap to greet" : "Tap to hear the pattern rhythm")
    }

    private func filledSegmentButton(
        index: Int,
        kind: PatternBeadKind,
        beadDiameter: CGFloat,
        isRegular: Bool,
        wheelAnimation: Animation
    ) -> some View {
        let isEchoHighlighted = controller.echoHighlightedSegmentIndex == index
        let isWaveLifted = controller.waveRippleSegmentIndex == index
        let isXylophoneHop = controller.xylophoneHopSegmentIndex == index
        let isElevated = isEchoHighlighted || isWaveLifted || isXylophoneHop
        let hitHeight = max(beadDiameter, isRegular ? CalmTouchTargets.iPadControlMin : CalmTouchTargets.iPhoneControlMin)

        return Button {
            if controller.isRoundComplete {
                controller.tapCompletedToy()
            } else {
                controller.tapFilledSegment(at: index)
            }
        } label: {
            PatternBeadView(
                kind: kind,
                diameter: beadDiameter,
                showWheel: !controller.areWheelsHidden,
                isLifted: false,
                isHighlighted: isEchoHighlighted,
                reduceMotion: reduceMotion
            )
            .offset(y: (!reduceMotion && isElevated) ? -4 : 0)
            .animation(
                CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                value: isElevated
            )
            .animation(wheelAnimation, value: controller.areWheelsHidden)
            .frame(width: beadDiameter, height: hitHeight, alignment: .bottom)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(kind.accessibilityName)
        .accessibilityHint("Tap to play its wooden marimba note")
    }

    private func missingTailSlotView(
        isActive: Bool,
        beadDiameter: CGFloat,
        isRegular: Bool
    ) -> some View {
        let isHoveredOrEchoed = isActive && (controller.isHoveringActiveSlot || controller.echoHighlightActiveSlot)
        let hitSize = max(beadDiameter, isRegular ? CalmTouchTargets.iPadControlMin : CalmTouchTargets.iPhoneControlMin)

        return ZStack {
            if isActive && controller.echoHighlightActiveSlot {
                Circle()
                    .fill(CalmColors.feedbackGentle.color.opacity(0.15))
                    .frame(width: beadDiameter * 1.18, height: beadDiameter * 1.18)
            }

            if isActive {
                Circle()
                    .fill(CalmColors.surfaceSubtle.color)
                    .frame(width: beadDiameter, height: beadDiameter)
                    .overlay(
                        Circle()
                            .stroke(
                                isHoveredOrEchoed
                                    ? CalmColors.feedbackGentle.color
                                    : CalmColors.inkSecondary.color,
                                style: StrokeStyle(
                                    lineWidth: isHoveredOrEchoed ? 3.0 : 2.5,
                                    lineCap: .round,
                                    dash: [6, 5]
                                )
                            )
                    )
                    .overlay(
                        Circle()
                            .fill(CalmColors.inkMuted.color)
                            .frame(width: 6, height: 6)
                    )
            } else {
                // Subsequent future slots: quieter 1.5pt dashed hairline outline at 60% opacity
                Circle()
                    .stroke(
                        CalmColors.borderHairline.color.opacity(0.60),
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [5, 5])
                    )
                    .frame(width: beadDiameter * 0.92, height: beadDiameter * 0.92)
            }
        }
        .frame(width: beadDiameter, height: hitSize, alignment: .bottom)
        .background(
            GeometryReader { slotGeo in
                if isActive {
                    Color.clear.preference(
                        key: ActiveSlotFramePreferenceKey.self,
                        value: slotGeo.frame(in: .named(stageSpaceName))
                    )
                }
            }
        )
        .animation(
            .easeOut(duration: 0.20),
            value: isHoveredOrEchoed
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isActive ? "Next missing pattern slot" : "Upcoming pattern slot")
    }

    // MARK: - Calm Static Backdrop Layers

    private func meadowHillBackdrop(width: CGFloat, height: CGFloat, railY: CGFloat) -> some View {
        Path { p in
            p.move(to: CGPoint(x: -24, y: railY + 12))
            p.addQuadCurve(
                to: CGPoint(x: width + 24, y: railY + 16),
                control: CGPoint(x: width * 0.48, y: railY - 26)
            )
            p.addLine(to: CGPoint(x: width + 24, y: height + 24))
            p.addLine(to: CGPoint(x: -24, y: height + 24))
            p.closeSubpath()
        }
        .fill(CalmColors.accentSageTint.color.opacity(0.55))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func twigRailTrack(width: CGFloat, railY: CGFloat, beadDiameter: CGFloat) -> some View {
        let trackY = railY + max(6, beadDiameter * 0.14)
        return ZStack {
            // Soft outer shadow/rail base
            Path { p in
                p.move(to: CGPoint(x: 4, y: trackY + 2))
                p.addQuadCurve(
                    to: CGPoint(x: width - 4, y: trackY + 1),
                    control: CGPoint(x: width * 0.50, y: trackY - 7)
                )
            }
            .stroke(
                CalmColors.borderHairline.color,
                style: StrokeStyle(lineWidth: 7.0, lineCap: .round)
            )

            // Crisp wooden twig rail top line
            Path { p in
                p.move(to: CGPoint(x: 4, y: trackY + 2))
                p.addQuadCurve(
                    to: CGPoint(x: width - 4, y: trackY + 1),
                    control: CGPoint(x: width * 0.50, y: trackY - 7)
                )
            }
            .stroke(
                CalmColors.inkMuted.color,
                style: StrokeStyle(lineWidth: 3.0, lineCap: .round)
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - Lower Stage: Wooden Bead Tray OR Next Train Button + 5-Dot Indicator

    private func lowerTrayOrNextPanel(
        isRegular: Bool,
        isLandscape: Bool,
        snapMargin: CGFloat
    ) -> some View {
        let beadHitSize: CGFloat = isRegular ? 84 : 68
        let beadVisualSize: CGFloat = isRegular ? 68 : 54
        let beadSpacing: CGFloat = isRegular ? 24 : 20
        let trayCornerRadius: CGFloat = isRegular ? CalmRadii.iPadTileCornerRadius : CalmRadii.tileCornerRadius

        return VStack(spacing: isRegular ? 16 : 12) {
            if controller.isRoundComplete {
                nextTrainButton(isRegular: isRegular)
                    .transition(.opacity)

                roundProgressDots(isRegular: isRegular)
                    .transition(.opacity)
            } else {
                HStack(spacing: beadSpacing) {
                    ForEach(Array(controller.currentRound.trayChoices.enumerated()), id: \.offset) { index, kind in
                        trayBeadSlot(
                            trayIndex: index,
                            kind: kind,
                            hitSize: beadHitSize,
                            visualSize: beadVisualSize,
                            snapMargin: snapMargin
                        )
                        .zIndex(controller.draggingTrayIndex == index || controller.flyingTrayIndex == index ? 20 : 1)
                    }
                }
                .padding(.horizontal, isRegular ? 28 : 20)
                .padding(.vertical, isRegular ? 18 : (isLandscape ? 10 : 14))
                .background(
                    RoundedRectangle(cornerRadius: trayCornerRadius, style: .continuous)
                        .fill(CalmColors.surfaceSubtle.color)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: trayCornerRadius, style: .continuous)
                        .strokeBorder(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
                )
                .zIndex(controller.draggingTrayIndex != nil || controller.flyingTrayIndex != nil ? 20 : 1)
                .transition(.opacity)
            }
        }
    }

    private func trayBeadSlot(
        trayIndex: Int,
        kind: PatternBeadKind,
        hitSize: CGFloat,
        visualSize: CGFloat,
        snapMargin: CGFloat
    ) -> some View {
        let isDragging = controller.draggingTrayIndex == trayIndex
        let isFlying = controller.flyingTrayIndex == trayIndex

        let flightOffset: CGSize = {
            guard isFlying, !reduceMotion,
                  let origin = trayBeadOrigins[trayIndex],
                  !activeSlotFrame.isEmpty else {
                return .zero
            }
            return CGSize(
                width: activeSlotFrame.midX - origin.x,
                height: activeSlotFrame.midY - origin.y
            )
        }()

        let activeOffset: CGSize = isDragging ? controller.dragOffset : flightOffset

        return ZStack {
            // Subtle recessed wooden well underneath the loose tray bead
            Circle()
                .fill(CalmColors.surfaceTile.color.opacity(0.60))
                .frame(width: visualSize * 0.92, height: visualSize * 0.92)
                .overlay(
                    Circle()
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1.0)
                )

            PatternBeadView(
                kind: kind,
                diameter: visualSize,
                showWheel: false,
                isLifted: isDragging || isFlying,
                isHighlighted: false,
                reduceMotion: reduceMotion
            )
            .offset(activeOffset)
            .opacity(isFlying && reduceMotion ? 0.55 : 1.0)
            .animation(
                isDragging
                    ? nil
                    : (reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeInOut(duration: CalmMotion.objectTransitionDuration)),
                value: activeOffset
            )
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: isFlying
            )
        }
        .frame(width: hitSize, height: hitSize)
        .background(
            GeometryReader { slotGeo in
                let frame = slotGeo.frame(in: .named(stageSpaceName))
                Color.clear.preference(
                    key: TrayBeadOriginPreferenceKey.self,
                    value: [trayIndex: CGPoint(x: frame.midX, y: frame.midY)]
                )
            }
        )
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named(stageSpaceName))
                .onChanged { value in
                    guard !controller.isRoundComplete else { return }
                    let distance = hypot(value.translation.width, value.translation.height)
                    if distance >= 10 {
                        controller.beginDrag(trayIndex: trayIndex)
                        let origin = trayBeadOrigins[trayIndex] ?? value.startLocation
                        let currentPoint = CGPoint(
                            x: origin.x + value.translation.width,
                            y: origin.y + value.translation.height
                        )
                        controller.updateDrag(
                            offset: value.translation,
                            dropPoint: currentPoint,
                            activeSlotFrame: activeSlotFrame,
                            snapMargin: snapMargin
                        )
                    }
                }
                .onEnded { value in
                    guard !controller.isRoundComplete else { return }
                    let distance = hypot(value.translation.width, value.translation.height)
                    if distance < 10 {
                        controller.tapTrayBead(at: trayIndex)
                    } else {
                        let origin = trayBeadOrigins[trayIndex] ?? value.startLocation
                        let dropPoint = CGPoint(
                            x: origin.x + value.translation.width,
                            y: origin.y + value.translation.height
                        )
                        _ = controller.endDrag(
                            trayIndex: trayIndex,
                            dropPoint: dropPoint,
                            activeSlotFrame: activeSlotFrame,
                            snapMargin: snapMargin
                        )
                    }
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(kind.accessibilityName)
        .accessibilityHint("Tap or drag to the caterpillar's missing tail slot")
    }

    // MARK: - Chunky Wooden "Next Train" Button & 5-Dot Round Indicator

    private func nextTrainButton(isRegular: Bool) -> some View {
        let buttonSize: CGFloat = isRegular ? 88 : 78
        return Button {
            controller.tapNextTrain()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: isRegular ? 26 : 22, style: .continuous)
                    .fill(CalmColors.feedbackGentle.color)
                    .frame(width: buttonSize, height: buttonSize)
                    .overlay(
                        RoundedRectangle(cornerRadius: isRegular ? 26 : 22, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )

                NextTrainWoodenArrowShape()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        NextTrainWoodenArrowShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round)
                            )
                    )
                    .frame(width: buttonSize * 0.56, height: buttonSize * 0.56)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Next Train")
        .accessibilityHint("Move to the next caterpillar pattern")
    }

    private func roundProgressDots(isRegular: Bool) -> some View {
        let dotSize: CGFloat = isRegular ? 10 : 8
        return HStack(spacing: isRegular ? 10 : 8) {
            ForEach(PatternTrainRound.allCases, id: \.self) { round in
                let isActive = round == controller.currentRound
                Capsule()
                    .fill(isActive ? CalmColors.accentSage.color : CalmColors.borderHairline.color)
                    .frame(width: isActive ? dotSize * 2.4 : dotSize, height: dotSize)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Pattern train \(controller.currentRound.rawValue + 1) of \(PatternTrainRound.allCases.count)")
    }
}
