import CoreDesignSystem
import MiniGameKit
import SwiftUI

public struct ReusableStickerSandboxView: View {
    @ObservedObject var controller: ReusableStickerSandboxController

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.calmStageMetrics) private var stageMetrics

    // Active drag tracking in the shared root coordinate space
    @State private var activeTrayDragKind: StickerKind?
    @State private var activeTrayDragPoint: CGPoint = .zero
    @State private var activePlacedDragID: UUID?
    @State private var activePlacedDragPoint: CGPoint = .zero
    @State private var canvasFrame: CGRect = .zero
    @State private var trayFrame: CGRect = .zero

    public init(controller: ReusableStickerSandboxController) {
        self.controller = controller
    }

    private var isRegular: Bool {
        stageMetrics.layoutClass == .regular
    }

    private var isCompactLandscape: Bool {
        !isRegular && (stageMetrics.isLandscape || stageMetrics.stageSize.height < 420)
    }

    private var isNarrowPortrait: Bool {
        !isRegular && !isCompactLandscape
    }

    private var isDismissHintActive: Bool {
        guard activePlacedDragID != nil, trayFrame.height > 0 else { return false }
        return ReusableStickerSandboxState.isInDismissZone(
            stickerCenterY: activePlacedDragPoint.y,
            trayTopY: trayFrame.minY
        )
    }

    public var body: some View {
        let controlSize: CGFloat = isRegular ? 76 : CalmTouchTargets.iPhoneControlMin
        let cameraSize: CGFloat = isRegular ? 80 : (isNarrowPortrait ? 64 : 68)
        let trayHeight: CGFloat = isRegular ? 124 : (isCompactLandscape ? 92 : 104)
        let trayStickerSize: CGFloat = isRegular ? 84 : (isCompactLandscape ? 68 : 72)
        let traySpacing: CGFloat = isRegular ? 20 : 16
        let canvasStickerBase: CGFloat = isRegular ? 96 : (isCompactLandscape ? 72 : 82)
        let homeClearance: CGFloat = isRegular ? 96 : 80

        ZStack {
            VStack(spacing: 0) {
                topChrome(
                    controlSize: controlSize,
                    cameraSize: cameraSize,
                    homeClearance: homeClearance
                )
                .padding(.horizontal, isRegular ? 24 : 12)
                .padding(.top, isRegular ? 12 : 6)
                .padding(.bottom, isNarrowPortrait ? 6 : 8)

                // Center Scenic Backdrop Canvas
                scenicCanvas(stickerBaseSize: canvasStickerBase)
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear { canvasFrame = geo.frame(in: .named("stickerRoot")) }
                                .onChange(of: geo.frame(in: .named("stickerRoot"))) { _, newValue in
                                    canvasFrame = newValue
                                }
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: isRegular ? 24 : 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: isRegular ? 24 : 18, style: .continuous)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1)
                    )
                    .padding(.horizontal, isRegular ? 24 : 10)
                    .padding(.bottom, isCompactLandscape ? 4 : 8)

                // Bottom Sticker Tray (with category jump-pills)
                bottomTray(
                    height: trayHeight,
                    stickerSize: trayStickerSize,
                    spacing: traySpacing
                )
            }

            // Floating drag preview when picking a sticker up from the tray
            if let dragKind = activeTrayDragKind {
                let previewSize = canvasStickerBase * dragKind.relativeScale
                StickerArtworkView(kind: dragKind, strokeWidth: 2.5)
                    .frame(width: previewSize, height: previewSize)
                    .scaleEffect(reduceMotion ? 1.0 : 1.08)
                    .shadow(
                        color: CalmElevation.lightShadowColor.opacity(CalmElevation.lightShadowOpacity),
                        radius: CalmElevation.lightShadowRadius,
                        x: 0,
                        y: CalmElevation.lightShadowOffsetY
                    )
                    .position(activeTrayDragPoint)
                    .allowsHitTesting(false)
            }

            // Soft warm parchment shutter veil (never pure #FFFFFF strobe)
            if controller.shutterVeilOpacity > 0.001 {
                CalmColors.surfaceTile.color
                    .opacity(controller.shutterVeilOpacity)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .coordinateSpace(name: "stickerRoot")
        .background(CalmColors.canvasPrimary.color.ignoresSafeArea())
        .sheet(isPresented: $controller.isGalleryPresented) {
            StickerGallerySheetView(controller: controller)
                .presentationDetents([.large])
                .presentationCornerRadius(CalmRadii.sheetCornerRadius)
        }
    }

    // MARK: - Responsive Top Chrome

    @ViewBuilder
    private func topChrome(controlSize: CGFloat, cameraSize: CGFloat, homeClearance: CGFloat) -> some View {
        if isNarrowPortrait {
            // Portrait iPhone (375pt–430pt): slim 2nd row for 4 backdrop medallions so every button stays >= 64pt
            VStack(spacing: 6) {
                HStack(spacing: 12) {
                    Color.clear
                        .frame(width: homeClearance, height: controlSize)
                        .allowsHitTesting(false)
                    Spacer(minLength: 8)
                    cameraButton(size: cameraSize)
                    galleryButton(size: controlSize)
                }

                HStack(spacing: 12) {
                    ForEach(StickerBackdrop.allCases) { backdrop in
                        backdropButton(backdrop: backdrop, size: 64)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        } else {
            // iPhone Landscape & iPad Portrait/Landscape: single top strip
            HStack(spacing: isRegular ? 16 : 10) {
                Color.clear
                    .frame(width: homeClearance, height: controlSize)
                    .allowsHitTesting(false)

                Spacer(minLength: 8)

                HStack(spacing: isRegular ? 16 : 8) {
                    ForEach(StickerBackdrop.allCases) { backdrop in
                        backdropButton(backdrop: backdrop, size: controlSize)
                    }
                }

                Spacer(minLength: 8)

                cameraButton(size: cameraSize)
                galleryButton(size: controlSize)
            }
            .frame(height: max(controlSize, cameraSize))
        }
    }

    private func backdropButton(backdrop: StickerBackdrop, size: CGFloat) -> some View {
        let isSelected = controller.state.backdrop == backdrop
        let visualSize = isRegular ? size * 0.88 : min(size, 56)

        return Button {
            controller.switchBackdrop(to: backdrop)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? CalmColors.accentOchreTint.color : CalmColors.surfaceTile.color)
                    .frame(width: visualSize, height: visualSize)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                isSelected ? CalmColors.inkPrimary.color : CalmColors.borderHairline.color,
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
                BackdropMedallionIcon(backdrop: backdrop, strokeWidth: 2.5)
                    .frame(width: visualSize * 0.72, height: visualSize * 0.72)
            }
            .frame(minWidth: size, minHeight: size)
            .contentShape(Rectangle())
        }
        .buttonStyle(CalmTactilePressStyle(reduceMotion: reduceMotion))
        .accessibilityLabel(backdrop.accessibilityTitle)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func cameraButton(size: CGFloat) -> some View {
        Button {
            controller.captureSnapshot(reduceMotion: reduceMotion)
        } label: {
            ZStack {
                Circle()
                    .fill(CalmColors.accentOchreTint.color)
                    .frame(width: size, height: size)
                    .overlay(
                        Circle()
                            .stroke(CalmColors.accentOchre.color, lineWidth: 3)
                    )
                    .overlay(
                        Circle()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                            .padding(2)
                    )

                Image(systemName: "camera.fill")
                    .font(.system(size: size * 0.36, weight: .semibold, design: .rounded))
                    .foregroundStyle(CalmColors.inkPrimary.color)
            }
            .frame(minWidth: size, minHeight: size)
            .contentShape(Circle())
        }
        .buttonStyle(CalmTactilePressStyle(reduceMotion: reduceMotion))
        .accessibilityLabel("Take picture of scene")
    }

    private func galleryButton(size: CGFloat) -> some View {
        let latest = controller.state.gallery.last

        return Button {
            controller.isGalleryPresented = true
            controller.notifyPickup()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: size, height: size)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2)
                    )

                if let latest {
                    StickerSnapshotThumbnailView(snapshot: latest)
                        .frame(width: size - 8, height: size - 8)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: size * 0.36, weight: .medium, design: .rounded))
                        .foregroundStyle(CalmColors.inkMuted.color)
                }
            }
            .scaleEffect(reduceMotion ? 1.0 : controller.galleryPulseScale)
            .opacity(controller.galleryPulseOpacity)
            .frame(minWidth: size, minHeight: size)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(CalmTactilePressStyle(reduceMotion: reduceMotion))
        .accessibilityLabel(latest == nil ? "Open empty picture gallery" : "Open saved pictures gallery")
    }

    // MARK: - Center Scenic Canvas

    private func scenicCanvas(stickerBaseSize: CGFloat) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                StickerBackdropCanvas(backdrop: controller.state.backdrop)
                    .id(controller.state.backdrop)
                    .transition(.opacity)
                    .animation(
                        CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                        value: controller.state.backdrop
                    )

                ForEach(controller.state.placedStickers) { sticker in
                    let isDraggingThis = activePlacedDragID == sticker.id
                    let size = stickerBaseSize * sticker.kind.relativeScale
                    let hitSize = max(CalmTouchTargets.iPhoneControlMin, size)

                    let positionPoint: CGPoint = {
                        if isDraggingThis {
                            return CGPoint(
                                x: activePlacedDragPoint.x - canvasFrame.minX,
                                y: activePlacedDragPoint.y - canvasFrame.minY
                            )
                        }
                        return CGPoint(
                            x: w * sticker.normalizedX,
                            y: h * sticker.normalizedY
                        )
                    }()

                    PlacedStickerItemView(
                        sticker: sticker,
                        visualSize: size,
                        hitSize: hitSize,
                        isAnimating: controller.animatedStickerIDs.contains(sticker.id),
                        isLanding: controller.landingStickerIDs.contains(sticker.id),
                        isDragging: isDraggingThis,
                        reduceMotion: reduceMotion
                    )
                    .position(positionPoint)
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .named("stickerRoot"))
                            .onChanged { value in
                                let distance = hypot(value.translation.width, value.translation.height)
                                if distance > 8 {
                                    if activePlacedDragID != sticker.id {
                                        activePlacedDragID = sticker.id
                                        controller.bringToFront(id: sticker.id)
                                    }
                                    activePlacedDragPoint = value.location
                                }
                            }
                            .onEnded { value in
                                let distance = hypot(value.translation.width, value.translation.height)
                                if distance <= 8 {
                                    controller.tapPlacedSticker(sticker)
                                } else if trayFrame.height > 0 && ReusableStickerSandboxState.isInDismissZone(
                                    stickerCenterY: value.location.y,
                                    trayTopY: trayFrame.minY
                                ) {
                                    controller.dismissSticker(id: sticker.id)
                                } else if canvasFrame.width > 0 && canvasFrame.height > 0 {
                                    let nx = Double((value.location.x - canvasFrame.minX) / canvasFrame.width)
                                    let ny = Double((value.location.y - canvasFrame.minY) / canvasFrame.height)
                                    controller.moveSticker(id: sticker.id, toNormalizedX: nx, y: ny)
                                }
                                activePlacedDragID = nil
                            }
                    )
                }

                // Calm poof puffs on dismiss / FIFO eviction
                ForEach(controller.activePoofs) { poof in
                    StickerPoofView(reduceMotion: reduceMotion)
                        .position(
                            x: w * poof.normalizedX,
                            y: h * poof.normalizedY
                        )
                }
            }
            .frame(width: w, height: h)
        }
    }

    // MARK: - Bottom Scrollable Sticker Tray

    private func bottomTray(height: CGFloat, stickerSize: CGFloat, spacing: CGFloat) -> some View {
        let pillHitSize: CGFloat = isRegular ? CalmTouchTargets.iPadControlMin : CalmTouchTargets.iPhoneControlMin

        return ScrollViewReader { scrollProxy in
            Group {
                if isCompactLandscape {
                    // Compact iPhone Landscape (height < 420pt): 4 category jump-pills sit beside the
                    // scrollable sticker shelf so every pill keeps a full >= 64×64pt hit target with
                    // zero extra vertical chrome eating into the scenic canvas.
                    HStack(spacing: 8) {
                        HStack(spacing: 4) {
                            ForEach(StickerCategory.allCases) { category in
                                categoryJumpPill(category: category, pillHitSize: pillHitSize, scrollProxy: scrollProxy)
                            }
                        }
                        .padding(.leading, 8)

                        trayShelf(height: height, stickerSize: stickerSize, spacing: spacing)
                    }
                    .background(CalmColors.surfaceSubtle.color)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(CalmColors.borderHairline.color)
                            .frame(height: 1)
                    }
                } else {
                    VStack(spacing: 2) {
                        // Quiet 4-category jump pills (>= 64×64pt iPhone / >= 72×72pt iPad)
                        HStack(spacing: isRegular ? 16 : 12) {
                            ForEach(StickerCategory.allCases) { category in
                                categoryJumpPill(category: category, pillHitSize: pillHitSize, scrollProxy: scrollProxy)
                            }
                        }
                        .padding(.top, 2)

                        trayShelf(height: height, stickerSize: stickerSize, spacing: spacing)
                            .background(CalmColors.surfaceSubtle.color)
                            .overlay(alignment: .top) {
                                Rectangle()
                                    .fill(CalmColors.borderHairline.color)
                                    .frame(height: 1)
                            }
                    }
                }
            }
            .animation(
                .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.20),
                value: isDismissHintActive
            )
        }
    }

    private func categoryJumpPill(
        category: StickerCategory,
        pillHitSize: CGFloat,
        scrollProxy: ScrollViewProxy
    ) -> some View {
        let isSelected = controller.selectedCategory == category
        return Button {
            controller.selectedCategory = category
            if let first = category.stickers.first {
                withAnimation(.easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.30)) {
                    scrollProxy.scrollTo(first, anchor: .leading)
                }
            }
        } label: {
            Image(systemName: category.symbolName)
                .font(.system(size: isRegular ? 18 : 16, weight: .semibold))
                .foregroundStyle(isSelected ? CalmColors.inkPrimary.color : CalmColors.inkSecondary.color)
                .frame(width: isRegular ? 56 : 48, height: isRegular ? 40 : 34)
                .background(
                    Capsule(style: .continuous)
                        .fill(isSelected ? CalmColors.accentOchreTint.color : CalmColors.surfaceTile.color)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(
                            isSelected ? CalmColors.inkPrimary.color : CalmColors.borderHairline.color,
                            lineWidth: isSelected ? 1.5 : 1
                        )
                )
                .frame(minWidth: pillHitSize, minHeight: pillHitSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(category.accessibilityTitle)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func trayShelf(height: CGFloat, stickerSize: CGFloat, spacing: CGFloat) -> some View {
        ZStack {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(StickerKind.allCases) { kind in
                        trayStickerCell(kind: kind, stickerSize: stickerSize)
                            .id(kind)
                    }
                }
                .padding(.horizontal, isRegular ? 24 : 16)
                .padding(.vertical, 6)
            }
            .frame(height: height)
            .opacity(isDismissHintActive ? 0.30 : 1.0)

            // Quiet dismiss wash hint when dragging a placed sticker deep into tray
            if isDismissHintActive {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(CalmColors.accentTerracottaTint.color.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                CalmColors.accentTerracotta.color,
                                style: StrokeStyle(lineWidth: 2, dash: [8, 6])
                            )
                    )
                    .overlay(
                        Image(systemName: "cloud")
                            .font(.system(size: isRegular ? 34 : 28, weight: .medium))
                            .foregroundStyle(CalmColors.inkSecondary.color)
                    )
                    .padding(.horizontal, isRegular ? 24 : 12)
                    .padding(.vertical, 8)
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }
        }
        .background(
            GeometryReader { geo in
                Color.clear
                    .onAppear { trayFrame = geo.frame(in: .named("stickerRoot")) }
                    .onChange(of: geo.frame(in: .named("stickerRoot"))) { _, newValue in
                        trayFrame = newValue
                    }
            }
        )
    }

    private func trayStickerCell(kind: StickerKind, stickerSize: CGFloat) -> some View {
        let renderScale = min(1.0, kind.relativeScale * 0.90)
        let visualSize = stickerSize * renderScale

        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1)
                )
            StickerArtworkView(kind: kind, strokeWidth: 2.5)
                .frame(width: visualSize, height: visualSize)
        }
        .frame(width: stickerSize, height: stickerSize)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(kind.accessibilityTitle)
        .accessibilityAddTraits(.isButton)
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named("stickerRoot"))
                .onChanged { value in
                    let distance = hypot(value.translation.width, value.translation.height)
                    // Only start upward tray drag if movement is primarily vertical (lets horizontal ScrollView scroll freely)
                    if activeTrayDragKind == nil, distance > 10, abs(value.translation.height) > abs(value.translation.width) {
                        activeTrayDragKind = kind
                        activeTrayDragPoint = value.location
                        controller.notifyPickup()
                    } else if activeTrayDragKind == kind {
                        activeTrayDragPoint = value.location
                    }
                }
                .onEnded { value in
                    let distance = hypot(value.translation.width, value.translation.height)
                    if activeTrayDragKind == kind {
                        if canvasFrame.contains(value.location), canvasFrame.width > 0, canvasFrame.height > 0 {
                            let nx = Double((value.location.x - canvasFrame.minX) / canvasFrame.width)
                            let ny = Double((value.location.y - canvasFrame.minY) / canvasFrame.height)
                            controller.placeStickerFromTray(
                                kind,
                                normalizedX: nx,
                                normalizedY: ny,
                                reduceMotion: reduceMotion
                            )
                        }
                        activeTrayDragKind = nil
                    } else if distance <= 10 {
                        // Age-3 tap-to-stamp fallback
                        controller.stampSticker(kind, reduceMotion: reduceMotion)
                    }
                }
        )
    }
}

