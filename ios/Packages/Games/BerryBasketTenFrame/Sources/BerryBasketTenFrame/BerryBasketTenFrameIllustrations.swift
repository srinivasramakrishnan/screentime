import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork

/// Single iconic carved-wood berry basket holding three plump storybook strawberries
/// (warm terracotta bodies with uniform 2.5pt inkPrimary outline, sage calyx caps, ochre seeds).
/// Centered cleanly with generous inset for Daylight Calm and Dim Airplane Cabin modes.
struct BerryBasketTileArtwork: View {
    var body: some View {
        ZStack {
            // Soft sage leaf accents peeking behind the basket rim
            HStack(spacing: 34) {
                LeafPillowShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        LeafPillowShape()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                    )
                    .frame(width: 24, height: 14)
                    .rotationEffect(.degrees(-22))

                LeafPillowShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        LeafPillowShape()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.2)
                    )
                    .frame(width: 24, height: 14)
                    .rotationEffect(.degrees(22))
            }
            .offset(y: -14)

            // Three plump storybook strawberries nestled in the basket
            ZStack {
                StorybookStrawberryView(strokeWidth: 2.3)
                    .frame(width: 28, height: 32)
                    .rotationEffect(.degrees(-14))
                    .offset(x: -22, y: -12)

                StorybookStrawberryView(strokeWidth: 2.3)
                    .frame(width: 28, height: 32)
                    .rotationEffect(.degrees(14))
                    .offset(x: 22, y: -12)

                StorybookStrawberryView(strokeWidth: 2.5)
                    .frame(width: 32, height: 36)
                    .offset(x: 0, y: -17)
            }

            // Carved wooden berry basket body
            WoodenBasketShape()
                .fill(CalmColors.accentOchre.color)
                .overlay(
                    WoodenBasketShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
                .frame(width: 78, height: 36)
                .offset(y: 12)

            // Carved wooden rim bar
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(CalmColors.accentOchreTint.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                )
                .frame(width: 86, height: 11)
                .offset(y: -4)

            // Subtle woven wood-grain slats
            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(CalmColors.inkSecondary.color.opacity(0.32))
                        .frame(width: 3, height: 18)
                }
            }
            .offset(y: 14)
        }
        .frame(width: 100, height: 84)
        .accessibilityHidden(true)
    }
}

private struct WoodenBasketShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.04, y: h * 0.06))
        path.addLine(to: CGPoint(x: w * 0.96, y: h * 0.06))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.84, y: h * 0.96),
            control: CGPoint(x: w * 0.95, y: h * 0.80)
        )
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.96))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.06),
            control: CGPoint(x: w * 0.05, y: h * 0.80)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Wild Strawberry & Carved Imprint

/// Plump rounded heart/teardrop strawberry with 5-point sage calyx crown, stem, and matte seeds.
struct StorybookStrawberryView: View {
    var strokeWidth: CGFloat = 2.5

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Heart/teardrop berry body
                StrawberryBodyShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        StrawberryBodyShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)
                            )
                    )

                // 5 matte ovoid seeds
                Group {
                    seedDot(x: w * 0.34, y: h * 0.44, w: w)
                    seedDot(x: w * 0.66, y: h * 0.44, w: w)
                    seedDot(x: w * 0.50, y: h * 0.56, w: w)
                    seedDot(x: w * 0.38, y: h * 0.69, w: w)
                    seedDot(x: w * 0.62, y: h * 0.69, w: w)
                    seedDot(x: w * 0.50, y: h * 0.81, w: w)
                }

                // Short stem
                Path { path in
                    path.move(to: CGPoint(x: w * 0.50, y: h * 0.18))
                    path.addQuadCurve(
                        to: CGPoint(x: w * 0.54, y: h * 0.04),
                        control: CGPoint(x: w * 0.50, y: h * 0.08)
                    )
                }
                .stroke(
                    CalmColors.inkPrimary.color,
                    style: StrokeStyle(lineWidth: max(2.0, strokeWidth * 0.88), lineCap: .round)
                )

                // 5-point rounded leafy calyx crown
                StrawberryCalyxShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        StrawberryCalyxShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: max(1.8, strokeWidth * 0.82), lineCap: .round, lineJoin: .round)
                            )
                    )
            }
        }
        .accessibilityHidden(true)
    }

    private func seedDot(x: CGFloat, y: CGFloat, w: CGFloat) -> some View {
        let seedW = max(2.4, w * 0.08)
        let seedH = max(3.6, w * 0.12)
        return Capsule()
            .fill(CalmColors.illustrationCream)
            .frame(width: seedW, height: seedH)
            .position(x: x, y: y)
    }
}

