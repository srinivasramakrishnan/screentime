import CoreDesignSystem
import SwiftUI

// MARK: - Dual-Coded Carved Wooden Shape Motifs

struct CarvedMotifView: View {
    @Environment(\.colorScheme) private var colorScheme

    let kind: PatternBeadKind
    let size: CGFloat

    var body: some View {
        let strokeStyle = StrokeStyle(lineWidth: max(1.8, min(2.4, size * 0.095)), lineCap: .round, lineJoin: .round)
        let leafVeinColor = colorScheme == .dark ? kind.colorToken.color : CalmColors.inkPrimary.color
        Group {
            switch kind {
            case .terracottaRing:
                CarvedRingShape()
                    .fill(CalmColors.illustrationCream, style: FillStyle(eoFill: true))
                    .overlay(
                        CarvedRingShape()
                            .stroke(CalmColors.inkPrimary.color, style: strokeStyle)
                    )

            case .dustySkyDiamond:
                CarvedRoundedDiamondShape()
                    .fill(CalmColors.illustrationCream)
                    .overlay(
                        CarvedRoundedDiamondShape()
                            .stroke(CalmColors.inkPrimary.color, style: strokeStyle)
                    )

            case .ochreLeaf:
                ZStack {
                    CarvedLeafDropShape()
                        .fill(CalmColors.illustrationCream)
                        .overlay(
                            CarvedLeafDropShape()
                                .stroke(CalmColors.inkPrimary.color, style: strokeStyle)
                        )
                    // Subtle center leaf vein (high contrast in both Light and Dark modes)
                    Path { p in
                        p.move(to: CGPoint(x: size * 0.50, y: size * 0.30))
                        p.addLine(to: CGPoint(x: size * 0.50, y: size * 0.78))
                    }
                    .stroke(leafVeinColor, style: StrokeStyle(lineWidth: max(1.5, size * 0.07), lineCap: .round))
                }

            case .sageClover:
                CarvedRoundedCloverShape()
                    .fill(CalmColors.illustrationCream)
                    .overlay(
                        CarvedRoundedCloverShape()
                            .stroke(CalmColors.inkPrimary.color, style: strokeStyle)
                    )

            case .softPlumCrescent:
                CarvedCrescentShape()
                    .fill(CalmColors.illustrationCream)
                    .overlay(
                        CarvedCrescentShape()
                            .stroke(CalmColors.inkPrimary.color, style: strokeStyle)
                    )
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct CarvedRingShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let outerInset = rect.width * 0.08
        let innerInset = rect.width * 0.31
        path.addEllipse(in: rect.insetBy(dx: outerInset, dy: outerInset))
        path.addEllipse(in: rect.insetBy(dx: innerInset, dy: innerInset))
        return path
    }
}

private struct CarvedRoundedDiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.42
        let ry = rect.height * 0.44
        let k: CGFloat = 0.18

        var p = Path()
        p.move(to: CGPoint(x: cx, y: cy - ry))
        p.addQuadCurve(
            to: CGPoint(x: cx + rx, y: cy),
            control: CGPoint(x: cx + rx * (0.5 + k), y: cy - ry * (0.5 + k))
        )
        p.addQuadCurve(
            to: CGPoint(x: cx, y: cy + ry),
            control: CGPoint(x: cx + rx * (0.5 + k), y: cy + ry * (0.5 + k))
        )
        p.addQuadCurve(
            to: CGPoint(x: cx - rx, y: cy),
            control: CGPoint(x: cx - rx * (0.5 + k), y: cy + ry * (0.5 + k))
        )
        p.addQuadCurve(
            to: CGPoint(x: cx, y: cy - ry),
            control: CGPoint(x: cx - rx * (0.5 + k), y: cy - ry * (0.5 + k))
        )
        p.closeSubpath()
        return p
    }
}