// MARK: - Placed Sticker View with Child-Driven Non-Looping Animations

private struct PlacedStickerItemView: View {
    let sticker: PlacedSticker
    let visualSize: CGFloat
    let hitSize: CGFloat
    let isAnimating: Bool
    let isLanding: Bool
    let isDragging: Bool
    let reduceMotion: Bool

    @State private var hopOffset: CGFloat = 0
    @State private var wiggleDegrees: Double = 0
    @State private var spinDegrees: Double = 0
    @State private var bobDegrees: Double = 0
    @State private var landingScale: CGFloat = 1.0
    @State private var reduceMotionOpacity: Double = 1.0
    @State private var reactionTask: Task<Void, Never>?

    var body: some View {
        StickerArtworkView(kind: sticker.kind, strokeWidth: 2.5)
            .frame(width: visualSize, height: visualSize)
            .scaleEffect(effectiveScale)
            .rotationEffect(.degrees(wiggleDegrees + spinDegrees + bobDegrees))
            .offset(y: hopOffset)
            .opacity(reduceMotionOpacity)
            .shadow(
                color: isDragging
                    ? CalmElevation.lightShadowColor.opacity(CalmElevation.lightShadowOpacity)
                    : .clear,
                radius: CalmElevation.lightShadowRadius,
                x: 0,
                y: CalmElevation.lightShadowOffsetY
            )
            .frame(width: hitSize, height: hitSize)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(sticker.kind.accessibilityTitle)
            .accessibilityAddTraits(.isButton)
            .onChange(of: isLanding, initial: true) { _, landing in
                guard landing else { return }
                playLandingBounce()
            }
            .onChange(of: isAnimating) { _, animating in
                if animating {
                    playTapReaction()
                } else {
                    cancelTapReaction()
                }
            }
            .onDisappear {
                cancelTapReaction()
            }
    }

