import CoreDesignSystem
import SwiftUI

// MARK: - Guide Characters (2.5pt inkPrimary Outlines, Zero Idle Motion)

struct TracerGuideCharacterView: View {
    let kind: TracerGuideKind
    let size: CGFloat

    var body: some View {
        switch kind {
        case .bee:
            HoneybeeView(size: size)
        case .snail:
            GardenSnailView(size: size)
        case .ladybug:
            MeadowLadybugView(size: size)
        }
    }
}

/// Plump oval `accentOchre` body, 2 curved `inkPrimary` stripes, rounded `inkPrimary` head with
/// two curled antennae, 2 soft `surfaceTile` teardrop wings, dot eye & gentle smile.
struct HoneybeeView: View {
    let size: CGFloat
    var outlineWidth: CGFloat = 2.5

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ink = CalmColors.inkPrimary.color
            let strokeStyle = StrokeStyle(lineWidth: outlineWidth, lineCap: .round, lineJoin: .round)

            // Back teardrop wing
            var backWing = Path()
            backWing.move(to: CGPoint(x: w * 0.44, y: h * 0.44))
            backWing.addCurve(
                to: CGPoint(x: w * 0.24, y: h * 0.16),
                control1: CGPoint(x: w * 0.22, y: h * 0.36),
                control2: CGPoint(x: w * 0.16, y: h * 0.20)
            )
            backWing.addCurve(
                to: CGPoint(x: w * 0.50, y: h * 0.38),
                control1: CGPoint(x: w * 0.36, y: h * 0.12),
                control2: CGPoint(x: w * 0.48, y: h * 0.26)
            )
            backWing.closeSubpath()
            context.fill(backWing, with: .color(CalmColors.surfaceTile.color))
            context.stroke(backWing, with: .color(ink), style: strokeStyle)

            // Front teardrop wing
            var frontWing = Path()
            frontWing.move(to: CGPoint(x: w * 0.54, y: h * 0.42))
            frontWing.addCurve(
                to: CGPoint(x: w * 0.44, y: h * 0.13),
                control1: CGPoint(x: w * 0.40, y: h * 0.28),
                control2: CGPoint(x: w * 0.34, y: h * 0.15)
            )
            frontWing.addCurve(
                to: CGPoint(x: w * 0.62, y: h * 0.40),
                control1: CGPoint(x: w * 0.56, y: h * 0.10),
                control2: CGPoint(x: w * 0.65, y: h * 0.25)
            )
            frontWing.closeSubpath()
            context.fill(frontWing, with: .color(CalmColors.surfaceTile.color.opacity(0.95)))
            context.stroke(frontWing, with: .color(ink), style: strokeStyle)

            // Tiny soft tail stinger hint
            var tail = Path()
            tail.move(to: CGPoint(x: w * 0.17, y: h * 0.58))
            tail.addLine(to: CGPoint(x: w * 0.10, y: h * 0.60))
            context.stroke(tail, with: .color(ink), style: StrokeStyle(lineWidth: outlineWidth, lineCap: .round))

            // Plump oval body
            let bodyRect = CGRect(x: w * 0.17, y: h * 0.38, width: w * 0.58, height: h * 0.40)
            let bodyPath = Path(ellipseIn: bodyRect)
            context.fill(bodyPath, with: .color(CalmColors.accentOchre.color))

            // 2 curved stripes clipped inside body
            var stripeCtx = context
            stripeCtx.clip(to: bodyPath)
            for xFrac in [0.34, 0.50] {
                var stripe = Path()
                stripe.move(to: CGPoint(x: w * xFrac, y: h * 0.35))
                stripe.addQuadCurve(
                    to: CGPoint(x: w * (xFrac - 0.01), y: h * 0.80),
                    control: CGPoint(x: w * (xFrac + 0.06), y: h * 0.58)
                )
                stripeCtx.stroke(stripe, with: .color(ink), style: StrokeStyle(lineWidth: max(outlineWidth * 1.9, 4.0), lineCap: .round))
            }

            context.stroke(bodyPath, with: .color(ink), style: strokeStyle)