/// Subtle 32% opacity carved strawberry imprint for active empty wooden bowls.
struct CarvedBerryImprintView: View {
    var body: some View {
        ZStack {
            StrawberryBodyShape()
                .fill(CalmColors.inkSecondary.color.opacity(0.24))
            StrawberryBodyShape()
                .stroke(
                    CalmColors.inkSecondary.color.opacity(0.32),
                    style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round)
                )
            StrawberryCalyxShape()
                .fill(CalmColors.inkSecondary.color.opacity(0.28))
        }
        .accessibilityHidden(true)
    }
}

struct StrawberryBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Rounded heart-teardrop berry starting at top center cleft
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.22))
        // Right shoulder -> plump cheek -> rounded tip
        path.addCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.44),
            control1: CGPoint(x: w * 0.72, y: h * 0.16),
            control2: CGPoint(x: w * 0.94, y: h * 0.28)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.95),
            control1: CGPoint(x: w * 0.86, y: h * 0.68),
            control2: CGPoint(x: w * 0.68, y: h * 0.94)
        )
        // Rounded tip -> left cheek -> left shoulder
        path.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.44),
            control1: CGPoint(x: w * 0.32, y: h * 0.94),
            control2: CGPoint(x: w * 0.14, y: h * 0.68)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.22),
            control1: CGPoint(x: w * 0.06, y: h * 0.28),
            control2: CGPoint(x: w * 0.28, y: h * 0.16)
        )
        path.closeSubpath()
        return path
    }
}

struct StrawberryCalyxShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.14))
        // Right upper sepal
        path.addQuadCurve(to: CGPoint(x: w * 0.80, y: h * 0.25), control: CGPoint(x: w * 0.72, y: h * 0.12))
        path.addQuadCurve(to: CGPoint(x: w * 0.64, y: h * 0.30), control: CGPoint(x: w * 0.72, y: h * 0.30))
        // Right inner sepal
        path.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.38), control: CGPoint(x: w * 0.68, y: h * 0.35))
        path.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.31), control: CGPoint(x: w * 0.56, y: h * 0.37))
        // Center dipped sepal
        path.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.38), control: CGPoint(x: w * 0.44, y: h * 0.37))
        path.addQuadCurve(to: CGPoint(x: w * 0.36, y: h * 0.30), control: CGPoint(x: w * 0.32, y: h * 0.35))
        // Left upper sepal
        path.addQuadCurve(to: CGPoint(x: w * 0.20, y: h * 0.25), control: CGPoint(x: w * 0.28, y: h * 0.30))
        path.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.14), control: CGPoint(x: w * 0.28, y: h * 0.12))
        path.closeSubpath()
        return path
    }
}

// MARK: - Matte Storybook Blossom & Leaf Pillow

/// Soft 5-petal matte strawberry blossom (used on the bush and for calm celebration drift petals).
struct StrawberryBlossomView: View {
    var petalColor: Color = CalmColors.surfaceTile.color
    var strokeWidth: CGFloat = 1.6

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let petalSize = size * 0.44
            let orbit = size * 0.24

            ZStack {
                ForEach(0..<5, id: \.self) { index in
                    let angle = (Double(index) * 72.0 - 90.0) * .pi / 180.0
                    Circle()
                        .fill(petalColor)
                        .overlay(
                            Circle()
                                .stroke(CalmColors.inkPrimary.color.opacity(0.65), lineWidth: strokeWidth)
                        )
                        .frame(width: petalSize, height: petalSize)
                        .offset(
                            x: CGFloat(cos(angle)) * orbit,
                            y: CGFloat(sin(angle)) * orbit
                        )
                }

                Circle()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: size * 0.30, height: size * 0.30)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .accessibilityHidden(true)
    }
}

struct LeafPillowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.08, y: h * 0.50))
        path.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.50), control: CGPoint(x: w * 0.50, y: -h * 0.08))
        path.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.50), control: CGPoint(x: w * 0.50, y: h * 1.08))
        path.closeSubpath()
        return path
    }
}

