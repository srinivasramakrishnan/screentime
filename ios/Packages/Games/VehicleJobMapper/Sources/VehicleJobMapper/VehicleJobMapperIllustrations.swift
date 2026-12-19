import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork (Wordless, Calm, Terracotta Wash)

struct VehicleJobsTileArtwork: View {
    var body: some View {
        ZStack {
            CalmColors.accentTerracottaTint.color
            FireTruckArtwork(ladderTilted: false)
                .aspectRatio(1.45, contentMode: .fit)
                .padding(CalmSpacing.tileArtworkSafeInset)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Vehicle Dispatcher

struct VehicleSilhouetteView: View {
    let kind: VehicleJobKind
    var compactFerryWindows: Bool = false
    var ladderTilted: Bool = false

    var body: some View {
        switch kind {
        case .fireTruck:
            FireTruckArtwork(ladderTilted: ladderTilted)
        case .tractor:
            TractorArtwork()
        case .ferry:
            FerryArtwork(windowCount: compactFerryWindows ? 3 : 4)
        }
    }
}

// MARK: - Fire Truck Organic Path Silhouette

struct FireTruckArtwork: View {
    var ladderTilted: Bool = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let strokeWidth: CGFloat = max(2.0, min(2.5, w * 0.022))

            ZStack {
                // Static ochre dome lamp on cab roof
                RoundedRectangle(cornerRadius: h * 0.06, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: h * 0.06, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.85)
                    )
                    .frame(width: w * 0.09, height: h * 0.11)
                    .position(x: w * 0.72, y: h * 0.25)

                // Stepped terracotta body + driver cab
                Path { p in
                    let bottomY = h * 0.74
                    p.move(to: CGPoint(x: w * 0.08, y: bottomY))
                    p.addLine(to: CGPoint(x: w * 0.08, y: h * 0.42))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.16, y: h * 0.34),
                        control: CGPoint(x: w * 0.08, y: h * 0.34)
                    )
                    p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.34))
                    p.addLine(to: CGPoint(x: w * 0.59, y: h * 0.29))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.67, y: h * 0.27),
                        control: CGPoint(x: w * 0.61, y: h * 0.27)
                    )
                    p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.27))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.87, y: h * 0.36),
                        control: CGPoint(x: w * 0.84, y: h * 0.27)
                    )
                    p.addLine(to: CGPoint(x: w * 0.92, y: h * 0.53))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.93, y: h * 0.69),
                        control: CGPoint(x: w * 0.94, y: h * 0.60)
                    )
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.87, y: bottomY),
                        control: CGPoint(x: w * 0.92, y: bottomY)
                    )
                    p.closeSubpath()
                }
                .fill(CalmColors.accentTerracotta.color)
                .overlay(
                    Path { p in
                        let bottomY = h * 0.74
                        p.move(to: CGPoint(x: w * 0.08, y: bottomY))
                        p.addLine(to: CGPoint(x: w * 0.08, y: h * 0.42))
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.16, y: h * 0.34),
                            control: CGPoint(x: w * 0.08, y: h * 0.34)
                        )
                        p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.34))
                        p.addLine(to: CGPoint(x: w * 0.59, y: h * 0.29))
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.67, y: h * 0.27),
                            control: CGPoint(x: w * 0.61, y: h * 0.27)
                        )
                        p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.27))
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.87, y: h * 0.36),
                            control: CGPoint(x: w * 0.84, y: h * 0.27)
                        )
                        p.addLine(to: CGPoint(x: w * 0.92, y: h * 0.53))
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.93, y: h * 0.69),
                            control: CGPoint(x: w * 0.94, y: h * 0.60)
                        )
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.87, y: bottomY),
                            control: CGPoint(x: w * 0.92, y: bottomY)
                        )
                        p.closeSubpath()
                    }
                    .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth, lineJoin: .round))
                )

                // Warm cab cream trim stripe
                Capsule(style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: w * 0.44, height: h * 0.055)
                    .position(x: w * 0.33, y: h * 0.61)

                // Rounded cab windshield/window
                Path { p in
                    p.move(to: CGPoint(x: w * 0.64, y: h * 0.34))
                    p.addLine(to: CGPoint(x: w * 0.77, y: h * 0.34))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.82, y: h * 0.39),
                        control: CGPoint(x: w * 0.81, y: h * 0.34)
                    )
                    p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.50))
                    p.addLine(to: CGPoint(x: w * 0.64, y: h * 0.50))
                    p.closeSubpath()
                }
                .fill(CalmColors.accentDustySkyTint.color)
                .overlay(
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.64, y: h * 0.34))
                        p.addLine(to: CGPoint(x: w * 0.77, y: h * 0.34))
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.82, y: h * 0.39),
                            control: CGPoint(x: w * 0.81, y: h * 0.34)
                        )
                        p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.50))
                        p.addLine(to: CGPoint(x: w * 0.64, y: h * 0.50))
                        p.closeSubpath()
                    }
                    .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth * 0.85, lineJoin: .round))
                )

                // Side rolled-hose circle
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        Circle()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.8)
                    )
                    .overlay(
                        Circle()
                            .stroke(CalmColors.accentOchre.color, lineWidth: strokeWidth * 0.9)
                            .padding(w * 0.025)
                    )
                    .frame(width: min(w, h) * 0.24, height: min(w, h) * 0.24)
                    .position(x: w * 0.32, y: h * 0.49)

                // Unmistakable angled wooden roof ladder (accentOchre side rails + 4 rungs)
                WoodenLadderPath(strokeWidth: strokeWidth * 0.85)
                    .frame(width: w * 0.50, height: h * 0.14)
                    .rotationEffect(.degrees(ladderTilted ? -14 : -6), anchor: .leading)
                    .position(x: w * 0.38, y: h * 0.24)

                // Two bold round wheels (inkPrimary tires, surfaceTile hubcaps)
                WheelView(diameter: min(w * 0.24, h * 0.34), rimColor: CalmColors.surfaceTile.color, strokeWidth: strokeWidth * 0.7)
                    .position(x: w * 0.24, y: h * 0.74)
                WheelView(diameter: min(w * 0.24, h * 0.34), rimColor: CalmColors.surfaceTile.color, strokeWidth: strokeWidth * 0.7)
                    .position(x: w * 0.75, y: h * 0.74)
            }
        }
    }
}