            // Curled antennae
            var ant1 = Path()
            ant1.move(to: CGPoint(x: w * 0.72, y: h * 0.38))
            ant1.addQuadCurve(to: CGPoint(x: w * 0.82, y: h * 0.24), control: CGPoint(x: w * 0.73, y: h * 0.25))
            context.stroke(ant1, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.80, y: h * 0.21, width: w * 0.06, height: h * 0.06)), with: .color(ink))

            var ant2 = Path()
            ant2.move(to: CGPoint(x: w * 0.78, y: h * 0.40))
            ant2.addQuadCurve(to: CGPoint(x: w * 0.89, y: h * 0.29), control: CGPoint(x: w * 0.82, y: h * 0.29))
            context.stroke(ant2, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.87, y: h * 0.26, width: w * 0.06, height: h * 0.06)), with: .color(ink))

            // Rounded head cap
            let headRect = CGRect(x: w * 0.60, y: h * 0.39, width: w * 0.28, height: h * 0.32)
            let headPath = Path(ellipseIn: headRect)
            context.fill(headPath, with: .color(ink))

            // Dot eye (warm surface highlight so it reads calmly against inkPrimary head)
            let eyeRect = CGRect(x: w * 0.73, y: h * 0.48, width: w * 0.075, height: h * 0.075)
            context.fill(Path(ellipseIn: eyeRect), with: .color(CalmColors.surfaceTile.color))

            // Gentle smile
            var smile = Path()
            smile.move(to: CGPoint(x: w * 0.72, y: h * 0.61))
            smile.addQuadCurve(to: CGPoint(x: w * 0.82, y: h * 0.60), control: CGPoint(x: w * 0.78, y: h * 0.65))
            context.stroke(smile, with: .color(CalmColors.surfaceTile.color), style: StrokeStyle(lineWidth: max(1.5, outlineWidth * 0.65), lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Curled `accentTerracotta` spiral shell atop smooth elongated `accentOchreTint` body foot,
/// rounded head end, 2 gentle eyestalks with dot tips, and a soft smile.
struct GardenSnailView: View {
    let size: CGFloat
    var outlineWidth: CGFloat = 2.5

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ink = CalmColors.inkPrimary.color
            let strokeStyle = StrokeStyle(lineWidth: outlineWidth, lineCap: .round, lineJoin: .round)

            // Eyestalks
            var stalk1 = Path()
            stalk1.move(to: CGPoint(x: w * 0.74, y: h * 0.50))
            stalk1.addQuadCurve(to: CGPoint(x: w * 0.80, y: h * 0.30), control: CGPoint(x: w * 0.78, y: h * 0.40))
            context.stroke(stalk1, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.85), lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.76, y: h * 0.25, width: w * 0.08, height: h * 0.08)), with: .color(ink))

            var stalk2 = Path()
            stalk2.move(to: CGPoint(x: w * 0.82, y: h * 0.52))
            stalk2.addQuadCurve(to: CGPoint(x: w * 0.90, y: h * 0.35), control: CGPoint(x: w * 0.87, y: h * 0.43))
            context.stroke(stalk2, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.85), lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.86, y: h * 0.30, width: w * 0.08, height: h * 0.08)), with: .color(ink))

            // Elongated foot body + rounded head
            var body = Path()
            body.move(to: CGPoint(x: w * 0.12, y: h * 0.74))
            body.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.62), control: CGPoint(x: w * 0.14, y: h * 0.64))
            body.addLine(to: CGPoint(x: w * 0.66, y: h * 0.60))
            body.addCurve(
                to: CGPoint(x: w * 0.88, y: h * 0.58),
                control1: CGPoint(x: w * 0.72, y: h * 0.46),
                control2: CGPoint(x: w * 0.88, y: h * 0.46)
            )
            body.addCurve(
                to: CGPoint(x: w * 0.74, y: h * 0.76),
                control1: CGPoint(x: w * 0.89, y: h * 0.72),
                control2: CGPoint(x: w * 0.82, y: h * 0.76)
            )
            body.addLine(to: CGPoint(x: w * 0.18, y: h * 0.76))
            body.addQuadCurve(to: CGPoint(x: w * 0.12, y: h * 0.74), control: CGPoint(x: w * 0.13, y: h * 0.76))
            body.closeSubpath()
            context.fill(body, with: .color(CalmColors.accentOchreTint.color))
            context.stroke(body, with: .color(ink), style: strokeStyle)

            // Soft smile on head
            var smile = Path()
            smile.move(to: CGPoint(x: w * 0.78, y: h * 0.63))
            smile.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.62), control: CGPoint(x: w * 0.82, y: h * 0.67))
            context.stroke(smile, with: .color(ink), style: StrokeStyle(lineWidth: max(1.5, outlineWidth * 0.65), lineCap: .round))

            // Curled terracotta spiral shell
            let shellRect = CGRect(x: w * 0.22, y: h * 0.22, width: w * 0.46, height: h * 0.46)
            let shellPath = Path(ellipseIn: shellRect)
            context.fill(shellPath, with: .color(CalmColors.accentTerracotta.color))
            context.stroke(shellPath, with: .color(ink), style: strokeStyle)

            // Spiral curl inside shell
            var spiral = Path()
            let cx = shellRect.midX
            let cy = shellRect.midY
            let steps = 40
            for i in 0...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let angle = t * 2.4 * .pi
                let r = (w * 0.16) * (1.0 - t * 0.82)
                let pt = CGPoint(x: cx + r * cos(angle), y: cy + r * sin(angle))
                if i == 0 {
                    spiral.move(to: pt)
                } else {
                    spiral.addLine(to: pt)
                }
            }
            context.stroke(spiral, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Smooth domed `accentTerracotta` carapace with center split line, 4 balanced `inkPrimary` round
/// spots, rounded `inkPrimary` head cap with 2 short antennae, and tiny tucked side feet.
struct MeadowLadybugView: View {
    let size: CGFloat
    var outlineWidth: CGFloat = 2.5

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ink = CalmColors.inkPrimary.color
            let strokeStyle = StrokeStyle(lineWidth: outlineWidth, lineCap: .round, lineJoin: .round)

            // Tucked side feet
            for yFrac in [0.28, 0.72] {
                for xFrac in [0.30, 0.46, 0.62] {
                    var foot = Path()
                    foot.move(to: CGPoint(x: w * xFrac, y: h * (yFrac < 0.5 ? 0.30 : 0.70)))
                    foot.addLine(to: CGPoint(x: w * (xFrac - 0.02), y: h * (yFrac < 0.5 ? 0.19 : 0.81)))
                    context.stroke(foot, with: .color(ink), style: StrokeStyle(lineWidth: max(2.0, outlineWidth * 0.9), lineCap: .round))
                }
            }

            // Antennae
            var ant1 = Path()
            ant1.move(to: CGPoint(x: w * 0.78, y: h * 0.42))
            ant1.addQuadCurve(to: CGPoint(x: w * 0.89, y: h * 0.30), control: CGPoint(x: w * 0.84, y: h * 0.33))
            context.stroke(ant1, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round))

            var ant2 = Path()
            ant2.move(to: CGPoint(x: w * 0.78, y: h * 0.58))
            ant2.addQuadCurve(to: CGPoint(x: w * 0.89, y: h * 0.70), control: CGPoint(x: w * 0.84, y: h * 0.67))
            context.stroke(ant2, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round))

            // Rounded head cap (on the leading right side so it rotates cleanly with path tangent)
            let headRect = CGRect(x: w * 0.60, y: h * 0.34, width: w * 0.26, height: h * 0.32)
            let headPath = Path(ellipseIn: headRect)
            context.fill(headPath, with: .color(ink))

            // Dot eyes on head
            context.fill(Path(ellipseIn: CGRect(x: w * 0.73, y: h * 0.40, width: w * 0.06, height: w * 0.06)), with: .color(CalmColors.surfaceTile.color))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.73, y: h * 0.54, width: w * 0.06, height: w * 0.06)), with: .color(CalmColors.surfaceTile.color))

            // Smooth domed terracotta shell
            let shellRect = CGRect(x: w * 0.16, y: h * 0.24, width: w * 0.54, height: h * 0.52)
            let shellPath = Path(ellipseIn: shellRect)
            context.fill(shellPath, with: .color(CalmColors.accentTerracotta.color))

            // Center split line
            var split = Path()
            split.move(to: CGPoint(x: w * 0.16, y: h * 0.50))
            split.addLine(to: CGPoint(x: w * 0.68, y: h * 0.50))
            context.stroke(split, with: .color(ink), style: strokeStyle)

            // 4 balanced round spots
            let spotD = w * 0.115
            let spots: [CGPoint] = [
                CGPoint(x: w * 0.34, y: h * 0.36),
                CGPoint(x: w * 0.52, y: h * 0.36),
                CGPoint(x: w * 0.34, y: h * 0.64),
                CGPoint(x: w * 0.52, y: h * 0.64)
            ]
            for sp in spots {
                context.fill(
                    Path(ellipseIn: CGRect(x: sp.x - spotD * 0.5, y: sp.y - spotD * 0.5, width: spotD, height: spotD)),
                    with: .color(ink)
                )
            }

            context.stroke(shellPath, with: .color(ink), style: strokeStyle)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Destinations (Closed Bud -> Full Bloom / Resting Leaf -> Unfurled Leaf)

