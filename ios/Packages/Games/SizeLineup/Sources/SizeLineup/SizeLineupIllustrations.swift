import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork

/// Wordless calm artwork for the Home Grid tile: three graduated painted-wood nesting dolls
/// standing in ascending order atop three stepped wooden pedestals.
struct SizeLineupTileArtwork: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let shelfY = h * 0.84

            ZStack {
                // Soft wooden shelf ledge
                RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                    .fill(CalmColors.surfaceSubtle.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                            .stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                    )
                    .frame(width: w * 0.88, height: max(8, h * 0.08))
                    .position(x: w * 0.5, y: shelfY + h * 0.04)

                HStack(alignment: .bottom, spacing: max(6, w * 0.06)) {
                    ForEach(0..<3, id: \.self) { rank in
                        let pedH = CGFloat(10 + rank * 6)
                        let dollH = CGFloat(24 + rank * 11)
                        let dollW = dollH * 0.68

                        VStack(spacing: 0) {
                            NestingDollShapeView(
                                sizeRank: rank,
                                isSilhouette: false
                            )
                            .frame(width: dollW, height: dollH)

                            SteppedWoodenPedestalView(
                                width: max(20, w * 0.21),
                                height: pedH,
                                rimState: .none
                            )
                        }
                    }
                }
                .position(x: w * 0.5, y: shelfY - (h * 0.30))
            }
            .frame(width: w, height: h)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Stepped Wooden Pedestal

enum PedestalRimState: Equatable {
    case none
    case hovering
    case matched
}

struct SteppedWoodenPedestalView: View {
    let width: CGFloat
    let height: CGFloat
    let rimState: PedestalRimState

    var body: some View {
        let cornerRadius = CalmRadii.illustrationMinCornerRadius
        let rimColor: Color = {
            switch rimState {
            case .none: return .clear
            case .hovering: return CalmColors.inkSecondary.color
            case .matched: return CalmColors.feedbackGentle.color
            }
        }()

        ZStack(alignment: .top) {
            // Main carved wooden block
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .overlay(
                    // Subtle wood-grain horizontal groove
                    Capsule(style: .continuous)
                        .fill(CalmColors.surfaceSubtle.color)
                        .frame(width: width * 0.58, height: max(2.5, height * 0.10))
                        .offset(y: height * 0.14)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(CalmColors.inkPrimary.color, lineWidth: 2)
                )

            // Flat top landing lip
            RoundedRectangle(cornerRadius: cornerRadius * 0.65, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
                .frame(width: width + 4, height: max(6, min(9, height * 0.24)))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius * 0.65, style: .continuous)
                        .stroke(
                            rimState == .none ? CalmColors.inkPrimary.color : rimColor,
                            lineWidth: rimState == .none ? 1.75 : 3.0
                        )
                )
                .offset(y: -2)
        }
        .frame(width: width, height: height)
        .animation(.easeOut(duration: 0.20), value: rimState)
    }
}

// MARK: - Toy Sizing & Unified View

struct SizeLineupToyView: View {
    let toySet: SizeLineupToySet
    let sizeRank: Int
    let totalCount: Int
    let baseUnitHeight: CGFloat
    let isSilhouette: Bool

    /// Graduated `1.0x` to `2.2x` height progression across `0..<totalCount`.
    static func visualSize(
        forRank rank: Int,
        totalCount: Int,
        toySet: SizeLineupToySet,
        baseUnitHeight: CGFloat
    ) -> CGSize {
        let maxRank = max(1, totalCount - 1)
        let progress = CGFloat(rank) / CGFloat(maxRank)
        let scale = 1.0 + progress * 1.15 // 1.0x -> 2.15x
        let height = baseUnitHeight * scale

        let aspect: CGFloat = {
            switch toySet {
            case .nestingDolls: return 0.68
            case .pineTrees: return 0.78
            case .woodenBowls: return 1.18
            }
        }()

        let bowlHeightAdjust: CGFloat = toySet == .woodenBowls ? 0.66 : 1.0
        let finalHeight = height * bowlHeightAdjust
        let finalWidth = finalHeight * aspect
        return CGSize(width: finalWidth, height: finalHeight)
    }

    var body: some View {
        let size = Self.visualSize(
            forRank: sizeRank,
            totalCount: totalCount,
            toySet: toySet,
            baseUnitHeight: baseUnitHeight
        )

        Group {
            switch toySet {
            case .nestingDolls:
                NestingDollShapeView(sizeRank: sizeRank, isSilhouette: isSilhouette)
            case .pineTrees:
                CarvedPineTreeShapeView(sizeRank: sizeRank, isSilhouette: isSilhouette)
            case .woodenBowls:
                TurnedWoodenBowlShapeView(sizeRank: sizeRank, isSilhouette: isSilhouette)
            }
        }
        .frame(width: size.width, height: size.height)
    }
}

