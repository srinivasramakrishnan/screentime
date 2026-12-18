import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork

/// Wordless painted-wooden-toy tile illustration for Quiet Farm:
/// iconic painted terracotta gambrel barn with warm cream cross-braced doors on a sage meadow base.
struct QuietFarmTileArtwork: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            MeadowBaseShape()
                .fill(CalmColors.accentSage.color.opacity(0.45))
                .frame(height: 24)
                .padding(.horizontal, 4)

            WoodenBarnView(
                isOpen: false,
                reveal: .hayAndChick,
                deliveredHayCount: 0,
                deliveryHighlight: false,
                reduceMotion: true
            )
            .frame(width: 82, height: 70)
            .padding(.bottom, 8)
        }
        .accessibilityHidden(true)
    }
}

private struct MeadowBaseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.42))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.42),
            control: CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.10)
        )
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Gambrel Barn

/// Classic 5-segment gambrel barn with cross-braced sliding double doors, arched hayloft window,
/// dark timber interior, warm cream straw floor, and high-contrast peeking animal / delivered hay.
struct WoodenBarnView: View {
    let isOpen: Bool
    let reveal: BarnRevealKind
    let deliveredHayCount: Int
    let deliveryHighlight: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let doorAreaW = w * 0.48
            let doorAreaH = h * 0.46

            ZStack(alignment: .bottom) {
                if deliveryHighlight {
                    Ellipse()
                        .fill(CalmColors.feedbackGentle.color.opacity(0.15))
                        .frame(width: w * 1.14, height: h * 0.96)
                        .transition(.opacity)
                }

                // Barn facade (gambrel wall profile)
                GambrelFacadeShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.86, height: h * 0.86)
                    .overlay(
                        // Subtle vertical wood plank seams
                        HStack(spacing: w * 0.11) {
                            ForEach(0..<6, id: \.self) { _ in
                                Rectangle()
                                    .fill(CalmColors.inkPrimary.lightColor.opacity(0.08))
                                    .frame(width: 1)
                            }
                        }
                        .clipShape(GambrelFacadeShape())
                    )
                    .overlay(
                        GambrelFacadeShape()
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.4)
                    )

                // Classic 5-segment gambrel roof with overhanging eaves
                GambrelRoofShape()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.98, height: h * 0.48)
                    .offset(y: -h * 0.50)

                GambrelRoofShape()
                    .stroke(CalmColors.illustrationCream, style: StrokeStyle(lineWidth: max(2, w * 0.02), lineCap: .round, lineJoin: .round))
                    .frame(width: w * 0.96, height: h * 0.46)
                    .offset(y: -h * 0.50)

                // Arched hayloft window
                ArchedLoftWindowShape()
                    .fill(CalmColors.surfaceSubtle.darkColor)
                    .frame(width: w * 0.17, height: h * 0.17)
                    .overlay(
                        ArchedLoftWindowShape()
                            .stroke(CalmColors.illustrationCream, lineWidth: max(1.8, w * 0.016))
                    )
                    .offset(y: -h * 0.56)

                // Doorway recess + warm cream straw + peeking friend + sliding cross-braced double doors
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                        .fill(CalmColors.surfaceSubtle.darkColor)
                        .frame(width: doorAreaW, height: doorAreaH)

                    if isOpen {
                        BarnInteriorView(
                            kind: reveal,
                            hasDeliveredHay: deliveredHayCount > 0
                        )
                        .frame(width: doorAreaW * 0.92, height: doorAreaH * 0.90)
                        .transition(.opacity)
                    }

                    // Cross-braced double doors
                    HStack(spacing: 1.5) {
                        barnDoorLeaf(width: doorAreaW * 0.49, height: doorAreaH)
                            .offset(x: isOpen && !reduceMotion ? -doorAreaW * 0.48 : 0)
                            .opacity(isOpen && reduceMotion ? 0.10 : 1.0)
                        barnDoorLeaf(width: doorAreaW * 0.49, height: doorAreaH)
                            .offset(x: isOpen && !reduceMotion ? doorAreaW * 0.48 : 0)
                            .opacity(isOpen && reduceMotion ? 0.10 : 1.0)
                    }
                }
                .frame(width: doorAreaW, height: doorAreaH)
                .clipShape(RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                        .strokeBorder(CalmColors.illustrationCream, lineWidth: max(2, w * 0.016))
                )
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }

    private func barnDoorLeaf(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(CalmColors.accentTerracotta.color)
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .strokeBorder(CalmColors.illustrationCream, lineWidth: 1.5)
            CrossBraceShape()
                .stroke(CalmColors.illustrationCream.opacity(0.82), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .padding(3)
        }
        .frame(width: width, height: height)
    }
}

private struct GambrelFacadeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.40))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.minY + rect.height * 0.14))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.18, y: rect.minY + rect.height * 0.14))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.40))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

private struct GambrelRoofShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.02, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.minY + rect.height * 0.34))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.16, y: rect.minY + rect.height * 0.34))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.02, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.10, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.20, y: rect.minY + rect.height * 0.42))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.16))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.20, y: rect.minY + rect.height * 0.42))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

private struct ArchedLoftWindowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: rect.width * 0.5,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

private struct CrossBraceShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return p
    }
}

private struct BarnInteriorView: View {
    let kind: BarnRevealKind
    let hasDeliveredHay: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Warm cream straw floor (high contrast against dark timber & ochre chick)
                StrawMoundShape()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.96, height: h * 0.30)

                // Delivered hay bale tucked neatly inside
                if hasDeliveredHay {
                    HayBaleMiniView()
                        .frame(width: w * 0.38, height: h * 0.32)
                        .offset(x: w * 0.24, y: -h * 0.14)
                }

                switch kind {
                case .hayAndChick:
                    BabyChickIllustration(isHopping: false)
                        .frame(width: w * 0.54, height: h * 0.62)
                        .offset(x: hasDeliveredHay ? -w * 0.14 : 0, y: -h * 0.14)

                case .restingLamb:
                    PeekingLambIllustration()
                        .frame(width: w * 0.68, height: h * 0.62)
                        .offset(x: hasDeliveredHay ? -w * 0.12 : 0, y: -h * 0.12)
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct StrawMoundShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.15),
            control: CGPoint(x: rect.width * 0.22, y: rect.minY)
        )
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.width * 0.78, y: rect.minY)
        )
        p.closeSubpath()
        return p
    }
}

// MARK: - Gentle Cow (Organic Curved Path Silhouette)

