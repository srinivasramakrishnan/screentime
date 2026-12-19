import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct SceneFramePreferenceKey: PreferenceKey {
    static let defaultValue: [VehicleJobKind: CGRect] = [:]
    static func reduce(value: inout [VehicleJobKind: CGRect], nextValue: () -> [VehicleJobKind: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, latest in latest })
    }
}

public struct VehicleJobMapperView: View {
    @Bindable var controller: VehicleJobMapperController
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var sceneFrames: [VehicleJobKind: CGRect] = [:]

    public init(controller: VehicleJobMapperController) {
        self.controller = controller
    }

    public var body: some View {
        GeometryReader { geo in
            let isIPad = horizontalSizeClass == .regular
            let isLandscape = geo.size.width > geo.size.height
            let useVerticalStrips = !isIPad && !isLandscape

            ZStack {
                CalmColors.canvasPrimary.color
                    .ignoresSafeArea()

                VStack(spacing: isIPad ? 28 : 16) {
                    Spacer(minLength: isIPad ? 36 : 44)

                    // Upper Zone: 3 Destination Scene Plaques
                    if useVerticalStrips {
                        VStack(spacing: CalmSpacing.inGameObjectSpacingMin) {
                            ForEach(controller.board.pairs) { pair in
                                destinationStrip(
                                    for: pair.kind,
                                    isCompact: true,
                                    stripHeight: max(96, min(116, (geo.size.height - 290) / 3))
                                )
                            }
                        }
                        .padding(.horizontal, CalmSpacing.outerMarginPortrait)
                    } else {
                        HStack(spacing: isIPad ? 24 : CalmSpacing.gridGutter) {
                            ForEach(controller.board.pairs) { pair in
                                destinationPlaque(
                                    for: pair.kind,
                                    isIPad: isIPad,
                                    isCompactFerry: !isIPad
                                )
                            }
                        }
                        .frame(maxWidth: isIPad ? CalmSpacing.iPadMaxContentWidth : .infinity)
                        .padding(.horizontal, isIPad ? CalmSpacing.iPadOuterMarginLandscape : CalmSpacing.outerMarginLandscape)
                    }

                    // Lower Zone: Tactile Recessed Parking Bay OR Wordless Play Again Button
                    ZStack {
                        RoundedRectangle(cornerRadius: isIPad ? CalmRadii.iPadTileCornerRadius : CalmRadii.tileCornerRadius, style: .continuous)
                            .fill(CalmColors.surfaceSubtle.color)
                            .overlay(
                                RoundedRectangle(cornerRadius: isIPad ? CalmRadii.iPadTileCornerRadius : CalmRadii.tileCornerRadius, style: .continuous)
                                    .stroke(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
                            )

                        if controller.showPlayAgainButton {
                            WoodenPlayAgainButton(size: isIPad ? 92 : 80) {
                                withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                                    controller.tapPlayAgain()
                                }
                            }
                            .transition(.opacity)
                        } else {
                            HStack(spacing: isIPad ? 32 : 16) {
                                ForEach(controller.parkingOrder) { kind in
                                    parkingSlot(
                                        for: kind,
                                        isIPad: isIPad,
                                        isCompactFerry: !isIPad && !isLandscape
                                    )
                                }
                            }
                            .padding(.horizontal, isIPad ? 28 : 14)
                            .padding(.vertical, isIPad ? 18 : 12)
                        }
                    }
                    .frame(
                        maxWidth: isIPad ? CalmSpacing.iPadMaxContentWidth : .infinity,
                        minHeight: isIPad ? 128 : 100,
                        maxHeight: isIPad ? 148 : 116
                    )
                    .padding(.horizontal, isIPad ? CalmSpacing.iPadOuterMarginLandscape : CalmSpacing.outerMarginPortrait)
                    .padding(.bottom, max(geo.safeAreaInsets.bottom, 12))
                }

                // Calm 6-item matte drifting stars/leaves payoff (<= 1.2s rest ceiling)
                if controller.showCompletionBlossoms {
                    StorybookBlossomDriftView(reduceMotion: reduceMotion)
                        .position(x: geo.size.width * 0.50, y: geo.size.height * 0.50)
                        .transition(.opacity)
                }
            }
            .coordinateSpace(name: "VehicleJobBoard")
            .onPreferenceChange(SceneFramePreferenceKey.self) { updated in
                sceneFrames = updated
            }
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.showCompletionBlossoms)
            .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.showPlayAgainButton)
        }
    }

    // MARK: - iPhone Portrait Strip Band (>= 96pt tall, scene left + dashed pocket right)

    private func destinationStrip(for kind: VehicleJobKind, isCompact: Bool, stripHeight: CGFloat) -> some View {
        let isMatched = controller.isMatched(kind)

        return HStack(spacing: 14) {
            sceneArtwork(for: kind, isHorizontalStrip: true)
                .frame(maxWidth: .infinity)
                .frame(height: stripHeight - 20)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                        if controller.selectedVehicle != nil || controller.isMatched(kind) {
                            _ = controller.tapDestinationScene(kind)
                        } else {
                            controller.tapCuriosityProp(for: kind)
                        }
                    }
                }
                .accessibilityLabel(kind.curiosityPropLabel)
                .accessibilityAddTraits(.isButton)

            recessedPocket(for: kind, isMatched: isMatched, isCompactFerry: isCompact)
                .frame(width: 112, height: stripHeight - 20)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(height: stripHeight)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
                )
        )
        .background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: SceneFramePreferenceKey.self,
                    value: [kind: proxy.frame(in: .named("VehicleJobBoard"))]
                )
            }
        )
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onTapGesture {
            withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                _ = controller.tapDestinationScene(kind)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(kind.sceneTitle)\(isMatched ? ", matched with \(kind.vehicleTitle)" : "")")
    }

    // MARK: - iPhone Landscape & iPad Plaque Column

    private func destinationPlaque(for kind: VehicleJobKind, isIPad: Bool, isCompactFerry: Bool) -> some View {
        let isMatched = controller.isMatched(kind)
        let plaqueRadius: CGFloat = isIPad ? CalmRadii.iPadTileCornerRadius : 20

        return VStack(spacing: isIPad ? 14 : 10) {
            sceneArtwork(for: kind, isHorizontalStrip: false)
                .frame(maxWidth: .infinity)
                .frame(minHeight: isIPad ? 150 : 96, maxHeight: isIPad ? 190 : 120)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                        if controller.selectedVehicle != nil || controller.isMatched(kind) {
                            _ = controller.tapDestinationScene(kind)
                        } else {
                            controller.tapCuriosityProp(for: kind)
                        }
                    }
                }

            recessedPocket(for: kind, isMatched: isMatched, isCompactFerry: isCompactFerry)
                .frame(maxWidth: .infinity)
                .frame(height: isIPad ? 96 : 68)
        }
        .padding(isIPad ? 16 : 10)
        .background(
            RoundedRectangle(cornerRadius: plaqueRadius, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .overlay(
                    RoundedRectangle(cornerRadius: plaqueRadius, style: .continuous)
                        .stroke(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
                )
        )
        .background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: SceneFramePreferenceKey.self,
                    value: [kind: proxy.frame(in: .named("VehicleJobBoard"))]
                )
            }
        )
        .contentShape(RoundedRectangle(cornerRadius: plaqueRadius, style: .continuous))
        .onTapGesture {
            withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                _ = controller.tapDestinationScene(kind)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(kind.sceneTitle)\(isMatched ? ", matched with \(kind.vehicleTitle)" : "")")
    }

    // MARK: - Scene Artwork Router

    @ViewBuilder
    private func sceneArtwork(for kind: VehicleJobKind, isHorizontalStrip: Bool) -> some View {
        switch kind {
        case .fireTruck:
            CampfireSceneArtwork(
                isExtinguished: controller.campfireExtinguished,
                isMisting: controller.fireTruckMisting,
                steamVisible: controller.campfireSteamVisible,
                curiosityActive: controller.curiosityScene == .fireTruck,
                isHorizontalStrip: isHorizontalStrip,
                reduceMotion: reduceMotion
            )
        case .tractor:
            FarmFieldSceneArtwork(
                isHarvested: controller.tractorHarvested,
                curiosityActive: controller.curiosityScene == .tractor,
                smokeVisible: controller.tractorSmokeVisible,
                reduceMotion: reduceMotion
            )
        case .ferry:
            RiverDockSceneArtwork(
                curiosityActive: controller.curiosityScene == .ferry,
                ripplesVisible: controller.ferryRipplesVisible,
                reduceMotion: reduceMotion
            )
        }
    }

    // MARK: - Recessed Dashed Parking Pocket (Shows Matched Vehicle + Re-Trigger)

    private func recessedPocket(for kind: VehicleJobKind, isMatched: Bool, isCompactFerry: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            isMatched ? kind.accentToken.color.opacity(0.65) : CalmColors.inkSecondary.color,
                            style: StrokeStyle(lineWidth: 1.6, dash: isMatched ? [] : [6, 4])
                        )
                )

            if isMatched {
                VehicleSilhouetteView(
                    kind: kind,
                    compactFerryWindows: isCompactFerry,
                    ladderTilted: kind == .fireTruck && controller.fireTruckMisting
                )
                .padding(8)
                .offset(x: matchedVehicleXOffset(for: kind))
                .rotationEffect(.degrees(kind == .tractor && controller.tractorRocking && !reduceMotion ? -4 : 0))
                .animation(
                    reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeInOut(duration: kind == .tractor ? 0.90 : 0.70),
                    value: matchedVehicleXOffset(for: kind)
                )
                .transition(.opacity)
            }
        }
    }

    private func matchedVehicleXOffset(for kind: VehicleJobKind) -> CGFloat {
        guard !reduceMotion else { return 0 }
        switch kind {
        case .fireTruck:
            return 0
        case .tractor:
            return controller.tractorActionProgress > 0.5 ? 16 : -16
        case .ferry:
            return controller.ferryAtFarBank ? 18 : -18
        }
    }

    // MARK: - Lower Parking Bay Vehicle Slot

    private func parkingSlot(for kind: VehicleJobKind, isIPad: Bool, isCompactFerry: Bool) -> some View {
        let isMatched = controller.isMatched(kind)
        let isSelected = controller.selectedVehicle == kind
        let isDragging = controller.draggingVehicle == kind
        let isPressed = controller.pressedVehicle == kind
        let width: CGFloat = isIPad ? 140 : 94
        let height: CGFloat = isIPad ? 96 : 76

        return ZStack {
            if !isMatched {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                isSelected ? kind.accentToken.color : CalmColors.borderHairline.color,
                                lineWidth: isSelected ? 2.5 : CalmElevation.tileBorderWidth
                            )
                    )

                VehicleSilhouetteView(kind: kind, compactFerryWindows: isCompactFerry)
                    .padding(isIPad ? 10 : 6)

                if controller.soundPuffVehicle == kind {
                    SoundPuffCueView()
                        .offset(x: width * 0.34, y: -height * 0.36 + (reduceMotion ? 0 : -8))
                        .transition(.opacity)
                }
            } else {
                // Empty recessed slot outline so layout never shifts when a vehicle leaves
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        CalmColors.borderHairline.color,
                        style: StrokeStyle(lineWidth: 1.2, dash: [5, 4])
                    )
            }
        }
        .frame(width: width, height: height)
        .scaleEffect(reduceMotion ? 1.0 : (isDragging ? 1.05 : (isPressed ? 0.97 : 1.0)))
        .offset(isSelected && !isDragging && !reduceMotion ? CGSize(width: 0, height: -4) : .zero)
        .offset(isDragging ? controller.dragOffset : .zero)
        .zIndex(isDragging ? 10 : (isSelected ? 5 : 1))
        .contentShape(Rectangle())
        .onTapGesture {
            guard !isMatched else { return }
            withAnimation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion)) {
                controller.tapParkedVehicle(kind)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 8, coordinateSpace: .named("VehicleJobBoard"))
                .onChanged { value in
                    guard !isMatched else { return }
                    if controller.draggingVehicle != kind {
                        controller.beginDrag(kind)
                    }
                    controller.updateDrag(offset: value.translation)
                }
                .onEnded { value in
                    guard !isMatched else { return }
                    withAnimation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion)) {
                        _ = controller.endDrag(
                            kind,
                            dropPoint: value.location,
                            sceneFrames: sceneFrames
                        )
                    }
                }
        )
        .accessibilityLabel(kind.vehicleTitle)
        .accessibilityHint(isMatched ? "Already matched" : "Tap to hear, or drag to matching scene")
        .accessibilityAddTraits(.isButton)
        .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: controller.soundPuffVehicle)
    }
}