/// Layered 3-cloud organic scalloped woodland foliage silhouette for the strawberry bush.
struct StrawberryBushBackdropView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Main scalloped 3-cloud bush silhouette
                ScallopedBushShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        ScallopedBushShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                            )
                    )

                // Soft interior foliage highlight ridge
                ScallopedBushShape()
                    .fill(CalmColors.accentSageTint.color.opacity(0.28))
                    .scaleEffect(x: 0.86, y: 0.78, anchor: .bottom)
                    .offset(y: -h * 0.04)

                // 3 tiny matte storybook blossoms tucked into the foliage edges
                StrawberryBlossomView(petalColor: CalmColors.surfaceTile.color, strokeWidth: 1.2)
                    .frame(width: 14, height: 14)
                    .position(x: w * 0.14, y: h * 0.24)

                StrawberryBlossomView(petalColor: CalmColors.surfaceTile.color, strokeWidth: 1.2)
                    .frame(width: 12, height: 12)
                    .position(x: w * 0.86, y: h * 0.22)

                StrawberryBlossomView(petalColor: CalmColors.accentTerracottaTint.color, strokeWidth: 1.2)
                    .frame(width: 12, height: 12)
                    .position(x: w * 0.50, y: h * 0.12)
            }
        }
        .accessibilityHidden(true)
    }
}

struct ScallopedBushShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.08, y: h * 0.94))
        // Left lower curve -> left lobe
        path.addCurve(
            to: CGPoint(x: w * 0.20, y: h * 0.24),
            control1: CGPoint(x: -w * 0.02, y: h * 0.74),
            control2: CGPoint(x: w * 0.02, y: h * 0.30)
        )
        // Left lobe -> center crown lobe
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.06),
            control1: CGPoint(x: w * 0.28, y: h * 0.08),
            control2: CGPoint(x: w * 0.40, y: h * 0.06)
        )
        // Center crown lobe -> right lobe
        path.addCurve(
            to: CGPoint(x: w * 0.80, y: h * 0.24),
            control1: CGPoint(x: w * 0.60, y: h * 0.06),
            control2: CGPoint(x: w * 0.72, y: h * 0.08)
        )
        // Right lobe -> right lower curve
        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.94),
            control1: CGPoint(x: w * 0.98, y: h * 0.30),
            control2: CGPoint(x: w * 1.02, y: h * 0.74)
        )
        // Soft rounded ground base
        path.addQuadCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.94),
            control: CGPoint(x: w * 0.50, y: h * 1.00)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Five Self-Contained Painted-Wood Woodland Friends

/// Organic `Path` painted-wood illustrations for Bear, Bunny, Squirrel, Woodland Deer, and Little Fox Cub.
/// Uses strictly `CoreDesignSystem` tokens with uniform 2.5pt `inkPrimary` rounded strokes.
struct WoodlandFriendView: View {
    let friend: BerryWoodlandFriend
    let expression: BerryAnimalExpression
    let isNodding: Bool
    let isEarsPerked: Bool
    let reduceMotion: Bool