private struct CarvedLeafDropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.50, y: h * 0.10))
        p.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.90),
            control1: CGPoint(x: w * 0.96, y: h * 0.34),
            control2: CGPoint(x: w * 0.90, y: h * 0.88)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.10),
            control1: CGPoint(x: w * 0.10, y: h * 0.88),
            control2: CGPoint(x: w * 0.04, y: h * 0.34)
        )
        p.closeSubpath()
        return p
    }
}

private struct CarvedRoundedCloverShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height)
        let notch = r * 0.14
        let spread = notch * 2.10
        let reach = r * 0.48

        let topLeft = CGPoint(x: cx - notch, y: cy - notch)
        let topRight = CGPoint(x: cx + notch, y: cy - notch)
        let bottomRight = CGPoint(x: cx + notch, y: cy + notch)
        let bottomLeft = CGPoint(x: cx - notch, y: cy + notch)

        // Four-way symmetrical, outward, non-intersecting rounded clover lobes
        var p = Path()
        p.move(to: topLeft)

        // Top petal
        p.addCurve(
            to: topRight,
            control1: CGPoint(x: cx - spread, y: cy - reach),
            control2: CGPoint(x: cx + spread, y: cy - reach)
        )

        // Right petal
        p.addCurve(
            to: bottomRight,
            control1: CGPoint(x: cx + reach, y: cy - spread),
            control2: CGPoint(x: cx + reach, y: cy + spread)
        )

        // Bottom petal
        p.addCurve(
            to: bottomLeft,
            control1: CGPoint(x: cx + spread, y: cy + reach),
            control2: CGPoint(x: cx - spread, y: cy + reach)
        )

        // Left petal
        p.addCurve(
            to: topLeft,
            control1: CGPoint(x: cx - reach, y: cy + spread),
            control2: CGPoint(x: cx - reach, y: cy - spread)
        )

        p.closeSubpath()
        return p
    }
}

private struct CarvedCrescentShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.68, y: h * 0.14))
        p.addCurve(
            to: CGPoint(x: w * 0.68, y: h * 0.86),
            control1: CGPoint(x: w * 0.08, y: h * 0.16),
            control2: CGPoint(x: w * 0.08, y: h * 0.84)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.68, y: h * 0.14),
            control1: CGPoint(x: w * 0.40, y: h * 0.72),
            control2: CGPoint(x: w * 0.40, y: h * 0.28)
        )
        p.closeSubpath()
        return p
    }
}

// MARK: - Wooden Wheel

struct WoodenWheelView: View {
    let diameter: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(CalmColors.inkSecondary.color)
            Circle()
                .fill(CalmColors.surfaceSubtle.color)
                .frame(width: diameter * 0.42, height: diameter * 0.42)
            Circle()
                .stroke(CalmColors.inkPrimary.color, lineWidth: max(1.6, diameter * 0.12))
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}

// MARK: - Painted-Wood Pattern Bead

struct PatternBeadView: View {
    @Environment(\.colorScheme) private var colorScheme

    let kind: PatternBeadKind
    let diameter: CGFloat
    let showWheel: Bool
    let isLifted: Bool
    let isHighlighted: Bool
    let reduceMotion: Bool

    var body: some View {
        let wheelDiameter = max(12, diameter * 0.28)
        let showLightShadow = isLifted && colorScheme != .dark
        ZStack(alignment: .bottom) {
            if showWheel {
                WoodenWheelView(diameter: wheelDiameter)
                    .offset(y: wheelDiameter * 0.42)
                    .transition(.opacity)
            }

            ZStack {
                if isHighlighted {
                    Circle()
                        .fill(CalmColors.feedbackGentle.color.opacity(0.15))
                        .frame(width: diameter * 1.24, height: diameter * 1.24)
                }

                Circle()
                    .fill(kind.colorToken.color)
                    .frame(width: diameter, height: diameter)
                    .overlay(
                        // Subtle matte wooden inner rim
                        Circle()
                            .stroke(CalmColors.illustrationCream.opacity(0.28), lineWidth: 2.0)
                            .padding(3.5)
                    )
                    .overlay(
                        Circle()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )

                CarvedMotifView(kind: kind, size: diameter * 0.56)
            }
            .scaleEffect(
                reduceMotion ? 1.0 : (isLifted ? 1.06 : (isHighlighted ? 1.08 : 1.0))
            )
            .shadow(
                color: showLightShadow ? CalmElevation.lightShadowColor.opacity(CalmElevation.lightShadowOpacity) : .clear,
                radius: showLightShadow ? CalmElevation.lightShadowRadius : 0,
                x: 0,
                y: showLightShadow ? CalmElevation.lightShadowOffsetY : 0
            )
        }
        .frame(width: diameter, height: diameter)
    }
}