struct TracerDestinationView: View {
    let kind: TracerDestinationKind
    let isBloomed: Bool
    let isNodding: Bool
    let reduceMotion: Bool
    let size: CGFloat

    var body: some View {
        Group {
            if reduceMotion {
                ZStack {
                    destinationShape(bloomProgress: 0.0)
                        .opacity(isBloomed ? 0.0 : 1.0)
                    destinationShape(bloomProgress: 1.0)
                        .opacity(isBloomed ? 1.0 : 0.0)
                }
                .animation(.easeInOut(duration: CalmMotion.reduceMotionDuration), value: isBloomed)
            } else {
                destinationShape(bloomProgress: isBloomed ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.40), value: isBloomed)
            }
        }
        .scaleEffect(isNodding && !reduceMotion ? 1.09 : 1.0)
        .animation(
            reduceMotion
                ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                : .easeInOut(duration: 0.25),
            value: isNodding
        )
    }

    @ViewBuilder
    private func destinationShape(bloomProgress: CGFloat) -> some View {
        switch kind {
        case .flower:
            DestinationFlowerView(bloomProgress: bloomProgress, size: size)
        case .leaf:
            DestinationLeafView(bloomProgress: bloomProgress, size: size)
        }
    }
}

struct DestinationFlowerView: View, Animatable {
    var bloomProgress: CGFloat
    let size: CGFloat
    var outlineWidth: CGFloat = 2.5

