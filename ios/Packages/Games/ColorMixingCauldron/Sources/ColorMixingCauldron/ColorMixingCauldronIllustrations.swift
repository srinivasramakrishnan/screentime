import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork

/// Single iconic matte storybook cauldron (`surfaceSubtle` body, `2.5pt` `inkPrimary` outline,
/// gentle curved handles) filled with a calm two-tone swirl of `accentSage` and `accentOchre`,
/// with two small resting paint droplets (`accentOchre` + `accentDustySky`) beside its base.
struct ColorCauldronTileArtwork: View {
    var body: some View {
        ZStack {
            // Calm two-tone liquid swirl peeking inside the cauldron rim
            Ellipse()
                .fill(CalmColors.accentSage.color)
                .frame(width: 58, height: 18)
                .overlay(
                    SwirlRibbonShape()
                        .fill(CalmColors.accentOchre.color.opacity(0.85))
                        .clipShape(Ellipse())
                )
                .overlay(
                    Ellipse()
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                )
                .offset(y: -14)

            // Storybook cauldron body & handles
            StorybookCauldronBodyShape()
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    StorybookCauldronBodyShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
                .frame(width: 78, height: 52)
                .offset(y: 6)

            // Flared rolled rim
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                )
                .frame(width: 68, height: 10)
                .offset(y: -14)

            // Two small resting paint droplets beside the cauldron base
            OrganicPaintBlobShape(variant: .yellow)
                .fill(CalmColors.accentOchre.color)
                .overlay(
                    OrganicPaintBlobShape(variant: .yellow)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.0)
                )
                .frame(width: 18, height: 16)
                .offset(x: -36, y: 24)

            OrganicPaintBlobShape(variant: .blue)
                .fill(CalmColors.accentDustySky.color)
                .overlay(
                    OrganicPaintBlobShape(variant: .blue)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.0)
                )
                .frame(width: 16, height: 15)
                .offset(x: 37, y: 25)
        }
        .frame(width: 100, height: 84)
        .accessibilityHidden(true)
    }
}

// MARK: - Storybook Cauldron View

struct StorybookCauldronView: View {
    let liquidColor: Color
    let secondarySwirlColor: Color?
    let hasLiquid: Bool
    let isSwirling: Bool
    let swirlBubblesVisible: Bool
    let isStirring: Bool
    let isDiscoverySettling: Bool
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            // Resting wooden ladle handle peeking from the trailing side
            WoodenLadleShape()
                .fill(CalmColors.accentOchre.color)
                .overlay(
                    WoodenLadleShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
                .frame(width: 64, height: 48)
                .offset(x: 28, y: -38)
                .rotationEffect(
                    .degrees(!reduceMotion && (isStirring || isSwirling) ? -14 : 0),
                    anchor: .bottomLeading
                )
                .animation(
                    CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                    value: isStirring
                )

            // Recessed oval liquid surface inside the rim
            Ellipse()
                .fill(hasLiquid ? liquidColor : CalmColors.surfaceSubtle.color)
                .overlay {
                    if let secondarySwirlColor, hasLiquid {
                        SwirlRibbonShape()
                            .fill(secondarySwirlColor.opacity(0.65))
                            .rotationEffect(.degrees(!reduceMotion && isSwirling ? 180 : 0))
                            .clipShape(Ellipse())
                            .animation(
                                reduceMotion
                                    ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                                    : .easeInOut(duration: 0.45),
                                value: isSwirling
                            )
                    }
                }
                .overlay(
                    Ellipse()
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                )
                .frame(width: 112, height: 32)
                .offset(y: -34)

            // Cauldron ceramic body + side ear-handles + flat foot
            StorybookCauldronBodyShape()
                .fill(CalmColors.surfaceTile.color)
                .overlay(
                    StorybookCauldronBodyShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
                .frame(width: 152, height: 92)
                .offset(y: 12)

            // Flared rolled rim
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                )
                .frame(width: 128, height: 14)
                .offset(y: -28)

            // Subtle matte ceramic band highlight
            Capsule(style: .continuous)
                .fill(CalmColors.surfaceSubtle.color.opacity(0.65))
                .frame(width: 44, height: 8)
                .offset(x: -22, y: 12)

            // 3 calm matte bubbles lifted ONLY during active swirl (zero idle loops)
            if swirlBubblesVisible && !reduceMotion {
                HStack(spacing: 14) {
                    Circle()
                        .fill(CalmColors.surfaceTile.color)
                        .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: 12, height: 12)
                        .offset(y: -4)

                    Circle()
                        .fill(CalmColors.surfaceTile.color)
                        .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: 15, height: 15)
                        .offset(y: -14)

                    Circle()
                        .fill(CalmColors.surfaceTile.color)
                        .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                        .frame(width: 11, height: 11)
                        .offset(y: -6)
                }
                .offset(y: -58)
                .transition(.opacity)
            }
        }
        .scaleEffect(!reduceMotion && isDiscoverySettling ? 1.04 : 1.0)
        .animation(
            CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
            value: isDiscoverySettling
        )
    }
}