    private var effectiveScale: CGFloat {
        if isDragging && !reduceMotion {
            return 1.08
        }
        return landingScale
    }

    private func playLandingBounce() {
        if reduceMotion {
            reduceMotionOpacity = 0.65
            withAnimation(.easeInOut(duration: CalmMotion.reduceMotionDuration)) {
                reduceMotionOpacity = 1.0
            }
            return
        }
        landingScale = 0.90
        withAnimation(.spring(response: 0.35, dampingFraction: 0.88)) {
            landingScale = 1.0
        }
    }

    private func cancelTapReaction() {
        reactionTask?.cancel()
        reactionTask = nil
        hopOffset = 0
        wiggleDegrees = 0
        spinDegrees = 0
        bobDegrees = 0
        reduceMotionOpacity = 1.0
    }

    private func playTapReaction() {
        reactionTask?.cancel()
        if reduceMotion {
            reduceMotionOpacity = 0.60
            withAnimation(.easeInOut(duration: CalmMotion.reduceMotionDuration)) {
                reduceMotionOpacity = 1.0
            }
            return
        }

        let animationKind = sticker.kind.tapAnimation
        reactionTask = Task { @MainActor in
            switch animationKind {
            case .hop:
                withAnimation(.easeOut(duration: 0.18)) {
                    hopOffset = -20
                }
                try? await Task.sleep(nanoseconds: 180_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.spring(response: 0.27, dampingFraction: 0.88)) {
                    hopOffset = 0
                }

            case .wiggle:
                withAnimation(.easeInOut(duration: 0.11)) { wiggleDegrees = -10 }
                try? await Task.sleep(nanoseconds: 110_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.13)) { wiggleDegrees = 10 }
                try? await Task.sleep(nanoseconds: 130_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.10)) { wiggleDegrees = -4 }
                try? await Task.sleep(nanoseconds: 100_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.11)) { wiggleDegrees = 0 }

