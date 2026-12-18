import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork

/// Single iconic painted-wood under-slung balance scale centered over a soft dusty-sky creek curve,
/// with a warm 2-dot weight block in the left cradle and two unit blocks balancing the right cradle.
/// No extra animals or trees; centered cleanly for Daylight Calm and Dim Airplane Cabin modes.
struct BalanceScaleBridgeTileArtwork: View {
    var body: some View {
        ZStack {
            // Soft dusty-sky creek curve beneath the fulcrum
            Path { path in
                path.move(to: CGPoint(x: 4, y: 74))
                path.addQuadCurve(
                    to: CGPoint(x: 108, y: 72),
                    control: CGPoint(x: 56, y: 60)
                )
                path.addLine(to: CGPoint(x: 108, y: 88))
                path.addQuadCurve(
                    to: CGPoint(x: 4, y: 90),
                    control: CGPoint(x: 56, y: 78)
                )
                path.closeSubpath()
            }
            .fill(CalmColors.accentDustySky.color.opacity(0.45))

            // Fulcrum A-frame wooden base
            FulcrumAFrameShape()
                .fill(CalmColors.accentOchre.color)
                .overlay(
                    FulcrumAFrameShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round)
                        )
                )
                .frame(width: 28, height: 34)
                .offset(y: 12)

            // Under-slung hanging struts + cradles (balanced level)
            HStack(spacing: 38) {
                // Left hanging cradle with 2-dot target weight block
                VStack(spacing: 0) {
                    CradleStrutsShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.0, lineCap: .round)
                        )
                        .frame(width: 26, height: 14)

                    ZStack(alignment: .bottom) {
                        // Miniature 2-dot weight block
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(CalmColors.surfaceTile.color)
                            .frame(width: 22, height: 20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .stroke(CalmColors.accentTerracotta.color, lineWidth: 2.0)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                            )
                            .overlay(
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(CalmColors.feedbackGentle.color)
                                        .frame(width: 5, height: 5)
                                    Circle()
                                        .fill(CalmColors.feedbackGentle.color)
                                        .frame(width: 5, height: 5)
                                }
                            )
                            .offset(y: -4)

                        UnderSlungCradleBowlShape()
                            .fill(CalmColors.accentTerracotta.color)
                            .overlay(
                                UnderSlungCradleBowlShape()
                                    .stroke(
                                        CalmColors.inkPrimary.color,
                                        style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round)
                                    )
                            )
                            .frame(width: 34, height: 14)
                    }
                }

                // Right hanging cradle with 2 balancing unit blocks
                VStack(spacing: 0) {
                    CradleStrutsShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.0, lineCap: .round)
                        )
                        .frame(width: 26, height: 14)

                    ZStack(alignment: .bottom) {
                        HStack(spacing: 3) {
                            ForEach(0..<2, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(CalmColors.accentOchre.color)
                                    .frame(width: 12, height: 12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                                    )
                                    .overlay(
                                        Circle()
                                            .fill(CalmColors.inkPrimary.color)
                                            .frame(width: 3.5, height: 3.5)
                                    )
                            }
                        }
                        .offset(y: -5)

                        UnderSlungCradleBowlShape()
                            .fill(CalmColors.accentOchre.color)
                            .overlay(
                                UnderSlungCradleBowlShape()
                                    .stroke(
                                        CalmColors.inkPrimary.color,
                                        style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round)
                                    )
                            )
                            .frame(width: 34, height: 14)
                    }
                }
            }
            .offset(y: 12)

            // Flat-topped wooden bridge beam
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(CalmColors.accentOchre.color)
                .frame(width: 96, height: 11)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                )
                .offset(y: -7)

            // Center fulcrum level-seal medallion (calm moss)
            Circle()
                .fill(CalmColors.feedbackGentle.color)
                .frame(width: 18, height: 18)
                .overlay(
                    Circle()
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                )
                .overlay(
                    Capsule()
                        .fill(CalmColors.inkPrimary.color)
                        .frame(width: 8, height: 2.2)
                )
                .offset(y: -7)
        }
        .frame(width: 112, height: 96)
        .accessibilityHidden(true)
    }
}