/// Unmistakable matte wooden-toy cow: pear-shaped torso with irregular spots,
/// upward-curved ochre horns, floppy leaf ears, wide terracotta snout with nostrils,
/// 4 sturdy tapered legs with hooves, swishing curved tail, and happy closed eyes (`◡ ◡`) when eating.
struct WoodenCowIllustration: View {
    let isHappy: Bool
    let isEating: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Curved swishing tail on right
                CowTailShape()
                    .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: max(2.2, w * 0.028), lineCap: .round))
                    .frame(width: w * 0.20, height: h * 0.34)
                    .offset(x: w * 0.39, y: h * 0.04)
                    .rotationEffect(.degrees(isHappy ? -10 : 0), anchor: .topLeading)

                // 4 sturdy tapered legs with espresso hooves
                CowFourLegsView()
                    .frame(width: w * 0.62, height: h * 0.36)
                    .offset(x: w * 0.05, y: h * 0.30)

                // Pear-shaped organic curved torso with clipped irregular spots
                CowTorsoShape()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.70, height: h * 0.50)
                    .overlay(
                        ZStack {
                            CowSpotShapeA()
                                .fill(CalmColors.inkPrimary.lightColor)
                                .frame(width: w * 0.24, height: h * 0.24)
                                .offset(x: w * 0.10, y: -h * 0.09)

                            CowSpotShapeB()
                                .fill(CalmColors.inkPrimary.lightColor)
                                .frame(width: w * 0.18, height: h * 0.18)
                                .offset(x: -w * 0.12, y: h * 0.10)

                            CowSpotShapeB()
                                .fill(CalmColors.inkPrimary.lightColor)
                                .frame(width: w * 0.13, height: h * 0.14)
                                .offset(x: w * 0.22, y: h * 0.10)
                        }
                        .clipShape(CowTorsoShape())
                    )
                    .overlay(
                        CowTorsoShape()
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.2)
                    )
                    .offset(x: w * 0.05, y: h * 0.02)

                // Broad cow head with curved horns, floppy leaf ears, wide snout, expressive eyes
                CowHeadView(isHappy: isHappy, isEating: isEating)
                    .frame(width: w * 0.44, height: h * 0.50)
                    .offset(x: -w * 0.26, y: isEating ? h * 0.08 : (isHappy ? -h * 0.02 : -h * 0.06))
                    .rotationEffect(.degrees(isEating ? -12 : (isHappy ? -5 : 0)), anchor: .trailing)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct CowTorsoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.minY + rect.height * 0.14))
        p.addCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.minY + rect.height * 0.10),
            control1: CGPoint(x: rect.width * 0.42, y: rect.minY + rect.height * 0.02),
            control2: CGPoint(x: rect.width * 0.72, y: rect.minY)
        )
        p.addCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.04, y: rect.maxY - rect.height * 0.18),
            control1: CGPoint(x: rect.maxX + rect.width * 0.02, y: rect.height * 0.24),
            control2: CGPoint(x: rect.maxX + rect.width * 0.02, y: rect.height * 0.68)
        )
        p.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY - rect.height * 0.12),
            control1: CGPoint(x: rect.width * 0.72, y: rect.maxY + rect.height * 0.04),
            control2: CGPoint(x: rect.width * 0.34, y: rect.maxY + rect.height * 0.02)
        )
        p.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.minY + rect.height * 0.14),
            control1: CGPoint(x: rect.minX - rect.width * 0.04, y: rect.height * 0.66),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.30)
        )
        p.closeSubpath()
        return p
    }
}

private struct CowSpotShapeA: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.width * 0.18, y: rect.height * 0.22))
        p.addCurve(
            to: CGPoint(x: rect.width * 0.84, y: rect.height * 0.24),
            control1: CGPoint(x: rect.width * 0.40, y: rect.minY),
            control2: CGPoint(x: rect.width * 0.74, y: rect.height * 0.04)
        )
        p.addCurve(
            to: CGPoint(x: rect.width * 0.76, y: rect.height * 0.86),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.50),
            control2: CGPoint(x: rect.width * 0.94, y: rect.height * 0.78)
        )
        p.addCurve(
            to: CGPoint(x: rect.width * 0.16, y: rect.height * 0.74),
            control1: CGPoint(x: rect.width * 0.54, y: rect.maxY),
            control2: CGPoint(x: rect.width * 0.24, y: rect.height * 0.92)
        )
        p.addCurve(
            to: CGPoint(x: rect.width * 0.18, y: rect.height * 0.22),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.54),
            control2: CGPoint(x: rect.width * 0.04, y: rect.height * 0.34)
        )
        p.closeSubpath()
        return p
    }
}

private struct CowSpotShapeB: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.width * 0.28, y: rect.height * 0.12))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.90, y: rect.height * 0.42), control: CGPoint(x: rect.width * 0.78, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.58, y: rect.height * 0.94), control: CGPoint(x: rect.maxX, y: rect.height * 0.86))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.10, y: rect.height * 0.54), control: CGPoint(x: rect.width * 0.14, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.28, y: rect.height * 0.12), control: CGPoint(x: rect.minX, y: rect.height * 0.20))
        p.closeSubpath()
        return p
    }
}

private struct CowTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.15, y: rect.minY + rect.height * 0.10))
        p.addCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.18, y: rect.maxY - rect.height * 0.12),
            control1: CGPoint(x: rect.maxX * 0.82, y: rect.height * 0.22),
            control2: CGPoint(x: rect.width * 0.38, y: rect.height * 0.74)
        )
        return p
    }
}

private struct CowFourLegsView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            HStack(spacing: w * 0.08) {
                taperedLeg(width: w * 0.16, height: h, isBack: true)
                taperedLeg(width: w * 0.17, height: h, isBack: false)
                Spacer(minLength: w * 0.08)
                taperedLeg(width: w * 0.16, height: h, isBack: true)
                taperedLeg(width: w * 0.17, height: h, isBack: false)
            }
        }
    }

    private func taperedLeg(width: CGFloat, height: CGFloat, isBack: Bool) -> some View {
        VStack(spacing: 0) {
            TaperedLegShape()
                .fill(isBack ? CalmColors.surfaceSubtle.lightColor : CalmColors.illustrationCream)
                .frame(width: width, height: height * 0.76)
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(CalmColors.inkPrimary.lightColor)
                .frame(width: width * 0.88, height: height * 0.24)
        }
    }
}

private struct TaperedLegShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

