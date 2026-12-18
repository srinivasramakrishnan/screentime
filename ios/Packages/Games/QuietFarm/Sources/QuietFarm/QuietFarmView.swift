import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct AnimalFramePreferenceKey: PreferenceKey {
    static var defaultValue: [FarmAnimal: CGRect] = [:]

    static func reduce(value: inout [FarmAnimal: CGRect], nextValue: () -> [FarmAnimal: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct QuietFarmView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: QuietFarmController

    @State private var dragStartProgress: CGFloat?
    @State private var animalFrames: [FarmAnimal: CGRect] = [:]
    @State private var draggingFood: FarmFood?
    @State private var dragLocation: CGPoint = .zero

    private let stageCoordinateSpace = "quietFarmStage"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let topClearance: CGFloat = isRegular ? 84 : (isLandscape ? 58 : 74)
        let bottomBuffer: CGFloat = isRegular ? 28 : (isLandscape ? 16 : 20)
        let horizontalPadding: CGFloat = isRegular ? 36 : (isLandscape ? 20 : 16)

        let barnWidth: CGFloat = isRegular ? 196 : (isLandscape ? 128 : 148)
        let barnHeight: CGFloat = isRegular ? 166 : (isLandscape ? 110 : 126)
        let animalWidth: CGFloat = isRegular ? 114 : (isLandscape ? 82 : 94)
        let animalHeight: CGFloat = isRegular ? 96 : (isLandscape ? 68 : 78)
        let propSize: CGFloat = isRegular ? 72 : (isLandscape ? 64 : 64)
        let foodSlotSize: CGFloat = isRegular ? 76 : 64
        let tractorWidth: CGFloat = isRegular ? 196 : (isLandscape ? 142 : 154)

        ZStack {
            backgroundLayers

            VStack(spacing: isRegular ? 18 : (isLandscape ? 8 : 14)) {
                if isLandscape && !isRegular {
                    // iPhone Landscape: Barn on left, 3 animal care stations across middle, feed tray + tractor lane below
                    HStack(alignment: .bottom, spacing: 14) {
                        barnControl(width: barnWidth, height: barnHeight)
                        animalStationsRow(
                            animalWidth: animalWidth,
                            animalHeight: animalHeight,
                            propSize: propSize,
                            spacing: 12,
                            compact: true
                        )
                    }
                    .frame(maxWidth: .infinity)

                    HStack(alignment: .center, spacing: 14) {
                        woodenFeedTray(slotSize: foodSlotSize, isRegular: false)
                        tractorLane(tractorWidth: tractorWidth, isRegular: false)
                    }
                } else {
                    // iPhone Portrait & iPad Portrait / Landscape
                    HStack {
                        barnControl(width: barnWidth, height: barnHeight)
                        if isRegular {
                            Spacer(minLength: 24)
                            woodenFeedTray(slotSize: foodSlotSize, isRegular: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: isRegular ? .center : .leading)
                    .padding(.leading, isRegular ? 0 : 8)

                    animalStationsRow(
                        animalWidth: animalWidth,
                        animalHeight: animalHeight,
                        propSize: propSize,
                        spacing: isRegular ? 28 : 10,
                        compact: !isRegular
                    )

                    if !isRegular {
                        woodenFeedTray(slotSize: foodSlotSize, isRegular: false)
                    }

                    tractorLane(tractorWidth: tractorWidth, isRegular: isRegular)
                }
            }
            .frame(maxWidth: CalmSpacing.iPadMaxContentWidth)
            .padding(.horizontal, horizontalPadding)
            .padding(.top, topClearance)
            .padding(.bottom, bottomBuffer)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            // Floating dragged food prop (child-initiated single-finger drag)
            if let draggingFood {
                FarmFoodIllustration(food: draggingFood)
                    .frame(width: foodSlotSize * 0.92, height: foodSlotSize * 0.92)
                    .scaleEffect(reduceMotion ? 1.0 : 1.08)
                    .position(dragLocation)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .coordinateSpace(name: stageCoordinateSpace)
        .onPreferenceChange(AnimalFramePreferenceKey.self) { frames in
            animalFrames = frames
        }
        .onChange(of: controller.isPaused) { _, paused in
            if paused {
                draggingFood = nil
                dragStartProgress = nil
            }
        }
    }

    // MARK: - Background Layers (Max 3 Calm Matte Layers)

    private var backgroundLayers: some View {
        ZStack {
            // Layer 1: Soft sky wash
            VStack(spacing: 0) {
                CalmColors.accentDustySkyTint.color
                    .frame(height: metrics.stageSize.height * 0.38)
                CalmColors.canvasPrimary.color
            }
            .ignoresSafeArea()

            // Layer 2 & 3: Distant rolling sage hill + foreground pasture wash
            GeometryReader { geo in
                Ellipse()
                    .fill(CalmColors.accentSageTint.color)
                    .frame(width: geo.size.width * 1.48, height: geo.size.height * 0.42)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.50)

                Rectangle()
                    .fill(CalmColors.accentSage.color.opacity(0.22))
                    .frame(width: geo.size.width, height: geo.size.height * 0.52)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.76)
            }
            .ignoresSafeArea()
        }
    }

    // MARK: - Gambrel Barn

    private func barnControl(width: CGFloat, height: CGFloat) -> some View {
        Button {
            controller.tapBarn()
        } label: {
            WoodenBarnView(
                isOpen: controller.isBarnOpen,
                reveal: controller.barnReveal,
                deliveredHayCount: controller.deliveredHayCount,
                deliveryHighlight: controller.isBarnDeliveryHighlighted,
                reduceMotion: reduceMotion
            )
            .frame(width: width, height: height)
            .frame(
                minWidth: max(width, metrics.minimumControlSize),
                minHeight: max(height, metrics.minimumControlSize)
            )
            .contentShape(Rectangle())
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.isBarnOpen
            )
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.deliveredHayCount
            )
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.isBarnDeliveryHighlighted
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(controller.isBarnOpen ? "Wooden barn, doors open" : "Wooden barn, doors closed")
        .accessibilityHint("Tap to open or close the barn doors")
        .accessibilityIdentifier("quietFarm.barnButton")
    }

    // MARK: - Three Living Animal Care Stations

    private func animalStationsRow(
        animalWidth: CGFloat,
        animalHeight: CGFloat,
        propSize: CGFloat,
        spacing: CGFloat,
        compact: Bool
    ) -> some View {
        HStack(alignment: .bottom, spacing: spacing) {
            // 1. Cow + Wooden Milk Pail
            stationGroup(compact: compact) {
                animalControl(.cow, width: animalWidth, height: animalHeight)
            } secondary: {
                milkPailControl(size: propSize)
            }

            // 2. Sheep (+ Tappable Wool Tuft) + Woven Wool Basket
            stationGroup(compact: compact) {
                sheepControl(width: animalWidth, height: animalHeight)
            } secondary: {
                woolBasketControl(size: propSize)
            }

            // 3. Little Hen + Warm Cream Straw Nest (Egg -> Baby Chick)
            stationGroup(compact: compact) {
                animalControl(.hen, width: animalWidth * 0.90, height: animalHeight * 0.92)
            } secondary: {
                nestEggChickControl(size: propSize)
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func stationGroup<Primary: View, Secondary: View>(
        compact: Bool,
        @ViewBuilder primary: () -> Primary,
        @ViewBuilder secondary: () -> Secondary
    ) -> some View {
        if compact {
            VStack(spacing: 4) {
                primary()
                secondary()
            }
            .frame(maxWidth: .infinity)
        } else {
            HStack(alignment: .bottom, spacing: 6) {
                primary()
                secondary()
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func animalControl(_ animal: FarmAnimal, width: CGFloat, height: CGFloat) -> some View {
        let isActive = controller.activeAnimals.contains(animal)
        let isEating = controller.feedingAnimals.contains(animal)
        let isTargetHighlight = controller.selectedFood?.targetAnimal == animal || draggingFood?.targetAnimal == animal
        let minTarget = max(width, metrics.layoutClass == .regular ? CalmTouchTargets.iPadControlRecommended : 72)

        return Button {
            controller.tapAnimal(animal)
        } label: {
            ZStack {
                if isActive {
                    Circle()
                        .fill(CalmColors.feedbackGentle.color.opacity(0.14))
                        .frame(width: width * 1.14, height: width * 1.14)
                        .transition(.opacity)
                } else if isTargetHighlight {
                    Circle()
                        .strokeBorder(CalmColors.accentOchre.color.opacity(0.45), style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                        .frame(width: width * 1.08, height: width * 1.08)
                        .transition(.opacity)
                }

                animalIllustration(animal, isActive: isActive, isEating: isEating)
                    .frame(width: width, height: height)
            }
            .frame(minWidth: minTarget, minHeight: max(height, metrics.minimumControlSize))
            .contentShape(Rectangle())
            .background(
                GeometryReader { geo in
                    Color.clear.preference(
                        key: AnimalFramePreferenceKey.self,
                        value: [animal: geo.frame(in: .named(stageCoordinateSpace))]
                    )
                }
            )
            .animation(
                CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                value: isActive
            )
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: isTargetHighlight
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(animal.accessibilityLabel)
        .accessibilityIdentifier("quietFarm.animal.\(animal.rawValue)")
    }

    private func sheepControl(width: CGFloat, height: CGFloat) -> some View {
        let isActive = controller.activeAnimals.contains(.sheep)
        let isEating = controller.feedingAnimals.contains(.sheep)
        let isTargetHighlight = controller.selectedFood?.targetAnimal == .sheep || draggingFood?.targetAnimal == .sheep
        let minTarget = max(width, metrics.layoutClass == .regular ? CalmTouchTargets.iPadControlRecommended : 72)

        return ZStack(alignment: .topTrailing) {
            Button {
                if controller.hasWoolTuftReady && controller.selectedFood == nil {
                    controller.tapWoolTuft()
                } else {
                    controller.tapAnimal(.sheep)
                }
            } label: {
                ZStack {
                    if isActive {
                        Circle()
                            .fill(CalmColors.feedbackGentle.color.opacity(0.14))
                            .frame(width: width * 1.14, height: width * 1.14)
                            .transition(.opacity)
                    } else if isTargetHighlight {
                        Circle()
                            .strokeBorder(CalmColors.accentOchre.color.opacity(0.45), style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                            .frame(width: width * 1.08, height: width * 1.08)
                            .transition(.opacity)
                    }

                    WoodenSheepIllustration(
                        isHappy: isActive && !reduceMotion,
                        isEating: isEating && !reduceMotion,
                        hasWoolTuft: controller.hasWoolTuftReady
                    )
                    .frame(width: width, height: height)
                }
                .frame(minWidth: minTarget, minHeight: max(height, metrics.minimumControlSize))
                .contentShape(Rectangle())
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: AnimalFramePreferenceKey.self,
                            value: [.sheep: geo.frame(in: .named(stageCoordinateSpace))]
                        )
                    }
                )
                .animation(
                    CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                    value: isActive
                )
                .animation(
                    CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: controller.hasWoolTuftReady
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(controller.hasWoolTuftReady ? "Wooly sheep with fluffy wool tuft ready to gather" : FarmAnimal.sheep.accessibilityLabel)
            .accessibilityIdentifier("quietFarm.animal.sheep")
        }
    }

    @ViewBuilder
    private func animalIllustration(_ animal: FarmAnimal, isActive: Bool, isEating: Bool) -> some View {
        let happyPose = isActive && !reduceMotion
        let eatPose = isEating && !reduceMotion
        switch animal {
        case .cow:
            WoodenCowIllustration(isHappy: happyPose, isEating: eatPose)
        case .sheep:
            WoodenSheepIllustration(isHappy: happyPose, isEating: eatPose, hasWoolTuft: controller.hasWoolTuftReady)
        case .hen:
            WoodenHenIllustration(isPecking: eatPose, isHappy: happyPose)
        }
    }

    // MARK: - Secondary Harvest Controls (Milk Pail, Wool Basket, Egg/Chick Nest)

    private func milkPailControl(size: CGFloat) -> some View {
        let target = max(size, metrics.minimumControlSize)
        return Button {
            controller.tapMilkPail()
        } label: {
            WoodenMilkPailView(
                isFilled: controller.isMilkPailFilled,
                isSwirling: controller.isMilkPailSwirling && !reduceMotion
            )
            .frame(width: size * 0.72, height: size * 0.74)
            .frame(minWidth: target, minHeight: target)
            .contentShape(Rectangle())
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.isMilkPailFilled
            )
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.isMilkPailSwirling
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(controller.isMilkPailFilled ? "Wooden milk pail, full of warm milk" : "Wooden milk pail, empty")
        .accessibilityIdentifier("quietFarm.milkPail")
    }

    private func woolBasketControl(size: CGFloat) -> some View {
        let target = max(size, metrics.minimumControlSize)
        return Button {
            controller.tapWoolBasket()
        } label: {
            WovenWoolBasketView(
                count: controller.woolBasketCount,
                isResetting: controller.isWoolBasketResetting && !reduceMotion
            )
            .frame(width: size * 0.86, height: size * 0.78)
            .frame(minWidth: target, minHeight: target)
            .contentShape(Rectangle())
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: controller.woolBasketCount
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Woven wool basket with \(controller.woolBasketCount) soft wool puffs")
        .accessibilityIdentifier("quietFarm.woolBasket")
    }

    private func nestEggChickControl(size: CGFloat) -> some View {
        let target = max(size, metrics.minimumControlSize)
        let label: String = {
            switch controller.henNestState {
            case .empty: return "Warm straw nest, empty"
            case .speckledEgg: return "Speckled egg in straw nest, tap to hatch"
            case .hatchedChick: return "Fuzzy baby chick in straw nest"
            }
        }()

        return Button {
            controller.tapEggOrChick()
        } label: {
            WarmStrawNestView(
                state: controller.henNestState,
                isChickHopping: controller.isChickHopping && !reduceMotion
            )
            .frame(width: size * 0.92, height: size * 0.84)
            .frame(minWidth: target, minHeight: target)
            .contentShape(Rectangle())
            .animation(
                CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                value: controller.henNestState
            )
            .animation(
                CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                value: controller.isChickHopping
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier("quietFarm.egg")
    }

    // MARK: - Recessed Wooden Feed Tray (Tap OR Drag)

    private func woodenFeedTray(slotSize: CGFloat, isRegular: Bool) -> some View {
        HStack(spacing: isRegular ? 16 : 12) {
            ForEach(FarmFood.allCases, id: \.self) { food in
                feedTraySlot(food: food, slotSize: slotSize)
            }
        }
        .padding(.horizontal, isRegular ? 18 : 14)
        .padding(.vertical, isRegular ? 10 : 8)
        .background(
            RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius * 0.85, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .overlay(
                    RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius * 0.85, style: .continuous)
                        .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                )
        )
    }

    private func feedTraySlot(food: FarmFood, slotSize: CGFloat) -> some View {
        let isSelected = controller.selectedFood == food
        let isDraggingThis = draggingFood == food
        let minSlot = max(slotSize, metrics.minimumControlSize)

        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected ? CalmColors.accentOchreTint.color : CalmColors.surfaceSubtle.color.opacity(0.65))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            isSelected ? CalmColors.accentOchre.color : CalmColors.borderHairline.color,
                            lineWidth: isSelected ? 2.2 : 1
                        )
                )

            FarmFoodIllustration(food: food)
                .frame(width: slotSize * 0.72, height: slotSize * 0.72)
                .opacity(isDraggingThis ? 0.30 : 1.0)
                .scaleEffect(isSelected && !reduceMotion ? 1.06 : 1.0)
        }
        .frame(width: minSlot, height: minSlot)
        .contentShape(Rectangle())
        .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: isSelected)
        .onTapGesture {
            controller.tapFood(food)
        }
        .gesture(
            DragGesture(minimumDistance: 8, coordinateSpace: .named(stageCoordinateSpace))
                .onChanged { value in
                    draggingFood = food
                    dragLocation = value.location
                }
                .onEnded { value in
                    let target = hitTestAnimal(at: value.location)
                    draggingFood = nil
                    controller.dropFood(food, onto: target)
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(food.accessibilityLabel)
        .accessibilityHint("Tap or drag to feed the matching farm animal")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("quietFarm.feed.\(food.rawValue)")
    }

    private func hitTestAnimal(at point: CGPoint) -> FarmAnimal? {
        let snapPadding = max(CalmTouchTargets.dragSnapRadiusMin, 36)
        var bestMatch: (animal: FarmAnimal, distance: CGFloat)?

        for (animal, frame) in animalFrames {
            let expanded = frame.insetBy(dx: -snapPadding, dy: -snapPadding)
            if expanded.contains(point) {
                let dx = point.x - frame.midX
                let dy = point.y - frame.midY
                let dist = hypot(dx, dy)
                if bestMatch == nil || dist < bestMatch!.distance {
                    bestMatch = (animal, dist)
                }
            }
        }
        return bestMatch?.animal
    }

    // MARK: - Meadow Lane: Wooden Tractor + Hitched Trailer

    private func tractorLane(tractorWidth: CGFloat, isRegular: Bool) -> some View {
        let laneHeight: CGFloat = isRegular ? 96 : 78
        let haystackWidth: CGFloat = isRegular ? 56 : 44

        return GeometryReader { geo in
            let usableTrack = max(1, geo.size.width - tractorWidth)
            let xOffset = usableTrack * controller.tractorProgress

            ZStack(alignment: .leading) {
                // Soft dirt meadow lane
                RoundedRectangle(cornerRadius: laneHeight * 0.35, style: .continuous)
                    .fill(CalmColors.surfaceSubtle.color)
                    .frame(height: isRegular ? 44 : 34)
                    .overlay(
                        RoundedRectangle(cornerRadius: laneHeight * 0.35, style: .continuous)
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1)
                    )
                    .offset(y: isRegular ? 16 : 12)

                // Cozy meadow haystack on far right edge (tap to reload hay bale)
                Button {
                    controller.tapHaystack()
                } label: {
                    MeadowHaystackView()
                        .frame(width: haystackWidth, height: laneHeight * 0.50)
                        .frame(minWidth: metrics.minimumControlSize, minHeight: metrics.minimumControlSize)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: geo.size.width - haystackWidth * 0.52, y: laneHeight * 0.56)
                .accessibilityLabel("Meadow haystack")
                .accessibilityHint("Tap to load a fresh hay bale onto the trailer")

                // Draggable & tappable wooden tractor + hitched trailer
                WoodenTractorWithTrailerView(
                    wheelDegrees: reduceMotion ? 0 : controller.tractorWheelDegrees,
                    isMoving: controller.isTractorMoving && !reduceMotion,
                    cargo: controller.trailerCargo
                )
                .frame(width: tractorWidth, height: laneHeight * 0.86)
                .frame(
                    minWidth: max(tractorWidth, metrics.minimumControlSize),
                    minHeight: max(laneHeight, metrics.minimumControlSize)
                )
                .contentShape(Rectangle())
                .offset(x: xOffset)
                .animation(
                    dragStartProgress == nil ? CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion) : nil,
                    value: controller.tractorProgress
                )
                .animation(
                    CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: controller.trailerCargo
                )
                .gesture(
                    DragGesture(minimumDistance: 6)
                        .onChanged { value in
                            if dragStartProgress == nil {
                                dragStartProgress = controller.tractorProgress
                            }
                            let start = dragStartProgress ?? controller.tractorProgress
                            let proposed = start + (value.translation.width / usableTrack)
                            controller.updateTractorDrag(toProgress: proposed)
                        }
                        .onEnded { _ in
                            dragStartProgress = nil
                            controller.endTractorDrag()
                        }
                )
                .onTapGesture {
                    controller.tapTractor()
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Wooden tractor with trailer")
                .accessibilityHint("Slide toward the open barn to deliver hay, or tap to roll")
                .accessibilityAddTraits(.isButton)
                .accessibilityIdentifier("quietFarm.tractor")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(height: laneHeight)
    }
}