// MARK: - Wooden Scale & Bridge Shapes

/// Sturdy chamfered trapezoidal A-frame wooden fulcrum base planted in the creek.
struct FulcrumAFrameShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.34, y: h * 0.06))
        path.addLine(to: CGPoint(x: w * 0.66, y: h * 0.06))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.74, y: h * 0.16),
            control: CGPoint(x: w * 0.72, y: h * 0.06)
        )
        path.addLine(to: CGPoint(x: w * 0.94, y: h * 0.88))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.84, y: h * 0.98),
            control: CGPoint(x: w * 0.96, y: h * 0.98)
        )
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.98))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.06, y: h * 0.88),
            control: CGPoint(x: w * 0.04, y: h * 0.98)
        )
        path.addLine(to: CGPoint(x: w * 0.26, y: h * 0.16))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.34, y: h * 0.06),
            control: CGPoint(x: w * 0.28, y: h * 0.06)
        )
        path.closeSubpath()
        return path
    }
}

/// Twin short wooden/rope hanging struts suspending an under-slung cradle beneath the beam end.
struct CradleStrutsShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.28, y: 0))
        path.addLine(to: CGPoint(x: w * 0.16, y: h))
        path.move(to: CGPoint(x: w * 0.72, y: 0))
        path.addLine(to: CGPoint(x: w * 0.84, y: h))
        return path
    }
}

/// Curved, flat-bottomed wooden cradle basket with wide flared rim.
struct UnderSlungCradleBowlShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.04, y: h * 0.14))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.14, y: h * 0.04),
            control: CGPoint(x: w * 0.04, y: h * 0.04)
        )
        path.addLine(to: CGPoint(x: w * 0.86, y: h * 0.04))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.14),
            control: CGPoint(x: w * 0.96, y: h * 0.04)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.78, y: h * 0.92),
            control: CGPoint(x: w * 0.94, y: h * 0.78)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.66, y: h * 0.98),
            control: CGPoint(x: w * 0.74, y: h * 0.98)
        )
        path.addLine(to: CGPoint(x: w * 0.34, y: h * 0.98))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.22, y: h * 0.92),
            control: CGPoint(x: w * 0.26, y: h * 0.98)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.14),
            control: CGPoint(x: w * 0.06, y: h * 0.78)
        )
        path.closeSubpath()
        return path
    }
}

/// Chunky rounded wooden forward-pointing arrow for the toddler Next Bridge button.
struct BalanceScaleWoodenArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.14, y: h * 0.36))
        path.addLine(to: CGPoint(x: w * 0.54, y: h * 0.36))
        path.addLine(to: CGPoint(x: w * 0.54, y: h * 0.18))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.64, y: h * 0.15),
            control: CGPoint(x: w * 0.54, y: h * 0.10)
        )
        path.addLine(to: CGPoint(x: w * 0.90, y: h * 0.44))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.56),
            control: CGPoint(x: w * 0.96, y: h * 0.50)
        )
        path.addLine(to: CGPoint(x: w * 0.64, y: h * 0.85))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.54, y: h * 0.82),
            control: CGPoint(x: w * 0.54, y: h * 0.90)
        )
        path.addLine(to: CGPoint(x: w * 0.54, y: h * 0.64))
        path.addLine(to: CGPoint(x: w * 0.14, y: h * 0.64))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.50),
            control: CGPoint(x: w * 0.08, y: h * 0.64)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.14, y: h * 0.36),
            control: CGPoint(x: w * 0.08, y: h * 0.36)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Target Weight Block & Canonical Subitizing Dots

/// Canonical dice/domino subitizing dot arrangement for counts `1...5`.
struct SubitizingDotsView: View {
    let totalCount: Int
    let filledCount: Int
    let dotDiameter: CGFloat
    let reduceMotion: Bool