private struct WoodenLadderPath: View {
    let strokeWidth: CGFloat

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Rails
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.22))
                    p.addLine(to: CGPoint(x: w, y: h * 0.22))
                    p.move(to: CGPoint(x: 0, y: h * 0.78))
                    p.addLine(to: CGPoint(x: w, y: h * 0.78))
                    for i in 1...4 {
                        let x = w * CGFloat(i) / 5.0
                        p.move(to: CGPoint(x: x, y: h * 0.22))
                        p.addLine(to: CGPoint(x: x, y: h * 0.78))
                    }
                }
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth * 2.1, lineCap: .round))

                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.22))
                    p.addLine(to: CGPoint(x: w, y: h * 0.22))
                    p.move(to: CGPoint(x: 0, y: h * 0.78))
                    p.addLine(to: CGPoint(x: w, y: h * 0.78))
                    for i in 1...4 {
                        let x = w * CGFloat(i) / 5.0
                        p.move(to: CGPoint(x: x, y: h * 0.22))
                        p.addLine(to: CGPoint(x: x, y: h * 0.78))
                    }
                }
                .stroke(CalmColors.accentOchre.color, style: StrokeStyle(lineWidth: strokeWidth * 1.15, lineCap: .round))
            }
        }
    }
}

// MARK: - Tractor Organic Path Silhouette