    var animatableData: CGFloat {
        get { bloomProgress }
        set { bloomProgress = newValue }
    }

    var body: some View {
        let p = min(max(bloomProgress, 0), 1)
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ink = CalmColors.inkPrimary.color
            let strokeStyle = StrokeStyle(lineWidth: outlineWidth, lineCap: .round, lineJoin: .round)

            // Stem
            var stem = Path()
            stem.move(to: CGPoint(x: w * 0.50, y: h * 0.52))
            stem.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.90), control: CGPoint(x: w * 0.46, y: h * 0.72))
            context.stroke(stem, with: .color(CalmColors.accentSage.color), style: StrokeStyle(lineWidth: max(4.5, w * 0.08), lineCap: .round))
            context.stroke(stem, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.75), lineCap: .round))

            // 2 rounded leaves on stem
            var leftLeaf = Path()
            leftLeaf.move(to: CGPoint(x: w * 0.49, y: h * 0.78))
            leftLeaf.addQuadCurve(to: CGPoint(x: w * 0.24, y: h * 0.70), control: CGPoint(x: w * 0.34, y: h * 0.66))
            leftLeaf.addQuadCurve(to: CGPoint(x: w * 0.49, y: h * 0.78), control: CGPoint(x: w * 0.32, y: h * 0.84))
            context.fill(leftLeaf, with: .color(CalmColors.accentSage.color))
            context.stroke(leftLeaf, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round, lineJoin: .round))

            var rightLeaf = Path()
            rightLeaf.move(to: CGPoint(x: w * 0.51, y: h * 0.76))
            rightLeaf.addQuadCurve(to: CGPoint(x: w * 0.76, y: h * 0.68), control: CGPoint(x: w * 0.66, y: h * 0.64))
            rightLeaf.addQuadCurve(to: CGPoint(x: w * 0.51, y: h * 0.76), control: CGPoint(x: w * 0.68, y: h * 0.82))
            context.fill(rightLeaf, with: .color(CalmColors.accentSage.color))
            context.stroke(rightLeaf, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round, lineJoin: .round))

            let cx = w * 0.50
            let cy = h * 0.40

            // Smoothly unfolding 6 rounded petals (cluster tightly as bud at p=0, radiate outward at p=1)
            let petalRadius = w * (0.095 + 0.05 * p)
            let petalOffset = w * (0.055 + 0.135 * p)
            for i in 0..<6 {
                let angle = (CGFloat(i) / 6.0) * 2.0 * .pi - .pi * 0.5
                let px = cx + petalOffset * cos(angle)
                let py = cy + petalOffset * sin(angle) - (1.0 - p) * (w * 0.03)
                let petalPath = Path(
                    ellipseIn: CGRect(
                        x: px - petalRadius,
                        y: py - petalRadius,
                        width: petalRadius * 2,
                        height: petalRadius * 2
                    )
                )
                context.fill(petalPath, with: .color(CalmColors.accentTerracotta.color))
                context.stroke(petalPath, with: .color(ink), style: strokeStyle)
            }

            // Center disc fades & grows smoothly as petals open
            let centerR = w * (0.05 + 0.09 * p)
            let centerPath = Path(ellipseIn: CGRect(x: cx - centerR, y: cy - centerR, width: centerR * 2, height: centerR * 2))
            context.fill(centerPath, with: .color(CalmColors.accentOchre.color.opacity(0.25 + 0.75 * p)))
            if p > 0.15 {
                context.stroke(centerPath, with: .color(ink.opacity(Double(p))), style: strokeStyle)
            }

            // Green sepal cup at base of bud (gently retracts behind bloom)
            let sepalOpacity = Double(1.0 - p * 0.85)
            if sepalOpacity > 0.05 {
                var sepal = Path()
                sepal.move(to: CGPoint(x: cx - w * 0.15, y: h * 0.46))
                sepal.addQuadCurve(to: CGPoint(x: cx, y: h * 0.56), control: CGPoint(x: cx - w * 0.08, y: h * 0.56))
                sepal.addQuadCurve(to: CGPoint(x: cx + w * 0.15, y: h * 0.46), control: CGPoint(x: cx + w * 0.08, y: h * 0.56))
                sepal.addQuadCurve(to: CGPoint(x: cx - w * 0.15, y: h * 0.46), control: CGPoint(x: cx, y: h * 0.49))
                context.fill(sepal, with: .color(CalmColors.accentSage.color.opacity(sepalOpacity)))
                context.stroke(sepal, with: .color(ink.opacity(sepalOpacity)), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
        .scaleEffect(0.84 + 0.16 * p)
        .accessibilityHidden(true)
    }
}