    /// Normalized `(x, y)` coordinates in `0...1` for canonical dice patterns `1...5`.
    private var dotPositions: [CGPoint] {
        switch totalCount {
        case 1:
            return [CGPoint(x: 0.50, y: 0.50)]
        case 2:
            return [
                CGPoint(x: 0.28, y: 0.32),
                CGPoint(x: 0.72, y: 0.68)
            ]
        case 3:
            return [
                CGPoint(x: 0.24, y: 0.28),
                CGPoint(x: 0.50, y: 0.52),
                CGPoint(x: 0.76, y: 0.76)
            ]
        case 4:
            return [
                CGPoint(x: 0.28, y: 0.30),
                CGPoint(x: 0.72, y: 0.30),
                CGPoint(x: 0.28, y: 0.72),
                CGPoint(x: 0.72, y: 0.72)
            ]
        default:
            return [
                CGPoint(x: 0.24, y: 0.26),
                CGPoint(x: 0.76, y: 0.26),
                CGPoint(x: 0.50, y: 0.52),
                CGPoint(x: 0.24, y: 0.78),
                CGPoint(x: 0.76, y: 0.78)
            ]
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(dotPositions.enumerated()), id: \.offset) { index, point in
                    let isFilled = index < filledCount
                    Circle()
                        .fill(isFilled ? CalmColors.feedbackGentle.color : CalmColors.surfaceSubtle.color)
                        .frame(width: dotDiameter, height: dotDiameter)
                        .overlay(
                            Circle()
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 1.8)
                        )
                        .position(
                            x: geo.size.width * point.x,
                            y: geo.size.height * point.y
                        )
                        .animation(
                            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                            value: isFilled
                        )
                }
            }
        }
    }
}

/// Chunky rounded painted-wood target weight cube displaying BOTH an `SF Pro Rounded` numeral
/// and matching canonical recessed subitizing dots (`1...5`).
struct TargetWeightBlockView: View {
    let targetCount: Int
    let filledDotCount: Int
    let blockSize: CGFloat
    let reduceMotion: Bool

    var body: some View {
        let cornerRadius = max(CalmRadii.illustrationMinCornerRadius * 2, blockSize * 0.18)
        let numeralSize = max(22, blockSize * 0.34)
        let dotDiameter = max(8.5, min(11.5, blockSize * 0.135))

        ZStack {
            // Outer painted wood trim
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(CalmColors.accentTerracotta.color)

            // Recessed warm linen face
            RoundedRectangle(cornerRadius: max(6, cornerRadius - 4), style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .padding(5)

            // Numeral + subitizing dots stacked cleanly
            VStack(spacing: 2) {
                Text("\(targetCount)")
                    .font(.system(size: numeralSize, weight: .bold, design: .rounded))
                    .foregroundStyle(CalmColors.inkPrimary.color)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)

                SubitizingDotsView(
                    totalCount: targetCount,
                    filledCount: filledDotCount,
                    dotDiameter: dotDiameter,
                    reduceMotion: reduceMotion
                )
                .frame(width: blockSize * 0.68, height: blockSize * 0.36)
            }
            .padding(.vertical, 4)

            // Uniform 2.5pt rounded inkPrimary stroke for >= 3.0:1 Light & Dark contrast
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
        }
        .frame(width: blockSize, height: blockSize)
    }
}

// MARK: - Identical Wooden Unit Block

/// Chunky rounded beechwood unit block displaying a single crisp carved center dot.
/// When `isOverTipExcess` is true, highlights with a `2.5pt` `accentTerracotta` rim and gentle `4°` tilt.
struct UnitBlockView: View {
    let visualSize: CGFloat
    let isOverTipExcess: Bool
    let isLifted: Bool
    let reduceMotion: Bool

    var body: some View {
        let cornerRadius = max(CalmRadii.illustrationMinCornerRadius + 4, visualSize * 0.22)
        let dotSize = max(7.5, min(11.0, visualSize * 0.22))

        ZStack {
            // Warm ochre wooden block body
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(CalmColors.accentOchre.color)

            // Recessed cream-ochre face
            RoundedRectangle(cornerRadius: max(6, cornerRadius - 4), style: .continuous)
                .fill(CalmColors.accentOchreTint.color)
                .padding(4.5)

            // Single centered carved dot
            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: dotSize, height: dotSize)

            // Uniform 2.5pt inkPrimary outline
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)

