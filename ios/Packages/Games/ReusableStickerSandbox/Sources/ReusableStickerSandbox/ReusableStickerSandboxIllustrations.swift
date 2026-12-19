import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork

/// Calm matte wooden sticker sheet on `accentOchreTint` with 1 hero sticker (Cow)
/// and 1 small peeling companion (Strawberry). Zero text, zero idle motion.
public struct StickerBoxTileArtwork: View {
    public init() {}

    public var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let side = min(w, h)
            let sheetW = side * 0.72
            let sheetH = side * 0.74
            let strokeWidth = max(2.2, side * 0.022)
            let cornerR = max(CalmRadii.illustrationMinCornerRadius, side * 0.11)
            let foldSize = side * 0.16

            ZStack {
                // Soft wooden sticker backing sheet with peeled bottom-right corner
                ZStack {
                    Path { p in
                        let rect = CGRect(x: 0, y: 0, width: sheetW, height: sheetH)
                        p.move(to: CGPoint(x: rect.minX + cornerR, y: rect.minY))
                        p.addLine(to: CGPoint(x: rect.maxX - cornerR, y: rect.minY))
                        p.addQuadCurve(
                            to: CGPoint(x: rect.maxX, y: rect.minY + cornerR),
                            control: CGPoint(x: rect.maxX, y: rect.minY)
                        )
                        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - foldSize))
                        p.addLine(to: CGPoint(x: rect.maxX - foldSize, y: rect.maxY))
                        p.addLine(to: CGPoint(x: rect.minX + cornerR, y: rect.maxY))
                        p.addQuadCurve(
                            to: CGPoint(x: rect.minX, y: rect.maxY - cornerR),
                            control: CGPoint(x: rect.minX, y: rect.maxY)
                        )
                        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cornerR))
                        p.addQuadCurve(
                            to: CGPoint(x: rect.minX + cornerR, y: rect.minY),
                            control: CGPoint(x: rect.minX, y: rect.minY)
                        )
                        p.closeSubpath()
                    }
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        Path { p in
                            let rect = CGRect(x: 0, y: 0, width: sheetW, height: sheetH)
                            p.move(to: CGPoint(x: rect.minX + cornerR, y: rect.minY))
                            p.addLine(to: CGPoint(x: rect.maxX - cornerR, y: rect.minY))
                            p.addQuadCurve(
                                to: CGPoint(x: rect.maxX, y: rect.minY + cornerR),
                                control: CGPoint(x: rect.maxX, y: rect.minY)
                            )
                            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - foldSize))
                            p.addLine(to: CGPoint(x: rect.maxX - foldSize, y: rect.maxY))
                            p.addLine(to: CGPoint(x: rect.minX + cornerR, y: rect.maxY))
                            p.addQuadCurve(
                                to: CGPoint(x: rect.minX, y: rect.maxY - cornerR),
                                control: CGPoint(x: rect.minX, y: rect.maxY)
                            )
                            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cornerR))
                            p.addQuadCurve(
                                to: CGPoint(x: rect.minX + cornerR, y: rect.minY),
                                control: CGPoint(x: rect.minX, y: rect.minY)
                            )
                            p.closeSubpath()
                        }
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth, lineJoin: .round))
                    )

                    // Gently peeled corner curl
                    Path { p in
                        p.move(to: CGPoint(x: sheetW, y: sheetH - foldSize))
                        p.addLine(to: CGPoint(x: sheetW - foldSize, y: sheetH - foldSize))
                        p.addLine(to: CGPoint(x: sheetW - foldSize, y: sheetH))
                        p.closeSubpath()
                    }
                    .fill(CalmColors.accentOchreTint.color)
                    .overlay(
                        Path { p in
                            p.move(to: CGPoint(x: sheetW, y: sheetH - foldSize))
                            p.addLine(to: CGPoint(x: sheetW - foldSize, y: sheetH - foldSize))
                            p.addLine(to: CGPoint(x: sheetW - foldSize, y: sheetH))
                            p.closeSubpath()
                        }
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: strokeWidth, lineJoin: .round))
                    )

                    // Subtle recessed sticker outline slot behind companion
                    Circle()
                        .fill(CalmColors.surfaceSubtle.color.opacity(0.65))
                        .frame(width: sheetW * 0.28, height: sheetW * 0.28)
                        .offset(x: sheetW * 0.20, y: sheetH * 0.19)
                }
                .frame(width: sheetW, height: sheetH)
                .rotationEffect(.degrees(-2.5))

                // 1 Hero sticker: Cow
                StickerArtworkView(kind: .cow, strokeWidth: strokeWidth)
                    .frame(width: side * 0.44, height: side * 0.44)
                    .offset(x: -side * 0.06, y: -side * 0.06)

                // 1 Small peeling companion: Strawberry
                StickerArtworkView(kind: .strawberry, strokeWidth: strokeWidth * 0.92)
                    .frame(width: side * 0.24, height: side * 0.24)
                    .rotationEffect(.degrees(10))
                    .offset(x: side * 0.17, y: side * 0.15)
            }
            .frame(width: w, height: h)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - 4 Backdrop Medallion Icons (Mandatory 2.5pt inkPrimary outline)

public struct BackdropMedallionIcon: View {
    public let backdrop: StickerBackdrop
    public var strokeWidth: CGFloat = 2.5

    public init(backdrop: StickerBackdrop, strokeWidth: CGFloat = 2.5) {
        self.backdrop = backdrop
        self.strokeWidth = strokeWidth
    }

    public var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let ink = CalmColors.inkPrimary.color
            let stroke = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)

            switch backdrop {
            case .farm:
                // Barn gable silhouette
                var barn = Path()
                barn.move(to: CGPoint(x: w * 0.18, y: h * 0.80))
                barn.addLine(to: CGPoint(x: w * 0.18, y: h * 0.46))
                barn.addLine(to: CGPoint(x: w * 0.31, y: h * 0.28))
                barn.addLine(to: CGPoint(x: w * 0.50, y: h * 0.17))
                barn.addLine(to: CGPoint(x: w * 0.69, y: h * 0.28))
                barn.addLine(to: CGPoint(x: w * 0.82, y: h * 0.46))
                barn.addLine(to: CGPoint(x: w * 0.82, y: h * 0.80))
                barn.closeSubpath()
                context.fill(barn, with: .color(CalmColors.accentTerracotta.color))
                context.stroke(barn, with: .color(ink), style: stroke)

                let door = Path(roundedRect: CGRect(x: w * 0.39, y: h * 0.53, width: w * 0.22, height: h * 0.27), cornerRadius: w * 0.04)
                context.fill(door, with: .color(CalmColors.surfaceTile.color))
                context.stroke(door, with: .color(ink), style: stroke)

                var cross = Path()
                cross.move(to: CGPoint(x: w * 0.39, y: h * 0.53))
                cross.addLine(to: CGPoint(x: w * 0.61, y: h * 0.80))
                cross.move(to: CGPoint(x: w * 0.61, y: h * 0.53))
                cross.addLine(to: CGPoint(x: w * 0.39, y: h * 0.80))
                context.stroke(cross, with: .color(ink), style: StrokeStyle(lineWidth: strokeWidth * 0.72, lineCap: .round))

            case .forest:
                // Twin layered pine trees
                drawPine(context: &context, cx: w * 0.36, baseY: h * 0.82, width: w * 0.38, height: h * 0.52, fill: CalmColors.accentSage.color, ink: ink, stroke: stroke)
                drawPine(context: &context, cx: w * 0.62, baseY: h * 0.82, width: w * 0.44, height: h * 0.64, fill: CalmColors.accentSage.color, ink: ink, stroke: stroke)

            case .beach:
                // Calm sun disc + curved wave
                let sun = Path(ellipseIn: CGRect(x: w * 0.46, y: h * 0.16, width: w * 0.34, height: w * 0.34))
                context.fill(sun, with: .color(CalmColors.accentOchre.color))
                context.stroke(sun, with: .color(ink), style: stroke)

                var wave = Path()
                wave.move(to: CGPoint(x: w * 0.14, y: h * 0.62))
                wave.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.62), control: CGPoint(x: w * 0.32, y: h * 0.48))
                wave.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.62), control: CGPoint(x: w * 0.68, y: h * 0.76))
                wave.addLine(to: CGPoint(x: w * 0.86, y: h * 0.80))
                wave.addLine(to: CGPoint(x: w * 0.14, y: h * 0.80))
                wave.closeSubpath()
                context.fill(wave, with: .color(CalmColors.accentDustySky.color))
                context.stroke(wave, with: .color(ink), style: stroke)

            case .kitchen:
                // Cozy rounded mixing bowl / teapot silhouette
                var spout = Path()
                spout.move(to: CGPoint(x: w * 0.24, y: h * 0.52))
                spout.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.37), control: CGPoint(x: w * 0.14, y: h * 0.49))
                spout.addLine(to: CGPoint(x: w * 0.23, y: h * 0.40))
                spout.closeSubpath()
                context.fill(spout, with: .color(CalmColors.accentTerracotta.color))
                context.stroke(spout, with: .color(ink), style: stroke)

                var handle = Path()
                handle.addArc(center: CGPoint(x: w * 0.74, y: h * 0.54), radius: w * 0.13, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
                context.stroke(handle, with: .color(ink), style: StrokeStyle(lineWidth: strokeWidth * 1.15, lineCap: .round))

                let body = Path(roundedRect: CGRect(x: w * 0.24, y: h * 0.34, width: w * 0.50, height: h * 0.44), cornerRadius: w * 0.20)
                context.fill(body, with: .color(CalmColors.accentSoftPlum.color))
                context.stroke(body, with: .color(ink), style: stroke)

                var stripe = Path()
                stripe.move(to: CGPoint(x: w * 0.26, y: h * 0.56))
                stripe.addLine(to: CGPoint(x: w * 0.72, y: h * 0.56))
                context.stroke(stripe, with: .color(CalmColors.surfaceTile.color), style: StrokeStyle(lineWidth: strokeWidth * 1.1, lineCap: .round))

                let knob = Path(ellipseIn: CGRect(x: w * 0.42, y: h * 0.22, width: w * 0.14, height: w * 0.14))
                context.fill(knob, with: .color(CalmColors.accentTerracotta.color))
                context.stroke(knob, with: .color(ink), style: stroke)
            }
        }
        .accessibilityHidden(true)
    }

    private func drawPine(
        context: inout GraphicsContext,
        cx: CGFloat,
        baseY: CGFloat,
        width: CGFloat,
        height: CGFloat,
        fill: Color,
        ink: Color,
        stroke: StrokeStyle
    ) {
        let trunk = Path(roundedRect: CGRect(x: cx - width * 0.10, y: baseY - height * 0.22, width: width * 0.20, height: height * 0.22), cornerRadius: 2)
        context.fill(trunk, with: .color(CalmColors.accentOchre.color))
        context.stroke(trunk, with: .color(ink), style: stroke)

        var crown = Path()
        crown.move(to: CGPoint(x: cx, y: baseY - height))
        crown.addLine(to: CGPoint(x: cx + width * 0.46, y: baseY - height * 0.46))
        crown.addLine(to: CGPoint(x: cx + width * 0.28, y: baseY - height * 0.46))
        crown.addLine(to: CGPoint(x: cx + width * 0.52, y: baseY - height * 0.18))
        crown.addLine(to: CGPoint(x: cx - width * 0.52, y: baseY - height * 0.18))
        crown.addLine(to: CGPoint(x: cx - width * 0.28, y: baseY - height * 0.46))
        crown.addLine(to: CGPoint(x: cx - width * 0.46, y: baseY - height * 0.46))
        crown.closeSubpath()
        context.fill(crown, with: .color(fill))
        context.stroke(crown, with: .color(ink), style: stroke)
    }
}