private struct CowHeadView: View {
    let isHappy: Bool
    let isEating: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Upward-curved ochre horns
                CowHornShape(isLeft: true)
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.24, height: h * 0.26)
                    .offset(x: -w * 0.24, y: -h * 0.34)

                CowHornShape(isLeft: false)
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.24, height: h * 0.26)
                    .offset(x: w * 0.24, y: -h * 0.34)

                // Outward-drooping leaf-shaped ears
                LeafEarShape(isLeft: true)
                    .fill(CalmColors.illustrationCream)
                    .overlay(LeafEarShape(isLeft: true).stroke(CalmColors.borderHairline.color, lineWidth: 1))
                    .frame(width: w * 0.32, height: h * 0.22)
                    .offset(x: -w * 0.42, y: -h * 0.14)

                LeafEarShape(isLeft: false)
                    .fill(CalmColors.illustrationCream)
                    .overlay(LeafEarShape(isLeft: false).stroke(CalmColors.borderHairline.color, lineWidth: 1))
                    .frame(width: w * 0.32, height: h * 0.22)
                    .offset(x: w * 0.42, y: -h * 0.14)

                // Broad tapered head base
                CowFaceShape()
                    .fill(CalmColors.illustrationCream)
                    .overlay(CowFaceShape().stroke(CalmColors.borderHairline.color, lineWidth: 1.2))
                    .frame(width: w * 0.72, height: h * 0.74)
                    .offset(y: -h * 0.02)

                // Wide rounded terracotta-blush snout
                RoundedRectangle(cornerRadius: h * 0.16, style: .continuous)
                    .fill(CalmColors.accentTerracotta.color.opacity(0.68))
                    .frame(width: w * 0.76, height: h * 0.34)
                    .offset(y: h * 0.20)

                // Gentle nostril ovals
                HStack(spacing: w * 0.22) {
                    Ellipse()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(3.5, w * 0.10), height: max(2.5, h * 0.06))
                    Ellipse()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(3.5, w * 0.10), height: max(2.5, h * 0.06))
                }
                .offset(y: h * 0.16)

                // Gentle smile arc on snout
                GentleSmileArc()
                    .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                    .frame(width: w * 0.22, height: h * 0.08)
                    .offset(y: h * 0.28)

                // Expressive eyes: calm dot eyes resting, happy closed arcs (`◡ ◡`) when munching/happy
                HStack(spacing: w * 0.20) {
                    if isEating || isHappy {
                        HappyClosedEyeArc()
                            .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                            .frame(width: max(6, w * 0.15), height: max(4, h * 0.08))
                        HappyClosedEyeArc()
                            .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                            .frame(width: max(6, w * 0.15), height: max(4, h * 0.08))
                    } else {
                        Circle()
                            .fill(CalmColors.inkPrimary.lightColor)
                            .frame(width: max(4.5, w * 0.10), height: max(4.5, w * 0.10))
                        Circle()
                            .fill(CalmColors.inkPrimary.lightColor)
                            .frame(width: max(4.5, w * 0.10), height: max(4.5, w * 0.10))
                    }
                }
                .offset(y: -h * 0.08)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct CowFaceShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.14, y: rect.minY + rect.height * 0.16))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.14, y: rect.minY + rect.height * 0.16),
            control: CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.04)
        )
        p.addCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.06, y: rect.maxY - rect.height * 0.14),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.36),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.68)
        )
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.06, y: rect.maxY - rect.height * 0.14),
            control: CGPoint(x: rect.midX, y: rect.maxY + rect.height * 0.04)
        )
        p.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.14, y: rect.minY + rect.height * 0.16),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.68),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.36)
        )
        p.closeSubpath()
        return p
    }
}

private struct CowHornShape: Shape {
    let isLeft: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        if isLeft {
            p.move(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addQuadCurve(to: CGPoint(x: rect.minX + rect.width * 0.15, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.height * 0.65))
            p.addQuadCurve(to: CGPoint(x: rect.maxX * 0.72, y: rect.maxY * 0.68), control: CGPoint(x: rect.width * 0.56, y: rect.height * 0.20))
            p.closeSubpath()
        } else {
            p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX - rect.width * 0.15, y: rect.minY), control: CGPoint(x: rect.maxX, y: rect.height * 0.65))
            p.addQuadCurve(to: CGPoint(x: rect.width * 0.28, y: rect.maxY * 0.68), control: CGPoint(x: rect.width * 0.44, y: rect.height * 0.20))
            p.closeSubpath()
        }
        return p
    }
}

private struct LeafEarShape: Shape {
    let isLeft: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        if isLeft {
            p.move(to: CGPoint(x: rect.maxX, y: rect.height * 0.36))
            p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.height * 0.68), control: CGPoint(x: rect.width * 0.35, y: rect.minY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.height * 0.72), control: CGPoint(x: rect.width * 0.48, y: rect.maxY))
            p.closeSubpath()
        } else {
            p.move(to: CGPoint(x: rect.minX, y: rect.height * 0.36))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.height * 0.68), control: CGPoint(x: rect.width * 0.65, y: rect.minY))
            p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.height * 0.72), control: CGPoint(x: rect.width * 0.52, y: rect.maxY))
            p.closeSubpath()
        }
        return p
    }
}

private struct HappyClosedEyeArc: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.25))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.25),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return p
    }
}

private struct GentleSmileArc: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return p
    }
}

// MARK: - Wooden Milk Pail

struct WoodenMilkPailView: View {
    let isFilled: Bool
    let isSwirling: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Curved bail handle
                PailHandleShape()
                    .stroke(CalmColors.inkSecondary.lightColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: w * 0.72, height: h * 0.36)
                    .offset(y: -h * 0.52)

                // Tapered wooden bucket
                MilkPailBucketShape()
                    .fill(CalmColors.accentOchreTint.lightColor)
                    .overlay(
                        VStack(spacing: h * 0.16) {
                            Rectangle()
                                .fill(CalmColors.inkSecondary.lightColor.opacity(0.65))
                                .frame(height: 2.2)
                            Rectangle()
                                .fill(CalmColors.inkSecondary.lightColor.opacity(0.65))
                                .frame(height: 2.2)
                        }
                        .clipShape(MilkPailBucketShape())
                    )
                    .overlay(
                        MilkPailBucketShape()
                            .stroke(CalmColors.inkSecondary.lightColor, lineWidth: 1.5)
                    )
                    .frame(width: w * 0.76, height: h * 0.62)

                // Warm oat-cream milk oval at top rim when filled
                if isFilled || isSwirling {
                    Ellipse()
                        .fill(CalmColors.illustrationCream)
                        .overlay(
                            Ellipse()
                                .stroke(CalmColors.borderHairline.color, lineWidth: 1.2)
                        )
                        .frame(width: w * 0.68, height: h * 0.22)
                        .offset(y: -h * 0.50)
                        .scaleEffect(isSwirling ? 1.06 : 1.0)
                        .transition(.opacity)
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct MilkPailBucketShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.14, y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.14, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.maxY + rect.height * 0.08)
        )
        p.closeSubpath()
        return p
    }
}

