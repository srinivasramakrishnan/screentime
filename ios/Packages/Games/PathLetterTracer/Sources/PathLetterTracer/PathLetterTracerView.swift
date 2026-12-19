import CoreDesignSystem
import MiniGameKit
import SwiftUI

struct PathLetterTracerView: View {
    @Environment(\.calmStageMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    let controller: PathLetterTracerController

    @State private var loopArcProgress: CGFloat = 0
    @State private var petalsDrifting = false
    @State private var dragMovedBeyondTap = false
    @State private var dragDidAdvance = false

    private let ribbonAccentColors: [Color] = [
        CalmColors.accentSage.color,
        CalmColors.accentOchre.color,
        CalmColors.accentTerracotta.color,
        CalmColors.accentSoftPlum.color,
        CalmColors.accentDustySky.color
    ]

    var body: some View {
        let isRegular = metrics.layoutClass == .regular
        let isLandscape = metrics.isLandscape
        let isCompactLandscape = isLandscape && !isRegular && metrics.stageSize.height < 420
        let controlHitSize: CGFloat = isRegular ? 72 : 64
        let nextHitSize: CGFloat = isRegular ? 84 : 72
        let topClearance: CGFloat = isRegular ? 76 : (isCompactLandscape ? 10 : 64)
        let bottomBuffer: CGFloat = isRegular ? 24 : (isCompactLandscape ? 8 : 16)
        let horizontalPadding: CGFloat = isRegular ? 32 : (isCompactLandscape ? 24 : 20)

        ZStack {
            // 100% static calm garden paper tabletop backdrop
            CalmColors.canvasPrimary.color
                .ignoresSafeArea()

            if isCompactLandscape {
                compactLandscapeLayout(
                    controlHitSize: controlHitSize,
                    nextHitSize: nextHitSize
                )
                .padding(.horizontal, horizontalPadding)
                .padding(.top, topClearance)
                .padding(.bottom, bottomBuffer)
            } else {
                verticalLayout(
                    isRegular: isRegular,
                    controlHitSize: controlHitSize,
                    nextHitSize: nextHitSize
                )
                .frame(maxWidth: isRegular ? 860 : 540)
                .padding(.horizontal, horizontalPadding)
                .padding(.top, topClearance)
                .padding(.bottom, bottomBuffer)
            }
        }
        .onChange(of: controller.isLoopArcActive) { _, active in
            if active {
                loopArcProgress = 0
                withAnimation(
                    reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeInOut(duration: 0.48)
                ) {
                    loopArcProgress = 1
                }
            } else {
                loopArcProgress = 0
            }
        }
        .onChange(of: controller.showFloatingPetals) { _, show in
            if show {
                petalsDrifting = false
                withAnimation(
                    reduceMotion
                        ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                        : .easeOut(duration: 0.70)
                ) {
                    petalsDrifting = true
                }
            } else {
                petalsDrifting = false
            }
        }
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: controller.pathIndexInSet
        )
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: controller.pathSet
        )
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: controller.trailMode
        )
        .animation(
            reduceMotion
                ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                : .easeInOut(duration: 0.35),
            value: controller.isReadyForNext
        )
    }

    // MARK: - iPhone Portrait & iPad Layout

    private func verticalLayout(
        isRegular: Bool,
        controlHitSize: CGFloat,
        nextHitSize: CGFloat
    ) -> some View {
        let trackWidth: CGFloat = isRegular ? 36 : 28

        return VStack(spacing: isRegular ? 20 : 14) {
            // Top Utility Row (dot progress + Trail Toggle clear of shell Home & Parent Gate)
            HStack(alignment: .center) {
                Spacer()
                    .frame(width: controlHitSize)

                Spacer()

                pathDotsIndicator

                Spacer()

                trailModeToggleButton(hitSize: controlHitSize, iconSize: isRegular ? 36 : 30)
            }
            .frame(minHeight: controlHitSize)

            // Generous Rounded Tracing Mat
            tracingMat(
                isRegular: isRegular,
                isCompactLandscape: false,
                trackWidth: trackWidth,
                controlHitSize: controlHitSize
            )
            .frame(maxWidth: .infinity, maxHeight: isRegular ? 580 : 460)
            .layoutPriority(1)

            // Bottom Shelf: Guide Picker, Wordless Path Set Toggle, and Next Arrow (when complete)
            HStack(spacing: isRegular ? 24 : 18) {
                guidePickerButton(hitSize: controlHitSize, visualSize: isRegular ? 44 : 38)

                pathSetToggleButton(hitSize: controlHitSize, iconSize: isRegular ? 38 : 32)

                Spacer(minLength: 8)

                if controller.isReadyForNext {
                    nextArrowButton(hitSize: nextHitSize)
                        .transition(.opacity)
                }
            }
            .frame(minHeight: nextHitSize)
        }
    }

    // MARK: - Compact iPhone Landscape Layout (height < 420pt)

    private func compactLandscapeLayout(
        controlHitSize: CGFloat,
        nextHitSize: CGFloat
    ) -> some View {
        HStack(alignment: .center, spacing: 14) {
            // Mat column with compact top-centered dot indicator (keeps trailing rail short & clean)
            VStack(spacing: 6) {
                pathDotsIndicator
                    .frame(height: 14)
                    .padding(.top, 26)

                tracingMat(
                    isRegular: false,
                    isCompactLandscape: true,
                    trackWidth: 28,
                    controlHitSize: controlHitSize
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Compact 2x2 trailing control cluster (fits comfortably inside < 340pt heights, clear of Parent Gate)
            VStack(spacing: 10) {
                Spacer(minLength: 44)

                HStack(spacing: 10) {
                    trailModeToggleButton(hitSize: controlHitSize, iconSize: 28)
                    guidePickerButton(hitSize: controlHitSize, visualSize: 36)
                }

                HStack(spacing: 10) {
                    pathSetToggleButton(hitSize: controlHitSize, iconSize: 30)

                    if controller.isReadyForNext {
                        nextArrowButton(hitSize: controlHitSize)
                            .transition(.opacity)
                    } else {
                        Color.clear
                            .frame(width: controlHitSize, height: controlHitSize)
                    }
                }

                Spacer(minLength: 4)
            }
            .frame(width: controlHitSize * 2 + 10)
        }
    }

    // MARK: - Center Tracing Mat

    private func tracingMat(
        isRegular: Bool,
        isCompactLandscape: Bool,
        trackWidth: CGFloat,
        controlHitSize: CGFloat
    ) -> some View {
        let pathDef = controller.currentPath
        let matCornerRadius: CGFloat = isRegular ? 28 : 24
        let guideSize: CGFloat = isRegular ? 72 : 58
        let destinationSize: CGFloat = isRegular ? 76 : 64
        let startVisualSize: CGFloat = isRegular ? 44 : 40

        return GeometryReader { geo in
            let matSize = geo.size
            let startPt = pathDef.pointInView(at: 0.0, size: matSize)
            let endPt = pathDef.pointInView(at: 1.0, size: matSize)
            let baseGuidePt = pathDef.pointInView(at: controller.currentProgress, size: matSize)
            let baseAngle = pathDef.tangentAngleInView(at: controller.currentProgress, size: matSize)

            // Compute loop-arc offset during completion celebration (`<= 32pt` radius above destination)
            let guideDisplayPt: CGPoint = {
                if controller.isLoopArcActive && !reduceMotion {
                    let radius: CGFloat = min(32, min(matSize.width, matSize.height) * 0.09)
                    let theta = loopArcProgress * 2.0 * .pi
                    return CGPoint(
                        x: endPt.x + radius * sin(theta),
                        y: endPt.y - radius * (1.0 - cos(theta)) - (isRegular ? 12 : 8)
                    )
                } else if controller.isComplete {
                    return CGPoint(x: endPt.x, y: endPt.y - (isRegular ? 14 : 10))
                }
                return baseGuidePt
            }()

            let guideRotationDegrees: Double = {
                if controller.isComplete { return 0 }
                return Double(baseAngle * 180.0 / .pi)
            }()

            // Keep side-profile guides (Honeybee & Garden Snail) right-side-up on leftward arcs
            let shouldFlipGuideVertically: Bool = {
                guard !controller.isComplete else { return false }
                guard controller.activeGuide == .bee || controller.activeGuide == .snail else { return false }
                return cos(baseAngle) < 0
            }()

            ZStack {
                // Static matte paper mat surface
                RoundedRectangle(cornerRadius: matCornerRadius, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: matCornerRadius, style: .continuous)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )

                // Letter Anchor Medallion (Letters Pack only)
                // Portrait/iPad: top-trailing interior corner; Compact Landscape: top-leading interior corner
                if let anchor = pathDef.letterAnchor {
                    letterAnchorMedallion(
                        anchor: anchor,
                        hitSize: controlHitSize,
                        isRegular: isRegular
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: isCompactLandscape ? .topLeading : .topTrailing)
                    .padding(isRegular ? 16 : 8)
                }

                // Thick dotted track + static directional chevron-dashes + traced trail
                Canvas { context, size in
                    drawDottedTrackAndChevrons(
                        context: context,
                        pathDef: pathDef,
                        size: size,
                        trackWidth: trackWidth
                    )
                    drawActiveTrail(
                        context: context,
                        pathDef: pathDef,
                        size: size,
                        progress: controller.currentProgress,
                        trackWidth: trackWidth
                    )
                }
                .allowsHitTesting(false)

                // Blossom Trail flat matte flower stamps along traced path
                if controller.trailMode == .blossom && controller.currentProgress > 0.04 {
                    blossomTrailStamps(pathDef: pathDef, matSize: matSize, isRegular: isRegular)
                        .allowsHitTesting(false)
                }

                // Start Medallion (t = 0.0) — static matte accentSage circle.
                // Hit-testing is unified on the mat DragGesture so tracing from t=0.0 is never intercepted.
                StartMedallionView(visualDiameter: startVisualSize)
                    .frame(width: controlHitSize, height: controlHitSize)
                    .position(startPt)
                    .allowsHitTesting(false)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(controller.isComplete ? "Replay path from start" : "Start point")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction {
                        controller.tapStartMedallion()
                    }

                // Destination Bud / Leaf (t = 1.0) — hit-testing unified on mat DragGesture.
                TracerDestinationView(
                    kind: controller.activeDestination,
                    isBloomed: controller.isBlooming,
                    isNodding: controller.isDestinationNodding,
                    reduceMotion: reduceMotion,
                    size: destinationSize
                )
                .frame(width: max(controlHitSize, destinationSize), height: max(controlHitSize, destinationSize))
                .position(endPt)
                .allowsHitTesting(false)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(
                    controller.isBlooming
                        ? "Bloomed \(controller.activeDestination.accessibilityName)"
                        : "Resting \(controller.activeDestination.accessibilityName)"
                )
                .accessibilityAddTraits(.isButton)
                .accessibilityAction {
                    controller.tapDestination()
                }

                // Calm 5-petal float celebration (zero confetti, settles <= 1.2s)
                if controller.showFloatingPetals {
                    floatingPetalsOverlay(center: endPt, isRegular: isRegular)
                        .allowsHitTesting(false)
                }

                // Active Guide Character sitting calmly at currentProgress (zero idle motion)
                TracerGuideCharacterView(kind: controller.activeGuide, size: guideSize)
                    .scaleEffect(y: shouldFlipGuideVertically ? -1 : 1)
                    .rotationEffect(.degrees(guideRotationDegrees))
                    .scaleEffect(controller.isDraggingGuide && !reduceMotion ? 1.07 : 1.0)
                    .position(guideDisplayPt)
                    .animation(
                        reduceMotion
                            ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                            : .easeOut(duration: 0.16),
                        value: controller.isDraggingGuide
                    )
                    .allowsHitTesting(false)
                    .accessibilityLabel("\(controller.activeGuide.accessibilityName) guide")
            }
            .contentShape(RoundedRectangle(cornerRadius: matCornerRadius, style: .continuous))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let travel = hypot(value.translation.width, value.translation.height)
                        if travel > 8 {
                            dragMovedBeyondTap = true
                        }
                        let progressBefore = controller.currentProgress
                        if !controller.isDraggingGuide {
                            _ = controller.beginTrace(
                                at: value.location,
                                matSize: matSize,
                                isRegular: isRegular
                            )
                        } else {
                            controller.updateTrace(
                                to: value.location,
                                matSize: matSize,
                                isRegular: isRegular
                            )
                        }
                        if controller.currentProgress > progressBefore {
                            dragDidAdvance = true
                        }
                    }
                    .onEnded { value in
                        let loc = value.location
                        let tapHitRadius = max(controlHitSize * 0.55, 36)
                        let wasTap = !dragMovedBeyondTap && !dragDidAdvance

                        if wasTap {
                            let distToStart = hypot(loc.x - startPt.x, loc.y - startPt.y)
                            let distToEnd = hypot(loc.x - endPt.x, loc.y - endPt.y)

                            if controller.isComplete && distToStart <= tapHitRadius {
                                controller.tapStartMedallion()
                            } else if distToEnd <= tapHitRadius {
                                controller.tapDestination()
                            } else if !controller.isComplete {
                                _ = controller.tapTrack(
                                    at: loc,
                                    matSize: matSize,
                                    isRegular: isRegular
                                )
                            }
                        }

                        controller.endTrace()
                        dragMovedBeyondTap = false
                        dragDidAdvance = false
                    }
            )
        }
    }

    // MARK: - Canvas Drawing Helpers

    private func drawDottedTrackAndChevrons(
        context: GraphicsContext,
        pathDef: TracerPathDefinition,
        size: CGSize,
        trackWidth: CGFloat
    ) {
        let samples = pathDef.samples
        guard samples.count >= 2 else { return }

        var trackPath = Path()
        trackPath.move(to: CGPoint(x: samples[0].x * size.width, y: samples[0].y * size.height))
        for i in 1..<samples.count {
            trackPath.addLine(to: CGPoint(x: samples[i].x * size.width, y: samples[i].y * size.height))
        }

        // Soft backing rail
        context.stroke(
            trackPath,
            with: .color(CalmColors.surfaceSubtle.color),
            style: StrokeStyle(lineWidth: trackWidth, lineCap: .round, lineJoin: .round)
        )

        // Thick dotted guide track — full opacity inkMuted in Dark Mode for crisp dim-cabin contrast
        let dotColor = colorScheme == .dark
            ? CalmColors.inkMuted.color.opacity(0.95)
            : CalmColors.inkMuted.color.opacity(0.80)
        context.stroke(
            trackPath,
            with: .color(dotColor),
            style: StrokeStyle(
                lineWidth: max(5, trackWidth * 0.22),
                lineCap: .round,
                lineJoin: .round,
                dash: [2, trackWidth * 0.62]
            )
        )

        // Quiet static directional chevrons spaced along tangent
        let chevronPositions: [CGFloat] = [0.20, 0.45, 0.70, 0.88]
        let chevronSize: CGFloat = trackWidth * 0.28
        for t in chevronPositions {
            let pt = pathDef.pointInView(at: t, size: size)
            let angle = pathDef.tangentAngleInView(at: t, size: size)
            let cosA = cos(angle)
            let sinA = sin(angle)

            func rot(_ lx: CGFloat, _ ly: CGFloat) -> CGPoint {
                CGPoint(
                    x: pt.x + lx * cosA - ly * sinA,
                    y: pt.y + lx * sinA + ly * cosA
                )
            }

            var chevron = Path()
            chevron.move(to: rot(-chevronSize * 0.6, -chevronSize))
            chevron.addLine(to: rot(chevronSize * 0.6, 0))
            chevron.addLine(to: rot(-chevronSize * 0.6, chevronSize))
            context.stroke(
                chevron,
                with: .color(dotColor.opacity(0.9)),
                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
            )
        }
    }

    private func drawActiveTrail(
        context: GraphicsContext,
        pathDef: TracerPathDefinition,
        size: CGSize,
        progress: CGFloat,
        trackWidth: CGFloat
    ) {
        guard progress > 0.005 else { return }
        let segmentCount = 8
        let segStep = 1.0 / CGFloat(segmentCount)

        let ribbonStrokeWidth = controller.trailMode == .ribbon
            ? trackWidth * 0.74
            : trackWidth * 0.38

        for segIdx in 0..<segmentCount {
            let segStart = CGFloat(segIdx) * segStep
            guard segStart < progress else { break }
            let segEnd = min(progress, segStart + segStep)
            guard segEnd > segStart else { continue }

            var segPath = Path()
            let steps = 10
            for s in 0...steps {
                let t = segStart + (segEnd - segStart) * (CGFloat(s) / CGFloat(steps))
                let pt = pathDef.pointInView(at: t, size: size)
                if s == 0 {
                    segPath.move(to: pt)
                } else {
                    segPath.addLine(to: pt)
                }
            }

            let color = ribbonAccentColors[segIdx % ribbonAccentColors.count]
            context.stroke(
                segPath,
                with: .color(color),
                style: StrokeStyle(lineWidth: ribbonStrokeWidth, lineCap: .round, lineJoin: .round)
            )
        }
    }

    private func blossomTrailStamps(
        pathDef: TracerPathDefinition,
        matSize: CGSize,
        isRegular: Bool
    ) -> some View {
        let stampStep: CGFloat = 0.085
        let stampCount = Int(floor(Double(controller.currentProgress / stampStep)))
        let stampSize: CGFloat = isRegular ? 18 : 15

        return ZStack {
            ForEach(1...max(1, stampCount), id: \.self) { idx in
                if CGFloat(idx) * stampStep <= controller.currentProgress {
                    let t = CGFloat(idx) * stampStep
                    let pt = pathDef.pointInView(at: t, size: matSize)
                    let color = ribbonAccentColors[idx % ribbonAccentColors.count]
                    BlossomStampView(color: color, size: stampSize)
                        .position(pt)
                }
            }
        }
    }

    // MARK: - 5 Soft Matte Floating Petals (<= 1.2s Static Rest)

    private func floatingPetalsOverlay(center: CGPoint, isRegular: Bool) -> some View {
        let offsets: [CGSize] = [
            CGSize(width: -36, height: -18),
            CGSize(width: -18, height: -34),
            CGSize(width: 0, height: -38),
            CGSize(width: 20, height: -32),
            CGSize(width: 36, height: -16)
        ]
        let sizes: [CGFloat] = [13, 14, 15, 13, 12]
        let petalFills: [Color] = colorScheme == .dark
            ? [
                CalmColors.accentTerracotta.color.opacity(0.65),
                CalmColors.accentOchre.color.opacity(0.65),
                CalmColors.accentSoftPlum.color.opacity(0.65),
                CalmColors.accentTerracotta.color.opacity(0.65),
                CalmColors.accentOchre.color.opacity(0.65)
            ]
            : [
                CalmColors.accentTerracottaTint.color,
                CalmColors.accentOchreTint.color,
                CalmColors.accentSoftPlumTint.color,
                CalmColors.surfaceTile.color,
                CalmColors.accentTerracottaTint.color
            ]
        let edgeColor = colorScheme == .dark
            ? CalmColors.inkMuted.color
            : CalmColors.inkPrimary.color.opacity(0.55)

        return ZStack {
            if reduceMotion {
                Circle()
                    .fill(CalmColors.feedbackGentle.color.opacity(0.28))
                    .frame(width: isRegular ? 112 : 92, height: isRegular ? 112 : 92)
                    .position(center)
            } else {
                ForEach(0..<5, id: \.self) { idx in
                    Ellipse()
                        .fill(petalFills[idx])
                        .overlay(
                            Ellipse()
                                .stroke(edgeColor, lineWidth: 1.0)
                        )
                        .frame(width: sizes[idx], height: sizes[idx] * 1.25)
                        .position(
                            x: center.x + offsets[idx].width,
                            y: center.y + offsets[idx].height - (petalsDrifting ? 28 : 0)
                        )
                        .rotationEffect(.degrees(Double(idx - 2) * 18))
                        .opacity(petalsDrifting ? 0.0 : 0.95)
                }
            }
        }
    }

    // MARK: - Controls (All >= 64pt iPhone / >= 72pt iPad)

    private func letterAnchorMedallion(
        anchor: LetterAnchorKind,
        hitSize: CGFloat,
        isRegular: Bool
    ) -> some View {
        Button {
            controller.tapLetterAnchor()
        } label: {
            HStack(spacing: 6) {
                Text(anchor.glyph)
                    .font(.system(size: isRegular ? 30 : 24, weight: .bold, design: .rounded))
                    .foregroundStyle(CalmColors.inkPrimary.color)

                LetterAnchorSilhouetteView(kind: anchor, size: isRegular ? 48 : 42)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(CalmColors.surfaceSubtle.color.opacity(0.85))
                    .overlay(
                        Capsule()
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )
            )
            .frame(minWidth: hitSize, minHeight: hitSize)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .scaleEffect(controller.isAnchorNodding && !reduceMotion ? 1.08 : 1.0)
        .animation(
            reduceMotion
                ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                : .easeInOut(duration: 0.30),
            value: controller.isAnchorNodding
        )
        .accessibilityLabel(anchor.accessibilityName)
    }

    private func trailModeToggleButton(hitSize: CGFloat, iconSize: CGFloat) -> some View {
        Button {
            controller.toggleTrailMode()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )
                TrailModeToggleIcon(mode: controller.trailMode, size: iconSize)
            }
            .frame(width: hitSize, height: hitSize)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Switch trail style, current \(controller.trailMode.accessibilityName)")
    }

    private func guidePickerButton(hitSize: CGFloat, visualSize: CGFloat) -> some View {
        Button {
            controller.cycleGuide()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )
                TracerGuideCharacterView(kind: controller.activeGuide, size: visualSize)
            }
            .frame(width: hitSize, height: hitSize)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Switch guide character, current \(controller.activeGuide.accessibilityName)")
    }

    private func pathSetToggleButton(hitSize: CGFloat, iconSize: CGFloat) -> some View {
        Button {
            controller.togglePathSet()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        controller.pathSet == .earlyLetters
                            ? CalmColors.accentSageTint.color
                            : CalmColors.surfaceTile.color
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )
                PathSetToggleIcon(activeSet: controller.pathSet, size: iconSize)
            }
            .frame(width: hitSize, height: hitSize)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Switch between paths and letters, current \(controller.pathSet.accessibilityName)")
    }

    private func nextArrowButton(hitSize: CGFloat) -> some View {
        Button {
            controller.tapNextPath()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(CalmColors.accentSageTint.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                Image(systemName: "arrow.right")
                    .font(.system(size: hitSize * 0.36, weight: .bold, design: .rounded))
                    .foregroundStyle(CalmColors.inkPrimary.color)
            }
            .frame(width: hitSize, height: hitSize)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Next path")
    }

    private var pathDotsIndicator: some View {
        HStack(spacing: 7) {
            ForEach(0..<controller.pathsInCurrentSet.count, id: \.self) { idx in
                Circle()
                    .fill(
                        idx == controller.pathIndexInSet
                            ? CalmColors.inkPrimary.color
                            : CalmColors.borderHairline.color
                    )
                    .frame(width: 8, height: 8)
            }
        }
        .accessibilityHidden(true)
    }
}