private struct StorybookCauldronBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        // Left ear handle
        path.move(to: CGPoint(x: w * 0.16, y: h * 0.22))
        path.addCurve(
            to: CGPoint(x: w * 0.13, y: h * 0.46),
            control1: CGPoint(x: w * 0.02, y: h * 0.18),
            control2: CGPoint(x: w * 0.02, y: h * 0.48)
        )

        // Right ear handle
        path.move(to: CGPoint(x: w * 0.84, y: h * 0.22))
        path.addCurve(
            to: CGPoint(x: w * 0.87, y: h * 0.46),
            control1: CGPoint(x: w * 0.98, y: h * 0.18),
            control2: CGPoint(x: w * 0.98, y: h * 0.48)
        )

        // Main rounded pot belly + flat ceramic foot as a single continuous closed subpath
        path.move(to: CGPoint(x: w * 0.16, y: h * 0.08))
        path.addCurve(
            to: CGPoint(x: w * 0.26, y: h * 0.86),
            control1: CGPoint(x: w * 0.08, y: h * 0.44),
            control2: CGPoint(x: w * 0.14, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.24, y: h * 0.96),
            control1: CGPoint(x: w * 0.22, y: h * 0.88),
            control2: CGPoint(x: w * 0.22, y: h * 0.96)
        )
        path.addLine(to: CGPoint(x: w * 0.76, y: h * 0.96))
        path.addCurve(
            to: CGPoint(x: w * 0.74, y: h * 0.86),
            control1: CGPoint(x: w * 0.78, y: h * 0.96),
            control2: CGPoint(x: w * 0.78, y: h * 0.88)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.84, y: h * 0.08),
            control1: CGPoint(x: w * 0.86, y: h * 0.78),
            control2: CGPoint(x: w * 0.92, y: h * 0.44)
        )
        path.closeSubpath()
        return path
    }
}

private struct SwirlRibbonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.12, y: h * 0.55))
        path.addCurve(
            to: CGPoint(x: w * 0.88, y: h * 0.45),
            control1: CGPoint(x: w * 0.36, y: h * 0.15),
            control2: CGPoint(x: w * 0.64, y: h * 0.85)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.12, y: h * 0.55),
            control1: CGPoint(x: w * 0.64, y: h * 0.95),
            control2: CGPoint(x: w * 0.36, y: h * 0.35)
        )
        return path
    }
}

private struct WoodenLadleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.14, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.16))
        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.24),
            control1: CGPoint(x: w * 0.84, y: h * 0.10),
            control2: CGPoint(x: w * 0.96, y: h * 0.16)
        )
        path.addLine(to: CGPoint(x: w * 0.26, y: h * 0.96))
        path.closeSubpath()
        return path
    }
}

// MARK: - Primary Paint Blob View

struct PrimaryPaintBlobView: View {
    let paint: PrimaryPaintColor
    let size: CGFloat

