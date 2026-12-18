import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct RightBowlFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if !next.isEmpty {
            value = next
        }
    }
}

private struct SupplyBlockOriginPreferenceKey: PreferenceKey {
    static var defaultValue: [Int: CGPoint] = [:]
    static func reduce(value: inout [Int: CGPoint], nextValue: () -> [Int: CGPoint]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct BalanceScaleBridgeView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: BalanceScaleBridgeController

    @State private var rightBowlFrame: CGRect = .zero
    @State private var supplyBlockOrigins: [Int: CGPoint] = [:]

    private let stageSpaceName = "balanceScaleBridge.stageSpace"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let useSideTray = isLandscape
        let topClearance: CGFloat = isRegular ? 84 : (isLandscape ? 64 : 74)
        let bottomBuffer: CGFloat = isRegular ? 28 : (isLandscape ? 16 : 22)
        let horizontalPadding: CGFloat = isRegular ? 36 : (isLandscape ? 20 : 16)
        let snapMargin: CGFloat = isRegular ? 68 : BalanceScaleBridgeController.minimumSnapRadius

        ZStack {
            // Layer 1: Quiet sky & warm paper backdrop
            VStack(spacing: 0) {
                CalmColors.accentDustySkyTint.color.opacity(0.75)
                    .frame(height: metrics.stageSize.height * 0.46)
                CalmColors.canvasPrimary.color
            }
            .ignoresSafeArea()

            // Main adaptive stage
            Group {
                if useSideTray {
                    HStack(alignment: .center, spacing: isRegular ? 28 : 16) {
                        VStack(spacing: isRegular ? 16 : 10) {
                            roundProgressDots(isRegular: isRegular)
                            bridgeCreekStage(isRegular: isRegular, isLandscape: true)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                        supplyOrNextPanel(
                            isRegular: isRegular,
                            isSideTray: true,
                            snapMargin: snapMargin
                        )
                    }
                } else {
                    VStack(spacing: isRegular ? 20 : 14) {
                        roundProgressDots(isRegular: isRegular)
                        bridgeCreekStage(isRegular: isRegular, isLandscape: false)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        supplyOrNextPanel(
                            isRegular: isRegular,
                            isSideTray: false,
                            snapMargin: snapMargin
                        )
                    }
                }
            }
            .frame(maxWidth: CalmSpacing.iPadMaxContentWidth)
            .padding(.horizontal, horizontalPadding)
            .padding(.top, topClearance)
            .padding(.bottom, bottomBuffer)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .coordinateSpace(name: stageSpaceName)
            .onPreferenceChange(RightBowlFramePreferenceKey.self) { frame in
                rightBowlFrame = frame
            }
            .onPreferenceChange(SupplyBlockOriginPreferenceKey.self) { origins in
                supplyBlockOrigins = origins
            }
            .onChange(of: controller.currentRound) { _, _ in
                supplyBlockOrigins.removeAll()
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

    // MARK: - Quiet 5-Dot Round Indicator (Zero Text)

    private func roundProgressDots(isRegular: Bool) -> some View {
        let dotSize: CGFloat = isRegular ? 10 : 8
        return HStack(spacing: isRegular ? 10 : 8) {
            ForEach(BridgeRound.allCases, id: \.self) { round in
                let isActive = round == controller.currentRound
                Capsule()
                    .fill(isActive ? CalmColors.accentDustySky.color : CalmColors.borderHairline.color)
                    .frame(width: isActive ? dotSize * 2.4 : dotSize, height: dotSize)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Bridge \(controller.currentRound.rawValue + 1) of \(BridgeRound.allCases.count), target weight \(controller.targetCount)")
    }

    // MARK: - Creek, Mossy Banks & Under-Slung Wooden Balance Scale Stage

    private func bridgeCreekStage(isRegular: Bool, isLandscape: Bool) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            let bankWidth: CGFloat = isRegular ? min(152, w * 0.21) : (isLandscape ? min(104, w * 0.20) : min(72, w * 0.19))
            let beamSpan: CGFloat = {
                let available = w - (bankWidth * 2) + 20
                if isRegular {
                    return min(max(available, 300), 480)
                } else if isLandscape {
                    return min(max(available, 220), 340)
                } else {
                    return min(max(available, 200), 252)
                }
            }()
            let beamHeight: CGFloat = isRegular ? 20 : 16
            let pivotY: CGFloat = h * 0.44
            let pivotX: CGFloat = w * 0.50

            let targetBlockSize: CGFloat = isRegular ? 84 : (isLandscape ? 64 : 66)
            let bowlUnitBlockSize: CGFloat = isRegular ? 34 : (isLandscape ? 25 : 26)
            let cradleWidth: CGFloat = isRegular ? 132 : (isLandscape ? 98 : 102)
            let cradleHeight: CGFloat = isRegular ? 34 : 26
            let strutLength: CGFloat = isRegular ? 26 : 18
            let rightBowlHitSize: CGFloat = isRegular ? 88 : 76

            let friendSize: CGFloat = isRegular ? 76 : (isLandscape ? 58 : 60)
            let friendHitSize: CGFloat = isRegular ? 76 : 64
            let propSize: CGFloat = isRegular ? 68 : (isLandscape ? 52 : 54)

            let beamAnimation: Animation = {
                if reduceMotion {
                    return .easeInOut(duration: CalmMotion.reduceMotionDuration)
                }
                if controller.isOverTipped {
                    return .spring(response: 0.50, dampingFraction: 0.85)
                }
                return .spring(response: CalmMotion.dampedSpringResponse, dampingFraction: CalmMotion.dampedSpringDampingFraction)
            }()

            let beamAngle = controller.beamAngleDegrees

            let leftFriendX = max(friendHitSize * 0.52, bankWidth * 0.54)
            let rightFriendX = min(w - friendHitSize * 0.52, w - bankWidth * 0.62)
            let friendStandingY = pivotY - (beamHeight * 0.5) - (friendSize * 0.46)
            let friendCurrentX: CGFloat = {
                switch controller.friendPhase {
                case .waitingOnLeft:
                    return leftFriendX
                case .crossingBridge, .restingOnRight:
                    return rightFriendX
                }
            }()

            ZStack {
                // Layer 2: Calm curved creek ribbon (static, zero idle looping)
                creekRibbon(width: w, height: h, waterTopY: pivotY + (isRegular ? 58 : 42))

                // Layer 3: Left and right mossy banks framing the bridge deck
                mossyBanks(
                    width: w,
                    height: h,
                    bankWidth: bankWidth,
                    deckTopY: pivotY - (beamHeight * 0.5)
                )

                // Right-bank destination prop (carrot patch, lily-pad nook, mossy log, oak stump, clover meadow)
                DestinationPropView(prop: controller.currentRound.destinationProp)
                    .frame(width: propSize, height: propSize)
                    .position(
                        x: w - bankWidth * 0.42,
                        y: pivotY - (beamHeight * 0.5) - (propSize * 0.36)
                    )

                // Sturdy wooden A-frame fulcrum pedestal planted in the creek
                FulcrumAFrameShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        FulcrumAFrameShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                            )
                    )
                    .frame(width: isRegular ? 68 : 52, height: isRegular ? 84 : 64)
                    .position(x: pivotX, y: pivotY + (isRegular ? 44 : 34))

                // Under-slung balance scale beam + counter-rotated hanging cradles
                ZStack {
                    // Left hanging cradle (fixed target weight block)
                    leftHangingCradle(
                        cradleWidth: cradleWidth,
                        cradleHeight: cradleHeight,
                        strutLength: strutLength,
                        targetBlockSize: targetBlockSize,
                        counterAngle: -beamAngle
                    )
                    .position(x: beamSpan * 0.14, y: beamHeight)

                    // Right hanging cradle (generous wooden bowl receiving unit blocks)
                    rightHangingCradle(
                        cradleWidth: cradleWidth,
                        cradleHeight: cradleHeight,
                        strutLength: strutLength,
                        unitBlockSize: bowlUnitBlockSize,
                        hitSize: rightBowlHitSize,
                        counterAngle: -beamAngle
                    )
                    .position(x: beamSpan * 0.86, y: beamHeight)

                    // Broad flat-topped wooden bridge beam (100% unobstructed on top, flush with mossy banks at 0°)
                    RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius + 2, style: .continuous)
                        .fill(CalmColors.accentOchre.color)
                        .frame(width: beamSpan, height: beamHeight)
                        .overlay(
                            // Subtle wood-grain center plank line
                            Capsule()
                                .fill(CalmColors.accentOchreTint.color.opacity(0.45))
                                .frame(width: beamSpan * 0.86, height: 3)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius + 2, style: .continuous)
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                        )
                        .position(x: beamSpan * 0.5, y: beamHeight * 0.5)
                }
                .frame(width: beamSpan, height: beamHeight)
                .rotationEffect(.degrees(beamAngle), anchor: .center)
                .animation(beamAnimation, value: beamAngle)
                .position(x: pivotX, y: pivotY)

                // Center fulcrum level-seal medallion (shifts to feedbackGentle on level lock)
                fulcrumMedallion(isRegular: isRegular)
                    .position(x: pivotX, y: pivotY)

                // Waiting / crossing / resting woodland friend on unobstructed top deck
                if reduceMotion {
                    ZStack {
                        if controller.friendPhase == .waitingOnLeft {
                            woodlandFriendButton(friendSize: friendSize, friendHitSize: friendHitSize)
                                .position(x: leftFriendX, y: friendStandingY)
                                .transition(.opacity)
                        } else {
                            woodlandFriendButton(friendSize: friendSize, friendHitSize: friendHitSize)
                                .position(x: rightFriendX, y: friendStandingY)
                                .transition(.opacity)
                        }
                    }
                    .animation(
                        .easeInOut(duration: CalmMotion.reduceMotionDuration),
                        value: controller.friendPhase == .waitingOnLeft
                    )
                } else {
                    woodlandFriendButton(friendSize: friendSize, friendHitSize: friendHitSize)
                        .position(x: friendCurrentX, y: friendStandingY)
                        .animation(.easeInOut(duration: 0.70), value: controller.friendPhase)
                }
            }
        }
    }