struct TractorArtwork: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let strokeWidth: CGFloat = max(2.0, min(2.5, w * 0.022))

            ZStack {
                // Short curved smokestack pipe on front engine hood
                Path { p in
                    p.move(to: CGPoint(x: w * 0.72, y: h * 0.37))
                    p.addLine(to: CGPoint(x: w * 0.72, y: h * 0.19))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.79, y: h * 0.14),
                        control: CGPoint(x: w * 0.72, y: h * 0.14)
                    )
                }
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth * 2.1, lineCap: .round))

                Path { p in
                    p.move(to: CGPoint(x: w * 0.72, y: h * 0.37))
                    p.addLine(to: CGPoint(x: w * 0.72, y: h * 0.19))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.79, y: h * 0.14),
                        control: CGPoint(x: w * 0.72, y: h * 0.14)
                    )
                }
                .stroke(CalmColors.inkMuted.color, style: StrokeStyle(lineWidth: strokeWidth * 1.0, lineCap: .round))

                // Open curved cab canopy roof + steering wheel post
                Path { p in
                    p.move(to: CGPoint(x: w * 0.18, y: h * 0.50))
                    p.addLine(to: CGPoint(x: w * 0.21, y: h * 0.20))
                    p.move(to: CGPoint(x: w * 0.52, y: h * 0.42))
                    p.addLine(to: CGPoint(x: w * 0.49, y: h * 0.20))
                    // Steering column
                    p.move(to: CGPoint(x: w * 0.48, y: h * 0.48))
                    p.addLine(to: CGPoint(x: w * 0.43, y: h * 0.39))
                }
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round))

                // Curved ochre canopy roof trim
                Capsule(style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.85)
                    )
                    .frame(width: w * 0.38, height: h * 0.085)
                    .position(x: w * 0.35, y: h * 0.19)

                // Body & tall upright front engine hood
                let bodyPath = Path { p in
                    p.move(to: CGPoint(x: w * 0.14, y: h * 0.66))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.22, y: h * 0.46),
                        control: CGPoint(x: w * 0.15, y: h * 0.46)
                    )
                    p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.46))
                    p.addLine(to: CGPoint(x: w * 0.48, y: h * 0.37))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.84, y: h * 0.37),
                        control: CGPoint(x: w * 0.68, y: h * 0.35)
                    )
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.88, y: h * 0.45),
                        control: CGPoint(x: w * 0.88, y: h * 0.38)
                    )
                    p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.69))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.80, y: h * 0.74),
                        control: CGPoint(x: w * 0.87, y: h * 0.74)
                    )
                    p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.74))
                    p.closeSubpath()
                }
                bodyPath
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        bodyPath.stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth, lineJoin: .round))
                    )

                // Notched front engine grille
                VStack(spacing: h * 0.032) {
                    ForEach(0..<3, id: \.self) { _ in
                        Capsule()
                            .fill(CalmColors.inkPrimary.color)
                            .frame(width: w * 0.055, height: max(1.8, h * 0.024))
                    }
                }
                .position(x: w * 0.825, y: h * 0.52)

                // Unmistakable oversized rear wheel + smaller front wheel
                WheelView(diameter: min(w * 0.36, h * 0.48), rimColor: CalmColors.accentOchre.color, strokeWidth: strokeWidth * 0.8)
                    .position(x: w * 0.27, y: h * 0.68)
                WheelView(diameter: min(w * 0.20, h * 0.29), rimColor: CalmColors.accentOchre.color, strokeWidth: strokeWidth * 0.7)
                    .position(x: w * 0.77, y: h * 0.77)
            }
        }
    }
}

// MARK: - Ferry Organic Path Silhouette (Double Deck, 3 Compact / 4 Wide Windows)

struct FerryArtwork: View {
    var windowCount: Int = 4

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let strokeWidth: CGFloat = max(2.0, min(2.5, w * 0.02))

            ZStack {
                // Chunky stubby funnel stack
                RoundedRectangle(cornerRadius: h * 0.04, style: .continuous)
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: h * 0.04, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.85)
                    )
                    .frame(width: w * 0.09, height: h * 0.16)
                    .position(x: w * 0.61, y: h * 0.21)

                // Elevated central wheelhouse
                RoundedRectangle(cornerRadius: h * 0.07, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: h * 0.07, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.9)
                    )
                    .frame(width: w * 0.26, height: h * 0.18)
                    .position(x: w * 0.45, y: h * 0.28)

                // Wheelhouse window
                RoundedRectangle(cornerRadius: h * 0.03, style: .continuous)
                    .fill(CalmColors.accentDustySkyTint.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: h * 0.03, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.7)
                    )
                    .frame(width: w * 0.14, height: h * 0.085)
                    .position(x: w * 0.47, y: h * 0.27)

                // Upper deck cabin (surfaceTile)
                RoundedRectangle(cornerRadius: h * 0.08, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: h * 0.08, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth)
                    )
                    .frame(width: w * 0.68, height: h * 0.25)
                    .position(x: w * 0.50, y: h * 0.48)

                // Bold evenly spaced passenger windows (3 on compact iPhone, 4 on wide)
                HStack(spacing: w * (windowCount <= 3 ? 0.055 : 0.035)) {
                    ForEach(0..<windowCount, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: h * 0.04, style: .continuous)
                            .fill(CalmColors.accentDustySkyTint.color)
                            .overlay(
                                RoundedRectangle(cornerRadius: h * 0.04, style: .continuous)
                                    .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.75)
                            )
                            .frame(
                                width: w * (windowCount <= 3 ? 0.13 : 0.105),
                                height: h * 0.125
                            )
                    }
                }
                .position(x: w * 0.50, y: h * 0.48)

                // Sloped bow & stern boarding ramps
                Path { p in
                    // Stern ramp (left)
                    p.move(to: CGPoint(x: w * 0.03, y: h * 0.54))
                    p.addLine(to: CGPoint(x: w * 0.13, y: h * 0.60))
                    // Bow ramp (right)
                    p.move(to: CGPoint(x: w * 0.87, y: h * 0.60))
                    p.addLine(to: CGPoint(x: w * 0.97, y: h * 0.54))
                }
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth * 1.4, lineCap: .round))

                // Wide flat double-deck passenger boat hull (accentDustySky)
                let hullPath = Path { p in
                    p.move(to: CGPoint(x: w * 0.08, y: h * 0.59))
                    p.addLine(to: CGPoint(x: w * 0.92, y: h * 0.59))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.80, y: h * 0.82),
                        control: CGPoint(x: w * 0.90, y: h * 0.82)
                    )
                    p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.82))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.08, y: h * 0.59),
                        control: CGPoint(x: w * 0.10, y: h * 0.82)
                    )
                    p.closeSubpath()
                }
                hullPath
                    .fill(CalmColors.accentDustySky.color)
                    .overlay(
                        hullPath.stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth, lineJoin: .round))
                    )

                // Terracotta waterline stripe
                Capsule(style: .continuous)
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.68, height: max(2.5, h * 0.055))
                    .position(x: w * 0.50, y: h * 0.72)
            }
        }
    }
}

