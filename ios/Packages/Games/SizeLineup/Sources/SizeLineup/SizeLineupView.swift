import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct PedestalFramesPreferenceKey: PreferenceKey {
    static var defaultValue: [Int: CGRect] = [:]
    static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct SizeLineupView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: SizeLineupController

    @State private var pedestalFrames: [Int: CGRect] = [:]
    private let stageSpaceName = "sizeLineup.stageSpace"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let topClearance: CGFloat = isRegular ? 84 : (isLandscape ? 64 : 74)
        let bottomBuffer: CGFloat = isRegular ? 32 : (isLandscape ? 16 : 24)
        let horizontalPadding: CGFloat = isRegular ? 36 : (isLandscape ? 24 : 20)
        let snapMargin: CGFloat = isRegular ? 64 : SizeLineupController.minimumSnapRadius

        ZStack {
            // Soft Montessori playroom wall wash + canvas
            VStack(spacing: 0) {
                CalmColors.accentOchreTint.color.opacity(0.60)
                    .frame(height: metrics.stageSize.height * 0.44)
                CalmColors.canvasPrimary.color
            }
            .ignoresSafeArea()

            VStack(spacing: isRegular ? 28 : (isLandscape ? 16 : 24)) {
                pedestalShelfStage(
                    isRegular: isRegular,
                    isLandscape: isLandscape,
                    snapMargin: snapMargin
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                lowerTrayOrCompletionPanel(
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
            .onPreferenceChange(PedestalFramesPreferenceKey.self) { frames in
                pedestalFrames = frames
            }
            .onChange(of: controller.currentRound) { _, _ in
                pedestalFrames.removeAll()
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

    // MARK: - Upper/Mid Stage: Stepped Wooden Pedestal Shelf

    private func pedestalShelfStage(
        isRegular: Bool,
        isLandscape: Bool,
        snapMargin: CGFloat
    ) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let round = controller.currentRound
            let count = round.itemCount
            let isCompactPortrait = !isRegular && !isLandscape
            let useStaggeredShelf = isCompactPortrait && count == 5

            let minTarget: CGFloat = isRegular ? CalmTouchTargets.iPadControlMin : CalmTouchTargets.iPhoneControlMin
            let gap: CGFloat = isRegular ? CalmSpacing.inGameObjectSpacingPreferred : CalmSpacing.inGameObjectSpacingMin

            let baseUnitHeight: CGFloat = {
                if isRegular {
                    return isLandscape ? 46 : 50
                } else if isLandscape {
                    return 30
                } else {
                    return count == 5 ? 32 : 38
                }
            }()

            let pedestalWidth: CGFloat = {
                let columns = useStaggeredShelf ? 3 : count
                let available = w - CGFloat(columns - 1) * gap - 16
                let fitted = available / CGFloat(columns)
                let floorW = minTarget
                let capW: CGFloat = isRegular ? 116 : (isLandscape ? 88 : 84)
                return min(max(fitted, floorW), capW)
            }()

            ZStack {
                GoldenSunbeamAndBlossomMotesView(
                    isVisible: controller.showSunbeamArch || controller.showBlossomMotes,
                    reduceMotion: reduceMotion
                )

                if useStaggeredShelf {
                    VStack(spacing: max(18, h * 0.05)) {
                        shelfRow(
                            pedestalIndices: [0, 1, 2],
                            pedestalWidth: pedestalWidth,
                            baseUnitHeight: baseUnitHeight,
                            minTarget: minTarget,
                            gap: gap,
                            isRegular: isRegular,
                            snapMargin: snapMargin
                        )
                        shelfRow(
                            pedestalIndices: [3, 4],
                            pedestalWidth: pedestalWidth,
                            baseUnitHeight: baseUnitHeight,
                            minTarget: minTarget,
                            gap: gap,
                            isRegular: isRegular,
                            snapMargin: snapMargin
                        )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    shelfRow(
                        pedestalIndices: Array(0..<count),
                        pedestalWidth: pedestalWidth,
                        baseUnitHeight: baseUnitHeight,
                        minTarget: minTarget,
                        gap: gap,
                        isRegular: isRegular,
                        snapMargin: snapMargin
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, isLandscape ? 6 : 16)
                }
            }
            .frame(width: w, height: h)
        }
    }

    private func shelfRow(
        pedestalIndices: [Int],
        pedestalWidth: CGFloat,
        baseUnitHeight: CGFloat,
        minTarget: CGFloat,
        gap: CGFloat,
        isRegular: Bool,
        snapMargin: CGFloat
    ) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: gap) {
                ForEach(pedestalIndices, id: \.self) { index in
                    pedestalSlot(
                        pedestalIndex: index,
                        pedestalWidth: pedestalWidth,
                        baseUnitHeight: baseUnitHeight,
                        minTarget: minTarget,
                        isRegular: isRegular,
                        snapMargin: snapMargin
                    )
                }
            }
            .padding(.horizontal, 12)

            // Warm horizontal wooden shelf ledge
            RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                )
                .frame(height: isRegular ? 14 : 10)
        }
    }

    private func pedestalSlot(
        pedestalIndex: Int,
        pedestalWidth: CGFloat,
        baseUnitHeight: CGFloat,
        minTarget: CGFloat,
        isRegular: Bool,
        snapMargin: CGFloat
    ) -> some View {
        let round = controller.currentRound
        let pedestalHeight = CGFloat(isRegular ? (28 + pedestalIndex * 14) : (22 + pedestalIndex * 10))
        let occupantRank = controller.pedestalOccupants.indices.contains(pedestalIndex)
            ? controller.pedestalOccupants[pedestalIndex]
            : nil
        let isDraggingThisPedestal = controller.activeDrag?.source == .pedestal(pedestalIndex: pedestalIndex)
        let isLocked = controller.isPedestalLocked(pedestalIndex)
        let isHovered = controller.hoveredPedestalIndex == pedestalIndex
        let isHighlighted = controller.highlightedPedestalIndex == pedestalIndex
        let isWobbling = controller.wobblingPedestalIndex == pedestalIndex
        let isHopping = controller.hoppingPedestalIndex == pedestalIndex

        let rimState: PedestalRimState = {
            if isHighlighted { return .matched }
            if isHovered { return .hovering }
            return .none
        }()

        let wobbleDegrees: Double = (isWobbling && !reduceMotion) ? 4.0 : 0.0
        let hopOffsetY: CGFloat = (isHopping && !reduceMotion) ? -6.0 : 0.0

        return VStack(spacing: 0) {
            // Toy / Silhouette landing zone above pedestal
            ZStack(alignment: .bottom) {
                if round.showsSilhouettes && occupantRank == nil {
                    SizeLineupToyView(
                        toySet: round.toySet,
                        sizeRank: pedestalIndex,
                        totalCount: round.itemCount,
                        baseUnitHeight: baseUnitHeight,
                        isSilhouette: true
                    )
                    .padding(.bottom, 2)
                }

                if let rank = occupantRank {
                    let toyView = SizeLineupToyView(
                        toySet: round.toySet,
                        sizeRank: rank,
                        totalCount: round.itemCount,
                        baseUnitHeight: baseUnitHeight,
                        isSilhouette: false
                    )
                    .scaleEffect(isDraggingThisPedestal ? 1.06 : 1.0)
                    .shadow(
                        color: CalmColors.inkPrimary.color.opacity(isDraggingThisPedestal ? 0.06 : 0.0),
                        radius: 8,
                        y: 4
                    )
                    .rotationEffect(.degrees(wobbleDegrees), anchor: .bottom)
                    .offset(y: hopOffsetY)
                    .offset(isDraggingThisPedestal ? controller.dragOffset : .zero)
                    .opacity((isHopping && reduceMotion) ? 0.72 : 1.0)
                    .animation(
                        CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                        value: isHopping
                    )
                    .animation(
                        reduceMotion
                            ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                            : .spring(response: 0.35, dampingFraction: 0.88),
                        value: isWobbling
                    )

                    toyView
                        .frame(minWidth: minTarget, minHeight: minTarget, alignment: .bottom)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            controller.tapPedestalItem(at: pedestalIndex)
                        }
                        .highPriorityGesture(
                            DragGesture(minimumDistance: 6, coordinateSpace: .named(stageSpaceName))
                                .onChanged { value in
                                    guard !isLocked else { return }
                                    controller.beginDrag(from: .pedestal(pedestalIndex: pedestalIndex))
                                    controller.updateDrag(
                                        offset: value.translation,
                                        dropPoint: value.location,
                                        pedestalFrames: pedestalFrames,
                                        snapMargin: snapMargin
                                    )
                                }
                                .onEnded { value in
                                    guard !isLocked else { return }
                                    controller.endDrag(
                                        dropPoint: value.location,
                                        pedestalFrames: pedestalFrames,
                                        snapMargin: snapMargin
                                    )
                                }
                        )
                        .accessibilityLabel(
                            "\(round.toySet.accessibilitySingularName), size \(rank + 1) of \(round.itemCount)"
                        )
                        .accessibilityAddTraits(.isButton)
                }
            }
            .frame(minWidth: max(pedestalWidth, minTarget), minHeight: minTarget, alignment: .bottom)
            .background(
                GeometryReader { dropGeo in
                    Color.clear.preference(
                        key: PedestalFramesPreferenceKey.self,
                        value: [pedestalIndex: dropGeo.frame(in: .named(stageSpaceName))]
                    )
                }
            )

            SteppedWoodenPedestalView(
                width: pedestalWidth,
                height: pedestalHeight,
                rimState: rimState
            )
        }
        .zIndex(isDraggingThisPedestal ? 20 : 1)
    }

    // MARK: - Lower Stage: Wooden Toy Tray OR Post-Completion Controls

    private func lowerTrayOrCompletionPanel(
        isRegular: Bool,
        isLandscape: Bool,
        snapMargin: CGFloat
    ) -> some View {
        let minTarget: CGFloat = isRegular ? CalmTouchTargets.iPadControlMin : CalmTouchTargets.iPhoneControlMin

        return ZStack {
            if controller.isRoundComplete {
                completionControlsPanel(isRegular: isRegular, minTarget: minTarget)
                    .transition(.opacity)
            } else {
                woodenToyTray(
                    isRegular: isRegular,
                    isLandscape: isLandscape,
                    minTarget: minTarget,
                    snapMargin: snapMargin
                )
                .transition(.opacity)
            }
        }
    }

    private func woodenToyTray(
        isRegular: Bool,
        isLandscape: Bool,
        minTarget: CGFloat,
        snapMargin: CGFloat
    ) -> some View {
        let round = controller.currentRound
        let count = round.itemCount
        let isCompactPortrait = !isRegular && !isLandscape
        let useTwoRows = isCompactPortrait && count >= 4
        let gap: CGFloat = isRegular ? CalmSpacing.inGameObjectSpacingPreferred : CalmSpacing.inGameObjectSpacingMin
        let baseUnitHeight: CGFloat = isRegular ? 44 : (isLandscape ? 30 : 34)

        return VStack(spacing: gap) {
            if useTwoRows {
                let topCount = count == 4 ? 2 : 3
                HStack(spacing: gap) {
                    ForEach(0..<topCount, id: \.self) { slotIdx in
                        traySlotView(
                            slotIndex: slotIdx,
                            baseUnitHeight: baseUnitHeight,
                            minTarget: minTarget,
                            snapMargin: snapMargin
                        )
                    }
                }
                HStack(spacing: gap) {
                    ForEach(topCount..<count, id: \.self) { slotIdx in
                        traySlotView(
                            slotIndex: slotIdx,
                            baseUnitHeight: baseUnitHeight,
                            minTarget: minTarget,
                            snapMargin: snapMargin
                        )
                    }
                }
            } else {
                HStack(spacing: gap) {
                    ForEach(0..<count, id: \.self) { slotIdx in
                        traySlotView(
                            slotIndex: slotIdx,
                            baseUnitHeight: baseUnitHeight,
                            minTarget: minTarget,
                            snapMargin: snapMargin
                        )
                    }
                }
            }
        }
        .padding(.horizontal, isRegular ? 28 : 18)
        .padding(.vertical, isRegular ? 18 : 12)
        .background(
            RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1)
                )
        )
    }

    private func traySlotView(
        slotIndex: Int,
        baseUnitHeight: CGFloat,
        minTarget: CGFloat,
        snapMargin: CGFloat
    ) -> some View {
        let round = controller.currentRound
        let itemRank = controller.traySlots.indices.contains(slotIndex) ? controller.traySlots[slotIndex] : nil
        let isDraggingThis = controller.activeDrag?.source == .tray(slotIndex: slotIndex)
        let isFlyingThis = controller.flyingTraySlotIndex == slotIndex

        return ZStack {
            // Quiet recessed tray well
            Circle()
                .fill(CalmColors.surfaceTile.color.opacity(0.45))
                .frame(width: minTarget * 0.72, height: minTarget * 0.72)

            if let rank = itemRank {
                SizeLineupToyView(
                    toySet: round.toySet,
                    sizeRank: rank,
                    totalCount: round.itemCount,
                    baseUnitHeight: baseUnitHeight,
                    isSilhouette: false
                )
                .scaleEffect(isDraggingThis ? 1.06 : 1.0)
                .shadow(
                    color: CalmColors.inkPrimary.color.opacity(isDraggingThis ? 0.06 : 0.0),
                    radius: 8,
                    y: 4
                )
                .offset(isDraggingThis ? controller.dragOffset : .zero)
                .offset(y: (isFlyingThis && !reduceMotion) ? -24 : 0)
                .opacity(isFlyingThis ? 0.65 : 1.0)
                .animation(
                    CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: isFlyingThis
                )
                .frame(minWidth: minTarget, minHeight: minTarget)
                .contentShape(Rectangle())
                .onTapGesture {
                    controller.tapTrayItem(at: slotIndex)
                }
                .highPriorityGesture(
                    DragGesture(minimumDistance: 6, coordinateSpace: .named(stageSpaceName))
                        .onChanged { value in
                            controller.beginDrag(from: .tray(slotIndex: slotIndex))
                            controller.updateDrag(
                                offset: value.translation,
                                dropPoint: value.location,
                                pedestalFrames: pedestalFrames,
                                snapMargin: snapMargin
                            )
                        }
                        .onEnded { value in
                            controller.endDrag(
                                dropPoint: value.location,
                                pedestalFrames: pedestalFrames,
                                snapMargin: snapMargin
                            )
                        }
                )
                .accessibilityLabel(
                    "\(round.toySet.accessibilitySingularName), size \(rank + 1) of \(round.itemCount)"
                )
                .accessibilityAddTraits(.isButton)
            }
        }
        .frame(minWidth: minTarget, minHeight: minTarget)
        .zIndex(isDraggingThis ? 20 : 1)
    }

    // MARK: - Post-Completion Panel (5-Dot Indicator + Replay Scale + Next Lineup)

    private func completionControlsPanel(isRegular: Bool, minTarget: CGFloat) -> some View {
        let nextButtonSize: CGFloat = isRegular ? 88 : 76
        let replayButtonSize: CGFloat = minTarget

        return VStack(spacing: 14) {
            // Quiet 5-dot round indicator (zero text)
            HStack(spacing: 10) {
                ForEach(SizeLineupRound.allCases, id: \.self) { roundCase in
                    Circle()
                        .fill(
                            roundCase == controller.currentRound
                                ? CalmColors.inkPrimary.color
                                : CalmColors.inkMuted.color.opacity(0.35)
                        )
                        .frame(width: 10, height: 10)
                }
            }
            .accessibilityHidden(true)

            HStack(spacing: 24) {
                // Full-size wooden Replay Scale button (>= 64pt iPhone / >= 72pt iPad, >= 20pt spacing)
                Button {
                    controller.tapReplayScale()
                } label: {
                    Image(systemName: "music.note")
                        .font(.system(size: isRegular ? 28 : 24, weight: .semibold, design: .rounded))
                        .foregroundStyle(CalmColors.inkPrimary.color)
                        .frame(width: replayButtonSize, height: replayButtonSize)
                        .background(
                            RoundedRectangle(cornerRadius: CalmRadii.homeButtonCornerRadius, style: .continuous)
                                .fill(CalmColors.surfaceTile.color)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CalmRadii.homeButtonCornerRadius, style: .continuous)
                                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2)
                                )
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Replay Scale")

                // Chunky painted-wood Next Lineup forward-arrow button (>= 76pt iPhone / >= 88pt iPad)
                Button {
                    controller.tapNextLineup()
                } label: {
                    Image(systemName: "arrow.right")
                        .font(.system(size: isRegular ? 32 : 28, weight: .bold, design: .rounded))
                        .foregroundStyle(CalmColors.inkPrimary.color)
                        .frame(width: nextButtonSize, height: nextButtonSize)
                        .background(
                            RoundedRectangle(cornerRadius: CalmRadii.homeButtonCornerRadius, style: .continuous)
                                .fill(CalmColors.accentOchreTint.color)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CalmRadii.homeButtonCornerRadius, style: .continuous)
                                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                                )
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next Lineup")
            }
        }
    }
}