            case .spin:
                // Strictly one calm non-looping 360° turn (550ms easeInOut)
                spinDegrees = 0
                withAnimation(.easeInOut(duration: 0.55)) {
                    spinDegrees = 360
                }
                try? await Task.sleep(nanoseconds: 560_000_000)
                guard !Task.isCancelled else { return }
                spinDegrees = 0

            case .bob:
                withAnimation(.easeInOut(duration: 0.14)) { bobDegrees = -6 }
                try? await Task.sleep(nanoseconds: 140_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.14)) { bobDegrees = 6 }
                try? await Task.sleep(nanoseconds: 140_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.14)) { bobDegrees = 0 }
            }
            reactionTask = nil
        }
    }
}

// MARK: - In-App Gallery Sheet & Preview Modal

private struct StickerGallerySheetView: View {
    @ObservedObject var controller: ReusableStickerSandboxController
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.calmStageMetrics) private var stageMetrics

    @State private var selectedSnapshot: StickerSnapshot?

    private var isRegular: Bool {
        stageMetrics.layoutClass == .regular
    }

    private var closeButtonSize: CGFloat {
        isRegular ? CalmTouchTargets.iPadControlMin : CalmTouchTargets.iPhoneControlMin
    }

    var body: some View {
        ZStack {
            CalmColors.canvasPrimary.color.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header with wordless large Close/Back button
                HStack {
                    Button {
                        if selectedSnapshot != nil {
                            selectedSnapshot = nil
                        } else {
                            controller.isGalleryPresented = false
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(CalmColors.surfaceTile.color)
                                .frame(width: closeButtonSize, height: closeButtonSize)
                                .overlay(
                                    Circle()
                                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2)
                                )
                            Image(systemName: selectedSnapshot == nil ? "xmark" : "chevron.left")
                                .font(.system(size: isRegular ? 24 : 20, weight: .semibold, design: .rounded))
                                .foregroundStyle(CalmColors.inkPrimary.color)
                        }
                        .frame(minWidth: closeButtonSize, minHeight: closeButtonSize)
                        .contentShape(Circle())
                    }
                    .buttonStyle(CalmTactilePressStyle(reduceMotion: reduceMotion))
                    .accessibilityLabel(selectedSnapshot == nil ? "Close gallery" : "Back to gallery")

                    Spacer()

                    Text(selectedSnapshot == nil ? "Pictures" : "Picture")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(CalmColors.inkPrimary.color)

                    Spacer()

                    Color.clear
                        .frame(width: closeButtonSize, height: closeButtonSize)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                if let snapshot = selectedSnapshot {
                    snapshotPreview(snapshot)
                } else if controller.state.gallery.isEmpty {
                    emptyGalleryView
                } else {
                    galleryGrid
                }
            }
        }
    }

    private var emptyGalleryView: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(
                        CalmColors.inkMuted.color,
                        style: StrokeStyle(lineWidth: 2.5, dash: [8, 8])
                    )
                    .frame(width: 140, height: 112)
                Image(systemName: "camera")
                    .font(.system(size: 40, weight: .medium, design: .rounded))
                    .foregroundStyle(CalmColors.inkMuted.color)
            }
            Spacer()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("No saved pictures yet")
    }

    private var galleryGrid: some View {
        let snapshots = Array(controller.state.gallery.reversed())
        let columns = [GridItem(.adaptive(minimum: isRegular ? 180 : 132), spacing: 16)]

        return ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(snapshots) { snapshot in
                    Button {
                        selectedSnapshot = snapshot
                    } label: {
                        StickerSnapshotThumbnailView(snapshot: snapshot)
                            .aspectRatio(4.0 / 3.0, contentMode: .fit)
                            .background(CalmColors.surfaceTile.color)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(CalmColors.inkPrimary.color, lineWidth: 2)
                            )
                            .frame(minWidth: 120)
                    }
                    .buttonStyle(CalmTactilePressStyle(reduceMotion: reduceMotion))
                    .accessibilityLabel("Open saved \(snapshot.resolvedBackdrop?.shortLabel ?? "scene") picture")
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
    }

    private func snapshotPreview(_ snapshot: StickerSnapshot) -> some View {
        VStack(spacing: 24) {
            StickerSnapshotThumbnailView(snapshot: snapshot)
                .aspectRatio(4.0 / 3.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2)
                )
                .padding(.horizontal, 24)

            HStack(spacing: 20) {
                let actionHeight: CGFloat = isRegular ? CalmTouchTargets.iPadControlMin : 68

                // Load onto Canvas (>= 68pt iPhone / >= 72pt iPad)
                Button {
                    controller.loadSnapshot(snapshot)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "paintbrush.pointed.fill")
                            .font(.system(size: 24, weight: .semibold))
                        Text("Play")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(CalmColors.inkPrimary.color)
                    .padding(.horizontal, 28)
                    .frame(minWidth: 132, minHeight: actionHeight)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(CalmColors.accentOchreTint.color)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2)
                    )
                }
                .buttonStyle(CalmTactilePressStyle(reduceMotion: reduceMotion))
                .accessibilityLabel("Load picture onto canvas")

                // Calm 600ms Hold-to-Delete button (feedbackCaution, never pure red)
                CalmHoldToDeleteButton(
                    size: actionHeight,
                    reduceMotion: reduceMotion
                ) {
                    controller.deleteSnapshot(id: snapshot.id)
                    selectedSnapshot = nil
                }
            }

            Spacer()
        }
        .padding(.top, 8)
    }
}