    var body: some View {
        ZStack {
            OrganicPaintBlobShape(variant: paint)
                .fill(paint.token.color)
                .overlay(
                    OrganicPaintBlobShape(variant: paint)
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )

            // Tiny matte cream highlight crescent (zero glossy specular)
            BlobCrescentHighlightShape()
                .fill(CalmColors.surfaceTile.color.opacity(0.35))
                .frame(width: size * 0.32, height: size * 0.22)
                .offset(x: -size * 0.14, y: -size * 0.14)
        }
        .frame(width: size, height: size * 0.92)
    }
}

struct OrganicPaintBlobShape: Shape {
    let variant: PrimaryPaintColor

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        switch variant {
        case .red:
            path.move(to: CGPoint(x: w * 0.50, y: h * 0.08))
            path.addCurve(
                to: CGPoint(x: w * 0.92, y: h * 0.56),
                control1: CGPoint(x: w * 0.78, y: h * 0.06),
                control2: CGPoint(x: w * 0.96, y: h * 0.32)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.48, y: h * 0.92),
                control1: CGPoint(x: w * 0.90, y: h * 0.82),
                control2: CGPoint(x: w * 0.70, y: h * 0.94)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.08, y: h * 0.52),
                control1: CGPoint(x: w * 0.24, y: h * 0.90),
                control2: CGPoint(x: w * 0.06, y: h * 0.74)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.50, y: h * 0.08),
                control1: CGPoint(x: w * 0.10, y: h * 0.26),
                control2: CGPoint(x: w * 0.28, y: h * 0.10)
            )
        case .yellow:
            path.move(to: CGPoint(x: w * 0.44, y: h * 0.10))
            path.addCurve(
                to: CGPoint(x: w * 0.92, y: h * 0.48),
                control1: CGPoint(x: w * 0.72, y: h * 0.06),
                control2: CGPoint(x: w * 0.94, y: h * 0.24)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.56, y: h * 0.92),
                control1: CGPoint(x: w * 0.90, y: h * 0.76),
                control2: CGPoint(x: w * 0.78, y: h * 0.92)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.08, y: h * 0.56),
                control1: CGPoint(x: w * 0.28, y: h * 0.94),
                control2: CGPoint(x: w * 0.08, y: h * 0.80)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.44, y: h * 0.10),
                control1: CGPoint(x: w * 0.08, y: h * 0.30),
                control2: CGPoint(x: CGPoint.zero.x + w * 0.22, y: h * 0.12)
            )
        case .blue:
            path.move(to: CGPoint(x: w * 0.54, y: h * 0.08))
            path.addCurve(
                to: CGPoint(x: w * 0.92, y: h * 0.54),
                control1: CGPoint(x: w * 0.80, y: h * 0.12),
                control2: CGPoint(x: w * 0.94, y: h * 0.30)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.46, y: h * 0.92),
                control1: CGPoint(x: w * 0.90, y: h * 0.80),
                control2: CGPoint(x: w * 0.68, y: h * 0.94)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.08, y: h * 0.48),
                control1: CGPoint(x: w * 0.20, y: h * 0.90),
                control2: CGPoint(x: w * 0.06, y: h * 0.70)
            )
            path.addCurve(
                to: CGPoint(x: w * 0.54, y: h * 0.08),
                control1: CGPoint(x: w * 0.10, y: h * 0.22),
                control2: CGPoint(x: w * 0.32, y: h * 0.06)
            )
        }
        path.closeSubpath()
        return path
    }
}

private struct BlobCrescentHighlightShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.12, y: h * 0.80))
        path.addCurve(
            to: CGPoint(x: w * 0.88, y: h * 0.22),
            control1: CGPoint(x: w * 0.22, y: h * 0.24),
            control2: CGPoint(x: w * 0.55, y: h * 0.10)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.12, y: h * 0.80),
            control1: CGPoint(x: w * 0.64, y: h * 0.36),
            control2: CGPoint(x: w * 0.34, y: h * 0.48)
        )
        return path
    }
}

// MARK: - Water-Cup Rinse Button Artwork