private struct PailHandleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        return p
    }
}

// MARK: - Wooly Sheep (8-Lobe Scalloped Cloud Fleece Path)

/// Matte wooden-toy sheep with a continuous 8-lobe scalloped cloud fleece Path,
/// dark face with two drooping ears, crown wool puff, 4 sturdy tapered legs, and blooming wool tuft.
struct WoodenSheepIllustration: View {
    let isHappy: Bool
    let isEating: Bool
    let hasWoolTuft: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // 4 sturdy tapered legs (not thin sticks!)
                HStack(spacing: w * 0.06) {
                    sheepLeg(width: w * 0.10, height: h * 0.30)
                    sheepLeg(width: w * 0.11, height: h * 0.32)
                    Spacer(minLength: w * 0.06)
                    sheepLeg(width: w * 0.10, height: h * 0.30)
                    sheepLeg(width: w * 0.11, height: h * 0.32)
                }
                .frame(width: w * 0.56)
                .offset(x: w * 0.06, y: h * 0.31)

                // Tiny scalloped tail puff on right
                ScallopedCloudShape(lobes: 5)
                    .fill(CalmColors.illustrationCream)
                    .overlay(ScallopedCloudShape(lobes: 5).stroke(CalmColors.borderHairline.color, lineWidth: 1))
                    .frame(width: w * 0.16, height: h * 0.16)
                    .offset(x: w * 0.38, y: h * 0.02)

                // Continuous 8-lobe scalloped cloud fleece Path in illustrationCream
                ScallopedCloudShape(lobes: 8)
                    .fill(CalmColors.illustrationCream)
                    .overlay(
                        ScallopedCloudShape(lobes: 8)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.4)
                    )
                    .frame(width: w * 0.72, height: h * 0.56)
                    .offset(x: w * 0.05, y: h * 0.02)

                // Blooming puffy wool tuft ready to gather into the basket
                if hasWoolTuft {
                    ScallopedCloudShape(lobes: 6)
                        .fill(CalmColors.illustrationCream)
                        .overlay(
                            ScallopedCloudShape(lobes: 6)
                                .stroke(CalmColors.accentOchre.color, lineWidth: 1.8)
                        )
                        .frame(width: w * 0.30, height: h * 0.26)
                        .offset(x: w * 0.10, y: -h * 0.28)
                        .transition(.opacity)
                }

                // Tucked warm charcoal-espresso oval head with floppy ears & crown tuft
                SheepHeadView(isHappy: isHappy, isEating: isEating)
                    .frame(width: w * 0.42, height: h * 0.44)
                    .offset(x: -w * 0.27, y: isEating ? h * 0.06 : -h * 0.04)
                    .rotationEffect(.degrees(isEating ? -10 : 0), anchor: .trailing)
            }
            .frame(width: w, height: h)
        }
    }

    private func sheepLeg(width: CGFloat, height: CGFloat) -> some View {
        TaperedLegShape()
            .fill(CalmColors.inkPrimary.lightColor)
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
    }
}

/// Smooth continuous multi-lobe scalloped cloud Path built from tangent quadratic Bézier arcs.
struct ScallopedCloudShape: Shape {
    let lobes: Int

    func path(in rect: CGRect) -> Path {
        let count = max(5, lobes)
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.41
        let ry = rect.height * 0.40
        let bumpX = rect.width * 0.11
        let bumpY = rect.height * 0.12

        var p = Path()
        for i in 0..<count {
            let a0 = (Double(i) / Double(count)) * 2.0 * .pi
            let a1 = (Double(i + 1) / Double(count)) * 2.0 * .pi
            let mid = (a0 + a1) * 0.5

            let p0 = CGPoint(x: cx + cos(a0) * rx, y: cy + sin(a0) * ry)
            let p1 = CGPoint(x: cx + cos(a1) * rx, y: cy + sin(a1) * ry)
            let ctrl = CGPoint(x: cx + cos(mid) * (rx + bumpX), y: cy + sin(mid) * (ry + bumpY))

            if i == 0 {
                p.move(to: p0)
            }
            p.addQuadCurve(to: p1, control: ctrl)
        }
        p.closeSubpath()
        return p
    }
}

private struct SheepHeadView: View {
    let isHappy: Bool
    let isEating: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Two soft drooping teardrop ears
                LeafEarShape(isLeft: true)
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.34, height: h * 0.26)
                    .offset(x: -w * 0.38, y: -h * 0.04)
                    .rotationEffect(.degrees(isHappy || isEating ? -12 : 0), anchor: .trailing)

                LeafEarShape(isLeft: false)
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.34, height: h * 0.26)
                    .offset(x: w * 0.38, y: -h * 0.04)
                    .rotationEffect(.degrees(isHappy || isEating ? 12 : 0), anchor: .leading)

                // Dark espresso oval head
                Ellipse()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.68, height: h * 0.74)

                // Fluffy crown wool puff on top of forehead
                ScallopedCloudShape(lobes: 5)
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.48, height: h * 0.30)
                    .offset(y: -h * 0.30)

                // Expressive eyes in illustrationCream (readable in both Light & Dark modes)
                HStack(spacing: w * 0.16) {
                    if isEating || isHappy {
                        HappyClosedEyeArc()
                            .stroke(CalmColors.illustrationCream, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: max(5, w * 0.14), height: max(3.5, h * 0.08))
                        HappyClosedEyeArc()
                            .stroke(CalmColors.illustrationCream, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: max(5, w * 0.14), height: max(3.5, h * 0.08))
                    } else {
                        Circle()
                            .fill(CalmColors.illustrationCream)
                            .frame(width: max(4, w * 0.10), height: max(4, w * 0.10))
                        Circle()
                            .fill(CalmColors.illustrationCream)
                            .frame(width: max(4, w * 0.10), height: max(4, w * 0.10))
                    }
                }
                .offset(y: -h * 0.02)

                // Cute V-snout
                GentleSmileArc()
                    .stroke(CalmColors.illustrationCream.opacity(0.85), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                    .frame(width: w * 0.18, height: h * 0.08)
                    .offset(y: h * 0.18)
            }
            .frame(width: w, height: h)
        }
    }
}

/// Peeking little lamb used inside the barn doorway and tractor trailer passenger mode.
struct PeekingLambIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                ScallopedCloudShape(lobes: 7)
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.78, height: h * 0.62)
                    .offset(x: w * 0.06, y: h * 0.12)

                SheepHeadView(isHappy: true, isEating: false)
                    .frame(width: w * 0.56, height: h * 0.58)
                    .offset(x: -w * 0.20, y: -h * 0.04)
            }
            .frame(width: w, height: h)
        }
    }
}