            // Distinct 2.5pt accentTerracotta rim on topmost excess block during over-tip
            if isOverTipExcess {
                RoundedRectangle(cornerRadius: cornerRadius + 2, style: .continuous)
                    .stroke(CalmColors.accentTerracotta.color, lineWidth: 2.5)
                    .padding(-3.5)
            }
        }
        .frame(width: visualSize, height: visualSize)
        .scaleEffect(isLifted && !reduceMotion ? 1.05 : 1.0)
        .rotationEffect(.degrees(isOverTipExcess && !reduceMotion ? 4.0 : 0.0))
        .shadow(
            color: CalmElevation.lightShadowColor.opacity(isLifted ? CalmElevation.lightShadowOpacity : 0),
            radius: isLifted ? 6 : 0,
            x: 0,
            y: isLifted ? 3 : 0
        )
    }
}

// MARK: - Self-Contained Organic Path Woodland Friends (5 Curated Cast Members)

/// Self-contained painted-wood woodland toy animal with unmistakable 1-second silhouette,
/// strictly using `CalmColors` semantic tokens (zero `#FFFFFF`, zero sibling-game imports).
struct WoodlandFriendView: View {
    let friend: BridgeWoodlandFriend
    let isHappyResting: Bool
    let isCuriousOverTip: Bool
    let isNodding: Bool
    let reduceMotion: Bool

