import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct TrayFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if !next.isEmpty {
            value = next
        }
    }
}

private struct AnimalFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if !next.isEmpty {
            value = next
        }
    }
}

struct BerryBasketTenFrameView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: BerryBasketTenFrameController

    @State private var trayFrame: CGRect = .zero
    @State private var animalFrame: CGRect = .zero
    @State private var blossomDrifting = false

    private let stageSpaceName = "berryBasketTenFrame.stageSpace"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let isCompactLandscape = isLandscape && !isRegular && metrics.stageSize.height < 400
        let topClearance: CGFloat = isRegular ? 84 : (isLandscape ? 64 : 74)
        let bottomBuffer: CGFloat = isRegular ? 28 : (isLandscape ? 12 : 20)
        let horizontalPadding: CGFloat = isRegular ? 32 : (isLandscape ? 20 : 18)
        let snapMargin: CGFloat = isRegular ? 64 : BerryBasketTenFrameController.minimumSnapRadius

        ZStack {
            // Layer 1–3: Quiet woodland clearing backdrop (100% static)
            woodlandClearingBackground(stageSize: metrics.stageSize)

            // Main adaptive Montessori stage
            Group {
                if isLandscape {
                    landscapeStage(
                        isRegular: isRegular,
                        isCompactLandscape: isCompactLandscape,
                        snapMargin: snapMargin
                    )
                } else {
                    portraitStage(
                        isRegular: isRegular,
                        snapMargin: snapMargin
                    )
                }
            }
            .frame(maxWidth: CalmSpacing.iPadMaxContentWidth)
            .padding(.horizontal, horizontalPadding)
            .padding(.top, topClearance)
            .padding(.bottom, bottomBuffer)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .coordinateSpace(name: stageSpaceName)
            .onPreferenceChange(TrayFramePreferenceKey.self) { frame in
                trayFrame = frame
            }
            .onPreferenceChange(AnimalFramePreferenceKey.self) { frame in
                animalFrame = frame
            }

            // Calm 5-petal matte woodland blossom celebration overlay (zero confetti, <= 1.2s static rest)
            if controller.showBlossomPetals {
                blossomDriftOverlay(isRegular: isRegular)
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            controller.setCompactBushMode(isCompactLandscape)
        }
        .onChange(of: isCompactLandscape) { _, compact in
            controller.setCompactBushMode(compact)
        }
        .onChange(of: controller.showBlossomPetals) { _, show in
            if show {
                blossomDrifting = false
                withAnimation(
                    reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeOut(duration: 0.70)
                ) {
                    blossomDrifting = true
                }
            } else {
                blossomDrifting = false
            }
        }
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: controller.currentRound
        )
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: controller.celebrationPhase
        )
    }

    // MARK: - Quiet 3-Layer Woodland Clearing Backdrop

    private func woodlandClearingBackground(stageSize: CGSize) -> some View {
        ZStack(alignment: .bottom) {
            // Layer 1: Warm paper sky
            CalmColors.canvasPrimary.color
                .ignoresSafeArea()

            // Layer 2: Gentle rolling sage hill
            RollingHillShape()
                .fill(CalmColors.accentSageTint.color.opacity(0.85))
                .frame(height: max(180, stageSize.height * 0.44))
                .ignoresSafeArea(edges: .bottom)

            // Layer 3: Warm mossy ground band
            MossyGroundShape()
                .fill(CalmColors.surfaceSubtle.color.opacity(0.85))
                .frame(height: max(120, stageSize.height * 0.28))
                .ignoresSafeArea(edges: .bottom)
        }
        .accessibilityHidden(true)
    }

    // MARK: - Portrait Stage (iPhone & iPad Portrait)

    private func portraitStage(isRegular: Bool, snapMargin: CGFloat) -> some View {
        VStack(spacing: isRegular ? 24 : 16) {
            // Upper-Mid Band: Woodland Animal on left beside generous Target Number Bubble
            HStack(alignment: .center, spacing: isRegular ? 24 : 14) {
                woodlandAnimalButton(
                    width: isRegular ? 164 : 100,
                    height: isRegular ? 156 : 104
                )

                targetNumberBubble(
                    isRegular: isRegular,
                    pointerOnLeading: true
                )
                .frame(minWidth: isRegular ? 260 : 168, maxWidth: isRegular ? 360 : .infinity)
            }

            // Center Stage: Carved Wooden 5-Frame / 2x5 10-Frame Tray
            woodenTenFrameTray(
                isRegular: isRegular,
                isCompactLandscape: false
            )

            Spacer(minLength: 4)

            // Lower Meadow Band: Wild Strawberry Bush OR Child-Paced Next Basket + 6-Dot Indicator
            bushOrNextBasketPanel(
                isRegular: isRegular,
                isLandscape: false,
                isCompactLandscape: false,
                snapMargin: snapMargin
            )
        }
    }

    // MARK: - Landscape Stage (Left-to-Right Storybook Stage)

    private func landscapeStage(
        isRegular: Bool,
        isCompactLandscape: Bool,
        snapMargin: CGFloat
    ) -> some View {
        HStack(alignment: .center, spacing: isRegular ? 28 : 14) {
            // Left: Hungry Woodland Friend
            woodlandAnimalButton(
                width: isRegular ? 176 : (isCompactLandscape ? 92 : 108),
                height: isRegular ? 172 : (isCompactLandscape ? 96 : 114)
            )

            // Center: Target Number Bubble centered cleanly above 5-Frame / 10-Frame Tray
            VStack(spacing: isRegular ? 20 : (isCompactLandscape ? 8 : 12)) {
                targetNumberBubble(
                    isRegular: isRegular,
                    pointerOnLeading: true
                )
                .frame(maxWidth: isRegular ? 340 : 250)

                woodenTenFrameTray(
                    isRegular: isRegular,
                    isCompactLandscape: isCompactLandscape
                )
            }
            .frame(maxWidth: .infinity)

            // Right: Wild Strawberry Bush OR Child-Paced Next Basket + 6-Dot Indicator
            bushOrNextBasketPanel(
                isRegular: isRegular,
                isLandscape: true,
                isCompactLandscape: isCompactLandscape,
                snapMargin: snapMargin
            )
        }
    }

    // MARK: - Hungry Woodland Animal

    private func woodlandAnimalButton(width: CGFloat, height: CGFloat) -> some View {
        Button {
            controller.tapAnimal()
        } label: {
            WoodlandFriendView(
                friend: controller.currentRound.friend,
                expression: controller.animalExpression,
                isNodding: controller.isAnimalNodding,
                isEarsPerked: controller.isAnimalEarsPerked,
                reduceMotion: reduceMotion
            )
            .frame(width: width, height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(minWidth: max(width, 64), minHeight: max(height, 64))
        .background(
            GeometryReader { geo in
                Color.clear.preference(
                    key: AnimalFramePreferenceKey.self,
                    value: geo.frame(in: .named(stageSpaceName))
                )
            }
        )
        .accessibilityLabel(
            "\(controller.currentRound.friend.accessibilityName), wants \(controller.targetCount) strawberries"
        )
        .accessibilityHint("Tap to hear and see how many strawberries to pick")
    }

    // MARK: - Carved Wooden Target Number Bubble

    private func targetNumberBubble(isRegular: Bool, pointerOnLeading: Bool) -> some View {
        let numeralSize: CGFloat = isRegular ? 42 : 34
        let pipSize: CGFloat = isRegular ? 11 : 9.5
        let pipSpacing: CGFloat = isRegular ? 6 : 4.5
        let isComplete = controller.isTargetBubbleCompleteGlow
        let isReplaying = controller.replayHighlightCount != nil

        return Button {
            controller.tapTargetBubble()
        } label: {
            HStack(spacing: isRegular ? 16 : 12) {
                Text("\(controller.targetCount)")
                    .font(.system(size: numeralSize, weight: .bold, design: .rounded))
                    .foregroundStyle(CalmColors.inkPrimary.color)
                    .monospacedDigit()
                    .frame(minWidth: isRegular ? 44 : 34)

                // Canonical 1x5 or 2x5 subitizing berry-pip array
                VStack(alignment: .leading, spacing: pipSpacing) {
                    pipRow(
                        startIndex: 0,
                        count: 5,
                        pipSize: pipSize,
                        pipSpacing: pipSpacing,
                        highlightTopGroup: controller.isReplayingTopRowGroup
                    )
                    if controller.isTenFrame {
                        pipRow(
                            startIndex: 5,
                            count: 5,
                            pipSize: pipSize,
                            pipSpacing: pipSpacing,
                            highlightTopGroup: false
                        )
                    }
                }
            }
            .padding(.horizontal, isRegular ? 20 : 14)
            .padding(.vertical, isRegular ? 14 : 10)
            .frame(minHeight: isRegular ? 84 : 64)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                isComplete ? CalmColors.feedbackGentle.color : CalmColors.inkPrimary.color,
                                lineWidth: 2.5
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(CalmColors.feedbackGentle.color.opacity(isComplete ? 0.12 : 0.0))
                    )
            )
            .overlay(alignment: .leading) {
                if pointerOnLeading {
                    BubblePointerTailShape()
                        .fill(CalmColors.surfaceTile.color)
                        .overlay(
                            BubblePointerTailShape()
                                .stroke(
                                    isComplete ? CalmColors.feedbackGentle.color : CalmColors.inkPrimary.color,
                                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                                )
                        )
                        .frame(width: 12, height: 18)
                        .offset(x: -10)
                }
            }
            .scaleEffect(isReplaying && !reduceMotion ? 1.04 : 1.0)
            .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: isReplaying)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: isComplete)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Target \(controller.targetCount) strawberries, \(controller.filledCount) placed")
        .accessibilityHint("Tap to count the target strawberries")
    }

    private func pipRow(
        startIndex: Int,
        count: Int,
        pipSize: CGFloat,
        pipSpacing: CGFloat,
        highlightTopGroup: Bool
    ) -> some View {
        HStack(spacing: pipSpacing) {
            ForEach(0..<count, id: \.self) { offset in
                let index = startIndex + offset
                let isTargetSlot = index < controller.targetCount
                let isIlluminated = index < controller.illuminatedPipCount
                let fillColor: Color = {
                    if !isTargetSlot {
                        return CalmColors.surfaceSubtle.color.opacity(0.6)
                    }
                    if isIlluminated {
                        return CalmColors.accentTerracotta.color
                    }
                    return Color.clear
                }()
                let strokeColor: Color = {
                    if !isTargetSlot {
                        return CalmColors.borderHairline.color.opacity(0.7)
                    }
                    if isIlluminated {
                        return CalmColors.inkPrimary.color
                    }
                    return CalmColors.inkSecondary.color.opacity(0.75)
                }()

                Circle()
                    .fill(fillColor)
                    .overlay(
                        Circle()
                            .stroke(strokeColor, lineWidth: isTargetSlot ? 1.6 : 1.0)
                    )
                    .frame(width: pipSize, height: pipSize)
                    .scaleEffect(highlightTopGroup && !reduceMotion ? 1.18 : 1.0)
                    .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: isIlluminated)
            }
        }
    }

    // MARK: - Carved Wooden 5-Frame / 2x5 10-Frame Tray

    private func woodenTenFrameTray(isRegular: Bool, isCompactLandscape: Bool) -> some View {
        let bowlSize: CGFloat = isRegular ? 74 : (isCompactLandscape ? 46 : 54)
        let slotSpacing: CGFloat = isRegular ? 12 : (isCompactLandscape ? 6 : 8)
        let trayPadding: CGFloat = isRegular ? 16 : (isCompactLandscape ? 8 : 10)
        let minHitHeight: CGFloat = isRegular ? 72 : 64

        return VStack(spacing: isRegular ? 12 : (isCompactLandscape ? 6 : 8)) {
            trayRow(
                startIndex: 0,
                bowlSize: bowlSize,
                slotSpacing: slotSpacing
            )

            if controller.isTenFrame {
                // Calm wooden mid-rail separating top 5 and bottom 5
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color.opacity(0.55), lineWidth: 1.0)
                    )
                    .frame(height: isRegular ? 7 : 5)

                trayRow(
                    startIndex: 5,
                    bowlSize: bowlSize,
                    slotSpacing: slotSpacing
                )
            }
        }
        .padding(trayPadding)
        .frame(minHeight: minHitHeight)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(CalmColors.accentOchre.color, lineWidth: isRegular ? 9 : 7)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                )
        )
        .contentShape(Rectangle())
        .background(
            GeometryReader { geo in
                Color.clear.preference(
                    key: TrayFramePreferenceKey.self,
                    value: geo.frame(in: .named(stageSpaceName))
                )
            }
        )
        // Unified >= 64pt-tall tray gesture: tap recounts without accidental undo; drag-out lifts topmost berry (LIFO)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let distance = hypot(value.translation.width, value.translation.height)
                    if distance >= 12 {
                        controller.beginTrayDrag()
                        controller.updateTrayDrag(offset: value.translation)
                    }
                }
                .onEnded { value in
                    let distance = hypot(value.translation.width, value.translation.height)
                    if distance < BerryBasketTenFrameController.trayDragRemovalThreshold {
                        _ = controller.endTrayDrag(translation: .zero)
                        controller.tapFilledTray()
                    } else {
                        _ = controller.endTrayDrag(translation: value.translation)
                    }
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "\(controller.isTenFrame ? "Ten-frame" : "Five-frame") wooden berry tray, \(controller.filledCount) of \(controller.targetCount) bowls filled"
        )
        .accessibilityHint("Tap to recount berries, or drag out to put the last berry back")
    }

    private func trayRow(startIndex: Int, bowlSize: CGFloat, slotSpacing: CGFloat) -> some View {
        HStack(spacing: slotSpacing) {
            ForEach(0..<5, id: \.self) { col in
                let index = startIndex + col
                traySlot(index: index, size: bowlSize)
            }
        }
    }

    private func traySlot(index: Int, size: CGFloat) -> some View {
        let isActiveTarget = index < controller.targetCount
        let isFilled = index < controller.filledCount
        let isTopmostFilled = isFilled && (index == controller.filledCount - 1)
        let isPulsing = controller.recountPulseIndex == index
        let berryDragOffset: CGSize = (isTopmostFilled && controller.isDraggingFromTray)
            ? controller.trayDragOffset
            : .zero

        return ZStack {
            if isActiveTarget {
                // Active target bowl: high-contrast surfaceTile recessed bowl + 2.5pt inkSecondary rim
                // Warms to accentSageTint + 2.5pt feedbackGentle rim when filled
                Circle()
                    .fill(isFilled ? CalmColors.accentSageTint.color : CalmColors.surfaceTile.color)
                    .overlay(
                        Circle()
                            .stroke(
                                isFilled ? CalmColors.feedbackGentle.color : CalmColors.inkSecondary.color,
                                lineWidth: 2.5
                            )
                    )

                if !isFilled {
                    // Clear 32% carved strawberry imprint inviting berries inside
                    CarvedBerryImprintView()
                        .frame(width: size * 0.56, height: size * 0.62)
                }
            } else {
                // Inactive structural indent: flat surfaceSubtle wood indent + 1pt borderHairline ring, zero imprint
                Circle()
                    .fill(CalmColors.surfaceSubtle.color)
                    .overlay(
                        Circle()
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.0)
                    )
            }

            // Seated strawberry (glides toward animal and vanishes when eaten)
            if isFilled && !controller.berriesEaten {
                StorybookStrawberryView(strokeWidth: 2.3)
                    .frame(width: size * 0.72, height: size * 0.78)
                    .scaleEffect(isPulsing && !reduceMotion ? 1.08 : 1.0)
                    .offset(
                        x: controller.berriesGlidingToAnimal && !reduceMotion ? -size * 1.4 : berryDragOffset.width,
                        y: controller.berriesGlidingToAnimal && !reduceMotion ? -size * 0.45 : berryDragOffset.height
                    )
                    .opacity(controller.berriesGlidingToAnimal ? 0.15 : 1.0)
                    .animation(
                        CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                        value: isFilled
                    )
                    .animation(
                        CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion),
                        value: isPulsing
                    )
                    .animation(
                        CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                        value: controller.berriesGlidingToAnimal
                    )
            }
        }
        .frame(width: size, height: size)
    }

    // MARK: - Wild Strawberry Bush OR Child-Paced Next Basket Panel

    private func bushOrNextBasketPanel(
        isRegular: Bool,
        isLandscape: Bool,
        isCompactLandscape: Bool,
        snapMargin: CGFloat
    ) -> some View {
        ZStack {
            if controller.isReadyForNextBasket {
                nextBasketPanel(isRegular: isRegular)
                    .transition(.opacity)
            } else {
                strawberryBushView(
                    isRegular: isRegular,
                    isLandscape: isLandscape,
                    isCompactLandscape: isCompactLandscape,
                    snapMargin: snapMargin
                )
                .opacity(controller.celebrationPhase == .munching ? 0.45 : 1.0)
                .allowsHitTesting(controller.celebrationPhase == .playing)
            }
        }
    }

    private func strawberryBushView(
        isRegular: Bool,
        isLandscape: Bool,
        isCompactLandscape: Bool,
        snapMargin: CGFloat
    ) -> some View {
        let hitSize: CGFloat = isRegular ? 76 : 64
        let spacing: CGFloat = isRegular ? 20 : 16
        let columnsCount = isCompactLandscape ? 2 : (isLandscape ? 2 : 3)
        let rowsCount = isCompactLandscape ? 2 : (isLandscape ? 3 : 2)
        let visibleCount = controller.visibleBushCapacity

        return ZStack {
            StrawberryBushBackdropView()
                .rotationEffect(.degrees(controller.isBushRustling && !reduceMotion ? 2.0 : 0), anchor: .bottom)
                .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: controller.isBushRustling)
                .contentShape(Rectangle())
                .onTapGesture {
                    controller.tapBushFoliage()
                }

            VStack(spacing: spacing) {
                ForEach(0..<rowsCount, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<columnsCount, id: \.self) { col in
                            let perchIndex = row * columnsCount + col
                            if perchIndex < visibleCount {
                                bushBerryPerch(
                                    perchIndex: perchIndex,
                                    hitSize: hitSize,
                                    snapMargin: snapMargin
                                )
                            }
                        }
                    }
                    // Gentle organic stagger so the bush feels natural rather than rigid
                    .offset(x: row.isMultiple(of: 2) ? 0 : (isRegular ? 8 : 5))
                }
            }
            .padding(.horizontal, isRegular ? 24 : 16)
            .padding(.vertical, isRegular ? 20 : 14)
        }
        .frame(
            width: isLandscape
                ? (isRegular ? 236 : (isCompactLandscape ? 176 : 186))
                : nil,
            height: isLandscape
                ? (isRegular ? 320 : (isCompactLandscape ? 186 : 268))
                : (isRegular ? 216 : 178)
        )
        .frame(maxWidth: isLandscape ? nil : (isRegular ? 440 : .infinity))
    }

    private func bushBerryPerch(
        perchIndex: Int,
        hitSize: CGFloat,
        snapMargin: CGFloat
    ) -> some View {
        let berryID: Int? = perchIndex < controller.bushPerches.count ? controller.bushPerches[perchIndex] : nil
        let isDraggingThis = berryID != nil && controller.draggingBerryID == berryID
        let berryVisualSize = hitSize * 0.72

        return ZStack {
            // Generous accentSageTint (Light) / Deep Moss (Dark) leaf pillow behind each berry perch
            // Guarantees >= 3.0:1 non-text silhouette contrast in both Daylight Calm and Dim Airplane Cabin modes
            LeafPillowShape()
                .fill(CalmColors.accentSageTint.color)
                .overlay(
                    LeafPillowShape()
                        .stroke(CalmColors.inkPrimary.color.opacity(0.35), lineWidth: 1.4)
                )
                .frame(width: hitSize * 0.88, height: hitSize * 0.62)
                .rotationEffect(.degrees(perchIndex.isMultiple(of: 2) ? -10 : 10))

            if let berryID {
                StorybookStrawberryView(strokeWidth: 2.5)
                    .frame(width: berryVisualSize, height: berryVisualSize * 1.08)
                    .shadow(
                        color: CalmElevation.lightShadowColor.opacity(isDraggingThis ? 0.06 : 0.0),
                        radius: isDraggingThis ? 6 : 0,
                        y: isDraggingThis ? 4 : 0
                    )
                    .scaleEffect(isDraggingThis && !reduceMotion ? 1.08 : 1.0)
                    .offset(isDraggingThis ? controller.dragOffset : .zero)
                    .frame(width: hitSize, height: hitSize)
                    .contentShape(Rectangle())
                    .transition(.opacity.combined(with: reduceMotion ? .identity : .scale(scale: 0.88)))
                    .animation(
                        CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                        value: berryID
                    )
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .named(stageSpaceName))
                            .onChanged { value in
                                let distance = hypot(value.translation.width, value.translation.height)
                                if distance >= 6 {
                                    controller.beginBushDrag(berryID: berryID)
                                    controller.updateBushDrag(offset: value.translation)
                                }
                            }
                            .onEnded { value in
                                let distance = hypot(value.translation.width, value.translation.height)
                                if distance < 12 {
                                    controller.tapBushBerry(berryID: berryID)
                                } else {
                                    controller.endBushDrag(
                                        berryID: berryID,
                                        dropPoint: value.location,
                                        trayFrame: trayFrame,
                                        animalFrame: animalFrame,
                                        snapMargin: snapMargin
                                    )
                                }
                            }
                    )
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Ripe strawberry")
                    .accessibilityHint("Drag to the wooden tray or tap to pick")
                    .accessibilityAddTraits(.isButton)
            }
        }
        .frame(width: hitSize, height: hitSize)
        .contentShape(Rectangle())
        .zIndex(isDraggingThis ? 10 : 0)
    }

    // MARK: - Child-Paced Next Basket Wooden Button & 6-Dot Indicator

    private func nextBasketPanel(isRegular: Bool) -> some View {
        let buttonSize: CGFloat = isRegular ? 88 : 76

        return VStack(spacing: isRegular ? 18 : 14) {
            Button {
                controller.tapNextBasket()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(CalmColors.accentOchre.color)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                        )

                    Image(systemName: "arrow.right")
                        .font(.system(size: isRegular ? 34 : 28, weight: .bold, design: .rounded))
                        .foregroundStyle(CalmColors.inkPrimary.color)
                }
                .frame(width: buttonSize, height: buttonSize)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next Basket")
            .accessibilityHint("Starts the next berry basket round")

            // Quiet 6-dot round indicator grouping 5-frame trio and 10-frame trio (zero text)
            roundProgressDots(isRegular: isRegular)
        }
        .padding(.vertical, 12)
        .frame(minWidth: isRegular ? 160 : 120)
    }

    private func roundProgressDots(isRegular: Bool) -> some View {
        let dotSize: CGFloat = isRegular ? 10 : 8.5
        return HStack(spacing: isRegular ? 14 : 12) {
            // Trio 1: 5-frame rounds (1–3)
            HStack(spacing: isRegular ? 8 : 6) {
                ForEach(0..<3, id: \.self) { idx in
                    roundDot(index: idx, dotSize: dotSize)
                }
            }
            // Trio 2: 10-frame rounds (4–6)
            HStack(spacing: isRegular ? 8 : 6) {
                ForEach(3..<6, id: \.self) { idx in
                    roundDot(index: idx, dotSize: dotSize)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Basket \(controller.currentRound.rawValue + 1) of \(BerryBasketRound.allCases.count)")
    }

    private func roundDot(index: Int, dotSize: CGFloat) -> some View {
        let isActive = index == controller.currentRound.rawValue
        let isPassed = index < controller.currentRound.rawValue
        return Circle()
            .fill(
                isActive
                    ? CalmColors.accentTerracotta.color
                    : (isPassed ? CalmColors.accentSage.color : CalmColors.borderHairline.color)
            )
            .frame(width: isActive ? dotSize * 1.25 : dotSize, height: isActive ? dotSize * 1.25 : dotSize)
    }

    // MARK: - Calm 5-Petal Woodland Blossom Drift (Zero Confetti)

    private func blossomDriftOverlay(isRegular: Bool) -> some View {
        let petalOffsets: [(x: CGFloat, yStart: CGFloat, lift: CGFloat, size: CGFloat, tint: Color)] = [
            (-96, 12, 28, 14, CalmColors.surfaceTile.color),
            (-42, -14, 34, 16, CalmColors.accentTerracottaTint.color),
            (10, 6, 30, 13, CalmColors.surfaceTile.color),
            (62, -10, 36, 15, CalmColors.accentOchreTint.color),
            (108, 14, 24, 12, CalmColors.surfaceTile.color)
        ]

        return ZStack {
            if reduceMotion {
                // Reduce Motion fallback: single 250ms soft glow cross-dissolve, zero drift trajectory
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(CalmColors.feedbackGentle.color.opacity(blossomDrifting ? 0.14 : 0.0))
                    .frame(width: isRegular ? 420 : 280, height: isRegular ? 180 : 130)
            } else {
                ForEach(0..<petalOffsets.count, id: \.self) { idx in
                    let spec = petalOffsets[idx]
                    StrawberryBlossomView(petalColor: spec.tint, strokeWidth: 1.2)
                        .frame(width: spec.size, height: spec.size)
                        .offset(
                            x: spec.x * (isRegular ? 1.35 : 1.0),
                            y: spec.yStart - (blossomDrifting ? spec.lift : 0)
                        )
                        .opacity(blossomDrifting ? 0.0 : 0.92)
                }
            }
        }
    }
}

// MARK: - Quiet Background & Bubble Shapes

private struct RollingHillShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.28))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.20),
            control: CGPoint(x: rect.width * 0.45, y: -rect.height * 0.08)
        )
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

private struct MossyGroundShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.18))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.26),
            control: CGPoint(x: rect.width * 0.52, y: -rect.height * 0.06)
        )
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

private struct BubblePointerTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.midY),
            control: CGPoint(x: rect.minX + 3, y: rect.minY + 3)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.minX + 3, y: rect.maxY - 3)
        )
        path.closeSubpath()
        return path
    }
}