struct WaterCupRinseView: View {
    let isHighlighted: Bool
    let hasLiquid: Bool
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(CalmColors.accentDustySkyTint.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(
                            isHighlighted ? CalmColors.inkPrimary.color : CalmColors.borderHairline.color,
                            lineWidth: isHighlighted ? 2.5 : 1.5
                        )
                )

            ZStack {
                // Tilted ceramic/wooden cup
                WaterCupShape()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        WaterCupShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                            )
                    )
                    .frame(width: size * 0.46, height: size * 0.44)
                    .rotationEffect(.degrees(-24))
                    .offset(x: 4, y: -4)

                // Single clean water droplet arc
                WaterDropletShape()
                    .fill(CalmColors.accentDustySky.color)
                    .overlay(
                        WaterDropletShape()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                    )
                    .frame(width: size * 0.22, height: size * 0.28)
                    .offset(x: -size * 0.18, y: size * 0.14)
            }
        }
        .frame(width: size, height: size)
        .opacity(hasLiquid ? 1.0 : 0.35)
    }
}

private struct WaterCupShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.12, y: h * 0.16))
        path.addLine(to: CGPoint(x: w * 0.88, y: h * 0.16))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.88))
        path.addCurve(
            to: CGPoint(x: w * 0.22, y: h * 0.88),
            control1: CGPoint(x: w * 0.66, y: h * 0.96),
            control2: CGPoint(x: w * 0.34, y: h * 0.96)
        )
        path.closeSubpath()
        return path
    }
}

private struct WaterDropletShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.06))
        path.addCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.66),
            control1: CGPoint(x: w * 0.76, y: h * 0.34),
            control2: CGPoint(x: w * 0.90, y: h * 0.50)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.66),
            control1: CGPoint(x: w * 0.90, y: h * 0.92),
            control2: CGPoint(x: w * 0.10, y: h * 0.92)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.06),
            control1: CGPoint(x: w * 0.10, y: h * 0.50),
            control2: CGPoint(x: w * 0.24, y: h * 0.34)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Target Color Swatch Medallion

struct TargetSwatchMedallionView: View {
    let targetColor: SecondaryPaintColor
    let isPulsing: Bool
    let reduceMotion: Bool

    var body: some View {
        Circle()
            .fill(targetColor.token.color)
            .overlay(
                Circle()
                    .stroke(CalmColors.inkPrimary.color, lineWidth: 2.0)
            )
            .frame(width: 32, height: 32)
            .scaleEffect(!reduceMotion && isPulsing ? 1.12 : 1.0)
            .animation(
                CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
                value: isPulsing
            )
    }
}

// MARK: - Six Waiting Storybook Friends (1-Second Silhouette Standard)

struct WaitingFriendView: View {
    let friend: WaitingFriendKind
    let targetColor: SecondaryPaintColor
    let isPainted: Bool
    let isNodding: Bool
    let reduceMotion: Bool
    let size: CGFloat

    private var fillColor: Color {
        isPainted ? targetColor.token.color : CalmColors.surfaceTile.color
    }