struct DestinationLeafView: View, Animatable {
    var bloomProgress: CGFloat
    let size: CGFloat
    var outlineWidth: CGFloat = 2.5

    var animatableData: CGFloat {
        get { bloomProgress }
        set { bloomProgress = newValue }
    }

    var body: some View {
        let p = min(max(bloomProgress, 0), 1)
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ink = CalmColors.inkPrimary.color
            let strokeStyle = StrokeStyle(lineWidth: outlineWidth, lineCap: .round, lineJoin: .round)

            let spread: CGFloat = 0.22 + 0.13 * p

            // Pointed-oval leaf body
            var leaf = Path()
            leaf.move(to: CGPoint(x: w * 0.50, y: h * 0.12))
            leaf.addCurve(
                to: CGPoint(x: w * 0.50, y: h * 0.82),
                control1: CGPoint(x: w * (0.50 + spread), y: h * 0.28),
                control2: CGPoint(x: w * (0.50 + spread), y: h * 0.68)
            )
            leaf.addCurve(
                to: CGPoint(x: w * 0.50, y: h * 0.12),
                control1: CGPoint(x: w * (0.50 - spread), y: h * 0.68),
                control2: CGPoint(x: w * (0.50 - spread), y: h * 0.28)
            )
            leaf.closeSubpath()
            context.fill(leaf, with: .color(CalmColors.accentSage.color))
            context.stroke(leaf, with: .color(ink), style: strokeStyle)

            // Central midrib + stem
            var rib = Path()
            rib.move(to: CGPoint(x: w * 0.50, y: h * 0.24))
            rib.addLine(to: CGPoint(x: w * 0.50, y: h * 0.92))
            context.stroke(rib, with: .color(ink), style: StrokeStyle(lineWidth: max(1.8, outlineWidth * 0.8), lineCap: .round))

            // 3 subtle diagonal vein strokes
            for yFrac in [0.40, 0.54, 0.66] {
                var vL = Path()
                vL.move(to: CGPoint(x: w * 0.50, y: h * yFrac))
                vL.addLine(to: CGPoint(x: w * (0.50 - spread * 0.48), y: h * (yFrac - 0.08)))
                context.stroke(vL, with: .color(ink.opacity(0.65)), style: StrokeStyle(lineWidth: max(1.4, outlineWidth * 0.6), lineCap: .round))

                var vR = Path()
                vR.move(to: CGPoint(x: w * 0.50, y: h * yFrac))
                vR.addLine(to: CGPoint(x: w * (0.50 + spread * 0.48), y: h * (yFrac - 0.08)))
                context.stroke(vR, with: .color(ink.opacity(0.65)), style: StrokeStyle(lineWidth: max(1.4, outlineWidth * 0.6), lineCap: .round))
            }

            // 2 calm matte dewdrops fade in smoothly as leaf unfurls
            if p > 0.05 {
                let dewOpacity = Double(0.55 * p)
                context.fill(
                    Path(ellipseIn: CGRect(x: w * 0.34, y: h * 0.34, width: w * 0.11, height: w * 0.11)),
                    with: .color(CalmColors.surfaceTile.color.opacity(dewOpacity))
                )
                context.fill(
                    Path(ellipseIn: CGRect(x: w * 0.56, y: h * 0.52, width: w * 0.09, height: w * 0.09)),
                    with: .color(CalmColors.surfaceTile.color.opacity(dewOpacity))
                )
            }
        }
        .frame(width: size, height: size)
        .scaleEffect(0.86 + 0.14 * p)
        .accessibilityHidden(true)
    }
}

// MARK: - Steady Matte Sage Start Medallion (Zero Idle Pulsing)

struct StartMedallionView: View {
    var visualDiameter: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: visualDiameter + 6, height: visualDiameter + 6)
            Circle()
                .fill(CalmColors.accentSage.color)
                .frame(width: visualDiameter, height: visualDiameter)
                .overlay(
                    Circle()
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                )
        }
        .accessibilityHidden(true)
    }
}

// MARK: - 6 Letter Anchor Silhouettes