// MARK: - Woven Wool Basket

struct WovenWoolBasketView: View {
    let count: Int
    let isResetting: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Stacked wool puffs peeking over rim (1 -> 2 -> 3)
                if count >= 1 {
                    ScallopedCloudShape(lobes: 6)
                        .fill(CalmColors.illustrationCream)
                        .overlay(ScallopedCloudShape(lobes: 6).stroke(CalmColors.borderHairline.color, lineWidth: 1))
                        .frame(width: w * 0.44, height: h * 0.36)
                        .offset(x: -w * 0.14, y: -h * 0.42)
                        .transition(.opacity)
                }
                if count >= 2 {
                    ScallopedCloudShape(lobes: 6)
                        .fill(CalmColors.illustrationCream)
                        .overlay(ScallopedCloudShape(lobes: 6).stroke(CalmColors.borderHairline.color, lineWidth: 1))
                        .frame(width: w * 0.44, height: h * 0.36)
                        .offset(x: w * 0.16, y: -h * 0.44)
                        .transition(.opacity)
                }
                if count >= 3 {
                    ScallopedCloudShape(lobes: 6)
                        .fill(CalmColors.illustrationCream)
                        .overlay(ScallopedCloudShape(lobes: 6).stroke(CalmColors.accentOchre.color, lineWidth: 1.2))
                        .frame(width: w * 0.46, height: h * 0.38)
                        .offset(y: -h * 0.56)
                        .transition(.opacity)
                }

                // Woven curved basket bowl
                WovenBasketBowlShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        BasketWeavePattern()
                            .stroke(CalmColors.inkSecondary.lightColor.opacity(0.40), lineWidth: 1.2)
                            .clipShape(WovenBasketBowlShape())
                    )
                    .overlay(
                        WovenBasketBowlShape()
                            .stroke(CalmColors.inkSecondary.lightColor, lineWidth: 1.4)
                    )
                    .frame(width: w * 0.86, height: h * 0.52)

                // Braided rim
                Capsule()
                    .fill(CalmColors.accentOchreTint.lightColor)
                    .overlay(Capsule().stroke(CalmColors.inkSecondary.lightColor, lineWidth: 1.2))
                    .frame(width: w * 0.92, height: max(5, h * 0.12))
                    .offset(y: -h * 0.44)
            }
            .frame(width: w, height: h, alignment: .bottom)
            .scaleEffect(isResetting ? 0.95 : 1.0)
        }
    }
}

private struct WovenBasketBowlShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.18, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.65),
            control2: CGPoint(x: rect.maxX - rect.width * 0.06, y: rect.maxY)
        )
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.maxY))
        p.addCurve(
            to: CGPoint(x: rect.minX, y: rect.minY),
            control1: CGPoint(x: rect.minX + rect.width * 0.06, y: rect.maxY),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.65)
        )
        p.closeSubpath()
        return p
    }
}

private struct BasketWeavePattern: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        for row in 1...2 {
            let y = rect.minY + rect.height * CGFloat(row) / 3.0
            p.move(to: CGPoint(x: rect.minX, y: y))
            p.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        for col in 1...4 {
            let x = rect.minX + rect.width * CGFloat(col) / 5.0
            p.move(to: CGPoint(x: x - 4, y: rect.minY))
            p.addLine(to: CGPoint(x: x + 4, y: rect.maxY))
        }
        return p
    }
}

// MARK: - Little Hen, Warm Cream Straw Nest, Speckled Egg & Baby Chick

/// Plump curved teardrop hen with scalloped terracotta comb, rounded triangular ochre beak,
/// layered folded wing Path, and 3 upturned fan tail feathers.
struct WoodenHenIllustration: View {
    let isPecking: Bool
    let isHappy: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Short ochre legs tucked neatly underneath
                HStack(spacing: w * 0.14) {
                    Capsule().fill(CalmColors.accentOchre.color).frame(width: max(3, w * 0.06), height: h * 0.18)
                    Capsule().fill(CalmColors.accentOchre.color).frame(width: max(3, w * 0.06), height: h * 0.18)
                }
                .offset(x: w * 0.02, y: h * 0.34)

                // Whole upper body pivots gently when pecking
                ZStack {
                    // 3-lobe scalloped comb on head
                    HenCombShape()
                        .fill(CalmColors.feedbackCaution.color)
                        .frame(width: w * 0.24, height: h * 0.18)
                        .offset(x: -w * 0.18, y: -h * 0.32)

                    // Rounded triangular ochre beak
                    TriangularBeakShape()
                        .fill(CalmColors.accentOchre.color)
                        .frame(width: w * 0.18, height: h * 0.14)
                        .offset(x: -w * 0.40, y: -h * 0.14)

                    // Small rounded wattle under beak
                    Ellipse()
                        .fill(CalmColors.feedbackCaution.color)
                        .frame(width: w * 0.09, height: h * 0.11)
                        .offset(x: -w * 0.32, y: -h * 0.04)

                    // Plump teardrop hen body with 3 upturned fan tail feathers
                    HenBodySilhouetteShape()
                        .fill(CalmColors.accentTerracotta.color)
                        .overlay(
                            HenBodySilhouetteShape()
                                .stroke(CalmColors.borderHairline.color.opacity(0.6), lineWidth: 1.2)
                        )
                        .frame(width: w * 0.80, height: h * 0.66)
                        .offset(x: w * 0.04, y: h * 0.02)

                    // Layered curved folded wing
                    HenWingShape()
                        .fill(CalmColors.illustrationCream.opacity(0.86))
                        .frame(width: w * 0.40, height: h * 0.28)
                        .offset(x: w * 0.06, y: h * 0.06)
                        .rotationEffect(.degrees(isHappy ? -8 : 0), anchor: .leading)

                    // Expressive eye in Warm Espresso
                    if isPecking || isHappy {
                        HappyClosedEyeArc()
                            .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                            .frame(width: max(6, w * 0.11), height: max(4, h * 0.06))
                            .offset(x: -w * 0.22, y: -h * 0.16)
                    } else {
                        Circle()
                            .fill(CalmColors.inkPrimary.lightColor)
                            .frame(width: max(4.5, w * 0.075), height: max(4.5, w * 0.075))
                            .offset(x: -w * 0.22, y: -h * 0.16)
                    }
                }
                .rotationEffect(.degrees(isPecking ? -15 : 0), anchor: .bottom)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct HenBodySilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        // Start at chest/neck front-left
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.28))
        // Rounded head crown
        p.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.minY + rect.height * 0.34),
            control1: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY),
            control2: CGPoint(x: rect.minX + rect.width * 0.36, y: rect.minY + rect.height * 0.02)
        )
        // Saddle curve toward tail
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.20, y: rect.minY + rect.height * 0.28),
            control: CGPoint(x: rect.width * 0.58, y: rect.height * 0.42)
        )
        // 3 scalloped upturned tail feathers
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.06, y: rect.minY + rect.height * 0.14),
            control: CGPoint(x: rect.maxX - rect.width * 0.16, y: rect.minY + rect.height * 0.08)
        )
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.34),
            control: CGPoint(x: rect.maxX + rect.width * 0.03, y: rect.minY + rect.height * 0.20)
        )
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.minY + rect.height * 0.56),
            control: CGPoint(x: rect.maxX + rect.width * 0.02, y: rect.minY + rect.height * 0.46)
        )
        // Full rounded belly curve back to chest
        p.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.06, y: rect.maxY - rect.height * 0.22),
            control1: CGPoint(x: rect.width * 0.78, y: rect.maxY + rect.height * 0.04),
            control2: CGPoint(x: rect.width * 0.24, y: rect.maxY + rect.height * 0.06)
        )
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.28),
            control: CGPoint(x: rect.minX - rect.width * 0.02, y: rect.height * 0.54)
        )
        p.closeSubpath()
        return p
    }
}

