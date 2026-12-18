import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct TargetFramePreferenceKey: PreferenceKey {
    static var defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct MeadowAnimalSorterView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: MeadowAnimalSorterController

    @State private var targetFrames: [String: CGRect] = [:]
    @State private var pieceOrigins: [String: CGPoint] = [:]

    private let boardSpaceName = "meadowAnimalSorter.boardSpace"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let topClearance: CGFloat = isRegular ? 88 : (isLandscape ? 68 : 76)
        let bottomBuffer: CGFloat = isRegular ? 32 : (isLandscape ? 20 : 24)
        let horizontalPadding: CGFloat = isRegular ? 40 : (isLandscape ? 24 : 20)
        let targetWidth: CGFloat = isRegular ? 176 : (isLandscape ? 124 : 148)
        let targetHeight: CGFloat = isRegular ? 156 : (isLandscape ? 110 : 132)
        let pieceSize: CGFloat = isRegular ? 98 : (isLandscape ? 74 : 76)
        let snapMargin: CGFloat = isRegular ? 44 : MeadowAnimalSorterController.minimumSnapRadius
        let trayCornerRadius: CGFloat = isRegular ? CalmRadii.iPadTileCornerRadius : CalmRadii.tileCornerRadius

        ZStack {
            // Layer 1: Upper meadow canvas with warm ochre horizon wash
            VStack(spacing: 0) {
                CalmColors.accentOchreTint.color.opacity(0.65)
                    .frame(height: metrics.stageSize.height * 0.44)
                CalmColors.canvasPrimary.color
            }
            .ignoresSafeArea()

            // Quiet <= 14% completion glow (settles to static rest within 1.0s)
            if controller.showCompletionGlow {
                CalmColors.feedbackGentle.color
                    .opacity(0.14)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }

            VStack(spacing: isRegular ? 24 : (isLandscape ? 12 : 18)) {
                // Quiet 3-dot board indicator (purely visual, zero text)
                boardProgressDots(isRegular: isRegular)

                // Upper Rich Painted-Wood Target Scenes Board
                Group {
                    if isLandscape || isRegular {
                        HStack(spacing: isRegular ? 24 : 16) {
                            ForEach(controller.currentSlots) { slot in
                                targetCard(slot, width: targetWidth, height: targetHeight, isRegular: isRegular)
                            }
                        }
                    } else {
                        let columns = [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ]
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(controller.currentSlots) { slot in
                                targetCard(slot, width: targetWidth, height: targetHeight, isRegular: isRegular)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .id(controller.currentBoard)
                .transition(.opacity)

                // Lower Wooden Piece Tray OR Friendly Wooden "Next Board" Control
                if controller.isBoardComplete {
                    nextBoardButton(isRegular: isRegular)
                        .transition(.opacity)
                } else {
                    HStack(spacing: isRegular ? 24 : 12) {
                        ForEach(controller.trayOrder) { slot in
                            traySlot(slot: slot, size: pieceSize, snapMargin: snapMargin)
                                .zIndex(controller.draggingSlotID == slot.id ? 10 : 1)
                        }
                    }
                    .padding(.horizontal, isRegular ? 28 : 16)
                    .padding(.vertical, isRegular ? 18 : 14)
                    .background(
                        RoundedRectangle(cornerRadius: trayCornerRadius, style: .continuous)
                            .fill(CalmColors.surfaceTile.color)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: trayCornerRadius, style: .continuous)
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
                    )
                    .zIndex(controller.draggingSlotID != nil ? 10 : 1)
                    .transition(.opacity)
                }
            }
            .frame(maxWidth: CalmSpacing.iPadMaxContentWidth)
            .padding(.horizontal, horizontalPadding)
            .padding(.top, topClearance)
            .padding(.bottom, bottomBuffer)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .coordinateSpace(name: boardSpaceName)
            .onPreferenceChange(TargetFramePreferenceKey.self) { frames in
                targetFrames = frames
            }
            .onChange(of: controller.currentBoard) { _, _ in
                pieceOrigins.removeAll()
                targetFrames.removeAll()
            }
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.currentBoard)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.isBoardComplete)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.showCompletionGlow)
        }
    }

    // MARK: - Quiet 3-Dot Board Indicator

    private func boardProgressDots(isRegular: Bool) -> some View {
        let dotSize: CGFloat = isRegular ? 10 : 8
        return HStack(spacing: isRegular ? 10 : 8) {
            ForEach(SorterBoard.allCases, id: \.self) { board in
                let isActive = board == controller.currentBoard
                Capsule()
                    .fill(isActive ? CalmColors.accentOchre.color : CalmColors.borderHairline.color)
                    .frame(width: isActive ? dotSize * 2.4 : dotSize, height: dotSize)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Board \(controller.currentBoard.rawValue + 1) of \(SorterBoard.allCases.count): \(controller.currentBoard.accessibilityTitle)")
    }

    // MARK: - Upper Painted-Wood Target Plaque

    private func targetCard(_ slot: SorterSlot, width: CGFloat, height: CGFloat, isRegular: Bool) -> some View {
        let isPlaced = controller.placedSlotIDs.contains(slot.id)
        let isCelebrating = controller.celebratingSlotID == slot.id
        let isRecentlySnapped = controller.recentlySnappedSlotID == slot.id
        let cornerRadius: CGFloat = isRegular ? 24 : 20

        return Button {
            controller.tapTarget(slot)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)

                SorterTargetSceneView(
                    slot: slot,
                    isPlaced: isPlaced,
                    isCelebrating: isCelebrating,
                    reduceMotion: reduceMotion
                )
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius - 2, style: .continuous))
                .padding(4)

                // Soft <= 14% confirm wash on snap
                if isRecentlySnapped {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(CalmColors.feedbackGentle.color.opacity(0.14))
                        .transition(.opacity)
                }
            }
            .frame(width: width, height: height)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        isPlaced ? CalmColors.feedbackGentle.color : CalmColors.borderHairline.color,
                        lineWidth: isPlaced ? 2 : 1
                    )
            )
            .contentShape(Rectangle())
            .background(
                GeometryReader { geo in
                    Color.clear.preference(
                        key: TargetFramePreferenceKey.self,
                        value: [slot.id: geo.frame(in: .named(boardSpaceName))]
                    )
                }
            )
            .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: isPlaced)
            .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: isCelebrating)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: isRecentlySnapped)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(slot.targetAccessibilityLabel)
        .accessibilityValue(isPlaced ? "Matched" : "Empty")
        .accessibilityIdentifier("meadowAnimalSorter.target.\(slot.id)")
    }

    // MARK: - Lower Wooden Tray Slot

    private func traySlot(slot: SorterSlot, size: CGFloat, snapMargin: CGFloat) -> some View {
        let isPlaced = controller.placedSlotIDs.contains(slot.id)
        let isSelected = controller.selectedSlotID == slot.id
        let isDragging = controller.draggingSlotID == slot.id
        let minTarget = max(size, metrics.minimumControlSize)

        return ZStack {
            // Recessed wooden tray well
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            isSelected ? CalmColors.accentOchre.color : CalmColors.borderHairline.color,
                            lineWidth: isSelected ? 2.5 : 1
                        )
                )

            if !isPlaced {
                SorterAnimalPieceView(kind: slot.piece, isCelebrating: false, reduceMotion: reduceMotion)
                    .frame(width: size * 0.84, height: size * 0.84)
                    .frame(minWidth: minTarget, minHeight: minTarget)
                    .contentShape(Rectangle())
                    .scaleEffect(isDragging && !reduceMotion ? 1.05 : 1.0)
                    .shadow(
                        color: CalmElevation.lightShadowColor.opacity(isDragging ? CalmElevation.lightShadowOpacity : 0),
                        radius: isDragging ? CalmElevation.lightShadowRadius : 0,
                        x: 0,
                        y: isDragging ? CalmElevation.lightShadowOffsetY : 0
                    )
                    .offset(
                        x: isDragging ? controller.dragOffset.width : 0,
                        y: isDragging ? controller.dragOffset.height : (isSelected && !reduceMotion ? -4 : 0)
                    )
                    .animation(
                        isDragging ? nil : CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                        value: controller.dragOffset
                    )
                    .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: isSelected)
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear {
                                    let frame = geo.frame(in: .named(boardSpaceName))
                                    pieceOrigins[slot.id] = CGPoint(x: frame.midX, y: frame.midY)
                                }
                                .onChange(of: geo.frame(in: .named(boardSpaceName))) { _, frame in
                                    pieceOrigins[slot.id] = CGPoint(x: frame.midX, y: frame.midY)
                                }
                        }
                    )
                    .gesture(
                        DragGesture(minimumDistance: 8, coordinateSpace: .named(boardSpaceName))
                            .onChanged { value in
                                controller.beginDrag(piece: slot)
                                controller.updateDrag(offset: value.translation)
                            }
                            .onEnded { value in
                                let origin = pieceOrigins[slot.id] ?? value.location
                                let dropPoint = CGPoint(
                                    x: origin.x + value.translation.width,
                                    y: origin.y + value.translation.height
                                )
                                controller.endDrag(
                                    piece: slot,
                                    dropPoint: dropPoint,
                                    targetFrames: targetFrames,
                                    snapMargin: snapMargin
                                )
                            }
                    )
                    .onTapGesture {
                        controller.tapPiece(slot)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(slot.pieceAccessibilityLabel)
                    .accessibilityHint("Drag to its matching scene or tap to select")
                    .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : [.isButton])
                    .accessibilityIdentifier("meadowAnimalSorter.piece.\(slot.id)")
            }
        }
        .frame(width: minTarget, height: minTarget)
    }

    // MARK: - Friendly Painted Wooden "Next Board" Control

    private func nextBoardButton(isRegular: Bool) -> some View {
        let buttonHeight: CGFloat = isRegular ? CalmTouchTargets.iPadControlRecommended : 76
        let buttonWidth: CGFloat = isRegular ? 140 : 116

        return Button {
            controller.tapNextBoard()
        } label: {
            ZStack {
                Capsule(style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: buttonWidth, height: buttonHeight)
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: 2)
                    )
                    .shadow(
                        color: CalmElevation.lightShadowColor.opacity(CalmElevation.lightShadowOpacity),
                        radius: CalmElevation.lightShadowRadius,
                        x: 0,
                        y: CalmElevation.lightShadowOffsetY
                    )

                WoodenForwardArrowShape()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: isRegular ? 52 : 44, height: isRegular ? 40 : 34)
            }
            .frame(minWidth: buttonWidth, minHeight: buttonHeight)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Next board")
        .accessibilityIdentifier("meadowAnimalSorter.nextBoardButton")
    }
}