private struct WheelView: View {
    let diameter: CGFloat
    let rimColor: Color
    let strokeWidth: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(CalmColors.inkPrimary.color)
            Circle()
                .fill(rimColor)
                .padding(diameter * 0.26)
                .overlay(
                    Circle()
                        .stroke(CalmColors.inkPrimary.color, lineWidth: strokeWidth * 0.5)
                        .padding(diameter * 0.26)
                )
            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: max(3, diameter * 0.18), height: max(3, diameter * 0.18))
        }
        .frame(width: diameter, height: diameter)
    }
}

// MARK: - Scene 1: Campfire Clearing

struct CampfireSceneArtwork: View {
    let isExtinguished: Bool
    let isMisting: Bool
    let steamVisible: Bool
    let curiosityActive: Bool
    let isHorizontalStrip: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Soft meadow ground & calm sky backdrop
                VStack(spacing: 0) {
                    CalmColors.accentDustySkyTint.color.opacity(0.65)
                        .frame(height: h * 0.42)
                    CalmColors.accentSageTint.color
                }

                // Background woodland pine silhouettes (55% sage)
                PineTreeShape()
                    .fill(CalmColors.accentSage.color.opacity(0.55))
                    .frame(width: w * 0.20, height: h * 0.50)
                    .position(x: w * 0.15, y: h * 0.40)