    var body: some View {
        ZStack {
            // Cozy warm halo for painted Storybook Pumpkin
            if friend == .storybookPumpkin && isPainted {
                Circle()
                    .fill(CalmColors.accentOchreTint.color.opacity(0.85))
                    .frame(width: size * 1.14, height: size * 1.14)
            }

            switch friend {
            case .pondFrog:
                pondFrogView
            case .storybookPumpkin:
                storybookPumpkinView
            case .gardenButterfly:
                gardenButterflyView
            case .gardenTurtle:
                gardenTurtleView
            case .cozyFoxCub:
                cozyFoxCubView
            case .sleepyBarnOwl:
                sleepyBarnOwlView
            }
        }
        .frame(width: size, height: size)
        .offset(y: (!reduceMotion && friend == .pondFrog && isPainted && isNodding) ? -10 : 0)
        .rotationEffect(
            .degrees(!reduceMotion && isNodding ? -4 : 0),
            anchor: .bottom
        )
        .animation(
            CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion),
            value: isPainted
        )
        .animation(
            CalmMotion.objectTransitionAnimation(reduceMotion: reduceMotion),
            value: isNodding
        )
    }

    private var pondFrogView: some View {
        ZStack {
            PondFrogSilhouette()
                .fill(fillColor)
                .overlay(
                    PondFrogSilhouette()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )

            // Eyes
            HStack(spacing: size * 0.24) {
                friendEye(happy: isPainted)
                friendEye(happy: isPainted)
            }
            .offset(y: -size * 0.26)

            // Soft smile
            FrogSmileShape()
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                .frame(width: size * 0.28, height: size * 0.08)
                .offset(y: -size * 0.08)
        }
    }

    private var storybookPumpkinView: some View {
        ZStack {
            // Curly stem + leaf
            PumpkinStemLeafShape()
                .fill(isPainted ? CalmColors.accentSage.color : CalmColors.surfaceSubtle.color)
                .overlay(
                    PumpkinStemLeafShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
                .frame(width: size * 0.34, height: size * 0.26)
                .offset(x: size * 0.05, y: -size * 0.34)

            // Plump 3-lobed gourd body
            PumpkinBodyShape()
                .fill(fillColor)
                .overlay(
                    PumpkinBodyShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
                .frame(width: size * 0.88, height: size * 0.66)
                .offset(y: size * 0.08)

            // Vertical rib lines
            PumpkinRibsShape()
                .stroke(CalmColors.inkPrimary.color.opacity(0.65), lineWidth: 2.0)
                .frame(width: size * 0.50, height: size * 0.58)
                .offset(y: size * 0.08)
        }
    }

    private var gardenButterflyView: some View {
        ZStack {
            ButterflyWingsShape()
                .fill(fillColor)
                .overlay(
                    ButterflyWingsShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
                .scaleEffect(x: isPainted ? 1.05 : 0.96, y: 1.0)

            // Thorax & antennae
            ButterflyBodyAntennaeShape()
                .fill(CalmColors.surfaceSubtle.color)
                .overlay(
                    ButterflyBodyAntennaeShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
        }
    }

    private var gardenTurtleView: some View {
        ZStack {
            // Stubby legs seated cleanly behind the shell
            HStack(spacing: size * 0.20) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(fillColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: size * 0.14, height: size * 0.22)

                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(fillColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: size * 0.14, height: size * 0.22)
            }
            .offset(x: -size * 0.09, y: size * 0.24)

            TurtleSilhouetteShape()
                .fill(fillColor)
                .overlay(
                    TurtleSilhouetteShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )

            // Geometric scute ridge lines on shell
            TurtleScuteLinesShape()
                .stroke(CalmColors.inkPrimary.color.opacity(0.70), lineWidth: 2.0)

            // Friendly eye on head
            friendEye(happy: isPainted)
                .offset(x: size * 0.30, y: -size * 0.06)
        }
    }

    private var cozyFoxCubView: some View {
        ZStack {
            FoxCubSilhouetteShape()
                .fill(fillColor)
                .overlay(
                    FoxCubSilhouetteShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )

            // Cream tail tip & cheek accent
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                .frame(width: size * 0.16, height: size * 0.16)
                .offset(x: size * 0.32, y: size * 0.16)

            // Eyes + nose
            HStack(spacing: size * 0.16) {
                friendEye(happy: isPainted)
                friendEye(happy: isPainted)
            }
            .offset(x: -size * 0.06, y: -size * 0.14)

            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 6, height: 6)
                .offset(x: -size * 0.06, y: -size * 0.03)
        }
    }

    private var sleepyBarnOwlView: some View {
        ZStack {
            BarnOwlSilhouetteShape()
                .fill(fillColor)
                .overlay(
                    BarnOwlSilhouetteShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )

            // Heart-shaped facial disc
            OwlFacialDiscShape()
                .fill(CalmColors.surfaceTile.color)
                .overlay(OwlFacialDiscShape().stroke(CalmColors.inkPrimary.color, lineWidth: 2.0))
                .frame(width: size * 0.46, height: size * 0.32)
                .offset(y: -size * 0.14)

            HStack(spacing: size * 0.16) {
                friendEye(happy: isPainted)
                friendEye(happy: isPainted)
            }
            .offset(y: -size * 0.16)

            // Small curved beak
            OwlBeakShape()
                .fill(CalmColors.accentOchre.color)
                .overlay(OwlBeakShape().stroke(CalmColors.inkPrimary.color, lineWidth: 1.8))
                .frame(width: 10, height: 10)
                .offset(y: -size * 0.06)
        }
    }

    @ViewBuilder
    private func friendEye(happy: Bool) -> some View {
        if happy {
            HappyCurvedEyeShape()
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                .frame(width: 10, height: 6)
        } else {
            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 6, height: 6)
        }
    }
}