// MARK: - Smiling Wooden Caterpillar Head

struct CaterpillarHeadView: View {
    let diameter: CGFloat
    let showWheel: Bool
    let isHappy: Bool
    let isNodding: Bool
    let reduceMotion: Bool

    var body: some View {
        let headWidth = diameter * 1.08
        let headHeight = diameter * 1.14
        let wheelDiameter = max(13, diameter * 0.30)

        ZStack(alignment: .bottom) {
            if showWheel {
                WoodenWheelView(diameter: wheelDiameter)
                    .offset(y: wheelDiameter * 0.42)
                    .transition(.opacity)
            }

            ZStack {
                // Twin curled wooden antennae + leaf-chimney tuft above the crown
                CaterpillarCrownView(size: diameter)
                    .offset(y: -headHeight * 0.54)
                    .rotationEffect(
                        .degrees(!reduceMotion && isNodding ? -6.0 : 0.0),
                        anchor: .bottom
                    )

                // Neutral natural-wood rounded oval head (`surfaceTile` across all 5 rounds)
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: headWidth, height: headHeight)
                    .overlay(
                        Ellipse()
                            .stroke(CalmColors.inkSecondary.color.opacity(0.35), lineWidth: 1.5)
                            .padding(3.5)
                    )
                    .overlay(
                        Ellipse()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )

                // Friendly face (dot eyes or happy curved `◡ ◡` smile on completion)
                VStack(spacing: diameter * 0.08) {
                    HStack(spacing: diameter * 0.22) {
                        if isHappy {
                            HappyEyeArc()
                                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                                .frame(width: diameter * 0.16, height: diameter * 0.10)
                            HappyEyeArc()
                                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                                .frame(width: diameter * 0.16, height: diameter * 0.10)
                        } else {
                            Circle()
                                .fill(CalmColors.inkPrimary.color)
                                .frame(width: max(5, diameter * 0.11), height: max(5, diameter * 0.11))
                            Circle()
                                .fill(CalmColors.inkPrimary.color)
                                .frame(width: max(5, diameter * 0.11), height: max(5, diameter * 0.11))
                        }
                    }

                    // Warm curved smile + rosy terracotta cheek dot
                    ZStack {
                        SmileArcShape()
                            .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                            .frame(width: diameter * 0.28, height: diameter * 0.14)

                        Circle()
                            .fill(CalmColors.accentTerracotta.color.opacity(0.65))
                            .frame(width: max(6, diameter * 0.14), height: max(6, diameter * 0.14))
                            .offset(x: -diameter * 0.24, y: -diameter * 0.02)
                    }
                }
                .offset(x: -diameter * 0.04, y: diameter * 0.04)
            }
            .rotationEffect(.degrees(!reduceMotion && isNodding ? -4.0 : 0.0), anchor: .bottom)
        }
        .frame(width: headWidth, height: headHeight)
    }
}