private struct HenCombShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.34, y: rect.height * 0.38), control: CGPoint(x: rect.width * 0.08, y: rect.minY + rect.height * 0.12))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.68, y: rect.height * 0.32), control: CGPoint(x: rect.width * 0.50, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.width * 0.96, y: rect.height * 0.16))
        p.closeSubpath()
        return p
    }
}

private struct HenWingShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.height * 0.26))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.height * 0.42), control: CGPoint(x: rect.width * 0.62, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.44, y: rect.maxY), control: CGPoint(x: rect.width * 0.86, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.height * 0.26), control: CGPoint(x: rect.minX, y: rect.height * 0.78))
        p.closeSubpath()
        return p
    }
}

private struct TriangularBeakShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.15))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY), control: CGPoint(x: rect.width * 0.35, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY - rect.height * 0.15), control: CGPoint(x: rect.width * 0.35, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Warm cream straw nest (`CalmColors.illustrationCream`) hosting either a speckled egg or a hatched yellow-ochre Baby Chick.
struct WarmStrawNestView: View {
    let state: HenNestState
    let isChickHopping: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Back rim of warm cream straw nest
                Ellipse()
                    .fill(CalmColors.surfaceSubtle.lightColor)
                    .frame(width: w * 0.88, height: h * 0.34)
                    .offset(y: -h * 0.12)

                // Egg or hatched Baby Chick
                switch state {
                case .empty:
                    EmptyView()

                case .speckledEgg:
                    SpeckledEggView()
                        .frame(width: w * 0.44, height: h * 0.56)
                        .offset(y: -h * 0.16)
                        .transition(.opacity)

                case .hatchedChick:
                    ZStack(alignment: .bottom) {
                        BabyChickIllustration(isHopping: isChickHopping)
                            .frame(width: w * 0.58, height: h * 0.64)
                            .offset(y: isChickHopping ? -h * 0.26 : -h * 0.18)

                        // Cracked lower eggshell rim
                        CrackedShellShape()
                            .fill(CalmColors.accentOchreTint.lightColor)
                            .overlay(CrackedShellShape().stroke(CalmColors.borderHairline.color, lineWidth: 1))
                            .frame(width: w * 0.46, height: h * 0.24)
                            .offset(y: -h * 0.14)
                    }
                    .transition(.opacity)
                }

                // Front woven cream straw bowl (guarantees >= 3.2:1 contrast under ochre chick & egg)
                StrawNestBowlShape()
                    .fill(CalmColors.illustrationCream)
                    .overlay(
                        StrawWispsShape()
                            .stroke(CalmColors.accentOchre.color.opacity(0.55), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                            .clipShape(StrawNestBowlShape())
                    )
                    .overlay(
                        StrawNestBowlShape()
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.3)
                    )
                    .frame(width: w * 0.94, height: h * 0.36)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct StrawNestBowlShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.18))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.18),
            control: CGPoint(x: rect.midX, y: rect.height * 0.48)
        )
        p.addCurve(
            to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.18),
            control1: CGPoint(x: rect.width * 0.82, y: rect.maxY + rect.height * 0.08),
            control2: CGPoint(x: rect.width * 0.18, y: rect.maxY + rect.height * 0.08)
        )
        p.closeSubpath()
        return p
    }
}

private struct StrawWispsShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.width * 0.14, y: rect.height * 0.46))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.56, y: rect.height * 0.62), control: CGPoint(x: rect.width * 0.34, y: rect.height * 0.72))
        p.move(to: CGPoint(x: rect.width * 0.44, y: rect.height * 0.52))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.86, y: rect.height * 0.44), control: CGPoint(x: rect.width * 0.68, y: rect.height * 0.70))
        p.move(to: CGPoint(x: rect.width * 0.24, y: rect.height * 0.74))
        p.addQuadCurve(to: CGPoint(x: rect.width * 0.74, y: rect.height * 0.74), control: CGPoint(x: rect.width * 0.50, y: rect.height * 0.92))
        return p
    }
}

private struct SpeckledEggView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                EggShape()
                    .fill(CalmColors.accentOchreTint.lightColor)
                    .overlay(
                        EggShape()
                            .stroke(CalmColors.accentOchre.color, lineWidth: 1.5)
                    )
                // Soft terracotta speckles
                Circle().fill(CalmColors.accentTerracotta.color.opacity(0.75)).frame(width: max(3, w * 0.12)).offset(x: -w * 0.14, y: -h * 0.12)
                Circle().fill(CalmColors.accentTerracotta.color.opacity(0.65)).frame(width: max(2.5, w * 0.09)).offset(x: w * 0.15, y: -h * 0.02)
                Circle().fill(CalmColors.accentTerracotta.color.opacity(0.70)).frame(width: max(3, w * 0.10)).offset(x: -w * 0.06, y: h * 0.14)
                Circle().fill(CalmColors.accentTerracotta.color.opacity(0.60)).frame(width: max(2.5, w * 0.08)).offset(x: w * 0.12, y: h * 0.20)
            }
        }
    }
}

private struct EggShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * 0.62),
            control1: CGPoint(x: rect.width * 0.84, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.34)
        )
        p.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.88),
            control2: CGPoint(x: rect.width * 0.76, y: rect.maxY)
        )
        p.addCurve(
            to: CGPoint(x: rect.minX, y: rect.height * 0.62),
            control1: CGPoint(x: rect.width * 0.24, y: rect.maxY),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.88)
        )
        p.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.34),
            control2: CGPoint(x: rect.width * 0.16, y: rect.minY)
        )
        p.closeSubpath()
        return p
    }
}