// MARK: - Friend Silhouette Paths

private struct PondFrogSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        // Rounded body + raised brow-eye domes + tucked hind legs
        path.move(to: CGPoint(x: w * 0.22, y: h * 0.84))
        path.addCurve(
            to: CGPoint(x: w * 0.14, y: h * 0.56),
            control1: CGPoint(x: w * 0.08, y: h * 0.82),
            control2: CGPoint(x: w * 0.06, y: h * 0.64)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.28, y: h * 0.22),
            control1: CGPoint(x: w * 0.18, y: h * 0.42),
            control2: CGPoint(x: w * 0.20, y: h * 0.26)
        )
        // Left eye dome
        path.addArc(
            center: CGPoint(x: w * 0.36, y: h * 0.22),
            radius: w * 0.10,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        // Brow bridge
        path.addLine(to: CGPoint(x: w * 0.54, y: h * 0.22))
        // Right eye dome
        path.addArc(
            center: CGPoint(x: w * 0.64, y: h * 0.22),
            radius: w * 0.10,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addCurve(
            to: CGPoint(x: w * 0.86, y: h * 0.56),
            control1: CGPoint(x: w * 0.80, y: h * 0.26),
            control2: CGPoint(x: w * 0.82, y: h * 0.42)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.78, y: h * 0.84),
            control1: CGPoint(x: w * 0.94, y: h * 0.64),
            control2: CGPoint(x: w * 0.92, y: h * 0.82)
        )
        path.addLine(to: CGPoint(x: w * 0.22, y: h * 0.84))
        path.closeSubpath()
        return path
    }
}

private struct FrogSmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

private struct PumpkinBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.08))
        path.addCurve(
            to: CGPoint(x: w * 0.95, y: h * 0.50),
            control1: CGPoint(x: w * 0.82, y: h * 0.04),
            control2: CGPoint(x: w * 0.96, y: h * 0.24)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.94),
            control1: CGPoint(x: w * 0.94, y: h * 0.80),
            control2: CGPoint(x: w * 0.76, y: h * 0.96)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.05, y: h * 0.50),
            control1: CGPoint(x: w * 0.24, y: h * 0.96),
            control2: CGPoint(x: w * 0.06, y: h * 0.80)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.08),
            control1: CGPoint(x: w * 0.04, y: h * 0.24),
            control2: CGPoint(x: w * 0.18, y: h * 0.04)
        )
        path.closeSubpath()
        return path
    }
}

private struct PumpkinRibsShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.28, y: h * 0.06))
        path.addCurve(
            to: CGPoint(x: w * 0.28, y: h * 0.94),
            control1: CGPoint(x: w * 0.12, y: h * 0.34),
            control2: CGPoint(x: w * 0.12, y: h * 0.66)
        )
        path.move(to: CGPoint(x: w * 0.72, y: h * 0.06))
        path.addCurve(
            to: CGPoint(x: w * 0.72, y: h * 0.94),
            control1: CGPoint(x: w * 0.88, y: h * 0.34),
            control2: CGPoint(x: w * 0.88, y: h * 0.66)
        )
        return path
    }
}