private struct CaterpillarCrownView: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            // Left curled antenna
            Path { p in
                p.move(to: CGPoint(x: size * 0.34, y: size * 0.44))
                p.addQuadCurve(
                    to: CGPoint(x: size * 0.14, y: size * 0.14),
                    control: CGPoint(x: size * 0.18, y: size * 0.34)
                )
            }
            .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))

            Circle()
                .fill(CalmColors.accentOchre.color)
                .frame(width: max(8, size * 0.17), height: max(8, size * 0.17))
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                .position(x: size * 0.14, y: size * 0.14)

            // Right curled antenna
            Path { p in
                p.move(to: CGPoint(x: size * 0.56, y: size * 0.44))
                p.addQuadCurve(
                    to: CGPoint(x: size * 0.48, y: size * 0.10),
                    control: CGPoint(x: size * 0.56, y: size * 0.24)
                )
            }
            .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))

            Circle()
                .fill(CalmColors.accentOchre.color)
                .frame(width: max(8, size * 0.17), height: max(8, size * 0.17))
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                .position(x: size * 0.48, y: size * 0.10)

            // Carved leaf-chimney tuft at the crown
            CarvedLeafDropShape()
                .fill(CalmColors.accentSage.color)
                .overlay(
                    CarvedLeafDropShape()
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round))
                )
                .frame(width: size * 0.24, height: size * 0.32)
                .rotationEffect(.degrees(22))
                .position(x: size * 0.74, y: size * 0.26)
        }
        .frame(width: size, height: size * 0.48)
        .accessibilityHidden(true)
    }
}

private struct HappyEyeArc: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.2))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.2),
            control: CGPoint(x: rect.midX, y: rect.maxY + rect.height * 0.3)
        )
        return p
    }
}

private struct SmileArcShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.25)
        )
        return p
    }
}

// MARK: - Patterned Painted-Wood Butterfly Wings (Rounds 2 & 4)

struct PatternedButterflyWingsView: View {
    let primary: PatternBeadKind
    let secondary: PatternBeadKind
    let spanWidth: CGFloat
    let spanHeight: CGFloat
    let isFluttering: Bool
    let reduceMotion: Bool

    var body: some View {
        let wingScaleY: CGFloat = (!reduceMotion && isFluttering) ? 0.84 : 1.0
        ZStack {
            // Left upper forewing & lower hindwing
            HStack(spacing: spanWidth * 0.04) {
                ButterflyWingSide(
                    primary: primary,
                    secondary: secondary,
                    isMirrored: false,
                    width: spanWidth * 0.46,
                    height: spanHeight
                )
                ButterflyWingSide(
                    primary: primary,
                    secondary: secondary,
                    isMirrored: true,
                    width: spanWidth * 0.46,
                    height: spanHeight
                )
            }
        }
        .frame(width: spanWidth, height: spanHeight)
        .scaleEffect(x: 1.0, y: wingScaleY, anchor: .center)
        .accessibilityHidden(true)
    }
}

private struct ButterflyWingSide: View {
    let primary: PatternBeadKind
    let secondary: PatternBeadKind
    let isMirrored: Bool
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack {
            // Lower hindwing lobe (secondary color)
            ScallopedWingLobeShape()
                .fill(secondary.colorToken.color)
                .overlay(
                    ScallopedWingLobeShape()
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                )
                .overlay(
                    CarvedMotifView(kind: secondary, size: min(width, height) * 0.24)
                        .offset(x: -width * 0.08, y: height * 0.04)
                )
                .frame(width: width * 0.82, height: height * 0.50)
                .offset(x: width * 0.04, y: height * 0.22)

            // Upper forewing lobe (primary color)
            ScallopedWingLobeShape()
                .fill(primary.colorToken.color)
                .overlay(
                    ScallopedWingLobeShape()
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                )
                .overlay(
                    CarvedMotifView(kind: primary, size: min(width, height) * 0.28)
                        .offset(x: -width * 0.10, y: -height * 0.02)
                )
                .frame(width: width, height: height * 0.58)
                .offset(y: -height * 0.18)
        }
        .scaleEffect(x: isMirrored ? -1.0 : 1.0, y: 1.0)
        .frame(width: width, height: height)
    }
}