    var body: some View {
        Group {
            switch friend {
            case .bear:
                bearIllustration
            case .bunny:
                bunnyIllustration
            case .squirrel:
                squirrelIllustration
            case .deer:
                deerIllustration
            case .foxCub:
                foxCubIllustration
            }
        }
        .rotationEffect(.degrees(isNodding && !reduceMotion ? 5.5 : 0), anchor: .bottom)
        .scaleEffect(isNodding && !reduceMotion ? 1.04 : 1.0, anchor: .bottom)
        .offset(y: isEarsPerked && !reduceMotion ? -3 : 0)
        .animation(CalmMotion.dampedSpringAnimation(reduceMotion: reduceMotion), value: isNodding)
        .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: isEarsPerked)
        .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: expression)
    }

    // MARK: 1. Warm Brown Bear

    private var bearIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Cozy round bear body
                RoundedRectangle(cornerRadius: w * 0.36, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.36, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: w * 0.68, height: h * 0.48)
                    .position(x: w * 0.50, y: h * 0.74)

                // Soft belly patch
                Ellipse()
                    .fill(CalmColors.accentOchreTint.color)
                    .frame(width: w * 0.36, height: h * 0.28)
                    .position(x: w * 0.52, y: h * 0.77)

                // Twin semicircular top ears
                HStack(spacing: w * 0.34) {
                    bearEar(size: w * 0.24)
                    bearEar(size: w * 0.24)
                }
                .position(x: w * 0.50, y: h * 0.22)

                // Broad rounded dome head
                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        Ellipse()
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: w * 0.70, height: h * 0.46)
                    .position(x: w * 0.50, y: h * 0.39)

                // Light snout oval
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        Ellipse()
                            .stroke(CalmColors.inkPrimary.color.opacity(0.45), lineWidth: 1.5)
                    )
                    .frame(width: w * 0.32, height: h * 0.19)
                    .position(x: w * 0.54, y: h * 0.46)

                // Oval nose
                Ellipse()
                    .fill(CalmColors.inkPrimary.color)
                    .frame(width: w * 0.12, height: h * 0.065)
                    .position(x: w * 0.55, y: h * 0.415)

                // Eyes, blush & animated munch mouth
                animalFaceDetails(
                    leftEye: CGPoint(x: w * 0.39, y: h * 0.35),
                    rightEye: CGPoint(x: w * 0.65, y: h * 0.35),
                    mouth: CGPoint(x: w * 0.55, y: h * 0.495),
                    blushLeft: CGPoint(x: w * 0.31, y: h * 0.43),
                    blushRight: CGPoint(x: w * 0.72, y: h * 0.43),
                    scale: w / 100.0
                )
            }
        }
    }

    private func bearEar(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(CalmColors.accentOchre.color)
                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.5))
            Circle()
                .fill(CalmColors.accentTerracottaTint.color)
                .frame(width: size * 0.52, height: size * 0.52)
        }
        .frame(width: size, height: size)
    }

    // MARK: 2. Woodland Bunny

    private var bunnyIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Fluffy cotton tail on left
                Circle()
                    .fill(CalmColors.illustrationCream)
                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.2))
                    .frame(width: w * 0.22, height: w * 0.22)
                    .position(x: w * 0.18, y: h * 0.80)

                // Rounded seated body
                RoundedRectangle(cornerRadius: w * 0.32, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.32, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: w * 0.56, height: h * 0.42)
                    .position(x: w * 0.50, y: h * 0.76)

                // Two tall gently curved upright ears with blush inner ears
                bunnyEar(width: w * 0.20, height: h * 0.38)
                    .rotationEffect(.degrees(-10))
                    .position(x: w * 0.38, y: h * 0.22)

                bunnyEar(width: w * 0.20, height: h * 0.38)
                    .rotationEffect(.degrees(10))
                    .position(x: w * 0.62, y: h * 0.22)

                // Round bunny cheeks/head
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.5))
                    .frame(width: w * 0.62, height: h * 0.38)
                    .position(x: w * 0.52, y: h * 0.48)

                // Tiny terracotta nose
                Ellipse()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.10, height: h * 0.055)
                    .position(x: w * 0.56, y: h * 0.50)

                animalFaceDetails(
                    leftEye: CGPoint(x: w * 0.42, y: h * 0.44),
                    rightEye: CGPoint(x: w * 0.66, y: h * 0.44),
                    mouth: CGPoint(x: w * 0.56, y: h * 0.57),
                    blushLeft: CGPoint(x: w * 0.33, y: h * 0.52),
                    blushRight: CGPoint(x: w * 0.72, y: h * 0.52),
                    scale: w / 100.0
                )
            }
        }
    }

    private func bunnyEar(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Capsule()
                .fill(CalmColors.surfaceTile.color)
                .overlay(Capsule().stroke(CalmColors.inkPrimary.color, lineWidth: 2.5))
            Capsule()
                .fill(CalmColors.accentTerracottaTint.color)
                .frame(width: width * 0.48, height: height * 0.66)
                .offset(y: height * 0.04)
        }
        .frame(width: width, height: height)
    }

    // MARK: 3. Foraging Squirrel

    private var squirrelIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Large S-curve bushy tail rising behind back
                SquirrelTailShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        SquirrelTailShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                            )
                    )
                    .frame(width: w * 0.52, height: h * 0.74)
                    .position(x: w * 0.28, y: h * 0.54)

                // Upright body
                RoundedRectangle(cornerRadius: w * 0.28, style: .continuous)
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.28, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: w * 0.48, height: h * 0.42)
                    .position(x: w * 0.58, y: h * 0.75)

                // Light belly bib
                Ellipse()
                    .fill(CalmColors.accentOchreTint.color)
                    .frame(width: w * 0.26, height: h * 0.28)
                    .position(x: w * 0.66, y: h * 0.77)

                // Pointed rounded ears
                PointedEarShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(PointedEarShape().stroke(CalmColors.inkPrimary.color, lineWidth: 2.3))
                    .frame(width: w * 0.18, height: h * 0.18)
                    .position(x: w * 0.48, y: h * 0.24)

                PointedEarShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(PointedEarShape().stroke(CalmColors.inkPrimary.color, lineWidth: 2.3))
                    .frame(width: w * 0.18, height: h * 0.18)
                    .position(x: w * 0.70, y: h * 0.24)

                // Round head with cheek tufts
                Ellipse()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.5))
                    .frame(width: w * 0.54, height: h * 0.36)
                    .position(x: w * 0.60, y: h * 0.42)

                // Warm nose
                Circle()
                    .fill(CalmColors.inkPrimary.color)
                    .frame(width: w * 0.085, height: w * 0.085)
                    .position(x: w * 0.74, y: h * 0.44)

                animalFaceDetails(
                    leftEye: CGPoint(x: w * 0.52, y: h * 0.38),
                    rightEye: CGPoint(x: w * 0.72, y: h * 0.38),
                    mouth: CGPoint(x: w * 0.68, y: h * 0.51),
                    blushLeft: CGPoint(x: w * 0.45, y: h * 0.46),
                    blushRight: CGPoint(x: w * 0.79, y: h * 0.46),
                    scale: w / 100.0
                )
            }
        }
    }

    // MARK: 4. Woodland Deer

    private var deerIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Slender rounded antlers
                DeerAntlersShape()
                    .stroke(
                        CalmColors.inkPrimary.color,
                        style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round)
                    )
                    .frame(width: w * 0.50, height: h * 0.22)
                    .position(x: w * 0.56, y: h * 0.16)

                // Speckled fawn body
                RoundedRectangle(cornerRadius: w * 0.26, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.26, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: w * 0.58, height: h * 0.34)
                    .position(x: w * 0.44, y: h * 0.80)

                // Fawn back spots (`surfaceTile`)
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: w * 0.09, height: w * 0.09)
                    .position(x: w * 0.28, y: h * 0.74)
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: w * 0.075, height: w * 0.075)
                    .position(x: w * 0.40, y: h * 0.78)
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: w * 0.07, height: w * 0.07)
                    .position(x: w * 0.34, y: h * 0.85)

                // Graceful long neck
                RoundedRectangle(cornerRadius: w * 0.12, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.12, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: w * 0.24, height: h * 0.34)
                    .position(x: w * 0.58, y: h * 0.60)

                // Large leaf-shaped ears
                LeafPillowShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(LeafPillowShape().stroke(CalmColors.inkPrimary.color, lineWidth: 2.3))
                    .frame(width: w * 0.26, height: h * 0.12)
                    .rotationEffect(.degrees(-25))
                    .position(x: w * 0.34, y: h * 0.28)

                LeafPillowShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(LeafPillowShape().stroke(CalmColors.inkPrimary.color, lineWidth: 2.3))
                    .frame(width: w * 0.26, height: h * 0.12)
                    .rotationEffect(.degrees(25))
                    .position(x: w * 0.78, y: h * 0.28)

                // Deer head
                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(Ellipse().stroke(CalmColors.inkPrimary.color, lineWidth: 2.5))
                    .frame(width: w * 0.48, height: h * 0.30)
                    .position(x: w * 0.58, y: h * 0.38)

                // Cream muzzle
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: w * 0.22, height: h * 0.13)
                    .position(x: w * 0.66, y: h * 0.44)

                // Nose
                Ellipse()
                    .fill(CalmColors.inkPrimary.color)
                    .frame(width: w * 0.10, height: h * 0.055)
                    .position(x: w * 0.70, y: h * 0.41)

                animalFaceDetails(
                    leftEye: CGPoint(x: w * 0.49, y: h * 0.35),
                    rightEye: CGPoint(x: w * 0.68, y: h * 0.35),
                    mouth: CGPoint(x: w * 0.65, y: h * 0.48),
                    blushLeft: CGPoint(x: w * 0.43, y: h * 0.42),
                    blushRight: CGPoint(x: w * 0.74, y: h * 0.42),
                    scale: w / 100.0
                )
            }
        }
    }

    // MARK: 5. Little Fox Cub

    private var foxCubIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Bushy tail with warm linen (`surfaceTile`) tip — never #FFFFFF
                ZStack {
                    FoxTailShape()
                        .fill(CalmColors.accentTerracotta.color)
                        .overlay(
                            FoxTailShape()
                                .stroke(
                                    CalmColors.inkPrimary.color,
                                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                                )
                        )
                    Circle()
                        .fill(CalmColors.surfaceTile.color)
                        .frame(width: w * 0.16, height: w * 0.16)
                        .offset(x: -w * 0.11, y: -h * 0.11)
                }
                .frame(width: w * 0.44, height: h * 0.40)
                .position(x: w * 0.24, y: h * 0.74)

                // Seated cub body
                RoundedRectangle(cornerRadius: w * 0.28, style: .continuous)
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.28, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
                    )
                    .frame(width: w * 0.50, height: h * 0.40)
                    .position(x: w * 0.56, y: h * 0.76)

                // Warm linen chest bib
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: w * 0.26, height: h * 0.24)
                    .position(x: w * 0.62, y: h * 0.76)

                // Tall triangular pointed ears
                foxEar(width: w * 0.22, height: h * 0.24)
                    .rotationEffect(.degrees(-12))
                    .position(x: w * 0.40, y: h * 0.22)

                foxEar(width: w * 0.22, height: h * 0.24)
                    .rotationEffect(.degrees(12))
                    .position(x: w * 0.72, y: h * 0.22)

                // Fox head
                FoxHeadShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        FoxHeadShape()
                            .stroke(
                                CalmColors.inkPrimary.color,
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                            )
                    )
                    .frame(width: w * 0.64, height: h * 0.38)
                    .position(x: w * 0.56, y: h * 0.43)

                // Warm linen (`surfaceTile`) cheek bib
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: w * 0.44, height: h * 0.17)
                    .position(x: w * 0.58, y: h * 0.51)

                // Small oval nose
                Ellipse()
                    .fill(CalmColors.inkPrimary.color)
                    .frame(width: w * 0.10, height: h * 0.055)
                    .position(x: w * 0.59, y: h * 0.47)

                animalFaceDetails(
                    leftEye: CGPoint(x: w * 0.44, y: h * 0.39),
                    rightEye: CGPoint(x: w * 0.69, y: h * 0.39),
                    mouth: CGPoint(x: w * 0.59, y: h * 0.54),
                    blushLeft: CGPoint(x: w * 0.38, y: h * 0.47),
                    blushRight: CGPoint(x: w * 0.74, y: h * 0.47),
                    scale: w / 100.0
                )
            }
        }
    }

    private func foxEar(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            PointedEarShape()
                .fill(CalmColors.accentTerracotta.color)
                .overlay(
                    PointedEarShape()
                        .stroke(
                            CalmColors.inkPrimary.color,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                )
            PointedEarShape()
                .fill(CalmColors.surfaceTile.color)
                .scaleEffect(0.55)
                .offset(y: height * 0.08)
        }
        .frame(width: width, height: height)
    }

    // MARK: Shared Calm Eyes, Blush & Animated Munch Mouth

    @ViewBuilder
    private func animalFaceDetails(
        leftEye: CGPoint,
        rightEye: CGPoint,
        mouth: CGPoint,
        blushLeft: CGPoint,
        blushRight: CGPoint,
        scale: CGFloat
    ) -> some View {
        let s = max(0.75, scale)

        // Rosy cheek blush during munching & happy smile
        if expression == .happy || expression == .munchingOpen || expression == .munchingClosed {
            Circle()
                .fill(CalmColors.accentTerracotta.color.opacity(0.26))
                .frame(width: 11 * s, height: 11 * s)
                .position(blushLeft)

            Circle()
                .fill(CalmColors.accentTerracotta.color.opacity(0.26))
                .frame(width: 11 * s, height: 11 * s)
                .position(blushRight)
        }

        // Calm dot eyes (waiting/anticipating) vs. happy curved eyes (`◡ ◡`)
        if expression == .happy || expression == .munchingClosed {
            HappyEyeArc()
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.2 * s, lineCap: .round))
                .frame(width: 10 * s, height: 5 * s)
                .position(leftEye)

            HappyEyeArc()
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.2 * s, lineCap: .round))
                .frame(width: 10 * s, height: 5 * s)
                .position(rightEye)
        } else {
            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 6.5 * s, height: 6.5 * s)
                .position(leftEye)

            Circle()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 6.5 * s, height: 6.5 * s)
                .position(rightEye)
        }

        // Mouth: animated oval during munching, warm curved smile when happy, gentle quiet curve otherwise
        switch expression {
        case .munchingOpen:
            Ellipse()
                .fill(CalmColors.inkPrimary.color)
                .frame(width: 13 * s, height: 10 * s)
                .position(mouth)
        case .munchingClosed, .happy:
            HappySmileArc()
                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.2 * s, lineCap: .round))
                .frame(width: 14 * s, height: 6 * s)
                .position(mouth)
        case .waiting, .anticipating:
            HappySmileArc()
                .stroke(CalmColors.inkPrimary.color.opacity(0.75), style: StrokeStyle(lineWidth: 1.8 * s, lineCap: .round))
                .frame(width: 10 * s, height: 4 * s)
                .position(mouth)
        }
    }
}