private struct PumpkinStemLeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        // Curved stem
        path.move(to: CGPoint(x: w * 0.38, y: h * 0.95))
        path.addCurve(
            to: CGPoint(x: w * 0.52, y: h * 0.14),
            control1: CGPoint(x: w * 0.36, y: h * 0.52),
            control2: CGPoint(x: w * 0.42, y: h * 0.24)
        )
        path.addLine(to: CGPoint(x: w * 0.66, y: h * 0.22))
        path.addCurve(
            to: CGPoint(x: w * 0.56, y: h * 0.95),
            control1: CGPoint(x: w * 0.58, y: h * 0.44),
            control2: CGPoint(x: w * 0.56, y: h * 0.70)
        )
        path.closeSubpath()

        // Curled tendril leaf
        path.move(to: CGPoint(x: w * 0.58, y: h * 0.58))
        path.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.48),
            control1: CGPoint(x: w * 0.72, y: h * 0.34),
            control2: CGPoint(x: w * 0.92, y: h * 0.36)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.58, y: h * 0.58),
            control1: CGPoint(x: w * 0.88, y: h * 0.70),
            control2: CGPoint(x: w * 0.70, y: h * 0.68)
        )
        return path
    }
}

private struct ButterflyWingsShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        // Left upper & lower wing
        path.move(to: CGPoint(x: w * 0.48, y: h * 0.46))
        path.addCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.26),
            control1: CGPoint(x: w * 0.30, y: h * 0.14),
            control2: CGPoint(x: w * 0.06, y: h * 0.12)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.24, y: h * 0.58),
            control1: CGPoint(x: w * 0.06, y: h * 0.42),
            control2: CGPoint(x: w * 0.14, y: h * 0.52)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.18, y: h * 0.82),
            control1: CGPoint(x: w * 0.10, y: h * 0.66),
            control2: CGPoint(x: w * 0.10, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.48, y: h * 0.66),
            control1: CGPoint(x: w * 0.32, y: h * 0.88),
            control2: CGPoint(x: w * 0.44, y: h * 0.78)
        )

        // Right upper & lower wing
        path.move(to: CGPoint(x: w * 0.52, y: h * 0.46))
        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.26),
            control1: CGPoint(x: w * 0.70, y: h * 0.14),
            control2: CGPoint(x: w * 0.94, y: h * 0.12)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.76, y: h * 0.58),
            control1: CGPoint(x: w * 0.94, y: h * 0.42),
            control2: CGPoint(x: w * 0.86, y: h * 0.52)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.82, y: h * 0.82),
            control1: CGPoint(x: w * 0.90, y: h * 0.66),
            control2: CGPoint(x: w * 0.90, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.52, y: h * 0.66),
            control1: CGPoint(x: w * 0.68, y: h * 0.88),
            control2: CGPoint(x: w * 0.56, y: h * 0.78)
        )
        return path
    }
}

private struct ButterflyBodyAntennaeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.addRoundedRect(
            in: CGRect(x: w * 0.45, y: h * 0.30, width: w * 0.10, height: h * 0.50),
            cornerSize: CGSize(width: w * 0.05, height: w * 0.05)
        )
        // Left antenna
        path.move(to: CGPoint(x: w * 0.48, y: h * 0.32))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.34, y: h * 0.14),
            control: CGPoint(x: w * 0.42, y: h * 0.16)
        )
        // Right antenna
        path.move(to: CGPoint(x: w * 0.52, y: h * 0.32))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.66, y: h * 0.14),
            control: CGPoint(x: w * 0.58, y: h * 0.16)
        )
        return path
    }
}

private struct TurtleSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        // Domed shell -> extended head -> belly as one continuous closed subpath
        path.move(to: CGPoint(x: w * 0.12, y: h * 0.64))
        path.addCurve(
            to: CGPoint(x: w * 0.70, y: h * 0.64),
            control1: CGPoint(x: w * 0.16, y: h * 0.18),
            control2: CGPoint(x: w * 0.66, y: h * 0.18)
        )
        // Friendly extended head
        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.54),
            control1: CGPoint(x: w * 0.78, y: h * 0.42),
            control2: CGPoint(x: w * 0.92, y: h * 0.44)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.70, y: h * 0.68),
            control1: CGPoint(x: w * 0.92, y: h * 0.66),
            control2: CGPoint(x: w * 0.78, y: h * 0.68)
        )
        path.addLine(to: CGPoint(x: w * 0.12, y: h * 0.64))
        path.closeSubpath()
        return path
    }
}