                PineTreeShape()
                    .fill(CalmColors.accentSage.color.opacity(0.72))
                    .overlay(
                        PineTreeShape()
                            .stroke(CalmColors.inkPrimary.color.opacity(0.55), lineWidth: 1.5)
                    )
                    .frame(width: w * 0.24, height: h * 0.58)
                    .rotationEffect(.degrees(curiosityActive && !reduceMotion ? 5 : 0), anchor: .bottom)
                    .position(x: w * 0.28, y: h * 0.38)
                    .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: curiosityActive)

                // Curiosity acorn with textured cap & stem under pine
                if curiosityActive {
                    AcornPropView()
                        .frame(width: 12, height: 15)
                        .offset(y: reduceMotion ? 0 : 10)
                        .position(x: w * 0.28, y: h * 0.56)
                        .transition(.opacity)
                }

                // Crossed wooden logs
                Group {
                    Capsule()
                        .fill(CalmColors.inkSecondary.color)
                        .frame(width: w * 0.30, height: max(5, h * 0.08))
                        .rotationEffect(.degrees(16))
                    Capsule()
                        .fill(CalmColors.inkSecondary.color)
                        .frame(width: w * 0.30, height: max(5, h * 0.08))
                        .rotationEffect(.degrees(-16))
                }
                .position(x: w * 0.62, y: h * 0.72)

                // Cozy teardrop flames or resting coals
                if !isExtinguished {
                    ZStack {
                        TeardropFlameShape()
                            .fill(CalmColors.accentTerracotta.color)
                            .overlay(
                                TeardropFlameShape()
                                    .stroke(CalmColors.inkPrimary.color, lineWidth: 2.0)
                            )
                            .frame(width: w * 0.22, height: h * 0.36)
                        TeardropFlameShape()
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: w * 0.12, height: h * 0.22)
                            .offset(y: h * 0.04)
                    }
                    .position(x: w * 0.62, y: h * 0.54)
                    .transition(.opacity)
                } else {
                    // Cozy resting coals (center coal warm terracotta tint for clear separation)
                    HStack(spacing: 4) {
                        Circle()
                            .fill(CalmColors.inkSecondary.color)
                            .frame(width: 8, height: 8)
                        Circle()
                            .fill(CalmColors.accentTerracotta.color.opacity(0.65))
                            .overlay(Circle().stroke(CalmColors.inkSecondary.color, lineWidth: 1.5))
                            .frame(width: 10, height: 10)
                        Circle()
                            .fill(CalmColors.inkSecondary.color)
                            .frame(width: 7, height: 7)
                    }
                    .position(x: w * 0.62, y: h * 0.67)
                    .transition(.opacity)
                }

                // Ring of 5 smooth campfire stones
                HStack(spacing: w * 0.018) {
                    ForEach(0..<5, id: \.self) { index in
                        Capsule()
                            .fill(index.isMultiple(of: 2) ? CalmColors.inkMuted.color : CalmColors.surfaceSubtle.color)
                            .overlay(
                                Capsule()
                                    .stroke(CalmColors.inkPrimary.color.opacity(0.6), lineWidth: 1.2)
                            )
                            .frame(width: w * 0.075, height: max(7, h * 0.095))
                    }
                }
                .position(x: w * 0.62, y: h * 0.78)

                // Soft water misting arc originating from the truck's actual pocket side
                if isMisting {
                    Path { p in
                        let start = isHorizontalStrip
                            ? CGPoint(x: w * 0.96, y: h * 0.44)
                            : CGPoint(x: w * 0.54, y: h * 0.96)
                        let control = isHorizontalStrip
                            ? CGPoint(x: w * 0.78, y: h * 0.18)
                            : CGPoint(x: w * 0.80, y: h * 0.72)
                        p.move(to: start)
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.62, y: h * 0.58),
                            control: control
                        )
                    }
                    .stroke(
                        CalmColors.accentDustySky.color,
                        style: StrokeStyle(lineWidth: 4.5, lineCap: .round, dash: [8, 5])
                    )
                    .transition(.opacity)
                }

                // 2 curling 1.5pt inkMuted steam wisps
                if steamVisible {
                    SteamWispsView()
                        .frame(width: w * 0.24, height: h * 0.30)
                        .position(x: w * 0.62, y: h * 0.44)
                        .offset(y: reduceMotion ? 0 : -8)
                        .transition(.opacity)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

private struct PineTreeShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.50, y: 0))
        p.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.46), control: CGPoint(x: w * 0.76, y: h * 0.22))
        p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.46))
        p.addQuadCurve(to: CGPoint(x: w * 0.98, y: h * 0.84), control: CGPoint(x: w * 0.90, y: h * 0.65))
        p.addLine(to: CGPoint(x: w * 0.58, y: h * 0.84))
        p.addLine(to: CGPoint(x: w * 0.58, y: h))
        p.addLine(to: CGPoint(x: w * 0.42, y: h))
        p.addLine(to: CGPoint(x: w * 0.42, y: h * 0.84))
        p.addLine(to: CGPoint(x: w * 0.02, y: h * 0.84))
        p.addQuadCurve(to: CGPoint(x: w * 0.30, y: h * 0.46), control: CGPoint(x: w * 0.10, y: h * 0.65))
        p.addLine(to: CGPoint(x: w * 0.14, y: h * 0.46))
        p.addQuadCurve(to: CGPoint(x: w * 0.50, y: 0), control: CGPoint(x: w * 0.24, y: h * 0.22))
        p.closeSubpath()
        return p
    }
}

private struct TeardropFlameShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.50, y: 0))
        p.addCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.68),
            control1: CGPoint(x: w * 0.74, y: h * 0.22),
            control2: CGPoint(x: w * 1.0, y: h * 0.46)
        )
        p.addQuadCurve(
            to: CGPoint(x: w * 0.50, y: h),
            control: CGPoint(x: w * 0.86, y: h)
        )
        p.addQuadCurve(
            to: CGPoint(x: w * 0.06, y: h * 0.68),
            control: CGPoint(x: w * 0.14, y: h)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.50, y: 0),
            control1: CGPoint(x: 0, y: h * 0.46),
            control2: CGPoint(x: w * 0.26, y: h * 0.22)
        )
        p.closeSubpath()
        return p
    }
}

private struct SteamWispsView: View {
    var body: some View {
        HStack(spacing: 10) {
            SteamCurl()
            SteamCurl()
                .offset(y: -4)
        }
        .accessibilityHidden(true)
    }
}

private struct SteamCurl: View {
    var body: some View {
        Path { p in
            p.move(to: CGPoint(x: 6, y: 24))
            p.addCurve(
                to: CGPoint(x: 6, y: 2),
                control1: CGPoint(x: 0, y: 16),
                control2: CGPoint(x: 12, y: 9)
            )
        }
        .stroke(CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
        .frame(width: 12, height: 26)
    }
}

private struct AcornPropView: View {
    var body: some View {
        VStack(spacing: -2) {
            // Stem
            Capsule()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 2, height: 3.5)
            // Textured cap
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(CalmColors.inkSecondary.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 1.0)
                )
                .frame(width: 12, height: 5)
            // Rounded nut body
            Capsule(style: .continuous)
                .fill(CalmColors.accentOchre.color)
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 1.2)
                )
                .frame(width: 9, height: 8.5)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Scene 2: Muddy Farm Field