// MARK: - 1. Wooden Nesting Dolls (Matryoshka)

private struct NestingDollSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        // Classic hourglass-pear Matryoshka profile
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.03))
        path.addCurve(
            to: CGPoint(x: w * 0.80, y: h * 0.28),
            control1: CGPoint(x: w * 0.71, y: h * 0.03),
            control2: CGPoint(x: w * 0.80, y: h * 0.14)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.76, y: h * 0.42),
            control1: CGPoint(x: w * 0.80, y: h * 0.34),
            control2: CGPoint(x: w * 0.74, y: h * 0.37)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.74),
            control1: CGPoint(x: w * 0.85, y: h * 0.52),
            control2: CGPoint(x: w * 0.94, y: h * 0.62)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.76, y: h * 0.97),
            control1: CGPoint(x: w * 0.90, y: h * 0.88),
            control2: CGPoint(x: w * 0.84, y: h * 0.97)
        )
        path.addLine(to: CGPoint(x: w * 0.24, y: h * 0.97))
        path.addCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.74),
            control1: CGPoint(x: w * 0.16, y: h * 0.97),
            control2: CGPoint(x: w * 0.10, y: h * 0.88)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.24, y: h * 0.42),
            control1: CGPoint(x: w * 0.06, y: h * 0.62),
            control2: CGPoint(x: w * 0.15, y: h * 0.52)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.20, y: h * 0.28),
            control1: CGPoint(x: w * 0.26, y: h * 0.37),
            control2: CGPoint(x: w * 0.20, y: h * 0.34)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.03),
            control1: CGPoint(x: w * 0.20, y: h * 0.14),
            control2: CGPoint(x: w * 0.29, y: h * 0.03)
        )
        path.closeSubpath()
        return path
    }
}

private struct NestingDollShapeView: View {
    let sizeRank: Int
    let isSilhouette: Bool

    private var shawlColor: Color {
        switch sizeRank % 5 {
        case 0: return CalmColors.accentTerracotta.color
        case 1: return CalmColors.accentOchre.color
        case 2: return CalmColors.accentDustySky.color
        case 3: return CalmColors.accentSage.color
        default: return CalmColors.accentSoftPlum.color
        }
    }

    var body: some View {
        if isSilhouette {
            NestingDollSilhouetteShape()
                .stroke(
                    CalmColors.inkMuted.color.opacity(0.38),
                    style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round, dash: [4, 4])
                )
        } else {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    // Painted shawl body
                    NestingDollSilhouetteShape()
                        .fill(shawlColor)

                    // Natural-wood apron oval
                    Ellipse()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.50, height: h * 0.42)
                        .position(x: w * 0.50, y: h * 0.69)

                    // Subtle painted wooden belly flower dot
                    Circle()
                        .fill(CalmColors.accentOchreTint.color)
                        .frame(width: max(5, w * 0.14), height: max(5, w * 0.14))
                        .overlay(
                            Circle()
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 1.2)
                        )
                        .position(x: w * 0.50, y: h * 0.68)

                    // Natural-wood oval face framed by headscarf
                    Ellipse()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.42, height: h * 0.24)
                        .overlay(
                            Ellipse()
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 1.25)
                        )
                        .position(x: w * 0.50, y: h * 0.27)

                    // Tiny dot eyes
                    HStack(spacing: max(3, w * 0.11)) {
                        Circle()
                            .fill(CalmColors.inkPrimary.color)
                            .frame(width: max(2.2, w * 0.055), height: max(2.2, w * 0.055))
                        Circle()
                            .fill(CalmColors.inkPrimary.color)
                            .frame(width: max(2.2, w * 0.055), height: max(2.2, w * 0.055))
                    }
                    .position(x: w * 0.50, y: h * 0.25)

                    // Gentle curved smile
                    Path { smile in
                        let cx = w * 0.50
                        let sy = h * 0.31
                        let half = max(2.5, w * 0.07)
                        smile.move(to: CGPoint(x: cx - half, y: sy))
                        smile.addQuadCurve(
                            to: CGPoint(x: cx + half, y: sy),
                            control: CGPoint(x: cx, y: sy + max(2.0, h * 0.035))
                        )
                    }
                    .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 1.3, lineCap: .round))

                    // Outer ink outline
                    NestingDollSilhouetteShape()
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.0, lineJoin: .round))
                }
            }
        }
    }
}