private struct TurtleScuteLinesShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.30, y: h * 0.34))
        path.addLine(to: CGPoint(x: w * 0.30, y: h * 0.62))
        path.move(to: CGPoint(x: w * 0.52, y: h * 0.34))
        path.addLine(to: CGPoint(x: w * 0.52, y: h * 0.62))
        path.move(to: CGPoint(x: w * 0.20, y: h * 0.48))
        path.addLine(to: CGPoint(x: w * 0.62, y: h * 0.48))
        return path
    }
}

private struct FoxCubSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        // Seated fox cub with pointed ears and curled fluffy tail
        path.move(to: CGPoint(x: w * 0.16, y: h * 0.86))
        path.addCurve(
            to: CGPoint(x: w * 0.20, y: h * 0.48),
            control1: CGPoint(x: w * 0.14, y: h * 0.70),
            control2: CGPoint(x: w * 0.14, y: h * 0.56)
        )
        // Left ear
        path.addLine(to: CGPoint(x: w * 0.22, y: h * 0.14))
        path.addLine(to: CGPoint(x: w * 0.36, y: h * 0.28))
        // Crown
        path.addLine(to: CGPoint(x: w * 0.50, y: h * 0.28))
        // Right ear
        path.addLine(to: CGPoint(x: w * 0.64, y: h * 0.14))
        path.addLine(to: CGPoint(x: w * 0.66, y: h * 0.44))
        // Back & curled tail
        path.addCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.66),
            control1: CGPoint(x: w * 0.78, y: h * 0.54),
            control2: CGPoint(x: w * 0.92, y: h * 0.52)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.64, y: h * 0.86),
            control1: CGPoint(x: w * 0.88, y: h * 0.84),
            control2: CGPoint(x: w * 0.76, y: h * 0.86)
        )
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.86))
        path.closeSubpath()
        return path
    }
}

private struct BarnOwlSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        // Rounded feathered body + two ear tufts
        path.move(to: CGPoint(x: w * 0.24, y: h * 0.88))
        path.addCurve(
            to: CGPoint(x: w * 0.24, y: h * 0.26),
            control1: CGPoint(x: w * 0.12, y: h * 0.66),
            control2: CGPoint(x: w * 0.14, y: h * 0.40)
        )
        path.addLine(to: CGPoint(x: w * 0.28, y: h * 0.12))
        path.addLine(to: CGPoint(x: w * 0.40, y: h * 0.20))
        path.addLine(to: CGPoint(x: w * 0.60, y: h * 0.20))
        path.addLine(to: CGPoint(x: w * 0.72, y: h * 0.12))
        path.addLine(to: CGPoint(x: w * 0.76, y: h * 0.26))
        path.addCurve(
            to: CGPoint(x: w * 0.76, y: h * 0.88),
            control1: CGPoint(x: w * 0.86, y: h * 0.40),
            control2: CGPoint(x: w * 0.88, y: h * 0.66)
        )
        path.closeSubpath()
        return path
    }
}

private struct OwlFacialDiscShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.24))
        path.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.44),
            control1: CGPoint(x: w * 0.68, y: h * 0.04),
            control2: CGPoint(x: w * 0.98, y: h * 0.12)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.96),
            control1: CGPoint(x: w * 0.94, y: h * 0.78),
            control2: CGPoint(x: w * 0.68, y: h * 0.92)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.44),
            control1: CGPoint(x: w * 0.32, y: h * 0.92),
            control2: CGPoint(x: w * 0.06, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.24),
            control1: CGPoint(x: w * 0.02, y: h * 0.12),
            control2: CGPoint(x: w * 0.32, y: h * 0.04)
        )
        path.closeSubpath()
        return path
    }
}

private struct OwlBeakShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct HappyCurvedEyeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        return path
    }
}