struct LetterAnchorSilhouetteView: View {
    let kind: LetterAnchorKind
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ink = CalmColors.inkPrimary.color
            let stroke = StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round)

            switch kind {
            case .cloud:
                // Single unified rounded cloud path so fill & 2.5pt stroke share exact geometry (zero seams)
                var cloud = Path()
                cloud.move(to: CGPoint(x: w * 0.24, y: h * 0.72))
                cloud.addCurve(
                    to: CGPoint(x: w * 0.28, y: h * 0.42),
                    control1: CGPoint(x: w * 0.08, y: h * 0.72),
                    control2: CGPoint(x: w * 0.08, y: h * 0.42)
                )
                cloud.addCurve(
                    to: CGPoint(x: w * 0.70, y: h * 0.39),
                    control1: CGPoint(x: w * 0.34, y: h * 0.16),
                    control2: CGPoint(x: w * 0.66, y: h * 0.16)
                )
                cloud.addCurve(
                    to: CGPoint(x: w * 0.76, y: h * 0.72),
                    control1: CGPoint(x: w * 0.92, y: h * 0.42),
                    control2: CGPoint(x: w * 0.92, y: h * 0.72)
                )
                cloud.closeSubpath()
                context.fill(cloud, with: .color(CalmColors.accentDustySkyTint.color))
                context.stroke(cloud, with: .color(ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

            case .owl:
                // Body
                let body = Path(ellipseIn: CGRect(x: w * 0.24, y: h * 0.26, width: w * 0.52, height: h * 0.58))
                context.fill(body, with: .color(CalmColors.accentOchreTint.color))
                context.stroke(body, with: .color(ink), style: stroke)
                // Ear tufts
                var earL = Path()
                earL.move(to: CGPoint(x: w * 0.30, y: h * 0.34))
                earL.addLine(to: CGPoint(x: w * 0.26, y: h * 0.16))
                earL.addLine(to: CGPoint(x: w * 0.42, y: h * 0.28))
                context.fill(earL, with: .color(CalmColors.accentOchre.color))
                context.stroke(earL, with: .color(ink), style: stroke)
                var earR = Path()
                earR.move(to: CGPoint(x: w * 0.70, y: h * 0.34))
                earR.addLine(to: CGPoint(x: w * 0.74, y: h * 0.16))
                earR.addLine(to: CGPoint(x: w * 0.58, y: h * 0.28))
                context.fill(earR, with: .color(CalmColors.accentOchre.color))
                context.stroke(earR, with: .color(ink), style: stroke)
                // Eyes
                context.fill(Path(ellipseIn: CGRect(x: w * 0.33, y: h * 0.38, width: w * 0.14, height: h * 0.14)), with: .color(CalmColors.surfaceTile.color))
                context.stroke(Path(ellipseIn: CGRect(x: w * 0.33, y: h * 0.38, width: w * 0.14, height: h * 0.14)), with: .color(ink), style: StrokeStyle(lineWidth: 1.5))
                context.fill(Path(ellipseIn: CGRect(x: w * 0.53, y: h * 0.38, width: w * 0.14, height: h * 0.14)), with: .color(CalmColors.surfaceTile.color))
                context.stroke(Path(ellipseIn: CGRect(x: w * 0.53, y: h * 0.38, width: w * 0.14, height: h * 0.14)), with: .color(ink), style: StrokeStyle(lineWidth: 1.5))
                context.fill(Path(ellipseIn: CGRect(x: w * 0.38, y: h * 0.43, width: w * 0.05, height: h * 0.05)), with: .color(ink))
                context.fill(Path(ellipseIn: CGRect(x: w * 0.58, y: h * 0.43, width: w * 0.05, height: h * 0.05)), with: .color(ink))
                // Beak
                var beak = Path()
                beak.move(to: CGPoint(x: w * 0.46, y: h * 0.51))
                beak.addLine(to: CGPoint(x: w * 0.54, y: h * 0.51))
                beak.addLine(to: CGPoint(x: w * 0.50, y: h * 0.58))
                beak.closeSubpath()
                context.fill(beak, with: .color(CalmColors.accentTerracotta.color))

            case .sun:
                let cx = w * 0.50
                let cy = h * 0.50
                for i in 0..<8 {
                    let angle = CGFloat(i) * (.pi / 4.0)
                    var ray = Path()
                    ray.move(to: CGPoint(x: cx + w * 0.28 * cos(angle), y: cy + h * 0.28 * sin(angle)))
                    ray.addLine(to: CGPoint(x: cx + w * 0.39 * cos(angle), y: cy + h * 0.39 * sin(angle)))
                    context.stroke(ray, with: .color(ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                }
                let disc = Path(ellipseIn: CGRect(x: w * 0.29, y: h * 0.29, width: w * 0.42, height: h * 0.42))
                context.fill(disc, with: .color(CalmColors.accentOchre.color))
                context.stroke(disc, with: .color(ink), style: stroke)

            case .leaf:
                var leaf = Path()
                leaf.move(to: CGPoint(x: w * 0.50, y: h * 0.14))
                leaf.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.78), control1: CGPoint(x: w * 0.84, y: h * 0.28), control2: CGPoint(x: w * 0.82, y: h * 0.66))
                leaf.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.14), control1: CGPoint(x: w * 0.18, y: h * 0.66), control2: CGPoint(x: w * 0.16, y: h * 0.28))
                leaf.closeSubpath()
                context.fill(leaf, with: .color(CalmColors.accentSage.color))
                context.stroke(leaf, with: .color(ink), style: stroke)
                var rib = Path()
                rib.move(to: CGPoint(x: w * 0.50, y: h * 0.28))
                rib.addLine(to: CGPoint(x: w * 0.50, y: h * 0.88))
                context.stroke(rib, with: .color(ink), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))

            case .apple:
                // Stem
                var stem = Path()
                stem.move(to: CGPoint(x: w * 0.50, y: h * 0.30))
                stem.addQuadCurve(to: CGPoint(x: w * 0.55, y: h * 0.14), control: CGPoint(x: w * 0.50, y: h * 0.20))
                context.stroke(stem, with: .color(ink), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                // Small leaf
                var lf = Path()
                lf.move(to: CGPoint(x: w * 0.52, y: h * 0.24))
                lf.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.18), control: CGPoint(x: w * 0.62, y: h * 0.12))
                lf.addQuadCurve(to: CGPoint(x: w * 0.52, y: h * 0.24), control: CGPoint(x: w * 0.66, y: h * 0.28))
                context.fill(lf, with: .color(CalmColors.accentSage.color))
                context.stroke(lf, with: .color(ink), style: StrokeStyle(lineWidth: 1.6))
                // Plump dimpled fruit
                var apple = Path()
                apple.move(to: CGPoint(x: w * 0.50, y: h * 0.32))
                apple.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.82), control1: CGPoint(x: w * 0.86, y: h * 0.24), control2: CGPoint(x: w * 0.84, y: h * 0.86))
                apple.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.32), control1: CGPoint(x: w * 0.16, y: h * 0.86), control2: CGPoint(x: w * 0.14, y: h * 0.24))
                apple.closeSubpath()
                context.fill(apple, with: .color(CalmColors.accentTerracotta.color))
                context.stroke(apple, with: .color(ink), style: stroke)

            case .mushroom:
                // Plump cream stem
                let stemRect = CGRect(x: w * 0.36, y: h * 0.50, width: w * 0.28, height: h * 0.34)
                let stemPath = Path(roundedRect: stemRect, cornerSize: CGSize(width: 8, height: 8))
                context.fill(stemPath, with: .color(CalmColors.surfaceTile.color))
                context.stroke(stemPath, with: .color(ink), style: stroke)
                // Rounded terracotta cap
                var cap = Path()
                cap.move(to: CGPoint(x: w * 0.16, y: h * 0.52))
                cap.addCurve(to: CGPoint(x: w * 0.84, y: h * 0.52), control1: CGPoint(x: w * 0.16, y: h * 0.14), control2: CGPoint(x: w * 0.84, y: h * 0.14))
                cap.closeSubpath()
                context.fill(cap, with: .color(CalmColors.accentTerracotta.color))
                context.stroke(cap, with: .color(ink), style: stroke)
                // 3 surfaceTile spots
                context.fill(Path(ellipseIn: CGRect(x: w * 0.30, y: h * 0.32, width: w * 0.10, height: w * 0.10)), with: .color(CalmColors.surfaceTile.color))
                context.fill(Path(ellipseIn: CGRect(x: w * 0.48, y: h * 0.25, width: w * 0.10, height: w * 0.10)), with: .color(CalmColors.surfaceTile.color))
                context.fill(Path(ellipseIn: CGRect(x: w * 0.60, y: h * 0.38, width: w * 0.09, height: w * 0.09)), with: .color(CalmColors.surfaceTile.color))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Wordless Control Icons