// MARK: - 2. Carved Wooden Pine Trees

private struct PineTreeBoughsShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        // Three stacked rounded-lobe evergreen bough tiers (softly curved scallops)
        // Top crown
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.04))
        path.addCurve(
            to: CGPoint(x: w * 0.72, y: h * 0.30),
            control1: CGPoint(x: w * 0.60, y: h * 0.04),
            control2: CGPoint(x: w * 0.74, y: h * 0.22)
        )
        // Scallop inward to middle tier
        path.addQuadCurve(
            to: CGPoint(x: w * 0.62, y: h * 0.32),
            control: CGPoint(x: w * 0.68, y: h * 0.34)
        )
        // Middle bough
        path.addCurve(
            to: CGPoint(x: w * 0.84, y: h * 0.56),
            control1: CGPoint(x: w * 0.74, y: h * 0.40),
            control2: CGPoint(x: w * 0.86, y: h * 0.49)
        )
        // Scallop inward to bottom tier
        path.addQuadCurve(
            to: CGPoint(x: w * 0.72, y: h * 0.58),
            control: CGPoint(x: w * 0.79, y: h * 0.60)
        )
        // Bottom bough
        path.addCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.82),
            control1: CGPoint(x: w * 0.86, y: h * 0.68),
            control2: CGPoint(x: w * 0.96, y: h * 0.76)
        )
        // Rounded bottom base
        path.addQuadCurve(
            to: CGPoint(x: w * 0.06, y: h * 0.82),
            control: CGPoint(x: w * 0.50, y: h * 0.87)
        )
        // Left bottom bough up
        path.addCurve(
            to: CGPoint(x: w * 0.28, y: h * 0.58),
            control1: CGPoint(x: w * 0.04, y: h * 0.76),
            control2: CGPoint(x: w * 0.14, y: h * 0.68)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.16, y: h * 0.56),
            control: CGPoint(x: w * 0.21, y: h * 0.60)
        )
        // Left middle bough up
        path.addCurve(
            to: CGPoint(x: w * 0.38, y: h * 0.32),
            control1: CGPoint(x: w * 0.14, y: h * 0.49),
            control2: CGPoint(x: w * 0.26, y: h * 0.40)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.28, y: h * 0.30),
            control: CGPoint(x: w * 0.32, y: h * 0.34)
        )
        // Left top crown
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.04),
            control1: CGPoint(x: w * 0.26, y: h * 0.22),
            control2: CGPoint(x: w * 0.40, y: h * 0.04)
        )
        path.closeSubpath()
        return path
    }
}

private struct CarvedPineTreeShapeView: View {
    let sizeRank: Int
    let isSilhouette: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            if isSilhouette {
                ZStack {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(
                            CalmColors.inkMuted.color.opacity(0.38),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [4, 4])
                        )
                        .frame(width: w * 0.22, height: h * 0.22)
                        .position(x: w * 0.50, y: h * 0.87)

                    PineTreeBoughsShape()
                        .stroke(
                            CalmColors.inkMuted.color.opacity(0.38),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round, dash: [4, 4])
                        )
                }
            } else {
                let boughColor = sizeRank.isMultiple(of: 2)
                    ? CalmColors.accentSage.color
                    : CalmColors.accentSageTint.color

                ZStack {
                    // Sturdy rounded wooden trunk
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(CalmColors.surfaceSubtle.color)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.0)
                        )
                        .frame(width: w * 0.22, height: h * 0.22)
                        .position(x: w * 0.50, y: h * 0.87)

                    // Carved bough tiers
                    PineTreeBoughsShape()
                        .fill(boughColor)
                        .overlay(
                            // Subtle carved wood-grain arc
                            Path { grain in
                                grain.move(to: CGPoint(x: w * 0.36, y: h * 0.48))
                                grain.addQuadCurve(
                                    to: CGPoint(x: w * 0.64, y: h * 0.48),
                                    control: CGPoint(x: w * 0.50, y: h * 0.52)
                                )
                            }
                            .stroke(CalmColors.inkPrimary.color.opacity(0.30), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                        )
                        .overlay(
                            PineTreeBoughsShape()
                                .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.0, lineJoin: .round))
                        )
                }
            }
        }
    }
}

// MARK: - 3. Turned Wooden Bowls