private struct ScallopedWingLobeShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.96, y: h * 0.54))
        p.addCurve(
            to: CGPoint(x: w * 0.20, y: h * 0.10),
            control1: CGPoint(x: w * 0.84, y: h * 0.02),
            control2: CGPoint(x: w * 0.44, y: h * 0.02)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.78),
            control1: CGPoint(x: w * 0.00, y: h * 0.22),
            control2: CGPoint(x: w * 0.00, y: h * 0.62)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.54),
            control1: CGPoint(x: w * 0.26, y: h * 0.98),
            control2: CGPoint(x: w * 0.72, y: h * 0.92)
        )
        p.closeSubpath()
        return p
    }
}

// MARK: - Cozy Garden Destination Stations (Rounds 1, 3, 5)

struct GardenStationPropView: View {
    let station: GardenStationProp
    let size: CGFloat

    var body: some View {
        ZStack(alignment: .bottom) {
            switch station {
            case .berryStation:
                // Mossy berry bush with 3 warm terracotta berries
                RoundedBushShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        RoundedBushShape()
                            .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    )
                    .frame(width: size, height: size * 0.78)

                Circle()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: size * 0.18, height: size * 0.18)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                    .offset(x: -size * 0.18, y: -size * 0.28)
                Circle()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: size * 0.20, height: size * 0.20)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                    .offset(x: size * 0.08, y: -size * 0.42)
                Circle()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: size * 0.16, height: size * 0.16)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                    .offset(x: size * 0.22, y: -size * 0.20)

            case .acornStation:
                // Cozy wooden acorn arch
                AcornArchShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        AcornArchShape()
                            .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    )
                    .frame(width: size * 0.88, height: size * 0.88)

                Capsule()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: size * 0.72, height: size * 0.22)
                    .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .offset(y: -size * 0.68)

                CarvedLeafDropShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(CarvedLeafDropShape().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                    .frame(width: size * 0.24, height: size * 0.30)
                    .rotationEffect(.degrees(35))
                    .offset(x: size * 0.26, y: -size * 0.72)

            case .lavenderStation:
                // Twilight clover & soft plum blossom patch
                RoundedBushShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        RoundedBushShape()
                            .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    )
                    .frame(width: size * 0.96, height: size * 0.62)

                HStack(spacing: size * 0.08) {
                    ForEach(0..<3, id: \.self) { idx in
                        VStack(spacing: 0) {
                            Capsule()
                                .fill(CalmColors.accentSoftPlum.color)
                                .frame(width: size * 0.16, height: size * 0.34)
                                .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                            Rectangle()
                                .fill(CalmColors.inkPrimary.color)
                                .frame(width: 2.0, height: size * 0.18)
                        }
                        .offset(y: idx == 1 ? -size * 0.12 : -size * 0.04)
                    }
                }
                .offset(y: -size * 0.34)
            }
        }
        .frame(width: size, height: size, alignment: .bottom)
        .accessibilityLabel(station.accessibilityName)
    }
}

private struct RoundedBushShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.12, y: h))
        p.addCurve(
            to: CGPoint(x: w * 0.26, y: h * 0.30),
            control1: CGPoint(x: w * 0.00, y: h * 0.76),
            control2: CGPoint(x: w * 0.04, y: h * 0.36)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.74, y: h * 0.30),
            control1: CGPoint(x: w * 0.36, y: h * 0.02),
            control2: CGPoint(x: w * 0.64, y: h * 0.02)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.88, y: h),
            control1: CGPoint(x: w * 0.96, y: h * 0.36),
            control2: CGPoint(x: w * 1.00, y: h * 0.76)
        )
        p.closeSubpath()
        return p
    }
}

private struct AcornArchShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.14, y: h))
        p.addLine(to: CGPoint(x: w * 0.14, y: h * 0.42))
        p.addQuadCurve(
            to: CGPoint(x: w * 0.86, y: h * 0.42),
            control: CGPoint(x: w * 0.50, y: -h * 0.06)
        )
        p.addLine(to: CGPoint(x: w * 0.86, y: h))
        p.addLine(to: CGPoint(x: w * 0.68, y: h))
        p.addLine(to: CGPoint(x: w * 0.68, y: h * 0.48))
        p.addQuadCurve(
            to: CGPoint(x: w * 0.32, y: h * 0.48),
            control: CGPoint(x: w * 0.50, y: h * 0.24)
        )
        p.addLine(to: CGPoint(x: w * 0.32, y: h))
        p.closeSubpath()
        return p
    }
}