struct FarmFieldSceneArtwork: View {
    let isHarvested: Bool
    let curiosityActive: Bool
    let smokeVisible: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Calm dusty sky band for crisp golden wheat figure-ground contrast
                CalmColors.accentDustySkyTint.color

                // Wooden fence post on back edge (tappable curiosity prop)
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                    )
                    .frame(width: 10, height: h * 0.34)
                    .position(x: w * 0.16, y: h * 0.42)

                // Peeking friendly field mouse silhouette with tiny ears & snout on curiosity tap
                if curiosityActive {
                    FieldMousePeekView()
                        .frame(width: 20, height: 18)
                        .position(x: w * 0.23, y: h * 0.40)
                        .transition(.opacity)
                }

                // Rounded muddy earth mound
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.56))
                    p.addQuadCurve(
                        to: CGPoint(x: w, y: h * 0.58),
                        control: CGPoint(x: w * 0.50, y: h * 0.42)
                    )
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.addLine(to: CGPoint(x: 0, y: h))
                    p.closeSubpath()
                }
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h * 0.56))
                        p.addQuadCurve(
                            to: CGPoint(x: w, y: h * 0.58),
                            control: CGPoint(x: w * 0.50, y: h * 0.42)
                        )
                    }
                    .stroke(CalmColors.inkSecondary.color, lineWidth: 2.0)
                )

                // 3 bold curved soil furrow grooves
                Path { p in
                    for i in 0..<3 {
                        let y = h * (0.66 + CGFloat(i) * 0.12)
                        p.move(to: CGPoint(x: w * 0.08, y: y))
                        p.addQuadCurve(
                            to: CGPoint(x: w * 0.92, y: y),
                            control: CGPoint(x: w * 0.50, y: y - h * 0.06)
                        )
                    }
                }
                .stroke(CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))

                // Soil clod speckles
                Group {
                    Circle().fill(CalmColors.inkSecondary.color).frame(width: 4, height: 4).position(x: w * 0.22, y: h * 0.72)
                    Circle().fill(CalmColors.inkSecondary.color).frame(width: 3.5, height: 3.5).position(x: w * 0.48, y: h * 0.84)
                    Circle().fill(CalmColors.inkSecondary.color).frame(width: 4, height: 4).position(x: w * 0.74, y: h * 0.71)
                }

                // Standing golden wheat (4 stalks) OR 3 neat tied golden bundles
                if !isHarvested {
                    HStack(spacing: w * 0.08) {
                        ForEach(0..<4, id: \.self) { _ in
                            WheatStalkShape()
                                .frame(width: 14, height: h * 0.40)
                        }
                    }
                    .position(x: w * 0.54, y: h * 0.42)
                    .transition(.opacity)
                } else {
                    HStack(spacing: w * 0.08) {
                        ForEach(0..<3, id: \.self) { _ in
                            WheatBundleView()
                                .frame(width: w * 0.18, height: h * 0.26)
                        }
                    }
                    .position(x: w * 0.54, y: h * 0.52)
                    .transition(.opacity)
                }

                // Tractor smoke ring puff (1.8pt inkSecondary stroke for >= 3:1 contrast)
                if smokeVisible {
                    Circle()
                        .stroke(CalmColors.inkSecondary.color, lineWidth: 1.8)
                        .frame(width: 12, height: 12)
                        .position(x: w * 0.62, y: h * 0.24)
                        .offset(y: reduceMotion ? 0 : -6)
                        .transition(.opacity)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

private struct FieldMousePeekView: View {
    var body: some View {
        ZStack {
            // Tiny round ears
            Circle()
                .fill(CalmColors.inkSecondary.color)
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.1))
                .frame(width: 7, height: 7)
                .offset(x: -5, y: -5)
            Circle()
                .fill(CalmColors.inkSecondary.color)
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.1))
                .frame(width: 7, height: 7)
                .offset(x: 4, y: -5)
            // Head + gentle snout
            Path { p in
                p.move(to: CGPoint(x: 3, y: 12))
                p.addQuadCurve(to: CGPoint(x: 10, y: 5), control: CGPoint(x: 3, y: 5))
                p.addQuadCurve(to: CGPoint(x: 19, y: 12), control: CGPoint(x: 16, y: 6))
                p.addQuadCurve(to: CGPoint(x: 3, y: 12), control: CGPoint(x: 11, y: 16))
                p.closeSubpath()
            }
            .fill(CalmColors.inkSecondary.color)
            .overlay(
                Path { p in
                    p.move(to: CGPoint(x: 3, y: 12))
                    p.addQuadCurve(to: CGPoint(x: 10, y: 5), control: CGPoint(x: 3, y: 5))
                    p.addQuadCurve(to: CGPoint(x: 19, y: 12), control: CGPoint(x: 16, y: 6))
                    p.addQuadCurve(to: CGPoint(x: 3, y: 12), control: CGPoint(x: 11, y: 16))
                    p.closeSubpath()
                }
                .stroke(CalmColors.inkPrimary.color, lineWidth: 1.2)
            )
            // Tiny dark nose dot
            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 2.5, height: 2.5)
                .offset(x: 7.5, y: 2)
        }
        .accessibilityHidden(true)
    }
}