// MARK: - 4 Calm Static Scenic Backdrops

public struct StickerBackdropCanvas: View {
    public let backdrop: StickerBackdrop

    public init(backdrop: StickerBackdrop) {
        self.backdrop = backdrop
    }

    public var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height

            switch backdrop {
            case .farm:
                drawFarmBackdrop(context: &context, w: w, h: h)
            case .forest:
                drawForestBackdrop(context: &context, w: w, h: h)
            case .beach:
                drawBeachBackdrop(context: &context, w: w, h: h)
            case .kitchen:
                drawKitchenBackdrop(context: &context, w: w, h: h)
            }
        }
        .accessibilityHidden(true)
    }

    private func drawFarmBackdrop(context: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Soft sky wash
        context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .color(CalmColors.accentDustySkyTint.color))

        // Gentle static sun disc
        let sunR = min(w, h) * 0.085
        let sunRect = CGRect(x: w * 0.76, y: h * 0.09, width: sunR * 2, height: sunR * 2)
        context.fill(Path(ellipseIn: sunRect), with: .color(CalmColors.accentOchreTint.color))

        // Distant soft hill
        var farHill = Path()
        farHill.move(to: CGPoint(x: 0, y: h * 0.56))
        farHill.addQuadCurve(to: CGPoint(x: w, y: h * 0.52), control: CGPoint(x: w * 0.45, y: h * 0.36))
        farHill.addLine(to: CGPoint(x: w, y: h))
        farHill.addLine(to: CGPoint(x: 0, y: h))
        farHill.closeSubpath()
        context.fill(farHill, with: .color(CalmColors.accentSageTint.color))

        // Distant low-contrast terracotta barn silhouette
        let bw = min(w * 0.24, 150)
        let bh = bw * 0.72
        let bx = w * 0.14
        let by = h * 0.49 - bh * 0.55
        var barn = Path()
        barn.move(to: CGPoint(x: bx, y: by + bh))
        barn.addLine(to: CGPoint(x: bx, y: by + bh * 0.42))
        barn.addLine(to: CGPoint(x: bx + bw * 0.18, y: by + bh * 0.18))
        barn.addLine(to: CGPoint(x: bx + bw * 0.50, y: by))
        barn.addLine(to: CGPoint(x: bx + bw * 0.82, y: by + bh * 0.18))
        barn.addLine(to: CGPoint(x: bx + bw, y: by + bh * 0.42))
        barn.addLine(to: CGPoint(x: bx + bw, y: by + bh))
        barn.closeSubpath()
        context.fill(barn, with: .color(CalmColors.accentTerracotta.color.opacity(0.42)))
        context.stroke(barn, with: .color(CalmColors.inkMuted.color.opacity(0.45)), lineWidth: 1.5)

        // Foreground rolling meadow
        var nearHill = Path()
        nearHill.move(to: CGPoint(x: 0, y: h * 0.62))
        nearHill.addQuadCurve(to: CGPoint(x: w, y: h * 0.64), control: CGPoint(x: w * 0.55, y: h * 0.50))
        nearHill.addLine(to: CGPoint(x: w, y: h))
        nearHill.addLine(to: CGPoint(x: 0, y: h))
        nearHill.closeSubpath()
        context.fill(nearHill, with: .color(CalmColors.accentSage.color.opacity(0.28)))

        // Winding cream path
        var road = Path()
        road.move(to: CGPoint(x: w * 0.46, y: h))
        road.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.58), control: CGPoint(x: w * 0.52, y: h * 0.78))
        road.addLine(to: CGPoint(x: w * 0.73, y: h * 0.58))
        road.addQuadCurve(to: CGPoint(x: w * 0.68, y: h), control: CGPoint(x: w * 0.66, y: h * 0.80))
        road.closeSubpath()
        context.fill(road, with: .color(CalmColors.surfaceTile.color.opacity(0.55)))

        // Matte split-rail fence
        let fenceY = h * 0.60
        let postCount = max(4, Int(w / 95))
        let spacing = w / CGFloat(postCount + 1)
        let fenceColor = CalmColors.borderHairline.color
        for railOffset in [CGFloat(0), CGFloat(14)] {
            var rail = Path()
            rail.move(to: CGPoint(x: spacing * 0.4, y: fenceY + railOffset))
            rail.addLine(to: CGPoint(x: w - spacing * 0.4, y: fenceY + railOffset))
            context.stroke(rail, with: .color(fenceColor), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
        for i in 1...postCount {
            let px = spacing * CGFloat(i)
            let post = Path(roundedRect: CGRect(x: px - 4, y: fenceY - 8, width: 8, height: 34), cornerRadius: 3)
            context.fill(post, with: .color(CalmColors.surfaceSubtle.color))
            context.stroke(post, with: .color(CalmColors.inkMuted.color.opacity(0.45)), lineWidth: 1)
        }
    }

    private func drawForestBackdrop(context: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .color(CalmColors.accentSageTint.color))

        // Quiet distant pine silhouettes (static!)
        let trees: [(x: CGFloat, width: CGFloat, height: CGFloat, alpha: Double)] = [
            (0.10, 0.16, 0.44, 0.24),
            (0.24, 0.14, 0.36, 0.20),
            (0.76, 0.15, 0.40, 0.22),
            (0.90, 0.18, 0.48, 0.26)
        ]
        for t in trees {
            let cx = w * t.x
            let tw = w * t.width
            let th = h * t.height
            let baseY = h * 0.62
            var pine = Path()
            pine.move(to: CGPoint(x: cx, y: baseY - th))
            pine.addLine(to: CGPoint(x: cx + tw * 0.50, y: baseY - th * 0.44))
            pine.addLine(to: CGPoint(x: cx + tw * 0.30, y: baseY - th * 0.44))
            pine.addLine(to: CGPoint(x: cx + tw * 0.58, y: baseY))
            pine.addLine(to: CGPoint(x: cx - tw * 0.58, y: baseY))
            pine.addLine(to: CGPoint(x: cx - tw * 0.30, y: baseY - th * 0.44))
            pine.addLine(to: CGPoint(x: cx - tw * 0.50, y: baseY - th * 0.44))
            pine.closeSubpath()
            context.fill(pine, with: .color(CalmColors.accentSage.color.opacity(t.alpha)))
        }

        // Mossy clearing ground
        var clearing = Path()
        clearing.move(to: CGPoint(x: 0, y: h * 0.58))
        clearing.addQuadCurve(to: CGPoint(x: w, y: h * 0.59), control: CGPoint(x: w * 0.50, y: h * 0.49))
        clearing.addLine(to: CGPoint(x: w, y: h))
        clearing.addLine(to: CGPoint(x: 0, y: h))
        clearing.closeSubpath()
        context.fill(clearing, with: .color(CalmColors.accentSage.color.opacity(0.32)))

        // Smooth stepping stones
        let stones: [(x: CGFloat, y: CGFloat, rw: CGFloat, rh: CGFloat)] = [
            (0.34, 0.72, 0.08, 0.035),
            (0.47, 0.79, 0.09, 0.04),
            (0.61, 0.75, 0.085, 0.036)
        ]
        for s in stones {
            let rect = CGRect(x: w * s.x - w * s.rw / 2, y: h * s.y, width: w * s.rw, height: h * s.rh)
            context.fill(Path(ellipseIn: rect), with: .color(CalmColors.surfaceSubtle.color.opacity(0.85)))
            context.stroke(Path(ellipseIn: rect), with: .color(CalmColors.borderHairline.color), lineWidth: 1.5)
        }

        // Fallen log bench
        let logRect = CGRect(x: w * 0.16, y: h * 0.61, width: w * 0.24, height: max(18, h * 0.055))
        let log = Path(roundedRect: logRect, cornerRadius: logRect.height / 2)
        context.fill(log, with: .color(CalmColors.accentOchre.color.opacity(0.42)))
        context.stroke(log, with: .color(CalmColors.inkMuted.color.opacity(0.40)), lineWidth: 1.5)
    }

    private func drawBeachBackdrop(context: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Calm sky
        context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h * 0.44)), with: .color(CalmColors.accentDustySkyTint.color))

        // Static sun disc
        let sunR = min(w, h) * 0.075
        context.fill(
            Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.10, width: sunR * 2, height: sunR * 2)),
            with: .color(CalmColors.accentOchreTint.color)
        )

        // Flat horizon ocean band
        context.fill(
            Path(CGRect(x: 0, y: h * 0.44, width: w, height: h * 0.20)),
            with: .color(CalmColors.accentDustySky.color.opacity(0.45))
        )

        // Smooth shoreline foam curve
        var foam = Path()
        foam.move(to: CGPoint(x: 0, y: h * 0.62))
        foam.addQuadCurve(to: CGPoint(x: w, y: h * 0.60), control: CGPoint(x: w * 0.50, y: h * 0.53))
        foam.addLine(to: CGPoint(x: w, y: h * 0.65))
        foam.addQuadCurve(to: CGPoint(x: 0, y: h * 0.67), control: CGPoint(x: w * 0.50, y: h * 0.58))
        foam.closeSubpath()
        context.fill(foam, with: .color(CalmColors.surfaceTile.color.opacity(0.75)))

        // Warm sandy beach
        var sand = Path()
        sand.move(to: CGPoint(x: 0, y: h * 0.65))
        sand.addQuadCurve(to: CGPoint(x: w, y: h * 0.63), control: CGPoint(x: w * 0.50, y: h * 0.56))
        sand.addLine(to: CGPoint(x: w, y: h))
        sand.addLine(to: CGPoint(x: 0, y: h))
        sand.closeSubpath()
        context.fill(sand, with: .color(CalmColors.accentOchreTint.color))

        // Two static dune grass tufts
        for gx in [w * 0.12, w * 0.87] {
            let gy = h * 0.72
            var tuft = Path()
            tuft.move(to: CGPoint(x: gx, y: gy))
            tuft.addQuadCurve(to: CGPoint(x: gx - 14, y: gy - 26), control: CGPoint(x: gx - 4, y: gy - 14))
            tuft.move(to: CGPoint(x: gx, y: gy))
            tuft.addQuadCurve(to: CGPoint(x: gx + 2, y: gy - 32), control: CGPoint(x: gx + 1, y: gy - 16))
            tuft.move(to: CGPoint(x: gx, y: gy))
            tuft.addQuadCurve(to: CGPoint(x: gx + 15, y: gy - 24), control: CGPoint(x: gx + 6, y: gy - 14))
            context.stroke(tuft, with: .color(CalmColors.accentSage.color.opacity(0.55)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }

        // Quiet scallop shell
        let sx = w * 0.72
        let sy = h * 0.80
        var shell = Path()
        shell.addArc(center: CGPoint(x: sx, y: sy), radius: 14, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        shell.closeSubpath()
        context.fill(shell, with: .color(CalmColors.accentTerracottaTint.color))
        context.stroke(shell, with: .color(CalmColors.inkMuted.color.opacity(0.45)), lineWidth: 1.5)
    }

    private func drawKitchenBackdrop(context: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Warm linen upper wall
        context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .color(CalmColors.surfaceTile.color))

        // Quiet window showing muted sky
        let winW = min(w * 0.28, 160)
        let winH = min(h * 0.28, 120)
        let winRect = CGRect(x: w * 0.62, y: h * 0.14, width: winW, height: winH)
        let windowPath = Path(roundedRect: winRect, cornerRadius: 12)
        context.fill(windowPath, with: .color(CalmColors.accentDustySkyTint.color))
        context.stroke(windowPath, with: .color(CalmColors.borderHairline.color), lineWidth: 3)
        var mullion = Path()
        mullion.move(to: CGPoint(x: winRect.midX, y: winRect.minY))
        mullion.addLine(to: CGPoint(x: winRect.midX, y: winRect.maxY))
        mullion.move(to: CGPoint(x: winRect.minX, y: winRect.midY))
        mullion.addLine(to: CGPoint(x: winRect.maxX, y: winRect.midY))
        context.stroke(mullion, with: .color(CalmColors.borderHairline.color), lineWidth: 2)

        // Soft backsplash checkerboard band
        let bandTop = h * 0.48
        let bandH = h * 0.19
        let cols = 10
        let cellW = w / CGFloat(cols)
        let cellH = bandH / 2
        for r in 0..<2 {
            for c in 0..<cols {
                let rect = CGRect(x: CGFloat(c) * cellW, y: bandTop + CGFloat(r) * cellH, width: cellW, height: cellH)
                let color = (r + c).isMultiple(of: 2)
                    ? CalmColors.accentTerracottaTint.color.opacity(0.65)
                    : CalmColors.surfaceSubtle.color.opacity(0.55)
                context.fill(Path(rect), with: .color(color))
            }
        }

        // Generous wooden countertop stage across lower third
        let counterTop = h * 0.67
        context.fill(Path(CGRect(x: 0, y: counterTop, width: w, height: h - counterTop)), with: .color(CalmColors.accentOchreTint.color))
        context.fill(Path(CGRect(x: 0, y: counterTop, width: w, height: 10)), with: .color(CalmColors.surfaceSubtle.color))
        var edge = Path()
        edge.move(to: CGPoint(x: 0, y: counterTop))
        edge.addLine(to: CGPoint(x: w, y: counterTop))
        context.stroke(edge, with: .color(CalmColors.borderHairline.color), lineWidth: 1.5)
    }
}