// MARK: - Supporting Organic Shapes

private struct HappyEyeArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY + 2)
        )
        return path
    }
}

private struct HappySmileArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY + 2)
        )
        return path
    }
}

private struct PointedEarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.06))
        path.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.90), control: CGPoint(x: w * 0.88, y: h * 0.42))
        path.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.90), control: CGPoint(x: w * 0.50, y: h * 1.00))
        path.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.06), control: CGPoint(x: w * 0.12, y: h * 0.42))
        path.closeSubpath()
        return path
    }
}

private struct SquirrelTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.72, y: h * 0.90))
        path.addCurve(
            to: CGPoint(x: w * 0.12, y: h * 0.42),
            control1: CGPoint(x: w * 0.12, y: h * 0.90),
            control2: CGPoint(x: w * 0.02, y: h * 0.64)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.58, y: h * 0.08),
            control1: CGPoint(x: w * 0.18, y: h * 0.16),
            control2: CGPoint(x: w * 0.44, y: h * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.72, y: h * 0.90),
            control1: CGPoint(x: w * 0.82, y: h * 0.18),
            control2: CGPoint(x: w * 0.52, y: h * 0.56)
        )
        path.closeSubpath()
        return path
    }
}

private struct DeerAntlersShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Left antler stem & gentle tine
        path.move(to: CGPoint(x: w * 0.34, y: h * 0.96))
        path.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.14), control: CGPoint(x: w * 0.24, y: h * 0.44))
        path.move(to: CGPoint(x: w * 0.24, y: h * 0.52))
        path.addQuadCurve(to: CGPoint(x: w * 0.06, y: h * 0.34), control: CGPoint(x: w * 0.14, y: h * 0.46))
        // Right antler stem & gentle tine
        path.move(to: CGPoint(x: w * 0.66, y: h * 0.96))
        path.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.14), control: CGPoint(x: w * 0.76, y: h * 0.44))
        path.move(to: CGPoint(x: w * 0.76, y: h * 0.52))
        path.addQuadCurve(to: CGPoint(x: w * 0.94, y: h * 0.34), control: CGPoint(x: w * 0.86, y: h * 0.46))
        return path
    }
}