struct TrailModeToggleIcon: View {
    let mode: TrailMode
    let size: CGFloat

    var body: some View {
        switch mode {
        case .ribbon:
            Canvas { context, canvasSize in
                let w = canvasSize.width
                let h = canvasSize.height
                let bandColors = [
                    CalmColors.accentSage.color,
                    CalmColors.accentOchre.color,
                    CalmColors.accentTerracotta.color
                ]
                for (idx, color) in bandColors.enumerated() {
                    let yOff = CGFloat(idx - 1) * (h * 0.20)
                    var p = Path()
                    p.move(to: CGPoint(x: w * 0.14, y: h * 0.56 + yOff))
                    p.addQuadCurve(
                        to: CGPoint(x: w * 0.86, y: h * 0.44 + yOff),
                        control: CGPoint(x: w * 0.50, y: h * 0.22 + yOff)
                    )
                    context.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 5.5, lineCap: .round))
                }
            }
            .frame(width: size, height: size)
        case .blossom:
            BlossomStampView(color: CalmColors.accentTerracotta.color, size: size * 0.82)
        }
    }
}

/// Wordless Path Set Toggle icon:
/// - Pre-writing: mini wavy curve icon
/// - Early letters: rounded `C` + tiny cloud icon (avoids abstract `Aa` text for non-readers)
struct PathSetToggleIcon: View {
    let activeSet: TracerPathSet
    let size: CGFloat