// MARK: - Live Miniature Snapshot Renderer (Gallery Button & Gallery Cards)

public struct StickerSnapshotThumbnailView: View {
    public let snapshot: StickerSnapshot

    public init(snapshot: StickerSnapshot) {
        self.snapshot = snapshot
    }

    public var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let backdrop = snapshot.resolvedBackdrop ?? .farm
            let stickers = snapshot.resolvedStickers
            let baseStickerSize = max(14, min(w, h) * 0.24)

            ZStack {
                StickerBackdropCanvas(backdrop: backdrop)
                ForEach(stickers) { sticker in
                    StickerArtworkView(kind: sticker.kind, strokeWidth: max(0.8, baseStickerSize * 0.045))
                        .frame(
                            width: baseStickerSize * sticker.kind.relativeScale,
                            height: baseStickerSize * sticker.kind.relativeScale
                        )
                        .position(
                            x: w * sticker.normalizedX,
                            y: h * sticker.normalizedY
                        )
                }
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

// MARK: - Calm Poof Dismiss Effect (4 Matte Cream Dust Puffs)

public struct StickerPoofView: View {
    public let reduceMotion: Bool
    @State private var expanded = false

    public init(reduceMotion: Bool) {
        self.reduceMotion = reduceMotion
    }

    public var body: some View {
        ZStack {
            if reduceMotion {
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: 28, height: 28)
                    .opacity(expanded ? 0.0 : 0.75)
            } else {
                ForEach(0..<4, id: \.self) { index in
                    let angle = Double(index) * (.pi / 2.0) + (.pi / 4.0)
                    let distance: CGFloat = expanded ? 22 : 2
                    let size: CGFloat = index.isMultiple(of: 2) ? 14 : 11
                    Circle()
                        .fill(CalmColors.surfaceTile.color)
                        .overlay(
                            Circle().stroke(CalmColors.borderHairline.color, lineWidth: 1)
                        )
                        .frame(width: size, height: size)
                        .offset(
                            x: cos(angle) * distance,
                            y: sin(angle) * distance
                        )
                        .opacity(expanded ? 0.0 : 0.90)
                }
            }
        }
        .onAppear {
            let duration = reduceMotion ? CalmMotion.reduceMotionDuration : 0.38
            withAnimation(.easeOut(duration: duration)) {
                expanded = true
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - 20 Unmistakable Storybook Stickers (Mandatory 2.5pt inkPrimary outline)

public struct StickerArtworkView: View {
    public let kind: StickerKind
    public var strokeWidth: CGFloat = 2.5

    public init(kind: StickerKind, strokeWidth: CGFloat = 2.5) {
        self.kind = kind
        self.strokeWidth = strokeWidth
    }

    public var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let ink = CalmColors.inkPrimary.color
            let stroke = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)

            switch kind {
            case .cow:
                drawCow(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .sheep:
                drawSheep(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .hen:
                drawHen(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .chick:
                drawChick(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .fox:
                drawFox(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .owl:
                drawOwl(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .bear:
                drawBear(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .frog:
                drawFrog(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .strawberry:
                drawStrawberry(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .blueberry:
                drawBlueberry(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .acorn:
                drawAcorn(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .milkPail:
                drawMilkPail(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .tractor:
                drawTractor(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .sailboat:
                drawSailboat(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .caterpillar:
                drawCaterpillar(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .ferry:
                drawFerry(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .butterfly:
                drawButterfly(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .pumpkin:
                drawPumpkin(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .starBlock:
                drawStarBlock(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            case .blossom:
                drawBlossom(context: &context, w: w, h: h, ink: ink, stroke: stroke)
            }
        }
        .accessibilityHidden(true)
    }

    // 1. Cow
    private func drawCow(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let cream = CalmColors.illustrationCream
        // Hooves / legs
        for lx in [w * 0.28, w * 0.62] {
            let leg = Path(roundedRect: CGRect(x: lx, y: h * 0.72, width: w * 0.12, height: h * 0.18), cornerRadius: w * 0.04)
            context.fill(leg, with: .color(cream))
            context.stroke(leg, with: .color(ink), style: stroke)
            let hoof = Path(roundedRect: CGRect(x: lx, y: h * 0.83, width: w * 0.12, height: h * 0.07), cornerRadius: w * 0.02)
            context.fill(hoof, with: .color(CalmColors.inkSecondary.color))
        }
        // Plump body
        let body = Path(roundedRect: CGRect(x: w * 0.16, y: h * 0.36, width: w * 0.68, height: h * 0.44), cornerRadius: w * 0.20)
        context.fill(body, with: .color(cream))
        context.stroke(body, with: .color(ink), style: stroke)
        // Warm espresso spot
        let spot = Path(ellipseIn: CGRect(x: w * 0.50, y: h * 0.46, width: w * 0.24, height: h * 0.20))
        context.fill(spot, with: .color(CalmColors.inkSecondary.color))
        // Drooping ears
        let leftEar = Path(ellipseIn: CGRect(x: w * 0.09, y: h * 0.24, width: w * 0.16, height: w * 0.09))
        let rightEar = Path(ellipseIn: CGRect(x: w * 0.52, y: h * 0.24, width: w * 0.16, height: w * 0.09))
        context.fill(leftEar, with: .color(cream))
        context.stroke(leftEar, with: .color(ink), style: stroke)
        context.fill(rightEar, with: .color(cream))
        context.stroke(rightEar, with: .color(ink), style: stroke)
        // Curved horns with mandatory inkPrimary outline
        var horns = Path()
        horns.move(to: CGPoint(x: w * 0.26, y: h * 0.24))
        horns.addQuadCurve(to: CGPoint(x: w * 0.22, y: h * 0.10), control: CGPoint(x: w * 0.18, y: h * 0.16))
        horns.move(to: CGPoint(x: w * 0.50, y: h * 0.24))
        horns.addQuadCurve(to: CGPoint(x: w * 0.54, y: h * 0.10), control: CGPoint(x: w * 0.58, y: h * 0.16))
        context.stroke(horns, with: .color(ink), style: StrokeStyle(lineWidth: strokeWidth * 2.2, lineCap: .round))
        context.stroke(horns, with: .color(CalmColors.accentOchre.color), style: StrokeStyle(lineWidth: strokeWidth * 1.4, lineCap: .round))
        // Head
        let head = Path(roundedRect: CGRect(x: w * 0.20, y: h * 0.19, width: w * 0.36, height: h * 0.34), cornerRadius: w * 0.13)
        context.fill(head, with: .color(cream))
        context.stroke(head, with: .color(ink), style: stroke)
        // Terracotta muzzle
        let muzzle = Path(roundedRect: CGRect(x: w * 0.21, y: h * 0.37, width: w * 0.34, height: h * 0.16), cornerRadius: w * 0.08)
        context.fill(muzzle, with: .color(CalmColors.accentTerracottaTint.color))
        context.stroke(muzzle, with: .color(ink), style: stroke)
        // Eyes
        drawDot(context: &context, x: w * 0.31, y: h * 0.30, r: w * 0.025, color: ink)
        drawDot(context: &context, x: w * 0.45, y: h * 0.30, r: w * 0.025, color: ink)
        // Nostrils
        drawDot(context: &context, x: w * 0.33, y: h * 0.45, r: w * 0.018, color: ink)
        drawDot(context: &context, x: w * 0.43, y: h * 0.45, r: w * 0.018, color: ink)
    }

    // 2. Sheep
    private func drawSheep(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let cream = CalmColors.illustrationCream
        // 4 peg legs
        for lx in [w * 0.26, w * 0.38, w * 0.56, w * 0.68] {
            let leg = Path(roundedRect: CGRect(x: lx, y: h * 0.66, width: w * 0.075, height: h * 0.24), cornerRadius: w * 0.03)
            context.fill(leg, with: .color(CalmColors.inkSecondary.color))
            context.stroke(leg, with: .color(ink), style: stroke)
        }
        // Scalloped wool cloud body
        var cloud = Path()
        let puffs: [(CGFloat, CGFloat, CGFloat)] = [
            (0.32, 0.42, 0.20),
            (0.50, 0.33, 0.22),
            (0.68, 0.42, 0.20),
            (0.68, 0.58, 0.18),
            (0.48, 0.60, 0.22),
            (0.30, 0.57, 0.18)
        ]
        for (px, py, pr) in puffs {
            cloud.addEllipse(in: CGRect(x: w * (px - pr), y: h * (py - pr), width: w * pr * 2, height: h * pr * 2))
        }
        context.fill(cloud, with: .color(cream))
        context.stroke(cloud, with: .color(ink), style: stroke)
        // Re-fill interior softly so scallops read cleanly
        for (px, py, pr) in puffs {
            context.fill(Path(ellipseIn: CGRect(x: w * (px - pr), y: h * (py - pr), width: w * pr * 2, height: h * pr * 2)), with: .color(cream))
        }
        // Tucked espresso face
        let face = Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.34, width: w * 0.28, height: h * 0.29))
        context.fill(face, with: .color(CalmColors.inkSecondary.color))
        context.stroke(face, with: .color(ink), style: stroke)
        // Floppy ear
        let ear = Path(ellipseIn: CGRect(x: w * 0.34, y: h * 0.37, width: w * 0.12, height: w * 0.07))
        context.fill(ear, with: .color(CalmColors.inkSecondary.color))
        context.stroke(ear, with: .color(ink), style: stroke)
        drawDot(context: &context, x: w * 0.23, y: h * 0.45, r: w * 0.024, color: cream)
        drawDot(context: &context, x: w * 0.31, y: h * 0.45, r: w * 0.024, color: cream)
    }

    // 3. Hen
    private func drawHen(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Legs
        var legs = Path()
        legs.move(to: CGPoint(x: w * 0.42, y: h * 0.74))
        legs.addLine(to: CGPoint(x: w * 0.42, y: h * 0.89))
        legs.move(to: CGPoint(x: w * 0.56, y: h * 0.74))
        legs.addLine(to: CGPoint(x: w * 0.56, y: h * 0.89))
        context.stroke(legs, with: .color(CalmColors.accentOchre.color), style: StrokeStyle(lineWidth: strokeWidth * 1.2, lineCap: .round))
        // Terracotta comb
        let comb = Path { p in
            p.addEllipse(in: CGRect(x: w * 0.28, y: h * 0.14, width: w * 0.14, height: w * 0.14))
            p.addEllipse(in: CGRect(x: w * 0.36, y: h * 0.12, width: w * 0.14, height: w * 0.14))
            p.addEllipse(in: CGRect(x: w * 0.44, y: h * 0.16, width: w * 0.12, height: w * 0.12))
        }
        context.fill(comb, with: .color(CalmColors.accentTerracotta.color))
        context.stroke(comb, with: .color(ink), style: stroke)
        // Curved beak
        var beak = Path()
        beak.move(to: CGPoint(x: w * 0.24, y: h * 0.36))
        beak.addLine(to: CGPoint(x: w * 0.10, y: h * 0.42))
        beak.addLine(to: CGPoint(x: w * 0.24, y: h * 0.47))
        beak.closeSubpath()
        context.fill(beak, with: .color(CalmColors.accentOchre.color))
        context.stroke(beak, with: .color(ink), style: stroke)
        // Plump body
        var body = Path()
        body.move(to: CGPoint(x: w * 0.22, y: h * 0.54))
        body.addQuadCurve(to: CGPoint(x: w * 0.42, y: h * 0.24), control: CGPoint(x: w * 0.20, y: h * 0.24))
        body.addQuadCurve(to: CGPoint(x: w * 0.62, y: h * 0.44), control: CGPoint(x: w * 0.58, y: h * 0.28))
        body.addLine(to: CGPoint(x: w * 0.84, y: h * 0.32))
        body.addQuadCurve(to: CGPoint(x: w * 0.78, y: h * 0.70), control: CGPoint(x: w * 0.90, y: h * 0.58))
        body.addQuadCurve(to: CGPoint(x: w * 0.22, y: h * 0.54), control: CGPoint(x: w * 0.40, y: h * 0.86))
        body.closeSubpath()
        context.fill(body, with: .color(CalmColors.illustrationCream))
        context.stroke(body, with: .color(ink), style: stroke)
        // Folded wing
        let wing = Path(ellipseIn: CGRect(x: w * 0.42, y: h * 0.47, width: w * 0.28, height: h * 0.20))
        context.fill(wing, with: .color(CalmColors.accentTerracottaTint.color))
        context.stroke(wing, with: .color(ink), style: stroke)
        drawDot(context: &context, x: w * 0.34, y: h * 0.37, r: w * 0.028, color: ink)
    }

    // 4. Chick
    private func drawChick(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Tiny feet
        var feet = Path()
        feet.move(to: CGPoint(x: w * 0.42, y: h * 0.78))
        feet.addLine(to: CGPoint(x: w * 0.42, y: h * 0.89))
        feet.move(to: CGPoint(x: w * 0.58, y: h * 0.78))
        feet.addLine(to: CGPoint(x: w * 0.58, y: h * 0.89))
        context.stroke(feet, with: .color(CalmColors.accentTerracotta.color), style: StrokeStyle(lineWidth: strokeWidth * 1.1, lineCap: .round))
        // Round ochre body
        let body = Path(ellipseIn: CGRect(x: w * 0.18, y: h * 0.22, width: w * 0.64, height: h * 0.60))
        context.fill(body, with: .color(CalmColors.accentOchre.color))
        context.stroke(body, with: .color(ink), style: stroke)
        // Tiny wing curve
        let wing = Path(ellipseIn: CGRect(x: w * 0.52, y: h * 0.47, width: w * 0.22, height: h * 0.18))
        context.fill(wing, with: .color(CalmColors.accentOchreTint.color))
        context.stroke(wing, with: .color(ink), style: stroke)
        // Tiny beak
        var beak = Path()
        beak.move(to: CGPoint(x: w * 0.21, y: h * 0.44))
        beak.addLine(to: CGPoint(x: w * 0.09, y: h * 0.49))
        beak.addLine(to: CGPoint(x: w * 0.21, y: h * 0.54))
        beak.closeSubpath()
        context.fill(beak, with: .color(CalmColors.accentTerracotta.color))
        context.stroke(beak, with: .color(ink), style: stroke)
        // Eye + rosy cheek dot
        drawDot(context: &context, x: w * 0.34, y: h * 0.42, r: w * 0.030, color: ink)
        drawDot(context: &context, x: w * 0.30, y: h * 0.53, r: w * 0.036, color: CalmColors.accentTerracotta.color.opacity(0.60))
    }

    // 5. Fox
    private func drawFox(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let cream = CalmColors.illustrationCream
        let terra = CalmColors.accentTerracotta.color
        // Bushy tail with cream tip
        var tail = Path()
        tail.move(to: CGPoint(x: w * 0.60, y: h * 0.74))
        tail.addQuadCurve(to: CGPoint(x: w * 0.90, y: h * 0.44), control: CGPoint(x: w * 0.90, y: h * 0.78))
        tail.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.60), control: CGPoint(x: w * 0.74, y: h * 0.42))
        tail.closeSubpath()
        context.fill(tail, with: .color(terra))
        context.stroke(tail, with: .color(ink), style: stroke)
        let tip = Path(ellipseIn: CGRect(x: w * 0.78, y: h * 0.40, width: w * 0.14, height: w * 0.14))
        context.fill(tip, with: .color(cream))
        context.stroke(tip, with: .color(ink), style: stroke)
        // Seated torso
        let torso = Path(roundedRect: CGRect(x: w * 0.28, y: h * 0.46, width: w * 0.38, height: h * 0.40), cornerRadius: w * 0.16)
        context.fill(torso, with: .color(terra))
        context.stroke(torso, with: .color(ink), style: stroke)
        let belly = Path(ellipseIn: CGRect(x: w * 0.36, y: h * 0.56, width: w * 0.22, height: h * 0.26))
        context.fill(belly, with: .color(cream))
        // Pointed ears
        var leftEar = Path()
        leftEar.move(to: CGPoint(x: w * 0.24, y: h * 0.34))
        leftEar.addLine(to: CGPoint(x: w * 0.26, y: h * 0.12))
        leftEar.addLine(to: CGPoint(x: w * 0.40, y: h * 0.26))
        leftEar.closeSubpath()
        context.fill(leftEar, with: .color(terra))
        context.stroke(leftEar, with: .color(ink), style: stroke)

        var rightEar = Path()
        rightEar.move(to: CGPoint(x: w * 0.66, y: h * 0.34))
        rightEar.addLine(to: CGPoint(x: w * 0.64, y: h * 0.12))
        rightEar.addLine(to: CGPoint(x: w * 0.50, y: h * 0.26))
        rightEar.closeSubpath()
        context.fill(rightEar, with: .color(terra))
        context.stroke(rightEar, with: .color(ink), style: stroke)
        // Head with cheek tufts
        let head = Path(roundedRect: CGRect(x: w * 0.18, y: h * 0.24, width: w * 0.54, height: h * 0.30), cornerRadius: w * 0.15)
        context.fill(head, with: .color(terra))
        context.stroke(head, with: .color(ink), style: stroke)
        // Cream cheeks
        let cheeks = Path(ellipseIn: CGRect(x: w * 0.20, y: h * 0.39, width: w * 0.50, height: h * 0.16))
        context.fill(cheeks, with: .color(cream))
        drawDot(context: &context, x: w * 0.34, y: h * 0.36, r: w * 0.026, color: ink)
        drawDot(context: &context, x: w * 0.56, y: h * 0.36, r: w * 0.026, color: ink)
        drawDot(context: &context, x: w * 0.45, y: h * 0.46, r: w * 0.030, color: ink)
    }

    // 6. Owl
    private func drawOwl(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let plum = CalmColors.accentSoftPlum.color
        let cream = CalmColors.illustrationCream
        // Twin ear tufts
        var leftTuft = Path()
        leftTuft.move(to: CGPoint(x: w * 0.26, y: h * 0.26))
        leftTuft.addLine(to: CGPoint(x: w * 0.20, y: h * 0.12))
        leftTuft.addLine(to: CGPoint(x: w * 0.38, y: h * 0.20))
        leftTuft.closeSubpath()
        context.fill(leftTuft, with: .color(plum))
        context.stroke(leftTuft, with: .color(ink), style: stroke)

        var rightTuft = Path()
        rightTuft.move(to: CGPoint(x: w * 0.74, y: h * 0.26))
        rightTuft.addLine(to: CGPoint(x: w * 0.80, y: h * 0.12))
        rightTuft.addLine(to: CGPoint(x: w * 0.62, y: h * 0.20))
        rightTuft.closeSubpath()
        context.fill(rightTuft, with: .color(plum))
        context.stroke(rightTuft, with: .color(ink), style: stroke)
        // Body
        let body = Path(roundedRect: CGRect(x: w * 0.20, y: h * 0.18, width: w * 0.60, height: h * 0.68), cornerRadius: w * 0.28)
        context.fill(body, with: .color(plum))
        context.stroke(body, with: .color(ink), style: stroke)
        // Cream heart facial disc
        context.fill(Path(ellipseIn: CGRect(x: w * 0.28, y: h * 0.26, width: w * 0.24, height: w * 0.24)), with: .color(cream))
        context.fill(Path(ellipseIn: CGRect(x: w * 0.48, y: h * 0.26, width: w * 0.24, height: w * 0.24)), with: .color(cream))
        drawDot(context: &context, x: w * 0.39, y: h * 0.38, r: w * 0.032, color: ink)
        drawDot(context: &context, x: w * 0.61, y: h * 0.38, r: w * 0.032, color: ink)
        // Beak
        var beak = Path()
        beak.move(to: CGPoint(x: w * 0.45, y: h * 0.43))
        beak.addLine(to: CGPoint(x: w * 0.55, y: h * 0.43))
        beak.addLine(to: CGPoint(x: w * 0.50, y: h * 0.53))
        beak.closeSubpath()
        context.fill(beak, with: .color(CalmColors.accentOchre.color))
        context.stroke(beak, with: .color(ink), style: stroke)
        // Folded scalloped wings
        let leftWing = Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.48, width: w * 0.18, height: h * 0.30))
        let rightWing = Path(ellipseIn: CGRect(x: w * 0.68, y: h * 0.48, width: w * 0.18, height: h * 0.30))
        context.fill(leftWing, with: .color(CalmColors.accentSoftPlumTint.color))
        context.stroke(leftWing, with: .color(ink), style: stroke)
        context.fill(rightWing, with: .color(CalmColors.accentSoftPlumTint.color))
        context.stroke(rightWing, with: .color(ink), style: stroke)
        // Feet
        for fx in [w * 0.38, w * 0.56] {
            let foot = Path(ellipseIn: CGRect(x: fx, y: h * 0.82, width: w * 0.10, height: h * 0.08))
            context.fill(foot, with: .color(CalmColors.accentOchre.color))
            context.stroke(foot, with: .color(ink), style: stroke)
        }
    }

    // 7. Bear
    private func drawBear(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let fur = CalmColors.inkSecondary.color
        let cream = CalmColors.accentOchreTint.color
        // Rounded ears
        let leftEar = Path(ellipseIn: CGRect(x: w * 0.22, y: h * 0.12, width: w * 0.18, height: w * 0.18))
        let rightEar = Path(ellipseIn: CGRect(x: w * 0.60, y: h * 0.12, width: w * 0.18, height: w * 0.18))
        context.fill(leftEar, with: .color(fur))
        context.stroke(leftEar, with: .color(ink), style: stroke)
        context.fill(rightEar, with: .color(fur))
        context.stroke(rightEar, with: .color(ink), style: stroke)
        // Torso
        let torso = Path(roundedRect: CGRect(x: w * 0.18, y: h * 0.44, width: w * 0.64, height: h * 0.44), cornerRadius: w * 0.24)
        context.fill(torso, with: .color(fur))
        context.stroke(torso, with: .color(ink), style: stroke)
        // Soft belly patch
        context.fill(Path(ellipseIn: CGRect(x: w * 0.32, y: h * 0.56, width: w * 0.36, height: h * 0.26)), with: .color(cream))
        // Head
        let head = Path(ellipseIn: CGRect(x: w * 0.22, y: h * 0.18, width: w * 0.56, height: w * 0.46))
        context.fill(head, with: .color(fur))
        context.stroke(head, with: .color(ink), style: stroke)
        // Broad muzzle patch
        let muzzle = Path(ellipseIn: CGRect(x: w * 0.36, y: h * 0.38, width: w * 0.28, height: h * 0.18))
        context.fill(muzzle, with: .color(cream))
        drawDot(context: &context, x: w * 0.38, y: h * 0.34, r: w * 0.026, color: ink)
        drawDot(context: &context, x: w * 0.62, y: h * 0.34, r: w * 0.026, color: ink)
        drawDot(context: &context, x: w * 0.50, y: h * 0.43, r: w * 0.032, color: ink)
        // Soft paws
        let leftPaw = Path(ellipseIn: CGRect(x: w * 0.22, y: h * 0.74, width: w * 0.18, height: h * 0.14))
        let rightPaw = Path(ellipseIn: CGRect(x: w * 0.60, y: h * 0.74, width: w * 0.18, height: h * 0.14))
        context.fill(leftPaw, with: .color(cream))
        context.stroke(leftPaw, with: .color(ink), style: stroke)
        context.fill(rightPaw, with: .color(cream))
        context.stroke(rightPaw, with: .color(ink), style: stroke)
    }

    // 8. Frog
    private func drawFrog(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let sage = CalmColors.accentSage.color
        let cream = CalmColors.illustrationCream
        // Bent hind legs
        let leftLeg = Path(ellipseIn: CGRect(x: w * 0.10, y: h * 0.56, width: w * 0.26, height: h * 0.24))
        let rightLeg = Path(ellipseIn: CGRect(x: w * 0.64, y: h * 0.56, width: w * 0.26, height: h * 0.24))
        context.fill(leftLeg, with: .color(sage))
        context.stroke(leftLeg, with: .color(ink), style: stroke)
        context.fill(rightLeg, with: .color(sage))
        context.stroke(rightLeg, with: .color(ink), style: stroke)
        // Raised brow-eye domes
        let leftEyeDome = Path(ellipseIn: CGRect(x: w * 0.22, y: h * 0.18, width: w * 0.22, height: w * 0.22))
        let rightEyeDome = Path(ellipseIn: CGRect(x: w * 0.56, y: h * 0.18, width: w * 0.22, height: w * 0.22))
        context.fill(leftEyeDome, with: .color(sage))
        context.stroke(leftEyeDome, with: .color(ink), style: stroke)
        context.fill(rightEyeDome, with: .color(sage))
        context.stroke(rightEyeDome, with: .color(ink), style: stroke)
        // Plump body
        let body = Path(ellipseIn: CGRect(x: w * 0.18, y: h * 0.30, width: w * 0.64, height: h * 0.52))
        context.fill(body, with: .color(sage))
        context.stroke(body, with: .color(ink), style: stroke)
        // Soft belly
        context.fill(Path(ellipseIn: CGRect(x: w * 0.30, y: h * 0.52, width: w * 0.40, height: h * 0.26)), with: .color(CalmColors.accentSageTint.color))
        // Eye highlights + pupils
        drawDot(context: &context, x: w * 0.33, y: h * 0.28, r: w * 0.065, color: cream)
        drawDot(context: &context, x: w * 0.67, y: h * 0.28, r: w * 0.065, color: cream)
        drawDot(context: &context, x: w * 0.33, y: h * 0.28, r: w * 0.032, color: ink)
        drawDot(context: &context, x: w * 0.67, y: h * 0.28, r: w * 0.032, color: ink)
        // Wide smile
        var smile = Path()
        smile.move(to: CGPoint(x: w * 0.30, y: h * 0.46))
        smile.addQuadCurve(to: CGPoint(x: w * 0.70, y: h * 0.46), control: CGPoint(x: w * 0.50, y: h * 0.57))
        context.stroke(smile, with: .color(ink), style: stroke)
    }

    // 9. Strawberry
    private func drawStrawberry(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Heart berry body
        var berry = Path()
        berry.move(to: CGPoint(x: w * 0.50, y: h * 0.88))
        berry.addCurve(to: CGPoint(x: w * 0.16, y: h * 0.42), control1: CGPoint(x: w * 0.26, y: h * 0.78), control2: CGPoint(x: w * 0.14, y: h * 0.58))
        berry.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.24), control: CGPoint(x: w * 0.24, y: h * 0.18))
        berry.addQuadCurve(to: CGPoint(x: w * 0.84, y: h * 0.42), control: CGPoint(x: w * 0.76, y: h * 0.18))
        berry.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.88), control1: CGPoint(x: w * 0.86, y: h * 0.58), control2: CGPoint(x: w * 0.74, y: h * 0.78))
        berry.closeSubpath()
        context.fill(berry, with: .color(CalmColors.accentTerracotta.color))
        context.stroke(berry, with: .color(ink), style: stroke)
        // 5-point sage calyx crown
        var leaf = Path()
        leaf.move(to: CGPoint(x: w * 0.50, y: h * 0.12))
        leaf.addLine(to: CGPoint(x: w * 0.57, y: h * 0.23))
        leaf.addLine(to: CGPoint(x: w * 0.76, y: h * 0.22))
        leaf.addLine(to: CGPoint(x: w * 0.62, y: h * 0.34))
        leaf.addLine(to: CGPoint(x: w * 0.50, y: h * 0.38))
        leaf.addLine(to: CGPoint(x: w * 0.38, y: h * 0.34))
        leaf.addLine(to: CGPoint(x: w * 0.24, y: h * 0.22))
        leaf.addLine(to: CGPoint(x: w * 0.43, y: h * 0.23))
        leaf.closeSubpath()
        context.fill(leaf, with: .color(CalmColors.accentSage.color))
        context.stroke(leaf, with: .color(ink), style: stroke)
        // 6 tiny ochre seeds
        let seeds: [(CGFloat, CGFloat)] = [
            (0.36, 0.46), (0.64, 0.46),
            (0.50, 0.54),
            (0.38, 0.64), (0.62, 0.64),
            (0.50, 0.74)
        ]
        for (sx, sy) in seeds {
            drawDot(context: &context, x: w * sx, y: h * sy, r: w * 0.028, color: CalmColors.accentOchreTint.color)
        }
    }

    // 10. Blueberry Trio
    private func drawBlueberry(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Twin sage leaves
        let lLeaf = Path(ellipseIn: CGRect(x: w * 0.16, y: h * 0.18, width: w * 0.32, height: w * 0.18))
        let rLeaf = Path(ellipseIn: CGRect(x: w * 0.52, y: h * 0.18, width: w * 0.32, height: w * 0.18))
        context.fill(lLeaf, with: .color(CalmColors.accentSage.color))
        context.stroke(lLeaf, with: .color(ink), style: stroke)
        context.fill(rLeaf, with: .color(CalmColors.accentSage.color))
        context.stroke(rLeaf, with: .color(ink), style: stroke)

        let berries: [(CGFloat, CGFloat, CGFloat)] = [
            (0.32, 0.58, 0.19),
            (0.68, 0.58, 0.19),
            (0.50, 0.44, 0.21)
        ]
        for (bx, by, br) in berries {
            let b = Path(ellipseIn: CGRect(x: w * (bx - br), y: h * (by - br), width: w * br * 2, height: h * br * 2))
            context.fill(b, with: .color(CalmColors.accentDustySky.color))
            context.stroke(b, with: .color(ink), style: stroke)
            // Soft surface highlight
            drawDot(context: &context, x: w * (bx - br * 0.32), y: h * (by - br * 0.28), r: w * 0.032, color: CalmColors.surfaceTile.color.opacity(0.45))
            // Tiny star crown
            drawDot(context: &context, x: w * bx, y: h * (by + br * 0.45), r: w * 0.035, color: ink)
        }
    }

    // 11. Acorn
    private func drawAcorn(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Stem
        var stem = Path()
        stem.move(to: CGPoint(x: w * 0.50, y: h * 0.24))
        stem.addQuadCurve(to: CGPoint(x: w * 0.58, y: h * 0.12), control: CGPoint(x: w * 0.50, y: h * 0.15))
        context.stroke(stem, with: .color(ink), style: StrokeStyle(lineWidth: strokeWidth * 1.4, lineCap: .round))
        // Smooth plump nut body
        var nut = Path()
        nut.move(to: CGPoint(x: w * 0.25, y: h * 0.42))
        nut.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.88), control1: CGPoint(x: w * 0.24, y: h * 0.72), control2: CGPoint(x: w * 0.40, y: h * 0.84))
        nut.addCurve(to: CGPoint(x: w * 0.75, y: h * 0.42), control1: CGPoint(x: w * 0.60, y: h * 0.84), control2: CGPoint(x: w * 0.76, y: h * 0.72))
        nut.closeSubpath()
        context.fill(nut, with: .color(CalmColors.accentOchreTint.color))
        context.stroke(nut, with: .color(ink), style: stroke)
        // Cross-hatched ochre cap
        let cap = Path(roundedRect: CGRect(x: w * 0.20, y: h * 0.24, width: w * 0.60, height: h * 0.22), cornerRadius: w * 0.11)
        context.fill(cap, with: .color(CalmColors.accentOchre.color))
        context.stroke(cap, with: .color(ink), style: stroke)
        var hatch = Path()
        for hx in [0.34, 0.50, 0.66] {
            hatch.move(to: CGPoint(x: w * hx, y: h * 0.26))
            hatch.addLine(to: CGPoint(x: w * (hx - 0.05), y: h * 0.44))
        }
        context.stroke(hatch, with: .color(ink.opacity(0.45)), style: StrokeStyle(lineWidth: strokeWidth * 0.7, lineCap: .round))
    }

    // 12. Milk Pail
    private func drawMilkPail(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Curved bail handle
        var handle = Path()
        handle.addArc(center: CGPoint(x: w * 0.50, y: h * 0.40), radius: w * 0.25, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        context.stroke(handle, with: .color(ink), style: StrokeStyle(lineWidth: strokeWidth * 1.15, lineCap: .round))
        // Flared wooden stave bucket
        var pail = Path()
        pail.move(to: CGPoint(x: w * 0.23, y: h * 0.34))
        pail.addLine(to: CGPoint(x: w * 0.77, y: h * 0.34))
        pail.addLine(to: CGPoint(x: w * 0.70, y: h * 0.85))
        pail.addLine(to: CGPoint(x: w * 0.30, y: h * 0.85))
        pail.closeSubpath()
        context.fill(pail, with: .color(CalmColors.accentDustySkyTint.color))
        context.stroke(pail, with: .color(ink), style: stroke)
        // Calm bands
        var band = Path()
        band.move(to: CGPoint(x: w * 0.27, y: h * 0.64))
        band.addLine(to: CGPoint(x: w * 0.73, y: h * 0.64))
        context.stroke(band, with: .color(CalmColors.accentDustySky.color), style: StrokeStyle(lineWidth: strokeWidth * 1.2, lineCap: .round))
        // Cream milk rim
        let rim = Path(ellipseIn: CGRect(x: w * 0.23, y: h * 0.28, width: w * 0.54, height: h * 0.14))
        context.fill(rim, with: .color(CalmColors.illustrationCream))
        context.stroke(rim, with: .color(ink), style: stroke)
    }

    // 13. Tractor
    private func drawTractor(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let terra = CalmColors.accentTerracotta.color
        // Exhaust pipe
        var pipe = Path()
        pipe.move(to: CGPoint(x: w * 0.70, y: h * 0.44))
        pipe.addLine(to: CGPoint(x: w * 0.70, y: h * 0.25))
        pipe.addLine(to: CGPoint(x: w * 0.75, y: h * 0.21))
        context.stroke(pipe, with: .color(ink), style: StrokeStyle(lineWidth: strokeWidth * 1.3, lineCap: .round))
        // Cab
        let cab = Path(roundedRect: CGRect(x: w * 0.16, y: h * 0.22, width: w * 0.34, height: h * 0.42), cornerRadius: w * 0.06)
        context.fill(cab, with: .color(terra))
        context.stroke(cab, with: .color(ink), style: stroke)
        let window = Path(roundedRect: CGRect(x: w * 0.23, y: h * 0.29, width: w * 0.20, height: h * 0.18), cornerRadius: w * 0.03)
        context.fill(window, with: .color(CalmColors.accentDustySkyTint.color))
        context.stroke(window, with: .color(ink), style: stroke)
        // Hood
        let hood = Path(roundedRect: CGRect(x: w * 0.46, y: h * 0.40, width: w * 0.38, height: h * 0.26), cornerRadius: w * 0.06)
        context.fill(hood, with: .color(terra))
        context.stroke(hood, with: .color(ink), style: stroke)
        // Big treaded rear wheel
        let bigWheel = Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.48, width: w * 0.36, height: w * 0.36))
        context.fill(bigWheel, with: .color(CalmColors.inkSecondary.color))
        context.stroke(bigWheel, with: .color(ink), style: stroke)
        let bigHub = Path(ellipseIn: CGRect(x: w * 0.24, y: h * 0.58, width: w * 0.16, height: w * 0.16))
        context.fill(bigHub, with: .color(CalmColors.accentOchre.color))
        context.stroke(bigHub, with: .color(ink), style: stroke)
        // Smaller front wheel
        let smallWheel = Path(ellipseIn: CGRect(x: w * 0.62, y: h * 0.60, width: w * 0.24, height: w * 0.24))
        context.fill(smallWheel, with: .color(CalmColors.inkSecondary.color))
        context.stroke(smallWheel, with: .color(ink), style: stroke)
        let smallHub = Path(ellipseIn: CGRect(x: w * 0.69, y: h * 0.67, width: w * 0.10, height: w * 0.10))
        context.fill(smallHub, with: .color(CalmColors.accentOchre.color))
        context.stroke(smallHub, with: .color(ink), style: stroke)
    }

    // 14. Sailboat
    private func drawSailboat(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Mast
        var mast = Path()
        mast.move(to: CGPoint(x: w * 0.46, y: h * 0.16))
        mast.addLine(to: CGPoint(x: w * 0.46, y: h * 0.62))
        context.stroke(mast, with: .color(ink), style: StrokeStyle(lineWidth: strokeWidth * 1.2, lineCap: .round))
        // Main linen sail
        var mainSail = Path()
        mainSail.move(to: CGPoint(x: w * 0.46, y: h * 0.16))
        mainSail.addLine(to: CGPoint(x: w * 0.80, y: h * 0.58))
        mainSail.addLine(to: CGPoint(x: w * 0.46, y: h * 0.58))
        mainSail.closeSubpath()
        context.fill(mainSail, with: .color(CalmColors.illustrationCream))
        context.stroke(mainSail, with: .color(ink), style: stroke)
        // Front dusty-sky jib sail
        var jib = Path()
        jib.move(to: CGPoint(x: w * 0.43, y: h * 0.24))
        jib.addLine(to: CGPoint(x: w * 0.19, y: h * 0.58))
        jib.addLine(to: CGPoint(x: w * 0.43, y: h * 0.58))
        jib.closeSubpath()
        context.fill(jib, with: .color(CalmColors.accentDustySkyTint.color))
        context.stroke(jib, with: .color(ink), style: stroke)
        // Curved wooden hull
        var hull = Path()
        hull.move(to: CGPoint(x: w * 0.14, y: h * 0.62))
        hull.addLine(to: CGPoint(x: w * 0.86, y: h * 0.62))
        hull.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.84), control: CGPoint(x: w * 0.82, y: h * 0.82))
        hull.addLine(to: CGPoint(x: w * 0.28, y: h * 0.84))
        hull.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.62), control: CGPoint(x: w * 0.18, y: h * 0.82))
        hull.closeSubpath()
        context.fill(hull, with: .color(CalmColors.accentOchre.color))
        context.stroke(hull, with: .color(ink), style: stroke)
    }

    // 15. Caterpillar Engine
    private func drawCaterpillar(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let sage = CalmColors.accentSage.color
        // Antennae
        var ant = Path()
        ant.move(to: CGPoint(x: w * 0.60, y: h * 0.28))
        ant.addQuadCurve(to: CGPoint(x: w * 0.55, y: h * 0.14), control: CGPoint(x: w * 0.54, y: h * 0.20))
        ant.move(to: CGPoint(x: w * 0.72, y: h * 0.28))
        ant.addQuadCurve(to: CGPoint(x: w * 0.80, y: h * 0.14), control: CGPoint(x: w * 0.79, y: h * 0.20))
        context.stroke(ant, with: .color(ink), style: stroke)
        // Wheels
        for wx in [w * 0.24, w * 0.46, w * 0.68] {
            let wheel = Path(ellipseIn: CGRect(x: wx - w * 0.08, y: h * 0.66, width: w * 0.16, height: w * 0.16))
            context.fill(wheel, with: .color(CalmColors.accentOchre.color))
            context.stroke(wheel, with: .color(ink), style: stroke)
        }
        // Train cab / body segments
        let back = Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.42, width: w * 0.30, height: w * 0.30))
        let mid = Path(ellipseIn: CGRect(x: w * 0.34, y: h * 0.40, width: w * 0.30, height: w * 0.30))
        let head = Path(ellipseIn: CGRect(x: w * 0.50, y: h * 0.26, width: w * 0.36, height: w * 0.36))
        context.fill(back, with: .color(CalmColors.accentSageTint.color))
        context.stroke(back, with: .color(ink), style: stroke)
        context.fill(mid, with: .color(sage))
        context.stroke(mid, with: .color(ink), style: stroke)
        context.fill(head, with: .color(sage))
        context.stroke(head, with: .color(ink), style: stroke)
        // Friendly smile & eyes
        drawDot(context: &context, x: w * 0.64, y: h * 0.40, r: w * 0.026, color: ink)
        drawDot(context: &context, x: w * 0.76, y: h * 0.40, r: w * 0.026, color: ink)
        var smile = Path()
        smile.move(to: CGPoint(x: w * 0.64, y: h * 0.49))
        smile.addQuadCurve(to: CGPoint(x: w * 0.75, y: h * 0.49), control: CGPoint(x: w * 0.695, y: h * 0.55))
        context.stroke(smile, with: .color(ink), style: stroke)
    }

    // 16. River Ferry
    private func drawFerry(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        // Smokestack
        let stack = Path(roundedRect: CGRect(x: w * 0.54, y: h * 0.20, width: w * 0.14, height: h * 0.22), cornerRadius: 4)
        context.fill(stack, with: .color(CalmColors.accentTerracotta.color))
        context.stroke(stack, with: .color(ink), style: stroke)
        // Cozy twin-window cabin
        let cabin = Path(roundedRect: CGRect(x: w * 0.24, y: h * 0.38, width: w * 0.52, height: h * 0.26), cornerRadius: w * 0.06)
        context.fill(cabin, with: .color(CalmColors.illustrationCream))
        context.stroke(cabin, with: .color(ink), style: stroke)
        for wx in [w * 0.32, w * 0.54] {
            let win = Path(roundedRect: CGRect(x: wx, y: h * 0.44, width: w * 0.15, height: h * 0.13), cornerRadius: 4)
            context.fill(win, with: .color(CalmColors.accentDustySky.color))
            context.stroke(win, with: .color(ink), style: stroke)
        }
        // Rounded wooden ferry hull
        var hull = Path()
        hull.move(to: CGPoint(x: w * 0.12, y: h * 0.62))
        hull.addLine(to: CGPoint(x: w * 0.88, y: h * 0.62))
        hull.addQuadCurve(to: CGPoint(x: w * 0.74, y: h * 0.84), control: CGPoint(x: w * 0.86, y: h * 0.82))
        hull.addLine(to: CGPoint(x: w * 0.26, y: h * 0.84))
        hull.addQuadCurve(to: CGPoint(x: w * 0.12, y: h * 0.62), control: CGPoint(x: w * 0.14, y: h * 0.82))
        hull.closeSubpath()
        context.fill(hull, with: .color(CalmColors.accentDustySky.color))
        context.stroke(hull, with: .color(ink), style: stroke)
    }

    // 17. Butterfly
    private func drawButterfly(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let plum = CalmColors.accentSoftPlum.color
        // Upper wings
        let lu = Path(ellipseIn: CGRect(x: w * 0.10, y: h * 0.18, width: w * 0.38, height: h * 0.36))
        let ru = Path(ellipseIn: CGRect(x: w * 0.52, y: h * 0.18, width: w * 0.38, height: h * 0.36))
        context.fill(lu, with: .color(plum))
        context.stroke(lu, with: .color(ink), style: stroke)
        context.fill(ru, with: .color(plum))
        context.stroke(ru, with: .color(ink), style: stroke)
        // Lower wings
        let ll = Path(ellipseIn: CGRect(x: w * 0.18, y: h * 0.50, width: w * 0.30, height: h * 0.30))
        let rl = Path(ellipseIn: CGRect(x: w * 0.52, y: h * 0.50, width: w * 0.30, height: h * 0.30))
        context.fill(ll, with: .color(CalmColors.accentSoftPlumTint.color))
        context.stroke(ll, with: .color(ink), style: stroke)
        context.fill(rl, with: .color(CalmColors.accentSoftPlumTint.color))
        context.stroke(rl, with: .color(ink), style: stroke)
        // Ochre spots
        drawDot(context: &context, x: w * 0.28, y: h * 0.35, r: w * 0.065, color: CalmColors.accentOchre.color)
        drawDot(context: &context, x: w * 0.72, y: h * 0.35, r: w * 0.065, color: CalmColors.accentOchre.color)
        // Knobbed antennae
        var ant = Path()
        ant.move(to: CGPoint(x: w * 0.48, y: h * 0.28))
        ant.addQuadCurve(to: CGPoint(x: w * 0.38, y: h * 0.12), control: CGPoint(x: w * 0.41, y: h * 0.18))
        ant.move(to: CGPoint(x: w * 0.52, y: h * 0.28))
        ant.addQuadCurve(to: CGPoint(x: w * 0.62, y: h * 0.12), control: CGPoint(x: w * 0.59, y: h * 0.18))
        context.stroke(ant, with: .color(ink), style: stroke)
        drawDot(context: &context, x: w * 0.38, y: h * 0.12, r: w * 0.025, color: ink)
        drawDot(context: &context, x: w * 0.62, y: h * 0.12, r: w * 0.025, color: ink)
        // Slender body
        let body = Path(roundedRect: CGRect(x: w * 0.45, y: h * 0.26, width: w * 0.10, height: h * 0.52), cornerRadius: w * 0.05)
        context.fill(body, with: .color(CalmColors.inkSecondary.color))
        context.stroke(body, with: .color(ink), style: stroke)
    }

    // 18. Pumpkin
    private func drawPumpkin(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let terra = CalmColors.accentTerracotta.color
        // Curly stem + sage leaf
        var stem = Path()
        stem.move(to: CGPoint(x: w * 0.50, y: h * 0.30))
        stem.addQuadCurve(to: CGPoint(x: w * 0.55, y: h * 0.13), control: CGPoint(x: w * 0.48, y: h * 0.18))
        context.stroke(stem, with: .color(CalmColors.inkSecondary.color), style: StrokeStyle(lineWidth: strokeWidth * 1.6, lineCap: .round))
        let leaf = Path(ellipseIn: CGRect(x: w * 0.52, y: h * 0.18, width: w * 0.22, height: w * 0.12))
        context.fill(leaf, with: .color(CalmColors.accentSage.color))
        context.stroke(leaf, with: .color(ink), style: stroke)
        // 3-lobed ribbed gourd
        let left = Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.30, width: w * 0.36, height: h * 0.54))
        let right = Path(ellipseIn: CGRect(x: w * 0.50, y: h * 0.30, width: w * 0.36, height: h * 0.54))
        let center = Path(ellipseIn: CGRect(x: w * 0.31, y: h * 0.28, width: w * 0.38, height: h * 0.58))
        context.fill(left, with: .color(terra))
        context.stroke(left, with: .color(ink), style: stroke)
        context.fill(right, with: .color(terra))
        context.stroke(right, with: .color(ink), style: stroke)
        context.fill(center, with: .color(terra))
        context.stroke(center, with: .color(ink), style: stroke)
        // Soft vertical highlight
        context.fill(Path(ellipseIn: CGRect(x: w * 0.40, y: h * 0.36, width: w * 0.08, height: h * 0.26)), with: .color(CalmColors.surfaceTile.color.opacity(0.32)))
    }