// MARK: - Quiet Matte-Linen Cloud Puffs (Train Chug Payoff — Zero Sparkles)

struct CloudPuffClusterView: View {
    let isVisible: Bool
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(CalmColors.surfaceTile.color.opacity(0.45))
                .frame(width: 10, height: 10)
                .offset(x: -6, y: isVisible && !reduceMotion ? -8 : 0)

            Circle()
                .fill(CalmColors.surfaceTile.color.opacity(0.45))
                .frame(width: 14, height: 14)
                .offset(x: 4, y: isVisible && !reduceMotion ? -14 : -2)

            Circle()
                .fill(CalmColors.surfaceTile.color.opacity(0.45))
                .frame(width: 16, height: 16)
                .offset(x: 14, y: isVisible && !reduceMotion ? -16 : -4)
        }
        .opacity(isVisible ? 1.0 : 0.0)
        .animation(
            reduceMotion
                ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                : .easeInOut(duration: isVisible ? 0.42 : 0.35),
            value: isVisible
        )
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Chunky Wooden Forward Arrow Shape (Next Train Button)

struct NextTrainWoodenArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.16, y: h * 0.36))
        p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.36))
        p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.18))
        p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.50))
        p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.82))
        p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.64))
        p.addLine(to: CGPoint(x: w * 0.16, y: h * 0.64))
        p.closeSubpath()
        return p
    }
}

// MARK: - Home Grid Tile Artwork (55%-70% fill, safe inset, Light & Dark verified)

struct CaterpillarPatternTrainTileArtwork: View {
    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let beadSize = side * 0.27
            let railWidth = side * 0.84

            ZStack {
                // Soft curved leaf-twig rail underneath the caterpillar
                Path { p in
                    let y = geo.size.height * 0.68
                    let startX = (geo.size.width - railWidth) * 0.5
                    p.move(to: CGPoint(x: startX, y: y + 4))
                    p.addQuadCurve(
                        to: CGPoint(x: startX + railWidth, y: y + 2),
                        control: CGPoint(x: geo.size.width * 0.50, y: y - 8)
                    )
                }
                .stroke(
                    CalmColors.inkSecondary.color,
                    style: StrokeStyle(lineWidth: max(3.0, side * 0.032), lineCap: .round)
                )

                // Small carved leaf on the right end of the twig rail
                CarvedLeafDropShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        CarvedLeafDropShape()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 1.8)
                    )
                    .frame(width: side * 0.13, height: side * 0.18)
                    .rotationEffect(.degrees(55))
                    .position(x: geo.size.width * 0.84, y: geo.size.height * 0.64)

                // Iconic 3-piece smiling painted-wood caterpillar (Head + Terracotta Ring + Dusty Sky Diamond)
                HStack(alignment: .bottom, spacing: -beadSize * 0.14) {
                    CaterpillarHeadView(
                        diameter: beadSize,
                        showWheel: true,
                        isHappy: false,
                        isNodding: false,
                        reduceMotion: true
                    )
                    PatternBeadView(
                        kind: .terracottaRing,
                        diameter: beadSize,
                        showWheel: true,
                        isLifted: false,
                        isHighlighted: false,
                        reduceMotion: true
                    )
                    PatternBeadView(
                        kind: .dustySkyDiamond,
                        diameter: beadSize,
                        showWheel: true,
                        isLifted: false,
                        isHighlighted: false,
                        reduceMotion: true
                    )
                }
                .position(x: geo.size.width * 0.49, y: geo.size.height * 0.51)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityHidden(true)
    }
}