private struct CrackedShellShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.18))
        p.addLine(to: CGPoint(x: rect.width * 0.25, y: rect.height * 0.46))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.width * 0.76, y: rect.height * 0.44))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.18))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.18),
            control: CGPoint(x: rect.midX, y: rect.maxY + rect.height * 0.28)
        )
        p.closeSubpath()
        return p
    }
}

/// Fuzzy yellow-ochre Baby Chick with head feather tuft, stubby raised wing buds, tiny terracotta beak, and espresso dot eyes.
struct BabyChickIllustration: View {
    let isHopping: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Stubby raised wing buds
                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(Ellipse().stroke(CalmColors.illustrationCream.opacity(0.65), lineWidth: 1))
                    .frame(width: w * 0.26, height: h * 0.18)
                    .offset(x: -w * 0.34, y: isHopping ? -h * 0.04 : h * 0.06)
                    .rotationEffect(.degrees(isHopping ? -24 : -10))

                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(Ellipse().stroke(CalmColors.illustrationCream.opacity(0.65), lineWidth: 1))
                    .frame(width: w * 0.26, height: h * 0.18)
                    .offset(x: w * 0.34, y: isHopping ? -h * 0.04 : h * 0.06)
                    .rotationEffect(.degrees(isHopping ? 24 : 10))

                // Pear-shaped fuzzy body + head feather tuft
                BabyChickSilhouetteShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        BabyChickSilhouetteShape()
                            .stroke(CalmColors.illustrationCream.opacity(0.75), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.72, height: h * 0.82)

                // Calm dot eyes in Warm Espresso
                HStack(spacing: w * 0.18) {
                    Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(3.5, w * 0.09))
                    Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(3.5, w * 0.09))
                }
                .offset(y: -h * 0.06)

                // Tiny terracotta triangular beak
                ChickBeakShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.18, height: h * 0.12)
                    .offset(y: h * 0.07)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct BabyChickSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        // Head tuft at top center
        p.move(to: CGPoint(x: rect.midX - rect.width * 0.08, y: rect.minY + rect.height * 0.14))
        p.addQuadCurve(
            to: CGPoint(x: rect.midX + rect.width * 0.04, y: rect.minY),
            control: CGPoint(x: rect.midX - rect.width * 0.04, y: rect.minY)
        )
        p.addQuadCurve(
            to: CGPoint(x: rect.midX + rect.width * 0.10, y: rect.minY + rect.height * 0.14),
            control: CGPoint(x: rect.midX + rect.width * 0.12, y: rect.minY + rect.height * 0.06)
        )
        // Right cheek & pear belly
        p.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * 0.68),
            control1: CGPoint(x: rect.width * 0.90, y: rect.height * 0.22),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.46)
        )
        p.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.92),
            control2: CGPoint(x: rect.width * 0.76, y: rect.maxY)
        )
        p.addCurve(
            to: CGPoint(x: rect.minX, y: rect.height * 0.68),
            control1: CGPoint(x: rect.width * 0.24, y: rect.maxY),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.92)
        )
        p.addCurve(
            to: CGPoint(x: rect.midX - rect.width * 0.08, y: rect.minY + rect.height * 0.14),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.46),
            control2: CGPoint(x: rect.width * 0.10, y: rect.height * 0.22)
        )
        p.closeSubpath()
        return p
    }
}

private struct ChickBeakShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Wooden Tractor + Hitched Trailer

/// Iconic wooden tractor (facing left toward the barn) with tall cab, sloped hood, chimney stack,
/// big rear + small front spoked wheels, wooden hitch bar, and 2-wheeled slatted flatbed trailer
/// visibly carrying a Hay Bale, happy Baby Chick, or peeking Lamb.
struct WoodenTractorWithTrailerView: View {
    let wheelDegrees: Double
    let isMoving: Bool
    let cargo: TrailerCargo

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let tractorW = w * 0.48
            let trailerW = w * 0.42

            ZStack(alignment: .bottomLeading) {
                // Wooden hitch bar connecting tractor rear to trailer front
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.18, height: max(4, h * 0.07))
                    .offset(x: tractorW * 0.86, y: -h * 0.22)

                // Left unit: Wooden Tractor (facing left toward barn)
                ZStack(alignment: .bottom) {
                    // Exhaust chimney stack (front-left)
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(CalmColors.inkSecondary.lightColor)
                        .frame(width: tractorW * 0.08, height: h * 0.28)
                        .offset(x: -tractorW * 0.30, y: -h * 0.48)

                    // Sloped forward engine hood (left)
                    TractorHoodShape()
                        .fill(CalmColors.accentDustySky.color)
                        .frame(width: tractorW * 0.50, height: h * 0.36)
                        .offset(x: -tractorW * 0.20, y: -h * 0.22)

                    // Tall rounded cab (right) with open window & ochre roof cap
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(CalmColors.accentDustySky.color)
                            .frame(width: tractorW * 0.46, height: h * 0.58)

                        // Ochre wooden roof cap
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: tractorW * 0.52, height: h * 0.11)
                            .offset(y: -h * 0.04)