    private func woodlandFriendButton(friendSize: CGFloat, friendHitSize: CGFloat) -> some View {
        Button {
            controller.tapWoodlandFriend()
        } label: {
            WoodlandFriendView(
                friend: controller.currentRound.friend,
                isHappyResting: controller.friendPhase == .restingOnRight,
                isCuriousOverTip: controller.isOverTipped && !controller.isRoundComplete,
                isNodding: controller.isFriendNodding,
                reduceMotion: reduceMotion
            )
            .frame(width: friendSize, height: friendSize)
            .frame(width: friendHitSize, height: friendHitSize)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(controller.currentRound.friend.accessibilityName)
        .accessibilityHint("Tap to greet woodland friend")
    }

    private func creekRibbon(width: CGFloat, height: CGFloat, waterTopY: CGFloat) -> some View {
        let clampedTopY = min(waterTopY, height * 0.72)
        return ZStack {
            Path { p in
                p.move(to: CGPoint(x: 0, y: clampedTopY + 6))
                p.addQuadCurve(
                    to: CGPoint(x: width, y: clampedTopY + 4),
                    control: CGPoint(x: width * 0.50, y: clampedTopY - 10)
                )
                p.addLine(to: CGPoint(x: width, y: height))
                p.addLine(to: CGPoint(x: 0, y: height))
                p.closeSubpath()
            }
            .fill(CalmColors.accentDustySky.color.opacity(0.36))

            // Two calm static water-line strokes (zero scrolling/looping animation)
            Path { p in
                p.move(to: CGPoint(x: width * 0.24, y: clampedTopY + 20))
                p.addQuadCurve(
                    to: CGPoint(x: width * 0.44, y: clampedTopY + 20),
                    control: CGPoint(x: width * 0.34, y: clampedTopY + 15)
                )
                p.move(to: CGPoint(x: width * 0.56, y: clampedTopY + 32))
                p.addQuadCurve(
                    to: CGPoint(x: width * 0.76, y: clampedTopY + 32),
                    control: CGPoint(x: width * 0.66, y: clampedTopY + 27)
                )
            }
            .stroke(
                CalmColors.accentDustySky.color.opacity(0.55),
                style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func mossyBanks(
        width: CGFloat,
        height: CGFloat,
        bankWidth: CGFloat,
        deckTopY: CGFloat
    ) -> some View {
        ZStack {
            // Left mossy bank ledge docking flush with the leveled bridge
            Path { p in
                p.move(to: CGPoint(x: 0, y: deckTopY))
                p.addLine(to: CGPoint(x: bankWidth - 10, y: deckTopY))
                p.addQuadCurve(
                    to: CGPoint(x: bankWidth + 8, y: deckTopY + 24),
                    control: CGPoint(x: bankWidth + 4, y: deckTopY)
                )
                p.addLine(to: CGPoint(x: bankWidth + 14, y: height))
                p.addLine(to: CGPoint(x: 0, y: height))
                p.closeSubpath()
            }
            .fill(CalmColors.accentSageTint.color)
            .overlay(
                Path { p in
                    p.move(to: CGPoint(x: 0, y: deckTopY))
                    p.addLine(to: CGPoint(x: bankWidth - 10, y: deckTopY))
                    p.addQuadCurve(
                        to: CGPoint(x: bankWidth + 8, y: deckTopY + 24),
                        control: CGPoint(x: bankWidth + 4, y: deckTopY)
                    )
                }
                .stroke(CalmColors.accentSage.color, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            )

            // Right mossy bank ledge docking flush with the leveled bridge
            Path { p in
                p.move(to: CGPoint(x: width, y: deckTopY))
                p.addLine(to: CGPoint(x: width - bankWidth + 10, y: deckTopY))
                p.addQuadCurve(
                    to: CGPoint(x: width - bankWidth - 8, y: deckTopY + 24),
                    control: CGPoint(x: width - bankWidth - 4, y: deckTopY)
                )
                p.addLine(to: CGPoint(x: width - bankWidth - 14, y: height))
                p.addLine(to: CGPoint(x: width, y: height))
                p.closeSubpath()
            }
            .fill(CalmColors.accentSageTint.color)
            .overlay(
                Path { p in
                    p.move(to: CGPoint(x: width, y: deckTopY))
                    p.addLine(to: CGPoint(x: width - bankWidth + 10, y: deckTopY))
                    p.addQuadCurve(
                        to: CGPoint(x: width - bankWidth - 8, y: deckTopY + 24),
                        control: CGPoint(x: width - bankWidth - 4, y: deckTopY)
                    )
                }
                .stroke(CalmColors.accentSage.color, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func fulcrumMedallion(isRegular: Bool) -> some View {
        let size: CGFloat = isRegular ? 40 : 34
        return ZStack {
            // Single quiet <= 15% opacity halo pulse on level lock
            if controller.showFulcrumHalo {
                Circle()
                    .fill(CalmColors.feedbackGentle.color.opacity(0.15))
                    .frame(width: size * 1.85, height: size * 1.85)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }

            Circle()
                .fill(controller.isRoundComplete ? CalmColors.feedbackGentle.color : CalmColors.surfaceSubtle.color)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                )
                .overlay(
                    // Subtle etched balance-bar mark
                    Capsule()
                        .fill(CalmColors.inkPrimary.color)
                        .frame(width: size * 0.44, height: 2.8)
                )
        }
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: controller.isRoundComplete
        )
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: controller.showFulcrumHalo
        )
        .accessibilityHidden(true)
    }

    // MARK: - Under-Slung Hanging Cradles

    private func leftHangingCradle(
        cradleWidth: CGFloat,
        cradleHeight: CGFloat,
        strutLength: CGFloat,
        targetBlockSize: CGFloat,
        counterAngle: Double
    ) -> some View {
        let totalHeight = strutLength + targetBlockSize + cradleHeight * 0.90
        return VStack(spacing: 0) {
            CradleStrutsShape()
                .stroke(
                    CalmColors.inkPrimary.color,
                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                )
                .frame(width: cradleWidth * 0.72, height: strutLength)

            Button {
                controller.tapTargetWeightBlock()
            } label: {
                ZStack(alignment: .bottom) {
                    TargetWeightBlockView(
                        targetCount: controller.targetCount,
                        filledDotCount: controller.filledSubitizingDotCount,
                        blockSize: targetBlockSize,
                        reduceMotion: reduceMotion
                    )
                    .offset(y: -cradleHeight * 0.82)

                    UnderSlungCradleBowlShape()
                        .fill(CalmColors.accentTerracotta.color)
                        .overlay(
                            UnderSlungCradleBowlShape()
                                .stroke(
                                    CalmColors.inkPrimary.color,
                                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                                )
                        )
                        .frame(width: cradleWidth, height: cradleHeight)
                }
                .frame(width: cradleWidth, height: targetBlockSize + cradleHeight * 0.85, alignment: .bottom)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Target weight block \(controller.targetCount)")
            .accessibilityValue("\(controller.filledSubitizingDotCount) of \(controller.targetCount) dots matched")
            .accessibilityHint("Tap to count dots")
        }
        .frame(width: cradleWidth, height: totalHeight, alignment: .top)
        .rotationEffect(.degrees(counterAngle), anchor: .top)
        .offset(y: totalHeight * 0.5)
    }

    private func rightHangingCradle(
        cradleWidth: CGFloat,
        cradleHeight: CGFloat,
        strutLength: CGFloat,
        unitBlockSize: CGFloat,
        hitSize: CGFloat,
        counterAngle: Double
    ) -> some View {
        let stackAreaHeight = unitBlockSize * 2.0 + 6
        let totalHeight = strutLength + stackAreaHeight + cradleHeight
        let bottomRowIDs = Array(controller.placedBlockIDs.prefix(3))
        let topRowIDs = Array(controller.placedBlockIDs.dropFirst(3))

        return VStack(spacing: 0) {
            CradleStrutsShape()
                .stroke(
                    CalmColors.inkPrimary.color,
                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                )
                .frame(width: cradleWidth * 0.72, height: strutLength)

            ZStack(alignment: .bottom) {
                // Clean 2-row pyramid/grid of placed unit blocks (up to 6, every block countable)
                VStack(spacing: 3) {
                    if !topRowIDs.isEmpty {
                        HStack(spacing: 3) {
                            ForEach(topRowIDs, id: \.self) { id in
                                let isTopmost = id == controller.placedBlockIDs.last
                                UnitBlockView(
                                    visualSize: unitBlockSize,
                                    isOverTipExcess: id == controller.topmostExcessBlockID,
                                    isLifted: isTopmost && controller.isDraggingFromBowl,
                                    reduceMotion: reduceMotion
                                )
                                .offset(isTopmost && controller.isDraggingFromBowl ? controller.bowlDragOffset : .zero)
                            }
                        }
                    }

                    if !bottomRowIDs.isEmpty {
                        HStack(spacing: 3) {
                            ForEach(bottomRowIDs, id: \.self) { id in
                                let isTopmost = id == controller.placedBlockIDs.last
                                UnitBlockView(
                                    visualSize: unitBlockSize,
                                    isOverTipExcess: id == controller.topmostExcessBlockID,
                                    isLifted: isTopmost && controller.isDraggingFromBowl,
                                    reduceMotion: reduceMotion
                                )
                                .offset(isTopmost && controller.isDraggingFromBowl ? controller.bowlDragOffset : .zero)
                            }
                        }
                    }
                }
                .offset(y: -cradleHeight * 0.56)
                .animation(
                    CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: controller.placedBlockIDs
                )

                // Generous curved wooden cradle bowl
                UnderSlungCradleBowlShape()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        UnderSlungCradleBowlShape()
                            .stroke(
                                controller.isOverTipped
                                    ? CalmColors.accentTerracotta.color
                                    : CalmColors.accentOchre.color,
                                style: StrokeStyle(lineWidth: 4.0, lineCap: .round, lineJoin: .round)
                            )
                            .padding(1.5)
                    )
                    .overlay(
                        UnderSlungCradleBowlShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                            )
                    )
                    .frame(width: cradleWidth, height: cradleHeight)
            }
            .frame(minWidth: max(cradleWidth, hitSize), minHeight: max(stackAreaHeight + cradleHeight, hitSize), alignment: .bottom)
            .background(
                GeometryReader { bowlGeo in
                    Color.clear.preference(
                        key: RightBowlFramePreferenceKey.self,
                        value: bowlGeo.frame(in: .named(stageSpaceName))
                    )
                }
            )
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let distance = hypot(value.translation.width, value.translation.height)
                        if distance >= 8 {
                            controller.beginBowlDrag()
                            controller.updateBowlDrag(offset: value.translation)
                        }
                    }
                    .onEnded { value in
                        let distance = hypot(value.translation.width, value.translation.height)
                        if distance < 24 {
                            // Tap anywhere on right bowl removes topmost block
                            _ = controller.removeTopBlock()
                        } else {
                            _ = controller.endBowlDrag(translation: value.translation)
                        }
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Right wooden balance bowl")
            .accessibilityValue("\(controller.rightCount) blocks placed")
            .accessibilityHint(controller.rightCount > 0 && !controller.isRoundComplete ? "Tap or drag to remove top block" : "Drop blocks here to balance")
        }
        .frame(width: max(cradleWidth, hitSize), height: totalHeight, alignment: .top)
        .rotationEffect(.degrees(counterAngle), anchor: .top)
        .offset(y: totalHeight * 0.5)
    }

    // MARK: - Supply Tray OR Next Bridge Control

    private func supplyOrNextPanel(
        isRegular: Bool,
        isSideTray: Bool,
        snapMargin: CGFloat
    ) -> some View {
        let hitSize: CGFloat = isRegular ? 80 : 64
        let visualBlockSize: CGFloat = isRegular ? 56 : 48
        let spacing: CGFloat = isRegular ? 20 : 16
        let trayCornerRadius: CGFloat = isRegular ? CalmRadii.iPadTileCornerRadius : CalmRadii.tileCornerRadius

        return Group {
            if controller.isRoundComplete {
                nextBridgeButton(isRegular: isRegular)
                    .transition(.opacity)
            } else {
                let columnsCount = isSideTray ? 2 : 3
                let columns = Array(
                    repeating: GridItem(.fixed(hitSize), spacing: spacing),
                    count: columnsCount
                )

                LazyVGrid(columns: columns, spacing: spacing) {
                    ForEach(controller.allSupplyBlockIDs, id: \.self) { blockID in
                        supplyBlockSlot(
                            blockID: blockID,
                            hitSize: hitSize,
                            visualSize: visualBlockSize,
                            snapMargin: snapMargin
                        )
                        .zIndex(controller.draggingBlockID == blockID ? 20 : 1)
                    }
                }
                .padding(.horizontal, isRegular ? 24 : 16)
                .padding(.vertical, isRegular ? 20 : 14)
                .background(
                    RoundedRectangle(cornerRadius: trayCornerRadius, style: .continuous)
                        .fill(CalmColors.surfaceTile.color)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: trayCornerRadius, style: .continuous)
                        .strokeBorder(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
                )
                .zIndex(controller.draggingBlockID != nil ? 20 : 1)
                .transition(.opacity)
            }
        }
    }

    private func supplyBlockSlot(
        blockID: Int,
        hitSize: CGFloat,
        visualSize: CGFloat,
        snapMargin: CGFloat
    ) -> some View {
        let isPlaced = controller.placedBlockIDs.contains(blockID)
        let isDragging = controller.draggingBlockID == blockID
        let slotCornerRadius = max(CalmRadii.illustrationMinCornerRadius + 4, visualSize * 0.22)

        return ZStack {
            // Subtle recessed tray well when block is placed in bowl
            RoundedRectangle(cornerRadius: slotCornerRadius, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color.opacity(0.65))
                .frame(width: visualSize, height: visualSize)

            if !isPlaced {
                UnitBlockView(
                    visualSize: visualSize,
                    isOverTipExcess: false,
                    isLifted: isDragging,
                    reduceMotion: reduceMotion
                )
                .offset(isDragging ? controller.dragOffset : .zero)
                .animation(
                    isDragging ? nil : CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: controller.dragOffset
                )
            }
        }
        .frame(width: hitSize, height: hitSize)
        .background(
            GeometryReader { slotGeo in
                let frame = slotGeo.frame(in: .named(stageSpaceName))
                Color.clear.preference(
                    key: SupplyBlockOriginPreferenceKey.self,
                    value: [blockID: CGPoint(x: frame.midX, y: frame.midY)]
                )
            }
        )
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named(stageSpaceName))
                .onChanged { value in
                    guard !isPlaced, !controller.isRoundComplete else { return }
                    let distance = hypot(value.translation.width, value.translation.height)
                    if distance >= 8 {
                        controller.beginDrag(blockID: blockID)
                        controller.updateDrag(offset: value.translation)
                    }
                }
                .onEnded { value in
                    guard !isPlaced, !controller.isRoundComplete else { return }
                    let distance = hypot(value.translation.width, value.translation.height)
                    if distance < 10 {
                        controller.tapSupplyBlock(blockID: blockID)
                    } else {
                        let origin = supplyBlockOrigins[blockID] ?? value.startLocation
                        let dropPoint = CGPoint(
                            x: origin.x + value.translation.width,
                            y: origin.y + value.translation.height
                        )
                        _ = controller.endDrag(
                            blockID: blockID,
                            dropPoint: dropPoint,
                            rightBowlFrame: rightBowlFrame,
                            snapMargin: snapMargin
                        )
                    }
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isPlaced ? "Empty wooden block slot" : "Wooden unit block")
        .accessibilityHint(isPlaced ? "" : "Tap or drag to right balance bowl")
    }

    // MARK: - Chunky Wooden "Next Bridge" Button

    private func nextBridgeButton(isRegular: Bool) -> some View {
        let buttonSize: CGFloat = isRegular ? 88 : 78
        return Button {
            controller.tapNextBridge()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: isRegular ? 26 : 22, style: .continuous)
                    .fill(CalmColors.feedbackGentle.color)
                    .frame(width: buttonSize, height: buttonSize)
                    .overlay(
                        RoundedRectangle(cornerRadius: isRegular ? 26 : 22, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )

                BalanceScaleWoodenArrowShape()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        BalanceScaleWoodenArrowShape()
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
        .accessibilityLabel("Next Bridge")
        .accessibilityHint("Move to the next wooden balance bridge")
    }
}