private struct WheatStalkShape: View {
    var body: some View {
        VStack(spacing: -1) {
            // Organic teardrop grain head with gentle bend
            Path { p in
                p.move(to: CGPoint(x: 7, y: 0))
                p.addCurve(
                    to: CGPoint(x: 12, y: 11),
                    control1: CGPoint(x: 11, y: 2),
                    control2: CGPoint(x: 13, y: 7)
                )
                p.addQuadCurve(to: CGPoint(x: 7, y: 19), control: CGPoint(x: 10.5, y: 17))
                p.addQuadCurve(to: CGPoint(x: 2, y: 11), control: CGPoint(x: 3.5, y: 17))
                p.addCurve(
                    to: CGPoint(x: 7, y: 0),
                    control1: CGPoint(x: 1, y: 7),
                    control2: CGPoint(x: 3, y: 2)
                )
                p.closeSubpath()
            }
            .fill(CalmColors.accentOchre.color)
            .overlay(
                Path { p in
                    p.move(to: CGPoint(x: 7, y: 0))
                    p.addCurve(
                        to: CGPoint(x: 12, y: 11),
                        control1: CGPoint(x: 11, y: 2),
                        control2: CGPoint(x: 13, y: 7)
                    )
                    p.addQuadCurve(to: CGPoint(x: 7, y: 19), control: CGPoint(x: 10.5, y: 17))
                    p.addQuadCurve(to: CGPoint(x: 2, y: 11), control: CGPoint(x: 3.5, y: 17))
                    p.addCurve(
                        to: CGPoint(x: 7, y: 0),
                        control1: CGPoint(x: 1, y: 7),
                        control2: CGPoint(x: 3, y: 2)
                    )
                    p.closeSubpath()
                }
                .stroke(CalmColors.inkPrimary.color, lineWidth: 1.7)
            )
            .frame(width: 14, height: 19)

            // Gently curved stem
            Path { p in
                p.move(to: CGPoint(x: 7, y: 0))
                p.addQuadCurve(to: CGPoint(x: 6, y: 18), control: CGPoint(x: 9, y: 9))
            }
            .stroke(CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            .frame(width: 14)
        }
    }
}

private struct WheatBundleView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let sheaf = Path { p in
                p.move(to: CGPoint(x: w * 0.08, y: h * 0.14))
                p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.32), control: CGPoint(x: w * 0.28, y: h * 0.12))
                p.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.14), control: CGPoint(x: w * 0.72, y: h * 0.12))
                p.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.86), control: CGPoint(x: w * 0.78, y: h * 0.50))
                p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.68), control: CGPoint(x: w * 0.72, y: h * 0.88))
                p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.86), control: CGPoint(x: w * 0.28, y: h * 0.88))
                p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.14), control: CGPoint(x: w * 0.22, y: h * 0.50))
                p.closeSubpath()
            }
            ZStack {
                sheaf
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        sheaf.stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 1.7, lineJoin: .round))
                    )
                // Pinched twine band around waist
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(CalmColors.inkSecondary.color)
                    .frame(width: max(4, w * 0.16), height: h * 0.44)
                    .position(x: w * 0.50, y: h * 0.50)
            }
        }
    }
}

// MARK: - Scene 3: River Dock

struct RiverDockSceneArtwork: View {
    let curiosityActive: Bool
    let ripplesVisible: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Grassy riverbanks
                CalmColors.accentSageTint.color