    // 19. Wooden Star Block
    private func drawStarBlock(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let star = roundedStarPath(center: CGPoint(x: w * 0.50, y: h * 0.50), outerRadius: min(w, h) * 0.40, innerRadius: min(w, h) * 0.20, points: 5)
        context.fill(star, with: .color(CalmColors.accentOchre.color))
        context.stroke(star, with: .color(ink), style: stroke)

        let inset = roundedStarPath(center: CGPoint(x: w * 0.50, y: h * 0.50), outerRadius: min(w, h) * 0.22, innerRadius: min(w, h) * 0.11, points: 5)
        context.stroke(inset, with: .color(CalmColors.surfaceTile.color.opacity(0.55)), style: StrokeStyle(lineWidth: strokeWidth * 0.8, lineCap: .round, lineJoin: .round))
    }

    // 20. Blossom
    private func drawBlossom(context: inout GraphicsContext, w: CGFloat, h: CGFloat, ink: Color, stroke: StrokeStyle) {
        let cx = w * 0.50
        let cy = h * 0.50
        let orbit = min(w, h) * 0.22
        let petalR = min(w, h) * 0.16
        for i in 0..<5 {
            let angle = (Double(i) * 2.0 * .pi / 5.0) - (.pi / 2.0)
            let px = cx + cos(angle) * orbit
            let py = cy + sin(angle) * orbit
            let petal = Path(ellipseIn: CGRect(x: px - petalR, y: py - petalR, width: petalR * 2, height: petalR * 2))
            context.fill(petal, with: .color(CalmColors.illustrationCream))
            context.stroke(petal, with: .color(ink), style: stroke)
        }
        let center = Path(ellipseIn: CGRect(x: cx - petalR * 0.85, y: cy - petalR * 0.85, width: petalR * 1.7, height: petalR * 1.7))
        context.fill(center, with: .color(CalmColors.accentOchre.color))
        context.stroke(center, with: .color(ink), style: stroke)
    }

    // MARK: - Helpers

    private func drawDot(context: inout GraphicsContext, x: CGFloat, y: CGFloat, r: CGFloat, color: Color) {
        context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(color))
    }

    private func roundedStarPath(center: CGPoint, outerRadius: CGFloat, innerRadius: CGFloat, points: Int) -> Path {
        var path = Path()
        let step = .pi / Double(points)
        for i in 0..<(points * 2) {
            let r = i.isMultiple(of: 2) ? outerRadius : innerRadius
            let angle = Double(i) * step - (.pi / 2.0)
            let pt = CGPoint(x: center.x + CGFloat(cos(angle)) * r, y: center.y + CGFloat(sin(angle)) * r)
            if i == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }
        }
        path.closeSubpath()
        return path
    }
}