// MARK: - Calm 600ms Hold-to-Delete Button (feedbackCaution + progress ring)

private struct CalmHoldToDeleteButton: View {
    let size: CGFloat
    let reduceMotion: Bool
    let onDelete: () -> Void

    @State private var isHolding = false
    @State private var progress: CGFloat = 0.0
    @State private var holdTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .fill(CalmColors.feedbackCaution.color.opacity(reduceMotion ? (isHolding ? 0.35 : 0.0) : 0.12))
                )
                .overlay(
                    Circle()
                        .stroke(CalmColors.feedbackCaution.color, lineWidth: 2.5)
                )

            if !reduceMotion && progress > 0 {
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        CalmColors.feedbackCaution.color,
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: size - 4, height: size - 4)
            }

            Image(systemName: "trash")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(CalmColors.feedbackCaution.color)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Hold to delete picture")
        .accessibilityAddTraits(.isButton)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !isHolding else { return }
                    startHold()
                }
                .onEnded { _ in
                    cancelHold()
                }
        )
        .onDisappear {
            cancelHold()
        }
    }

    private func startHold() {
        isHolding = true
        if !reduceMotion {
            withAnimation(.linear(duration: 0.60)) {
                progress = 1.0
            }
        }
        holdTask?.cancel()
        holdTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            guard !Task.isCancelled else { return }
            isHolding = false
            progress = 0.0
            onDelete()
        }
    }

    private func cancelHold() {
        holdTask?.cancel()
        holdTask = nil
        isHolding = false
        if reduceMotion {
            progress = 0.0
        } else {
            withAnimation(.easeOut(duration: 0.15)) {
                progress = 0.0
            }
        }
    }
}

// MARK: - Calm Tactile Press Style

private struct CalmTactilePressStyle: ButtonStyle {
    let reduceMotion: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? CalmMotion.tactilePressScale : 1.0)
            .opacity(configuration.isPressed && reduceMotion ? 0.72 : 1.0)
            .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}