private struct TurnedBowlSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        // Wide curved-profile lathe-turned bowl with flat footed base ring
        path.move(to: CGPoint(x: w * 0.06, y: h * 0.22))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.22),
            control: CGPoint(x: w * 0.50, y: h * 0.06)
        )
        // Right curved belly tapering to footed base
        path.addCurve(
            to: CGPoint(x: w * 0.72, y: h * 0.86),
            control1: CGPoint(x: w * 0.95, y: h * 0.56),
            control2: CGPoint(x: w * 0.84, y: h * 0.78)
        )
        // Footed base ring
        path.addLine(to: CGPoint(x: w * 0.74, y: h * 0.96))
        path.addLine(to: CGPoint(x: w * 0.26, y: h * 0.96))
        path.addLine(to: CGPoint(x: w * 0.28, y: h * 0.86))
        // Left curved belly up
        path.addCurve(
            to: CGPoint(x: w * 0.06, y: h * 0.22),
            control1: CGPoint(x: w * 0.16, y: h * 0.78),
            control2: CGPoint(x: w * 0.05, y: h * 0.56)
        )
        path.closeSubpath()
        return path
    }
}

private struct TurnedWoodenBowlShapeView: View {
    let sizeRank: Int
    let isSilhouette: Bool

    private var bowlColor: Color {
        switch sizeRank % 4 {
        case 0: return CalmColors.accentOchre.color
        case 1: return CalmColors.accentTerracotta.color
        case 2: return CalmColors.accentSage.color
        default: return CalmColors.accentDustySky.color
        }
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            if isSilhouette {
                TurnedBowlSilhouetteShape()
                    .stroke(
                        CalmColors.inkMuted.color.opacity(0.38),
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round, dash: [4, 4])
                    )
            } else {
                ZStack {
                    TurnedBowlSilhouetteShape()
                        .fill(bowlColor)

                    // Natural-wood interior rim ellipse
                    Ellipse()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.82, height: h * 0.20)
                        .overlay(
                            Ellipse()
                                .stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                        )
                        .position(x: w * 0.50, y: h * 0.23)

                    // Subtle turned wood-grain band
                    Path { band in
                        band.move(to: CGPoint(x: w * 0.18, y: h * 0.55))
                        band.addQuadCurve(
                            to: CGPoint(x: w * 0.82, y: h * 0.55),
                            control: CGPoint(x: w * 0.50, y: h * 0.65)
                        )
                    }
                    .stroke(CalmColors.inkPrimary.color.opacity(0.28), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

                    TurnedBowlSilhouetteShape()
                        .stroke(CalmColors.inkPrimary.color, style: StrokeStyle(lineWidth: 2.0, lineJoin: .round))
                }
            }
        }
    }
}

// MARK: - Calm Golden Sunbeam Arch & Blossom Motes (Zero Confetti)

struct GoldenSunbeamAndBlossomMotesView: View {
    let isVisible: Bool
    let reduceMotion: Bool

    private struct MoteSpec {
        let xFraction: CGFloat
        let yFraction: CGFloat
        let size: CGFloat
        let isOchre: Bool
    }

    private let motes: [MoteSpec] = [
        MoteSpec(xFraction: 0.20, yFraction: 0.34, size: 10, isOchre: false),
        MoteSpec(xFraction: 0.38, yFraction: 0.18, size: 8, isOchre: true),
        MoteSpec(xFraction: 0.64, yFraction: 0.16, size: 10, isOchre: false),
        MoteSpec(xFraction: 0.81, yFraction: 0.32, size: 8, isOchre: true)
    ]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Warm golden sunbeam arch behind the lineup
                Ellipse()
                    .fill(CalmColors.accentOchreTint.color.opacity(0.45))
                    .overlay(
                        Ellipse()
                            .stroke(CalmColors.accentOchre.color.opacity(0.28), lineWidth: 2.5)
                    )
                    .frame(width: w * 0.84, height: h * 0.72)
                    .position(x: w * 0.50, y: h * 0.54)
                    .opacity(isVisible ? 1.0 : 0.0)
                    .animation(
                        .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.45),
                        value: isVisible
                    )

                // 4 quiet matte-linen blossom/leaf motes drifting gently 12pt upward and resting
                ForEach(0..<motes.count, id: \.self) { index in
                    let mote = motes[index]
                    Circle()
                        .fill(mote.isOchre ? CalmColors.accentOchre.color : CalmColors.surfaceTile.color)
                        .overlay(
                            Circle()
                                .stroke(CalmColors.inkPrimary.color.opacity(0.25), lineWidth: 1)
                        )
                        .frame(width: mote.size, height: mote.size)
                        .position(x: w * mote.xFraction, y: h * mote.yFraction)
                        .offset(y: (isVisible && !reduceMotion) ? -12 : 0)
                        .opacity(isVisible ? 0.55 : 0.0)
                        .animation(
                            .easeOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.85),
                            value: isVisible
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
