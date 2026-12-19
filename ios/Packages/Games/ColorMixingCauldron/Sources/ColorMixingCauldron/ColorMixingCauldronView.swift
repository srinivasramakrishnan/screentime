import CoreDesignSystem
import MiniGameKit
import SwiftUI

private struct DropTargetFramePreferenceKey: PreferenceKey {
    static var defaultValue: [CGRect] = []
    static func reduce(value: inout [CGRect], nextValue: () -> [CGRect]) {
        value.append(contentsOf: nextValue())
    }
}

private struct CauldronFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if !next.isEmpty { value = next }
    }
}

private struct WaitingFriendFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if !next.isEmpty { value = next }
    }
}

struct ColorMixingCauldronView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let controller: ColorMixingCauldronController

    @State private var dropTargetFrames: [CGRect] = []
    @State private var cauldronFrame: CGRect = .zero
    @State private var waitingFriendFrame: CGRect = .zero
    @State private var paintArcProgress: CGFloat = 0
    @State private var blossomDrifting = false
    @State private var discoverySparkling = false

    private let stageSpaceName = "colorMixingCauldron.stageSpace"

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let isCompactLandscape = isLandscape && !isRegular && metrics.stageSize.height < 420
        let topClearance: CGFloat = isRegular ? 80 : (isCompactLandscape ? 54 : 72)
        let bottomBuffer: CGFloat = isRegular ? 24 : (isCompactLandscape ? 10 : 18)
        let horizontalPadding: CGFloat = isRegular ? 32 : (isLandscape ? 20 : 18)
        let snapMargin: CGFloat = isRegular ? 64 : ColorMixingCauldronController.minimumSnapRadius

        ZStack {
            // Calm art-table / woodland studio backdrop (100% static)
            studioBackdrop(stageSize: metrics.stageSize)

            Group {
                if isCompactLandscape {
                    compactLandscapeStage(snapMargin: snapMargin)
                } else {
                    verticalStage(
                        isRegular: isRegular,
                        snapMargin: snapMargin
                    )
                }
            }
            .frame(maxWidth: 840)
            .padding(.horizontal, horizontalPadding)
            .padding(.top, topClearance)
            .padding(.bottom, bottomBuffer)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .coordinateSpace(name: stageSpaceName)
            .onPreferenceChange(DropTargetFramePreferenceKey.self) { frames in
                dropTargetFrames = frames
            }
            .onPreferenceChange(CauldronFramePreferenceKey.self) { frame in
                cauldronFrame = frame
            }
            .onPreferenceChange(WaitingFriendFramePreferenceKey.self) { frame in
                waitingFriendFrame = frame
            }
            .overlay {
                if controller.showPaintArc {
                    paintArcOverlay(isRegular: isRegular)
                        .allowsHitTesting(false)
                }
            }

            // 5 soft matte paint-blossom droplets (zero confetti, <= 1.2s static rest)
            if controller.showPaintBlossom {
                paintBlossomOverlay(isRegular: isRegular)
                    .allowsHitTesting(false)
            }

            if controller.showDiscoverySparkles {
                discoverySparklesOverlay(isRegular: isRegular)
                    .allowsHitTesting(false)
            }
        }
        .onChange(of: controller.showPaintArc) { _, show in
            if show {
                paintArcProgress = 0
                withAnimation(
                    reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeInOut(duration: 0.40)
                ) {
                    paintArcProgress = 1
                }
            } else {
                paintArcProgress = 0
            }
        }
        .onChange(of: controller.showPaintBlossom) { _, show in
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
        .onChange(of: controller.showDiscoverySparkles) { _, show in
            if show {
                discoverySparkling = false
                withAnimation(
                    reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeOut(duration: 0.50)
                ) {
                    discoverySparkling = true
                }
            } else {
                discoverySparkling = false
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

    // MARK: - Studio Backdrop

    private func studioBackdrop(stageSize: CGSize) -> some View {
        ZStack(alignment: .bottom) {
            CalmColors.canvasPrimary.color
                .ignoresSafeArea()

            // Soft wooden tabletop band at bottom 28% of the screen
            VStack(spacing: 0) {
                Rectangle()
                    .fill(CalmColors.borderHairline.color)
                    .frame(height: 1.5)
                CalmColors.surfaceSubtle.color
            }
            .frame(height: max(120, stageSize.height * 0.28))
            .ignoresSafeArea(edges: .bottom)
        }
    }

    // MARK: - iPhone Portrait & iPad Stage

    private func verticalStage(isRegular: Bool, snapMargin: CGFloat) -> some View {
        let friendSize: CGFloat = isRegular ? 124 : 98
        let wellVisualSize: CGFloat = isRegular ? 64 : 56
        let wellHitSize: CGFloat = isRegular ? 72 : 64
        let cauldronWidth: CGFloat = isRegular ? 190 : 152
        let rinseSize: CGFloat = isRegular ? 80 : 68
        let blobSize: CGFloat = isRegular ? 92 : 76
        let blobSpacing: CGFloat = isRegular ? 28 : 20

        return VStack(spacing: isRegular ? 24 : 16) {
            // Top Center: Waiting Object + Unified Target Color Swatch Medallion
            HStack(spacing: isRegular ? 24 : 16) {
                waitingObjectSection(friendSize: friendSize)

                if controller.isReadyForNextToy {
                    nextToySection(isRegular: isRegular)
                        .transition(.opacity)
                }
            }

            Spacer(minLength: 4)

            // Center Stage: Two Drop-In Wells + Cauldron + Trailing Rinse Cup
            VStack(spacing: isRegular ? 12 : 8) {
                dropInWellsRow(
                    visualSize: wellVisualSize,
                    hitSize: wellHitSize
                )

                HStack(alignment: .center, spacing: isRegular ? 28 : 20) {
                    Spacer(minLength: rinseSize)

                    cauldronButton(width: cauldronWidth, scale: isRegular ? 1.2 : 1.0)

                    rinseButton(size: rinseSize)
                }
            }

            Spacer(minLength: 4)

            // Bottom Wooden Shelf: 3 Primary Paint Blobs
            primaryBlobsShelf(
                blobSize: blobSize,
                spacing: blobSpacing,
                snapMargin: snapMargin
            )
        }
    }

    // MARK: - Compact iPhone Landscape Stage (height < 420pt)

    private func compactLandscapeStage(snapMargin: CGFloat) -> some View {
        VStack(spacing: 8) {
            HStack(alignment: .center, spacing: 20) {
                // Left Column: Waiting Object + Swatch Medallion + Next Toy when celebrated
                VStack(spacing: 8) {
                    waitingObjectSection(friendSize: 82)

                    if controller.isReadyForNextToy {
                        nextToySection(isRegular: false)
                            .transition(.opacity)
                    } else {
                        roundDotsIndicator
                    }
                }
                .frame(maxWidth: .infinity)

                // Right Column: 2 Drop-In Wells + Cauldron + Rinse Cup directly beside cauldron
                VStack(spacing: 6) {
                    dropInWellsRow(visualSize: 48, hitSize: 64)

                    HStack(alignment: .center, spacing: 14) {
                        cauldronButton(width: 132, scale: 0.85)
                        rinseButton(size: 64)
                    }
                }
                .frame(maxWidth: .infinity)
            }

            // Bottom Shelf: 3 Primary Paint Blobs (>= 64pt targets, >= 16pt spacing)
            primaryBlobsShelf(
                blobSize: 64,
                spacing: 18,
                snapMargin: snapMargin
            )
        }
    }

    // MARK: - Subviews

    private func waitingObjectSection(friendSize: CGFloat) -> some View {
        Button {
            controller.tapWaitingObject()
        } label: {
            HStack(spacing: 12) {
                WaitingFriendView(
                    friend: controller.currentRound.friend,
                    targetColor: controller.currentRound.targetColor,
                    isPainted: controller.isObjectPainted,
                    isNodding: controller.isWaitingObjectNodding,
                    reduceMotion: reduceMotion,
                    size: friendSize
                )
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: WaitingFriendFramePreferenceKey.self,
                            value: geo.frame(in: .named(stageSpaceName))
                        )
                    }
                )

                TargetSwatchMedallionView(
                    targetColor: controller.currentRound.targetColor,
                    isPulsing: controller.isTargetSwatchPulsing,
                    reduceMotion: reduceMotion
                )
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(CalmColors.surfaceTile.color.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )
            )
            .frame(minWidth: 72, minHeight: 72)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            "\(controller.currentRound.friend.accessibilityName), waiting for \(controller.currentRound.targetColor.accessibilityName)"
        )
    }

    private func dropInWellsRow(visualSize: CGFloat, hitSize: CGFloat) -> some View {
        HStack(spacing: 20) {
            ForEach(0..<2, id: \.self) { index in
                let blob = index < controller.wellBlobs.count ? controller.wellBlobs[index] : nil
                Button {
                    _ = controller.tapWell(index: index)
                } label: {
                    ZStack {
                        Circle()
                            .fill(CalmColors.surfaceSubtle.color)
                            .overlay(
                                Circle()
                                    .stroke(
                                        CalmColors.borderHairline.color,
                                        style: StrokeStyle(lineWidth: 2, dash: blob == nil ? [5, 4] : [])
                                    )
                            )
                            .frame(width: visualSize, height: visualSize)

                        if let blob {
                            PrimaryPaintBlobView(paint: blob, size: visualSize * 0.72)
                                .transition(.opacity)
                        }
                    }
                    .frame(minWidth: hitSize, minHeight: hitSize)
                    .contentShape(Circle())
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: DropTargetFramePreferenceKey.self,
                                value: [geo.frame(in: .named(stageSpaceName))]
                            )
                        }
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    blob.map { "Mixing well \(index + 1): \($0.accessibilityName)" }
                        ?? "Empty mixing well \(index + 1)"
                )
            }
        }
    }

    private func cauldronButton(width: CGFloat, scale: CGFloat) -> some View {
        let liquidColor: Color = {
            if let result = controller.mixResult {
                return result.token.color
            } else if let first = controller.wellBlobs.first {
                return first.token.color
            } else {
                return CalmColors.surfaceSubtle.color
            }
        }()

        let secondarySwirlColor: Color? = {
            if controller.wellBlobs.count == 2 {
                return controller.wellBlobs[1].token.color
            }
            return nil
        }()

        return Button {
            controller.tapCauldron()
        } label: {
            StorybookCauldronView(
                liquidColor: liquidColor,
                secondarySwirlColor: secondarySwirlColor,
                hasLiquid: controller.hasLiquid,
                isSwirling: controller.isSwirling,
                swirlBubblesVisible: controller.swirlBubblesVisible,
                isStirring: controller.isStirring,
                isDiscoverySettling: controller.isDiscoverySettling,
                reduceMotion: reduceMotion
            )
            .scaleEffect(scale)
            .frame(width: width, height: 112 * scale)
            .contentShape(Rectangle())
            .background(
                GeometryReader { geo in
                    let frame = geo.frame(in: .named(stageSpaceName))
                    Color.clear
                        .preference(key: DropTargetFramePreferenceKey.self, value: [frame])
                        .preference(key: CauldronFramePreferenceKey.self, value: frame)
                }
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            controller.mixResult.map { "Mixing cauldron with \($0.accessibilityName)" }
                ?? (controller.hasLiquid ? "Mixing cauldron with one color" : "Empty mixing cauldron")
        )
    }

    private func rinseButton(size: CGFloat) -> some View {
        Button {
            _ = controller.rinse()
        } label: {
            WaterCupRinseView(
                isHighlighted: controller.isRinseHighlighted,
                hasLiquid: controller.hasLiquid,
                size: size
            )
        }
        .buttonStyle(.plain)
        .disabled(!controller.hasLiquid || controller.isInputLocked)
        .accessibilityLabel("Rinse cauldron")
    }

    private func primaryBlobsShelf(
        blobSize: CGFloat,
        spacing: CGFloat,
        snapMargin: CGFloat
    ) -> some View {
        HStack(spacing: spacing) {
            ForEach(PrimaryPaintColor.allCases, id: \.self) { paint in
                draggablePaintBlob(
                    paint: paint,
                    size: blobSize,
                    snapMargin: snapMargin
                )
            }
        }
    }

    private func draggablePaintBlob(
        paint: PrimaryPaintColor,
        size: CGFloat,
        snapMargin: CGFloat
    ) -> some View {
        let isDragging = controller.draggingBlob == paint
        let currentOffset = isDragging ? controller.dragOffset : .zero

        return GeometryReader { geo in
            let frameInStage = geo.frame(in: .named(stageSpaceName))
            PrimaryPaintBlobView(paint: paint, size: size)
                .frame(width: size, height: size)
                .scaleEffect(isDragging && !reduceMotion ? 1.08 : 1.0)
                .shadow(
                    color: isDragging ? CalmColors.inkPrimary.color.opacity(0.06) : .clear,
                    radius: 8,
                    x: 0,
                    y: 4
                )
                .offset(currentOffset)
                .zIndex(isDragging ? 10 : 0)
                .contentShape(Rectangle())
                .onTapGesture {
                    controller.tapBlob(paint)
                }
                .gesture(
                    DragGesture(minimumDistance: 6, coordinateSpace: .named(stageSpaceName))
                        .onChanged { value in
                            controller.beginBlobDrag(paint)
                            controller.updateBlobDrag(offset: value.translation)
                        }
                        .onEnded { value in
                            let dropPoint = CGPoint(
                                x: frameInStage.midX + value.translation.width,
                                y: frameInStage.midY + value.translation.height
                            )
                            _ = controller.endBlobDrag(
                                paint,
                                dropPoint: dropPoint,
                                dropTargetFrames: dropTargetFrames,
                                snapMargin: snapMargin
                            )
                        }
                )
                .animation(
                    CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
                    value: isDragging
                )
        }
        .frame(width: size, height: size)
        .accessibilityLabel(paint.accessibilityName)
    }

    private func nextToySection(isRegular: Bool) -> some View {
        let buttonSize: CGFloat = isRegular ? 88 : 76
        return VStack(spacing: 8) {
            Button {
                controller.tapNextToy()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(CalmColors.accentSageTint.color)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                        )

                    Image(systemName: "arrow.right")
                        .font(.system(size: isRegular ? 32 : 26, weight: .bold, design: .rounded))
                        .foregroundStyle(CalmColors.inkPrimary.color)
                }
                .frame(width: buttonSize, height: buttonSize)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next toy")

            roundDotsIndicator
        }
    }

    private var roundDotsIndicator: some View {
        HStack(spacing: 6) {
            ForEach(ColorCauldronRound.allCases, id: \.self) { round in
                Circle()
                    .fill(
                        round == controller.currentRound
                            ? CalmColors.inkPrimary.color
                            : CalmColors.borderHairline.color
                    )
                    .frame(width: 7, height: 7)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Calm Overlays (Zero Confetti, <= 1.2s Static Rest)

    private func paintArcOverlay(isRegular: Bool) -> some View {
        let start = cauldronFrame.isEmpty
            ? CGPoint(x: metrics.stageSize.width * 0.5, y: metrics.stageSize.height * 0.55)
            : CGPoint(x: cauldronFrame.midX, y: cauldronFrame.minY + 18)
        let end = waitingFriendFrame.isEmpty
            ? CGPoint(x: metrics.stageSize.width * 0.5, y: metrics.stageSize.height * 0.25)
            : CGPoint(x: waitingFriendFrame.midX, y: waitingFriendFrame.midY)

        return Group {
            if reduceMotion {
                Circle()
                    .fill(controller.currentRound.targetColor.token.color)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                    .frame(width: isRegular ? 34 : 26, height: isRegular ? 34 : 26)
                    .position(end)
                    .opacity(paintArcProgress)
            } else {
                PaintArcDropletView(
                    color: controller.currentRound.targetColor.token.color,
                    diameter: isRegular ? 34 : 26,
                    start: start,
                    end: end,
                    arcLift: isRegular ? 44 : 32,
                    progress: paintArcProgress
                )
            }
        }
    }

    private func paintBlossomOverlay(isRegular: Bool) -> some View {
        let offsets: [CGSize] = [
            CGSize(width: -52, height: -20),
            CGSize(width: -24, height: -38),
            CGSize(width: 0, height: -44),
            CGSize(width: 26, height: -36),
            CGSize(width: 50, height: -18)
        ]
        let sizes: [CGFloat] = [12, 14, 15, 13, 12]

        return ZStack {
            if reduceMotion {
                Circle()
                    .fill(CalmColors.feedbackGentle.color.opacity(0.28))
                    .frame(width: isRegular ? 150 : 120, height: isRegular ? 150 : 120)
                    .offset(y: -120)
            } else {
                ForEach(0..<5, id: \.self) { idx in
                    Circle()
                        .fill(
                            idx.isMultiple(of: 2)
                                ? controller.currentRound.targetColor.token.color
                                : CalmColors.surfaceTile.color
                        )
                        .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.5))
                        .frame(width: sizes[idx], height: sizes[idx])
                        .offset(
                            x: offsets[idx].width,
                            y: (isRegular ? -150 : -125) + offsets[idx].height - (blossomDrifting ? 28 : 0)
                        )
                        .opacity(blossomDrifting ? 0.0 : 0.92)
                }
            }
        }
    }

    private func discoverySparklesOverlay(isRegular: Bool) -> some View {
        HStack(spacing: isRegular ? 64 : 48) {
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                .frame(width: 14, height: 14)

            Circle()
                .fill(CalmColors.surfaceTile.color)
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                .frame(width: 14, height: 14)
        }
        .offset(y: (isRegular ? -20 : -10) - (discoverySparkling && !reduceMotion ? 22 : 0))
        .opacity(discoverySparkling ? 0.0 : 0.9)
    }
}

private struct PaintArcDropletView: View, Animatable {
    let color: Color
    let diameter: CGFloat
    let start: CGPoint
    let end: CGPoint
    let arcLift: CGFloat
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let clamped = min(max(progress, 0), 1)
        let x = start.x + (end.x - start.x) * clamped
        let y = start.y + (end.y - start.y) * clamped - sin(clamped * .pi) * arcLift

        Circle()
            .fill(color)
            .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
            .frame(width: diameter, height: diameter)
            .position(x: x, y: y)
    }
}