                        // Open cab window cutout
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(CalmColors.illustrationCream)
                            .frame(width: tractorW * 0.28, height: h * 0.24)
                            .offset(y: h * 0.12)
                    }
                    .offset(x: tractorW * 0.20, y: -h * 0.22)

                    // Clear size contrast: smaller front wheel (left) + oversized rear wheel (right)
                    HStack(alignment: .bottom, spacing: tractorW * 0.18) {
                        spokedWheel(diameter: h * 0.34)
                        spokedWheel(diameter: h * 0.50)
                    }
                    .offset(x: -tractorW * 0.02)
                }
                .frame(width: tractorW, height: h, alignment: .bottom)

                // Right unit: Hitched Wooden Flatbed Trailer + Cargo
                ZStack(alignment: .bottom) {
                    // Cargo resting visibly in the trailer bed
                    switch cargo {
                    case .hayBale:
                        HayBaleMiniView()
                            .frame(width: trailerW * 0.74, height: h * 0.44)
                            .offset(y: -h * 0.34)
                            .transition(.opacity)
                    case .chickPassenger:
                        BabyChickIllustration(isHopping: isMoving)
                            .frame(width: trailerW * 0.56, height: h * 0.54)
                            .offset(y: -h * 0.34)
                            .transition(.opacity)
                    case .lambPassenger:
                        PeekingLambIllustration()
                            .frame(width: trailerW * 0.68, height: h * 0.52)
                            .offset(y: -h * 0.34)
                            .transition(.opacity)
                    case .empty:
                        EmptyView()
                    }

                    // Slatted wooden trailer side rails
                    VStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: trailerW * 0.90, height: max(5, h * 0.09))
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(CalmColors.accentOchreTint.lightColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .stroke(CalmColors.inkSecondary.lightColor, lineWidth: 1)
                            )
                            .frame(width: trailerW * 0.94, height: max(8, h * 0.14))
                    }
                    .offset(y: -h * 0.22)

                    // 2 rotating trailer wheels
                    HStack(spacing: trailerW * 0.24) {
                        spokedWheel(diameter: h * 0.30)
                        spokedWheel(diameter: h * 0.30)
                    }
                }
                .frame(width: trailerW, height: h, alignment: .bottom)
                .offset(x: w - trailerW)
            }
            .frame(width: w, height: h, alignment: .bottomLeading)
            .scaleEffect(isMoving ? 1.02 : 1.0)
        }
    }

    private func spokedWheel(diameter: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(CalmColors.inkPrimary.lightColor)
                .frame(width: diameter, height: diameter)
            Circle()
                .fill(CalmColors.accentOchre.color)
                .frame(width: diameter * 0.54, height: diameter * 0.54)
            // Cross spokes rotate smoothly with travel distance
            ZStack {
                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(CalmColors.illustrationCream)
                    .frame(width: diameter * 0.42, height: 2)
                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(CalmColors.illustrationCream)
                    .frame(width: 2, height: diameter * 0.42)
            }
            .rotationEffect(.degrees(wheelDegrees))
        }
    }
}

private struct TractorHoodShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.minY + rect.height * 0.22))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.width * 0.48, y: rect.minY + rect.height * 0.02)
        )
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.minY + rect.height * 0.22),
            control: CGPoint(x: rect.minX, y: rect.height * 0.50)
        )
        p.closeSubpath()
        return p
    }
}

/// Tied golden hay bale rendered inside the trailer and inside the barn after delivery.
struct HayBaleMiniView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(CalmColors.inkSecondary.lightColor.opacity(0.6), lineWidth: 1.2)
                    )
                // Twin twine ties
                HStack(spacing: w * 0.34) {
                    Rectangle().fill(CalmColors.accentTerracotta.color).frame(width: 2.5, height: h)
                    Rectangle().fill(CalmColors.accentTerracotta.color).frame(width: 2.5, height: h)
                }
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
        }
    }
}

/// Cozy domed meadow haystack at the right end of the tractor lane.
struct MeadowHaystackView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .bottom) {
                StrawMoundShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        StrawMoundShape()
                            .stroke(CalmColors.inkSecondary.lightColor.opacity(0.45), lineWidth: 1.2)
                    )
                    .frame(width: w, height: h * 0.88)

                StrawWispsShape()
                    .stroke(CalmColors.illustrationCream.opacity(0.65), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                    .frame(width: w * 0.78, height: h * 0.52)
                    .offset(y: -h * 0.08)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

// MARK: - Wooden Feed Tray Food Illustrations

struct FarmFoodIllustration: View {
    let food: FarmFood

    var body: some View {
        switch food {
        case .hay:
            HayBundleIllustration()
        case .grain:
            GoldenGrainIllustration()
        case .clover:
            CloverTuftIllustration()
        }
    }
}

private struct HayBundleIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                HaySheafShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        HaySheafShape()
                            .stroke(CalmColors.inkSecondary.lightColor.opacity(0.5), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.80, height: h * 0.82)

                // Diagonal twine cinch band
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.44, height: max(4, h * 0.12))
            }
            .frame(width: w, height: h)
        }
    }
}

private struct HaySheafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - rect.width * 0.10, y: rect.minY), control: CGPoint(x: rect.midX, y: rect.height * 0.10))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.width * 0.68, y: rect.midY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY), control: CGPoint(x: rect.midX, y: rect.height * 0.90))
        p.addQuadCurve(to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.minY), control: CGPoint(x: rect.width * 0.32, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

private struct GoldenGrainIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Wooden scoop bowl
                WovenBasketBowlShape()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.78, height: h * 0.44)
                    .offset(y: h * 0.16)

                // Plump golden grain seeds mounded on top
                ZStack {
                    Ellipse().fill(CalmColors.accentOchre.color).frame(width: w * 0.24, height: h * 0.18).offset(x: -w * 0.16, y: -h * 0.06)
                    Ellipse().fill(CalmColors.accentOchre.color).frame(width: w * 0.24, height: h * 0.18).offset(x: w * 0.16, y: -h * 0.06)
                    Ellipse().fill(CalmColors.accentOchreTint.lightColor).frame(width: w * 0.26, height: h * 0.20).offset(y: -h * 0.14)
                    Ellipse().fill(CalmColors.accentOchre.color).frame(width: w * 0.22, height: h * 0.16).offset(x: -w * 0.08, y: -h * 0.20)
                    Ellipse().fill(CalmColors.accentOchre.color).frame(width: w * 0.22, height: h * 0.16).offset(x: w * 0.10, y: -h * 0.20)
                }
            }
            .frame(width: w, height: h)
        }
    }
}

private struct CloverTuftIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Curved stem
                CloverStemShape()
                    .stroke(CalmColors.accentSage.color, style: StrokeStyle(lineWidth: max(2.5, w * 0.07), lineCap: .round))
                    .frame(width: w * 0.28, height: h * 0.42)
                    .offset(x: w * 0.04, y: h * 0.24)

                // 3 organic clover leaves
                CloverLeafShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.36, height: h * 0.38)
                    .offset(y: -h * 0.20)

                CloverLeafShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.36, height: h * 0.38)
                    .rotationEffect(.degrees(-58))
                    .offset(x: -w * 0.22, y: h * 0.04)

                CloverLeafShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.36, height: h * 0.38)
                    .rotationEffect(.degrees(58))
                    .offset(x: w * 0.22, y: h * 0.04)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct CloverLeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.20),
            control1: CGPoint(x: rect.minX - rect.width * 0.12, y: rect.height * 0.48),
            control2: CGPoint(x: rect.width * 0.24, y: rect.minY - rect.height * 0.08)
        )
        p.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.width * 0.76, y: rect.minY - rect.height * 0.08),
            control2: CGPoint(x: rect.maxX + rect.width * 0.12, y: rect.height * 0.48)
        )
        p.closeSubpath()
        return p
    }
}

private struct CloverStemShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.20, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.height * 0.62)
        )
        return p
    }
}