private struct FoxTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.86, y: h * 0.86))
        path.addCurve(
            to: CGPoint(x: w * 0.14, y: h * 0.24),
            control1: CGPoint(x: w * 0.36, y: h * 0.92),
            control2: CGPoint(x: w * 0.04, y: h * 0.54)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.86, y: h * 0.86),
            control1: CGPoint(x: w * 0.42, y: h * 0.06),
            control2: CGPoint(x: w * 0.94, y: h * 0.52)
        )
        path.closeSubpath()
        return path
    }
}

private struct FoxHeadShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.08))
        path.addCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.58),
            control1: CGPoint(x: w * 0.78, y: h * 0.08),
            control2: CGPoint(x: w * 0.98, y: h * 0.34)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.94),
            control1: CGPoint(x: w * 0.92, y: h * 0.84),
            control2: CGPoint(x: w * 0.70, y: h * 0.96)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.04, y: h * 0.58),
            control1: CGPoint(x: w * 0.30, y: h * 0.96),
            control2: CGPoint(x: w * 0.08, y: h * 0.84)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.08),
            control1: CGPoint(x: w * 0.02, y: h * 0.34),
            control2: CGPoint(x: w * 0.22, y: h * 0.08)
        )
        path.closeSubpath()
        return path
    }
}