    var body: some View {
        let tiltDegrees: Double = {
            if reduceMotion { return 0 }
            if isNodding { return 7 }
            if isCuriousOverTip { return 6 }
            return 0
        }()

        Group {
            switch friend {
            case .rabbit:
                rabbitIllustration
            case .duckling:
                ducklingIllustration
            case .foxCub:
                foxCubIllustration
            case .squirrel:
                squirrelIllustration
            case .lamb:
                lambIllustration
            }
        }
        .rotationEffect(.degrees(tiltDegrees), anchor: .bottom)
        .scaleEffect(isNodding && !reduceMotion ? 1.04 : 1.0, anchor: .bottom)
        .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: tiltDegrees)
        .animation(CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion), value: isNodding)
    }

    // MARK: 1. Woodland Rabbit (tall twin ears & cotton tail)

    private var rabbitIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Cotton tail
                Circle()
                    .fill(CalmColors.illustrationCream)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                    .frame(width: w * 0.22, height: w * 0.22)
                    .position(x: w * 0.18, y: h * 0.72)

                // Back tall ear
                Capsule()
                    .fill(CalmColors.surfaceSubtle.color)
                    .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                    .frame(width: w * 0.16, height: h * 0.40)
                    .rotationEffect(.degrees(-14))
                    .position(x: w * 0.56, y: h * 0.24)

                // Plump rounded body
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.56, height: h * 0.44)
                    .position(x: w * 0.46, y: h * 0.72)

                // Front tall ear with soft terracotta inner
                Capsule()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        Capsule()
                            .fill(CalmColors.accentTerracottaTint.color)
                            .padding(3)
                    )
                    .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.17, height: h * 0.42)
                    .rotationEffect(.degrees(8))
                    .position(x: w * 0.64, y: h * 0.24)

                // Head
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.38, height: w * 0.38)
                    .position(x: w * 0.66, y: h * 0.48)

                // Warm terracotta nose
                Circle()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.08, height: w * 0.08)
                    .position(x: w * 0.82, y: h * 0.50)

                // Eye (resting curved smile or calm dot)
                friendEye(isHappy: isHappyResting)
                    .position(x: w * 0.71, y: h * 0.45)
            }
        }
    }

    // MARK: 2. Meadow Duckling (wide flat ochre bill & upturned tail)

    private var ducklingIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Upturned tail feather + rounded body
                Path { p in
                    p.move(to: CGPoint(x: w * 0.14, y: h * 0.58))
                    p.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.56), control: CGPoint(x: w * 0.22, y: h * 0.48))
                    p.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.62), control: CGPoint(x: w * 0.58, y: h * 0.52))
                    p.addQuadCurve(to: CGPoint(x: w * 0.62, y: h * 0.88), control: CGPoint(x: w * 0.76, y: h * 0.84))
                    p.addLine(to: CGPoint(x: w * 0.28, y: h * 0.88))
                    p.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.58), control: CGPoint(x: w * 0.12, y: h * 0.82))
                    p.closeSubpath()
                }
                .fill(CalmColors.accentOchre.color)
                .overlay(
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.14, y: h * 0.58))
                        p.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.56), control: CGPoint(x: w * 0.22, y: h * 0.48))
                        p.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.62), control: CGPoint(x: w * 0.58, y: h * 0.52))
                        p.addQuadCurve(to: CGPoint(x: w * 0.62, y: h * 0.88), control: CGPoint(x: w * 0.76, y: h * 0.84))
                        p.addLine(to: CGPoint(x: w * 0.28, y: h * 0.88))
                        p.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.58), control: CGPoint(x: w * 0.12, y: h * 0.82))
                        p.closeSubpath()
                    }
                    .stroke(
                        CalmColors.inkPrimary.color,
                        style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round)
                    )
                )

                // Soft wing curve
                Ellipse()
                    .fill(CalmColors.accentOchreTint.color)
                    .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                    .frame(width: w * 0.30, height: h * 0.18)
                    .rotationEffect(.degrees(-8))
                    .position(x: w * 0.42, y: h * 0.73)

                // Wide flat duck bill
                Capsule()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                    .frame(width: w * 0.24, height: h * 0.11)
                    .position(x: w * 0.84, y: h * 0.46)

                // Round head
                Circle()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.38, height: w * 0.38)
                    .position(x: w * 0.64, y: h * 0.42)

                friendEye(isHappy: isHappyResting)
                    .position(x: w * 0.70, y: h * 0.40)
            }
        }
    }

    // MARK: 3. Little Fox Cub (pointed ears & linen-tipped bushy tail, zero #FFFFFF)

    private var foxCubIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Bushy curved tail
                Path { p in
                    p.move(to: CGPoint(x: w * 0.30, y: h * 0.76))
                    p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.46), control: CGPoint(x: w * 0.06, y: h * 0.72))
                    p.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.56), control: CGPoint(x: w * 0.22, y: h * 0.38))
                    p.closeSubpath()
                }
                .fill(CalmColors.accentTerracotta.color)
                .overlay(
                    // Warm linen tail tip (surfaceTile/illustrationCream, never #FFFFFF)
                    Circle()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.14, height: w * 0.14)
                        .position(x: w * 0.13, y: h * 0.49)
                )
                .overlay(
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.30, y: h * 0.76))
                        p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.46), control: CGPoint(x: w * 0.06, y: h * 0.72))
                        p.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.56), control: CGPoint(x: w * 0.22, y: h * 0.38))
                        p.closeSubpath()
                    }
                    .stroke(
                        CalmColors.inkPrimary.color,
                        style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round)
                    )
                )

                // Body
                RoundedRectangle(cornerRadius: w * 0.18, style: .continuous)
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.18, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                    )
                    .frame(width: w * 0.48, height: h * 0.38)
                    .position(x: w * 0.50, y: h * 0.72)

                // Pointed fox ears (rounded tips >= 6pt feel)
                ForEach([CGPoint(x: 0.56, y: 0.24), CGPoint(x: 0.74, y: 0.24)], id: \.x) { ear in
                    Path { p in
                        let cx = w * ear.x
                        let cy = h * ear.y
                        p.move(to: CGPoint(x: cx - w * 0.08, y: cy + h * 0.14))
                        p.addQuadCurve(
                            to: CGPoint(x: cx + w * 0.08, y: cy + h * 0.14),
                            control: CGPoint(x: cx, y: cy - h * 0.08)
                        )
                        p.closeSubpath()
                    }
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        Path { p in
                            let cx = w * ear.x
                            let cy = h * ear.y
                            p.move(to: CGPoint(x: cx - w * 0.08, y: cy + h * 0.14))
                            p.addQuadCurve(
                                to: CGPoint(x: cx + w * 0.08, y: cy + h * 0.14),
                                control: CGPoint(x: cx, y: cy - h * 0.08)
                            )
                            p.closeSubpath()
                        }
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.2, lineJoin: .round))
                    )
                }

                // Fox head with warm linen cheek
                Circle()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        Ellipse()
                            .fill(CalmColors.illustrationCream)
                            .frame(width: w * 0.22, height: h * 0.14)
                            .offset(x: w * 0.06, y: h * 0.05)
                    )
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.38, height: w * 0.38)
                    .position(x: w * 0.66, y: h * 0.46)

                // Dark espresso nose tip
                Circle()
                    .fill(CalmColors.inkPrimary.color)
                    .frame(width: w * 0.08, height: w * 0.08)
                    .position(x: w * 0.84, y: h * 0.49)

                friendEye(isHappy: isHappyResting)
                    .position(x: w * 0.72, y: h * 0.43)
            }
        }
    }

    // MARK: 4. Foraging Squirrel (large S-curve bushy tail)

    private var squirrelIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Iconic large S-curve bushy tail
                Path { p in
                    p.move(to: CGPoint(x: w * 0.38, y: h * 0.80))
                    p.addCurve(
                        to: CGPoint(x: w * 0.18, y: h * 0.22),
                        control1: CGPoint(x: w * 0.04, y: h * 0.78),
                        control2: CGPoint(x: w * 0.04, y: h * 0.34)
                    )
                    p.addCurve(
                        to: CGPoint(x: w * 0.44, y: h * 0.56),
                        control1: CGPoint(x: w * 0.36, y: h * 0.14),
                        control2: CGPoint(x: w * 0.44, y: h * 0.38)
                    )
                    p.closeSubpath()
                }
                .fill(CalmColors.accentTerracotta.color)
                .overlay(
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.38, y: h * 0.80))
                        p.addCurve(
                            to: CGPoint(x: w * 0.18, y: h * 0.22),
                            control1: CGPoint(x: w * 0.04, y: h * 0.78),
                            control2: CGPoint(x: w * 0.04, y: h * 0.34)
                        )
                        p.addCurve(
                            to: CGPoint(x: w * 0.44, y: h * 0.56),
                            control1: CGPoint(x: w * 0.36, y: h * 0.14),
                            control2: CGPoint(x: w * 0.44, y: h * 0.38)
                        )
                        p.closeSubpath()
                    }
                    .stroke(
                        CalmColors.inkPrimary.color,
                        style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round)
                    )
                )

                // Upright perched body
                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.38, height: h * 0.44)
                    .position(x: w * 0.56, y: h * 0.68)

                // Rounded ear
                Circle()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                    .frame(width: w * 0.14, height: w * 0.14)
                    .position(x: w * 0.56, y: h * 0.28)

                // Head
                Circle()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.34, height: w * 0.34)
                    .position(x: w * 0.64, y: h * 0.42)

                // Tiny nose
                Circle()
                    .fill(CalmColors.inkPrimary.color)
                    .frame(width: w * 0.07, height: w * 0.07)
                    .position(x: w * 0.80, y: h * 0.45)

                friendEye(isHappy: isHappyResting)
                    .position(x: w * 0.69, y: h * 0.40)
            }
        }
    }

    // MARK: 5. Tiny Lamb (scalloped wool fleece & floppy ears)

    private var lambIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Sturdy wooden legs
                HStack(spacing: w * 0.20) {
                    Capsule()
                        .fill(CalmColors.inkSecondary.color)
                        .frame(width: w * 0.10, height: h * 0.22)
                    Capsule()
                        .fill(CalmColors.inkSecondary.color)
                        .frame(width: w * 0.10, height: h * 0.22)
                }
                .position(x: w * 0.46, y: h * 0.84)

                // Scalloped cloud-like wool fleece body (continuous outer ink silhouette behind cream puffs)
                ZStack {
                    Circle().fill(CalmColors.inkPrimary.color).frame(width: w * 0.30 + 4.4, height: w * 0.30 + 4.4).offset(x: -w * 0.16, y: 0)
                    Circle().fill(CalmColors.inkPrimary.color).frame(width: w * 0.32 + 4.4, height: w * 0.32 + 4.4).offset(x: 0, y: -h * 0.06)
                    Circle().fill(CalmColors.inkPrimary.color).frame(width: w * 0.30 + 4.4, height: w * 0.30 + 4.4).offset(x: w * 0.14, y: 0)
                    Circle().fill(CalmColors.inkPrimary.color).frame(width: w * 0.28 + 4.4, height: w * 0.28 + 4.4).offset(x: -w * 0.06, y: h * 0.08)
                    Circle().fill(CalmColors.inkPrimary.color).frame(width: w * 0.28 + 4.4, height: w * 0.28 + 4.4).offset(x: w * 0.08, y: h * 0.08)

                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.30, height: w * 0.30).offset(x: -w * 0.16, y: 0)
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.32, height: w * 0.32).offset(x: 0, y: -h * 0.06)
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.30, height: w * 0.30).offset(x: w * 0.14, y: 0)
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.28, height: w * 0.28).offset(x: -w * 0.06, y: h * 0.08)
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.28, height: w * 0.28).offset(x: w * 0.08, y: h * 0.08)
                }
                .position(x: w * 0.44, y: h * 0.62)

                // Floppy ear
                Capsule()
                    .fill(CalmColors.surfaceSubtle.color)
                    .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                    .frame(width: w * 0.13, height: h * 0.24)
                    .rotationEffect(.degrees(26))
                    .position(x: w * 0.56, y: h * 0.52)

                // Warm taupe face
                Ellipse()
                    .fill(CalmColors.surfaceSubtle.color)
                    .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.32, height: h * 0.32)
                    .position(x: w * 0.72, y: h * 0.48)

                // Woolly forehead tuft
                Circle()
                    .fill(CalmColors.illustrationCream)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                    .frame(width: w * 0.18, height: w * 0.18)
                    .position(x: w * 0.68, y: h * 0.34)

                friendEye(isHappy: isHappyResting)
                    .position(x: w * 0.76, y: h * 0.47)
            }
        }
    }

    @ViewBuilder
    private func friendEye(isHappy: Bool) -> some View {
        if isHappy {
            // Happy closed curved smile (◡)
            Path { p in
                p.move(to: CGPoint(x: 0, y: 2))
                p.addQuadCurve(to: CGPoint(x: 8, y: 2), control: CGPoint(x: 4, y: 7))
            }
            .stroke(
                CalmColors.inkPrimary.color,
                style: StrokeStyle(lineWidth: 2.0, lineCap: .round)
            )
            .frame(width: 8, height: 8)
        } else {
            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 5, height: 5)
        }
    }
}