    var body: some View {
        switch activeSet {
        case .preWriting:
            Canvas { context, canvasSize in
                let w = canvasSize.width
                let h = canvasSize.height
                var wave = Path()
                wave.move(to: CGPoint(x: w * 0.14, y: h * 0.62))
                wave.addCurve(
                    to: CGPoint(x: w * 0.86, y: h * 0.38),
                    control1: CGPoint(x: w * 0.36, y: h * 0.14),
                    control2: CGPoint(x: w * 0.64, y: h * 0.86)
                )
                context.stroke(wave, with: .color(CalmColors.inkPrimary.color), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                context.fill(Path(ellipseIn: CGRect(x: w * 0.08, y: h * 0.54, width: w * 0.16, height: w * 0.16)), with: .color(CalmColors.accentSage.color))
                context.stroke(Path(ellipseIn: CGRect(x: w * 0.08, y: h * 0.54, width: w * 0.16, height: w * 0.16)), with: .color(CalmColors.inkPrimary.color), style: StrokeStyle(lineWidth: 1.8))
            }
            .frame(width: size, height: size)
        case .earlyLetters:
            ZStack {
                Text("C")
                    .font(.system(size: size * 0.64, weight: .bold, design: .rounded))
                    .foregroundStyle(CalmColors.inkPrimary.color)
                    .offset(x: -size * 0.12, y: size * 0.06)

                LetterAnchorSilhouetteView(kind: .cloud, size: size * 0.46)
                    .offset(x: size * 0.22, y: -size * 0.22)
            }
            .frame(width: size, height: size)
        }
    }
}

/// Flat matte garden daisy/blossom stamped along the Blossom Trail (`14pt–18pt`).
struct BlossomStampView: View {
    let color: Color
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let cx = canvasSize.width * 0.5
            let cy = canvasSize.height * 0.5
            let pr = min(canvasSize.width, canvasSize.height) * 0.20
            let po = min(canvasSize.width, canvasSize.height) * 0.24
            let ink = CalmColors.inkPrimary.color

            for i in 0..<5 {
                let angle = (CGFloat(i) / 5.0) * 2.0 * .pi - .pi * 0.5
                let px = cx + po * cos(angle)
                let py = cy + po * sin(angle)
                let petal = Path(ellipseIn: CGRect(x: px - pr, y: py - pr, width: pr * 2, height: pr * 2))
                context.fill(petal, with: .color(color))
                context.stroke(petal, with: .color(ink.opacity(0.65)), style: StrokeStyle(lineWidth: 1.0))
            }
            let cr = min(canvasSize.width, canvasSize.height) * 0.16
            let center = Path(ellipseIn: CGRect(x: cx - cr, y: cy - cr, width: cr * 2, height: cr * 2))
            context.fill(center, with: .color(CalmColors.accentOchre.color))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Calm Static Tile Artwork (Honeybee + Dotted Trail + Bloom Flower on accentSageTint)

struct PathTracerTileArtwork: View {
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                // Curving dotted trail connecting Honeybee -> Bloom Flower
                Path { path in
                    path.move(to: CGPoint(x: size * 0.24, y: size * 0.62))
                    path.addCurve(
                        to: CGPoint(x: size * 0.76, y: size * 0.36),
                        control1: CGPoint(x: size * 0.42, y: size * 0.80),
                        control2: CGPoint(x: size * 0.58, y: size * 0.20)
                    )
                }
                .stroke(
                    CalmColors.inkMuted.color,
                    style: StrokeStyle(lineWidth: max(4, size * 0.055), lineCap: .round, dash: [size * 0.06, size * 0.08])
                )

                HoneybeeView(size: size * 0.42, outlineWidth: 2.5)
                    .rotationEffect(.degrees(-12))
                    .position(x: size * 0.28, y: size * 0.58)

                DestinationFlowerView(bloomProgress: 1.0, size: size * 0.42, outlineWidth: 2.5)
                    .position(x: size * 0.75, y: size * 0.38)
            }
            .frame(width: size, height: size)
            .position(x: geo.size.width * 0.5, y: geo.size.height * 0.5)
        }
        .accessibilityHidden(true)
    }
}