                // Calm curving river channel
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.30))
                    p.addQuadCurve(
                        to: CGPoint(x: w, y: h * 0.30),
                        control: CGPoint(x: w * 0.50, y: h * 0.20)
                    )
                    p.addLine(to: CGPoint(x: w, y: h * 0.80))
                    p.addQuadCurve(
                        to: CGPoint(x: 0, y: h * 0.80),
                        control: CGPoint(x: w * 0.50, y: h * 0.70)
                    )
                    p.closeSubpath()
                }
                .fill(CalmColors.accentDustySkyTint.color)
                .overlay(
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h * 0.30))
                        p.addQuadCurve(
                            to: CGPoint(x: w, y: h * 0.30),
                            control: CGPoint(x: w * 0.50, y: h * 0.20)
                        )
                        p.move(to: CGPoint(x: 0, y: h * 0.80))
                        p.addQuadCurve(
                            to: CGPoint(x: w, y: h * 0.80),
                            control: CGPoint(x: w * 0.50, y: h * 0.70)
                        )
                    }
                    .stroke(CalmColors.accentDustySky.color.opacity(0.6), lineWidth: 1.5)
                )

                // Slatted wooden dock pier on near bank (left)
                HStack(spacing: 3) {
                    ForEach(0..<4, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                            .fill(CalmColors.accentOchre.color)
                            .overlay(
                                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                                    .stroke(CalmColors.inkPrimary.color, lineWidth: 1.2)
                            )
                    }
                }
                .frame(width: w * 0.24, height: h * 0.14)
                .position(x: w * 0.18, y: h * 0.72)

                // Near mooring bollard & far mooring bollard
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(CalmColors.inkSecondary.color)
                    .frame(width: 7, height: 14)
                    .position(x: w * 0.14, y: h * 0.62)

                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(CalmColors.inkSecondary.color)
                    .frame(width: 7, height: 14)
                    .position(x: w * 0.86, y: h * 0.28)

                // Calm concentric fish/water ripples (curiosity tap or ferry sail)
                if curiosityActive || ripplesVisible {
                    ZStack {
                        Capsule()
                            .stroke(CalmColors.inkSecondary.color, lineWidth: 1.6)
                            .frame(width: reduceMotion ? 22 : 28, height: 9)
                        Capsule()
                            .stroke(CalmColors.accentDustySky.color, lineWidth: 1.6)
                            .frame(width: reduceMotion ? 12 : 16, height: 5)
                    }
                    .position(x: w * 0.52, y: h * 0.56)
                    .transition(.opacity)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

// MARK: - Quiet Sound-Puff Cue (Mute Parity, inkMuted stroke)

struct SoundPuffCueView: View {
    var body: some View {
        HStack(spacing: 4) {
            Path { p in
                p.addArc(
                    center: CGPoint(x: 0, y: 12),
                    radius: 8,
                    startAngle: .degrees(-45),
                    endAngle: .degrees(45),
                    clockwise: false
                )
            }
            .stroke(CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
            .frame(width: 10, height: 24)

            Path { p in
                p.addArc(
                    center: CGPoint(x: 0, y: 12),
                    radius: 13,
                    startAngle: .degrees(-45),
                    endAngle: .degrees(45),
                    clockwise: false
                )
            }
            .stroke(CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            .frame(width: 14, height: 24)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Calm 6-Item Matte Blossom/Star Drift (<= 1.2s Rest Ceiling)

struct StorybookBlossomDriftView: View {
    let reduceMotion: Bool
    @State private var hasDrifted = false

    private let items: [(dx: CGFloat, dy: CGFloat, size: CGFloat, isStar: Bool, color: CalmColorToken)] = [
        (-95, -26, 14, true, CalmColors.accentOchre),
        (-48, -32, 12, false, CalmColors.accentSage),
        (-12, -24, 15, true, CalmColors.accentDustySky),
        (24, -30, 13, false, CalmColors.accentOchre),
        (64, -24, 15, true, CalmColors.accentSage),
        (98, -32, 12, false, CalmColors.accentDustySky)
    ]

    var body: some View {
        ZStack {
            if reduceMotion {
                // Calm 250ms feedbackGentle glow cross-dissolve (zero particles)
                Circle()
                    .fill(CalmColors.feedbackGentle.color.opacity(0.28))
                    .frame(width: 160, height: 160)
                    .transition(.opacity)
            } else {
                ForEach(0..<items.count, id: \.self) { index in
                    let item = items[index]
                    Group {
                        if item.isStar {
                            Image(systemName: "star.fill")
                                .resizable()
                                .scaledToFit()
                                .foregroundStyle(item.color.color)
                        } else {
                            Image(systemName: "leaf.fill")
                                .resizable()
                                .scaledToFit()
                                .foregroundStyle(item.color.color)
                        }
                    }
                    .frame(width: item.size, height: item.size)
                    .offset(
                        x: item.dx,
                        y: hasDrifted ? item.dy : 0
                    )
                    .opacity(hasDrifted ? 0.0 : 1.0)
                }
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 0.90)) {
                hasDrifted = true
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Wordless Painted Wooden Play Again Button

struct WoodenPlayAgainButton: View {
    let size: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(CalmColors.accentTerracottaTint.color)
                    .overlay(
                        Circle()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                    )
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: size * 0.42, weight: .bold, design: .rounded))
                    .foregroundStyle(CalmColors.inkPrimary.color)
            }
            .frame(width: size, height: size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Play again")
        .accessibilityHint("Shuffles vehicles for a fresh round")
    }
}