// MARK: - Right-Bank Destination Props (5 Curated Cozy Stops)

struct DestinationPropView: View {
    let prop: BridgeDestinationProp

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            switch prop {
            case .carrotPatch:
                ZStack {
                    // Mossy mound
                    Ellipse()
                        .fill(CalmColors.accentSage.color)
                        .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: w * 0.86, height: h * 0.34)
                        .position(x: w * 0.50, y: h * 0.82)

                    // Two crisp terracotta carrots with leafy tops
                    ForEach([CGPoint(x: 0.36, y: 0.64), CGPoint(x: 0.64, y: 0.68)], id: \.x) { pos in
                        VStack(spacing: -2) {
                            HStack(spacing: 2) {
                                Capsule().fill(CalmColors.accentSage.color).frame(width: 5, height: 12).rotationEffect(.degrees(-20))
                                Capsule().fill(CalmColors.accentSage.color).frame(width: 5, height: 13).rotationEffect(.degrees(18))
                            }
                            Path { p in
                                p.move(to: CGPoint(x: 2, y: 0))
                                p.addLine(to: CGPoint(x: 16, y: 0))
                                p.addQuadCurve(to: CGPoint(x: 9, y: 22), control: CGPoint(x: 15, y: 16))
                                p.addQuadCurve(to: CGPoint(x: 2, y: 0), control: CGPoint(x: 3, y: 16))
                                p.closeSubpath()
                            }
                            .fill(CalmColors.accentTerracotta.color)
                            .overlay(
                                Path { p in
                                    p.move(to: CGPoint(x: 2, y: 0))
                                    p.addLine(to: CGPoint(x: 16, y: 0))
                                    p.addQuadCurve(to: CGPoint(x: 9, y: 22), control: CGPoint(x: 15, y: 16))
                                    p.addQuadCurve(to: CGPoint(x: 2, y: 0), control: CGPoint(x: 3, y: 16))
                                    p.closeSubpath()
                                }
                                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.0, lineJoin: .round))
                            )
                            .frame(width: 18, height: 22)
                        }
                        .position(x: w * pos.x, y: h * pos.y)
                    }
                }

            case .lilyPadNook:
                ZStack {
                    Ellipse()
                        .fill(CalmColors.accentDustySky.color.opacity(0.65))
                        .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: w * 0.88, height: h * 0.36)
                        .position(x: w * 0.50, y: h * 0.78)

                    Ellipse()
                        .fill(CalmColors.accentSage.color)
                        .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: w * 0.44, height: h * 0.22)
                        .position(x: w * 0.42, y: h * 0.74)

                    Circle()
                        .fill(CalmColors.accentOchreTint.color)
                        .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                        .frame(width: w * 0.22, height: w * 0.22)
                        .position(x: w * 0.64, y: h * 0.64)
                }

            case .mossyLog:
                ZStack {
                    Capsule()
                        .fill(CalmColors.accentOchre.color)
                        .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                        .frame(width: w * 0.84, height: h * 0.36)
                        .position(x: w * 0.50, y: h * 0.74)

                    Circle()
                        .fill(CalmColors.inkSecondary.color)
                        .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: w * 0.24, height: w * 0.24)
                        .position(x: w * 0.24, y: h * 0.74)

                    Capsule()
                        .fill(CalmColors.accentSage.color)
                        .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                        .frame(width: w * 0.48, height: h * 0.16)
                        .position(x: w * 0.56, y: h * 0.56)
                }

            case .oakStump:
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(CalmColors.accentOchre.color)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                        )
                        .frame(width: w * 0.58, height: h * 0.42)
                        .position(x: w * 0.46, y: h * 0.72)

                    Ellipse()
                        .fill(CalmColors.accentOchreTint.color)
                        .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: w * 0.58, height: h * 0.18)
                        .position(x: w * 0.46, y: h * 0.52)

                    // Tiny painted acorn beside stump
                    VStack(spacing: -3) {
                        Capsule()
                            .fill(CalmColors.accentTerracotta.color)
                            .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 1.6))
                            .frame(width: 14, height: 7)
                        Circle()
                            .fill(CalmColors.accentOchre.color)
                            .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.6))
                            .frame(width: 12, height: 12)
                    }
                    .position(x: w * 0.80, y: h * 0.78)
                }

            case .cloverMeadow:
                ZStack {
                    Ellipse()
                        .fill(CalmColors.accentSage.color)
                        .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: w * 0.84, height: h * 0.34)
                        .position(x: w * 0.50, y: h * 0.80)

                    // Soft three-leaf clover cluster
                    HStack(spacing: 2) {
                        Circle().fill(CalmColors.accentSage.color).overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8)).frame(width: 14, height: 14)
                        Circle().fill(CalmColors.accentOchreTint.color).overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8)).frame(width: 12, height: 12).offset(y: -8)
                        Circle().fill(CalmColors.accentSage.color).overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8)).frame(width: 14, height: 14)
                    }
                    .position(x: w * 0.50, y: h * 0.62)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
