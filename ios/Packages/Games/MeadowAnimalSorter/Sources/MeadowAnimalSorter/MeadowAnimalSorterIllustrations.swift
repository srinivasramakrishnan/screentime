import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork

/// Wordless painted-wooden-toy tile illustration for Meadow Animal Sorter:
/// iconic warm painted wooden duck puzzle piece resting gently over a recessed pond inset cutout.
struct MeadowAnimalSorterTileArtwork: View {
    var body: some View {
        ZStack {
            // Miniature dusty-sky pond plaque with recessed cutout
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(CalmColors.accentDustySkyTint.color)
                    .frame(width: 72, height: 64)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )

                // Soft pond water oval
                Ellipse()
                    .fill(CalmColors.accentDustySky.color.opacity(0.65))
                    .frame(width: 60, height: 34)
                    .offset(y: 10)

                // Notched sage lily pad
                NotchedLilyPadShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: 18, height: 14)
                    .offset(x: 18, y: 12)

                // Recessed duck silhouette cutout
                SorterInsetSilhouetteView(piece: .duck)
                    .frame(width: 34, height: 28)
                    .offset(x: -6, y: 4)
            }
            .offset(x: -8, y: 8)

            // Warm painted wooden duck puzzle piece resting gently over the cutout
            SorterAnimalPieceView(kind: .duck, isCelebrating: false, reduceMotion: false)
                .frame(width: 58, height: 52)
                .shadow(
                    color: CalmElevation.lightShadowColor.opacity(CalmElevation.lightShadowOpacity),
                    radius: 4,
                    x: 0,
                    y: 2
                )
                .offset(x: 12, y: -8)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Wooden Forward Arrow (Next Board Button)

/// Chunky, organic rounded wooden forward-pointing arrow for the toddler Next Board button.
struct WoodenForwardArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Smooth rounded shaft + broad friendly arrowhead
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

// MARK: - Rich Miniature Painted-Wood Target Scenes

/// Renders each upper-board wooden plaque as a rich miniature painted-wood scene
/// with a soft recessed inset cutout when empty and a living matched animation when placed.
struct SorterTargetSceneView: View {
    let slot: SorterSlot
    let isPlaced: Bool
    let isCelebrating: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                switch slot.target {
                // Board 1 — Animal Homes
                case .barn:
                    barnScene(w: w, h: h)
                case .treeHollow:
                    treeHollowScene(w: w, h: h)
                case .pond:
                    pondScene(w: w, h: h)
                case .burrow:
                    burrowScene(w: w, h: h)

                // Board 2 — Favorite Foods
                case .carrot:
                    foodScene(w: w, h: h, skyTint: CalmColors.accentSageTint.color) {
                        CarrotIllustration()
                            .frame(width: w * 0.34, height: h * 0.44)
                            .rotationEffect(.degrees(isCelebrating && !reduceMotion ? -6 : 0))
                    }
                case .berries:
                    foodScene(w: w, h: h, skyTint: CalmColors.accentSoftPlumTint.color) {
                        WoodlandBerriesIllustration()
                            .frame(width: w * 0.38, height: h * 0.40)
                            .scaleEffect(isCelebrating && !reduceMotion ? 1.04 : 1.0)
                    }
                case .hay:
                    foodScene(w: w, h: h, skyTint: CalmColors.accentOchreTint.color) {
                        HayBaleIllustration()
                            .frame(width: w * 0.40, height: h * 0.36)
                    }
                case .acorn:
                    foodScene(w: w, h: h, skyTint: CalmColors.accentTerracottaTint.color) {
                        AcornIllustration()
                            .frame(width: w * 0.34, height: h * 0.40)
                            .rotationEffect(.degrees(isCelebrating && !reduceMotion ? 7 : 0))
                    }

                // Board 3 — Baby to Parent
                case .hen:
                    parentScene(w: w, h: h, backdropTint: CalmColors.accentOchreTint.color) {
                        MotherHenIllustration(isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                            .frame(width: w * 0.50, height: h * 0.50)
                    }
                case .cow:
                    parentScene(w: w, h: h, backdropTint: CalmColors.accentSageTint.color) {
                        SorterAnimalPieceView(kind: .cow, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                            .frame(width: w * 0.52, height: h * 0.48)
                    }
                case .duck:
                    parentPondScene(w: w, h: h)
                case .sheep:
                    parentScene(w: w, h: h, backdropTint: CalmColors.accentSageTint.color) {
                        MotherSheepIllustration(isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                            .frame(width: w * 0.50, height: h * 0.46)
                    }
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    // MARK: - Board 1 Scenes

    private func barnScene(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Warm sky & meadow strip
            VStack(spacing: 0) {
                CalmColors.accentDustySkyTint.color.opacity(0.65)
                CalmColors.accentSageTint.color.frame(height: h * 0.24)
            }

            // Gabled Terracotta Barn
            ZStack {
                GambrelBarnRoofShape()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.88, height: h * 0.38)
                    .offset(y: -h * 0.24)

                // Gambrel gable body
                GambrelBarnBodyShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.80, height: h * 0.72)
                    .offset(y: h * 0.08)

                // Cream gable trim & hayloft window
                GambrelBarnRoofTrimShape()
                    .stroke(CalmColors.illustrationCream, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                    .frame(width: w * 0.84, height: h * 0.34)
                    .offset(y: -h * 0.23)

                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(CalmColors.inkPrimary.lightColor.opacity(0.75))
                    .frame(width: w * 0.16, height: h * 0.12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(CalmColors.illustrationCream, lineWidth: 1.5)
                    )
                    .offset(y: -h * 0.21)

                // Open arched doorway with warm straw floor
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(CalmColors.surfaceSubtle.color)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(CalmColors.illustrationCream, lineWidth: 1.5)
                        )
                    Capsule()
                        .fill(CalmColors.accentOchre.color.opacity(0.55))
                        .frame(width: w * 0.44, height: h * 0.09)
                        .padding(.bottom, 3)

                    if isPlaced {
                        SorterAnimalPieceView(kind: .cow, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                            .frame(width: w * 0.44, height: h * 0.40)
                            .offset(y: isCelebrating && !reduceMotion ? -3 : 0)
                            .padding(.bottom, 4)
                    } else {
                        SorterInsetSilhouetteView(piece: .cow)
                            .frame(width: w * 0.38, height: h * 0.34)
                            .padding(.bottom, 6)
                    }
                }
                .frame(width: w * 0.54, height: h * 0.46)
                .offset(y: h * 0.20)
            }
        }
    }

    private func treeHollowScene(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Woodland canopy wash
            CalmColors.accentSageTint.color.opacity(0.70)

            // Curved oak trunk & bough
            TreeTrunkShape()
                .fill(CalmColors.inkSecondary.lightColor)
                .frame(width: w * 0.56, height: h * 0.78)
                .offset(y: h * 0.14)

            // Layered scalloped sage leaf canopy
            ScallopedCanopyShape()
                .fill(CalmColors.accentSage.color)
                .frame(width: w * 0.92, height: h * 0.46)
                .offset(y: -h * 0.28)

            // Small leafy sprig accents
            Ellipse()
                .fill(CalmColors.accentSage.color)
                .frame(width: w * 0.18, height: h * 0.10)
                .rotationEffect(.degrees(-24))
                .offset(x: -w * 0.30, y: h * 0.02)
            Ellipse()
                .fill(CalmColors.accentSage.color)
                .frame(width: w * 0.16, height: h * 0.09)
                .rotationEffect(.degrees(22))
                .offset(x: w * 0.31, y: h * 0.06)

            // Cozy recessed oval tree hollow
            ZStack {
                Ellipse()
                    .fill(CalmColors.surfaceSubtle.color)
                    .overlay(
                        Ellipse()
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )

                if isPlaced {
                    SorterAnimalPieceView(kind: .owl, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                        .frame(width: w * 0.46, height: h * 0.44)
                        .offset(y: isCelebrating && !reduceMotion ? -3 : 0)
                } else {
                    SorterInsetSilhouetteView(piece: .owl)
                        .frame(width: w * 0.34, height: h * 0.36)
                }
            }
            .frame(width: w * 0.48, height: h * 0.48)
            .offset(y: h * 0.16)
        }
    }

    private func pondScene(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Sky & grassy bank
            VStack(spacing: 0) {
                CalmColors.accentDustySkyTint.color.opacity(0.60)
                CalmColors.accentSageTint.color.frame(height: h * 0.62)
            }

            // Soft dusty-sky pond oval
            Ellipse()
                .fill(CalmColors.accentDustySky.color.opacity(0.82))
                .frame(width: w * 0.88, height: h * 0.62)
                .overlay(
                    Ellipse()
                        .strokeBorder(CalmColors.accentDustySkyTint.color, lineWidth: 1.5)
                )
                .offset(y: h * 0.14)

            // Two notched sage lily pads
            NotchedLilyPadShape()
                .fill(CalmColors.accentSage.color)
                .frame(width: w * 0.22, height: h * 0.14)
                .offset(x: -w * 0.28, y: h * 0.28)
            NotchedLilyPadShape()
                .fill(CalmColors.accentSage.color)
                .frame(width: w * 0.20, height: h * 0.13)
                .rotationEffect(.degrees(160))
                .offset(x: w * 0.28, y: h * 0.04)

            // Calm expanding water ripples on living match celebration
            if isCelebrating && !reduceMotion {
                Ellipse()
                    .stroke(CalmColors.illustrationCream.opacity(0.65), lineWidth: 1.6)
                    .frame(width: w * 0.64, height: h * 0.24)
                    .offset(y: h * 0.26)
                Ellipse()
                    .stroke(CalmColors.illustrationCream.opacity(0.40), lineWidth: 1.2)
                    .frame(width: w * 0.78, height: h * 0.32)
                    .offset(y: h * 0.26)
            }

            // Recessed water well or bobbing duck
            if isPlaced {
                SorterAnimalPieceView(kind: .duck, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                    .frame(width: w * 0.48, height: h * 0.44)
                    .offset(y: isCelebrating && !reduceMotion ? h * 0.02 : h * 0.09)
            } else {
                ZStack {
                    Ellipse()
                        .fill(CalmColors.surfaceSubtle.color.opacity(0.88))
                        .overlay(
                            Ellipse()
                                .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                        )
                    SorterInsetSilhouetteView(piece: .duck)
                        .frame(width: w * 0.36, height: h * 0.32)
                }
                .frame(width: w * 0.50, height: h * 0.42)
                .offset(y: h * 0.12)
            }
        }
    }

    private func burrowScene(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Warm sunlit sky wash
            CalmColors.accentOchreTint.color.opacity(0.65)

            // Curved grassy hillside mound
            HillsideMoundShape()
                .fill(CalmColors.accentOchre.color.opacity(0.70))
                .frame(width: w * 0.96, height: h * 0.74)
                .offset(y: h * 0.16)

            // Soft sage grass crest & tufts
            HillsideGrassCapShape()
                .fill(CalmColors.accentSage.color)
                .frame(width: w * 0.92, height: h * 0.26)
                .offset(y: -h * 0.14)

            // Arched cozy burrow opening
            ZStack(alignment: .bottom) {
                BurrowArchShape()
                    .fill(CalmColors.surfaceSubtle.color)
                    .overlay(
                        BurrowArchShape()
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                    )

                if isPlaced {
                    SorterAnimalPieceView(kind: .rabbit, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                        .frame(width: w * 0.44, height: h * 0.46)
                        .offset(y: isCelebrating && !reduceMotion ? -6 : 0)
                        .padding(.bottom, 4)
                } else {
                    SorterInsetSilhouetteView(piece: .rabbit)
                        .frame(width: w * 0.34, height: h * 0.38)
                        .padding(.bottom, 6)
                }
            }
            .frame(width: w * 0.52, height: h * 0.50)
            .offset(y: h * 0.20)
        }
    }

    // MARK: - Board 2 Scenes (Favorite Foods)

    private func foodScene<Food: View>(
        w: CGFloat,
        h: CGFloat,
        skyTint: Color,
        @ViewBuilder food: () -> Food
    ) -> some View {
        ZStack {
            // Soft painted wooden garden/meadow backdrop
            VStack(spacing: 0) {
                skyTint.opacity(0.55)
                CalmColors.accentSageTint.color.opacity(0.65).frame(height: h * 0.38)
            }

            // Wooden table / garden patch base
            Ellipse()
                .fill(CalmColors.surfaceSubtle.color.opacity(0.70))
                .frame(width: w * 0.86, height: h * 0.30)
                .offset(y: h * 0.30)

            HStack(spacing: w * 0.04) {
                // Left: Recessed animal cutout or nibbling animal
                ZStack {
                    if !isPlaced {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(CalmColors.surfaceSubtle.color)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                            )
                        SorterInsetSilhouetteView(piece: slot.piece)
                            .frame(width: w * 0.32, height: h * 0.34)
                    } else {
                        SorterAnimalPieceView(kind: slot.piece, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                            .frame(width: w * 0.44, height: h * 0.44)
                            .offset(
                                x: isCelebrating && !reduceMotion ? 4 : 0,
                                y: isCelebrating && !reduceMotion ? -3 : 0
                            )
                    }
                }
                .frame(width: w * 0.46, height: h * 0.48)

                // Right: Tactile favorite food illustration
                food()
            }
            .offset(y: h * 0.06)
        }
    }

    // MARK: - Board 3 Scenes (Baby to Parent)

    private func parentScene<Parent: View>(
        w: CGFloat,
        h: CGFloat,
        backdropTint: Color,
        @ViewBuilder parent: () -> Parent
    ) -> some View {
        ZStack {
            VStack(spacing: 0) {
                backdropTint.opacity(0.55)
                CalmColors.accentSageTint.color.opacity(0.75).frame(height: h * 0.36)
            }

            // Cozy meadow/nest ground oval
            Ellipse()
                .fill(CalmColors.accentOchreTint.color.opacity(0.80))
                .frame(width: w * 0.86, height: h * 0.28)
                .offset(y: h * 0.30)

            HStack(alignment: .bottom, spacing: isPlaced && isCelebrating && !reduceMotion ? -w * 0.04 : w * 0.02) {
                // Parent animal on the left
                parent()
                    .offset(x: isPlaced && isCelebrating && !reduceMotion ? 3 : 0)

                // Baby recessed spot or snuggling baby on the right
                ZStack {
                    if !isPlaced {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(CalmColors.surfaceSubtle.color)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                            )
                        SorterInsetSilhouetteView(piece: slot.piece)
                            .frame(width: w * 0.26, height: h * 0.26)
                    } else {
                        SorterAnimalPieceView(kind: slot.piece, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                            .frame(width: w * 0.34, height: h * 0.34)
                            .offset(
                                x: isCelebrating && !reduceMotion ? -4 : 0,
                                y: isCelebrating && !reduceMotion ? -3 : 0
                            )
                    }
                }
                .frame(width: w * 0.36, height: h * 0.38)
            }
            .offset(y: h * 0.08)
        }
    }

    private func parentPondScene(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            VStack(spacing: 0) {
                CalmColors.accentDustySkyTint.color.opacity(0.65)
                CalmColors.accentSageTint.color.frame(height: h * 0.52)
            }

            Ellipse()
                .fill(CalmColors.accentDustySky.color.opacity(0.82))
                .frame(width: w * 0.90, height: h * 0.54)
                .offset(y: h * 0.16)

            NotchedLilyPadShape()
                .fill(CalmColors.accentSage.color)
                .frame(width: w * 0.18, height: h * 0.11)
                .offset(x: -w * 0.30, y: h * 0.28)

            if isCelebrating && !reduceMotion {
                Ellipse()
                    .stroke(CalmColors.illustrationCream.opacity(0.60), lineWidth: 1.4)
                    .frame(width: w * 0.72, height: h * 0.22)
                    .offset(y: h * 0.26)
            }

            HStack(alignment: .bottom, spacing: isPlaced && isCelebrating && !reduceMotion ? -w * 0.02 : w * 0.02) {
                // Mother Duck
                SorterAnimalPieceView(kind: .duck, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                    .frame(width: w * 0.46, height: h * 0.44)

                // Duckling cutout or paddling duckling
                ZStack {
                    if !isPlaced {
                        Ellipse()
                            .fill(CalmColors.surfaceSubtle.color.opacity(0.90))
                            .overlay(
                                Ellipse()
                                    .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.5)
                            )
                        SorterInsetSilhouetteView(piece: .duckling)
                            .frame(width: w * 0.26, height: h * 0.24)
                    } else {
                        SorterAnimalPieceView(kind: .duckling, isCelebrating: isCelebrating, reduceMotion: reduceMotion)
                            .frame(width: w * 0.34, height: h * 0.32)
                            .offset(
                                x: isCelebrating && !reduceMotion ? -4 : 0,
                                y: isCelebrating && !reduceMotion ? -3 : 0
                            )
                    }
                }
                .frame(width: w * 0.36, height: h * 0.34)
            }
            .offset(y: h * 0.08)
        }
    }
}

// MARK: - Recessed Inset Silhouettes (Full-Opacity `inkSecondary` >= 4.8:1 Contrast)

struct SorterInsetSilhouetteView: View {
    let piece: SorterPieceKind

    var body: some View {
        let fill = CalmColors.inkSecondary.color
        switch piece {
        case .cow, .calf:
            CowSilhouetteShape().fill(fill)
        case .owl:
            OwlSilhouetteShape().fill(fill)
        case .duck, .duckling:
            DuckSilhouetteShape().fill(fill)
        case .rabbit:
            RabbitSilhouetteShape().fill(fill)
        case .bear:
            BearSilhouetteShape().fill(fill)
        case .squirrel:
            SquirrelSilhouetteShape().fill(fill)
        case .chick:
            ChickSilhouetteShape().fill(fill)
        case .lamb:
            SheepSilhouetteShape().fill(fill)
        }
    }
}

// MARK: - Organic Curved Path Animal Pieces (All 10 Animals)

struct SorterAnimalPieceView: View {
    let kind: SorterPieceKind
    let isCelebrating: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            switch kind {
            case .cow:
                cowPiece(w: w, h: h, isBaby: false)
            case .calf:
                cowPiece(w: w, h: h, isBaby: true)
            case .owl:
                owlPiece(w: w, h: h)
            case .duck:
                duckPiece(w: w, h: h, isBaby: false)
            case .duckling:
                duckPiece(w: w, h: h, isBaby: true)
            case .rabbit:
                rabbitPiece(w: w, h: h)
            case .bear:
                bearPiece(w: w, h: h)
            case .squirrel:
                squirrelPiece(w: w, h: h)
            case .chick:
                chickPiece(w: w, h: h)
            case .lamb:
                lambPiece(w: w, h: h)
            }
        }
    }

    // MARK: Cow & Calf

    private func cowPiece(w: CGFloat, h: CGFloat, isBaby: Bool) -> some View {
        let scale: CGFloat = isBaby ? 0.86 : 1.0
        return ZStack {
            // Legs
            HStack(spacing: w * 0.24) {
                Capsule().fill(CalmColors.illustrationCream).frame(width: w * 0.11, height: h * 0.26)
                Capsule().fill(CalmColors.illustrationCream).frame(width: w * 0.11, height: h * 0.26)
            }
            .offset(x: w * 0.06, y: h * 0.28)

            // Curved cow body
            OrganicOvalBodyShape()
                .fill(CalmColors.illustrationCream)
                .overlay(
                    OrganicOvalBodyShape()
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1.4)
                )
                .frame(width: w * 0.66, height: h * 0.48)
                .offset(x: w * 0.08, y: h * 0.08)

            // Organic spots
            OrganicSpotShape()
                .fill(CalmColors.inkSecondary.lightColor)
                .frame(width: w * 0.22, height: h * 0.20)
                .offset(x: w * 0.14, y: h * 0.02)
            if !isBaby {
                Circle()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.13, height: w * 0.13)
                    .offset(x: w * 0.28, y: h * 0.14)
            }

            // Head (proportionally larger on baby calf)
            ZStack {
                // Soft horns (adult cow only)
                if !isBaby {
                    HStack(spacing: w * 0.18) {
                        CurvedHornShape(flipped: false)
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: w * 0.12, height: h * 0.14)
                        CurvedHornShape(flipped: true)
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: w * 0.12, height: h * 0.14)
                    }
                    .offset(y: -h * 0.19)
                }

                // Rounded ears
                HStack(spacing: w * 0.30) {
                    Ellipse().fill(CalmColors.illustrationCream).frame(width: w * 0.14, height: h * 0.09)
                    Ellipse().fill(CalmColors.illustrationCream).frame(width: w * 0.14, height: h * 0.09)
                }
                .offset(y: -h * 0.10)

                // Face oval
                RoundedRectangle(cornerRadius: w * 0.18, style: .continuous)
                    .fill(CalmColors.illustrationCream)
                    .overlay(
                        RoundedRectangle(cornerRadius: w * 0.18, style: .continuous)
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.2)
                    )
                    .frame(width: w * (isBaby ? 0.38 : 0.34), height: h * (isBaby ? 0.36 : 0.32))

                // Warm terracotta muzzle
                Capsule()
                    .fill(CalmColors.accentTerracotta.color.opacity(0.60))
                    .frame(width: w * 0.28, height: h * 0.15)
                    .offset(y: h * 0.09)

                // Nostrils
                HStack(spacing: w * 0.09) {
                    Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(2.5, w * 0.04))
                    Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(2.5, w * 0.04))
                }
                .offset(y: h * 0.09)

                // Calm eyes (smiling arcs when celebrating)
                AnimalEyesPair(
                    isHappyClosed: isCelebrating,
                    spacing: w * 0.12,
                    dotSize: max(3.5, w * 0.06)
                )
                .offset(y: -h * 0.04)
            }
            .offset(
                x: -w * 0.22,
                y: isCelebrating && !reduceMotion ? -h * 0.02 : -h * 0.08
            )
        }
        .scaleEffect(scale)
        .frame(width: w, height: h)
    }

    // MARK: Owl

    private func owlPiece(w: CGFloat, h: CGFloat) -> some View {
        let wingSpread: Double = isCelebrating && !reduceMotion ? 26 : 0
        return ZStack {
            // Left & right scalloped wings (spread smoothly on match celebration!)
            OwlWingShape(flipped: false)
                .fill(CalmColors.accentSoftPlum.color)
                .frame(width: w * 0.26, height: h * 0.44)
                .rotationEffect(.degrees(wingSpread), anchor: .topTrailing)
                .offset(x: -w * 0.28, y: h * 0.08)

            OwlWingShape(flipped: true)
                .fill(CalmColors.accentSoftPlum.color)
                .frame(width: w * 0.26, height: h * 0.44)
                .rotationEffect(.degrees(-wingSpread), anchor: .topLeading)
                .offset(x: w * 0.28, y: h * 0.08)

            // Ear tufts & plump oval body
            OwlSilhouetteShape()
                .fill(CalmColors.accentSoftPlum.color)
                .frame(width: w * 0.66, height: h * 0.80)

            // Heart-shaped cream facial disc
            HeartFacialDiscShape()
                .fill(CalmColors.illustrationCream)
                .frame(width: w * 0.50, height: h * 0.34)
                .offset(y: -h * 0.08)

            // Cream scalloped belly patch
            Ellipse()
                .fill(CalmColors.illustrationCream.opacity(0.92))
                .frame(width: w * 0.36, height: h * 0.28)
                .offset(y: h * 0.22)

            // Warm ochre beak
            TriangleBeakShape()
                .fill(CalmColors.accentOchre.color)
                .frame(width: w * 0.14, height: h * 0.12)
                .offset(y: -h * 0.01)

            // Big warm espresso eyes (blink/smile on match!)
            AnimalEyesPair(
                isHappyClosed: isCelebrating,
                spacing: w * 0.16,
                dotSize: max(4.5, w * 0.09)
            )
            .offset(y: -h * 0.10)
        }
        .frame(width: w, height: h)
    }

    // MARK: Duck & Duckling

    private func duckPiece(w: CGFloat, h: CGFloat, isBaby: Bool) -> some View {
        let bodyColor = isBaby ? CalmColors.accentOchre.color : CalmColors.illustrationCream
        let headColor = isBaby ? CalmColors.accentOchre.color : CalmColors.accentSage.color
        let billColor = isBaby ? CalmColors.accentTerracotta.color : CalmColors.accentOchre.color
        let wingColor = isBaby ? CalmColors.illustrationCream : CalmColors.accentOchreTint.lightColor

        return ZStack {
            // Smooth waterfowl silhouette body
            DuckBodyCurveShape()
                .fill(bodyColor)
                .overlay(
                    DuckBodyCurveShape()
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1.3)
                )
                .frame(width: w * (isBaby ? 0.68 : 0.78), height: h * (isBaby ? 0.44 : 0.46))
                .offset(x: w * 0.06, y: h * 0.16)

            // Neck & round head
            Circle()
                .fill(headColor)
                .frame(width: w * (isBaby ? 0.40 : 0.36), height: w * (isBaby ? 0.40 : 0.36))
                .offset(x: -w * 0.14, y: -h * 0.12)

            // Unmistakable wide flat rounded bill
            RoundedBillShape()
                .fill(billColor)
                .frame(width: w * (isBaby ? 0.18 : 0.24), height: h * 0.13)
                .offset(x: -w * (isBaby ? 0.34 : 0.37), y: -h * 0.10)

            // Teardrop folded wing
            TeardropWingShape()
                .fill(wingColor)
                .overlay(
                    TeardropWingShape()
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1.0)
                )
                .frame(width: w * 0.34, height: h * 0.20)
                .offset(x: w * 0.10, y: h * 0.14)

            // Calm eye
            AnimalSingleEye(
                isHappyClosed: isCelebrating,
                dotSize: max(3.5, w * 0.07)
            )
            .offset(x: -w * 0.19, y: -h * 0.15)
        }
        .frame(width: w, height: h)
    }

    // MARK: Rabbit

    private func rabbitPiece(w: CGFloat, h: CGFloat) -> some View {
        let earWiggle: Double = isCelebrating && !reduceMotion ? 10 : 0
        return ZStack {
            // Fluffy cotton tail
            Circle()
                .fill(CalmColors.illustrationCream)
                .overlay(Circle().stroke(CalmColors.borderHairline.color, lineWidth: 1.2))
                .frame(width: w * 0.18, height: w * 0.18)
                .offset(x: w * 0.32, y: h * 0.16)

            // Two tall rounded upright ears (one slightly tilted)
            ZStack {
                Capsule()
                    .fill(CalmColors.illustrationCream)
                    .overlay(Capsule().stroke(CalmColors.borderHairline.color, lineWidth: 1.2))
                    .frame(width: w * 0.16, height: h * 0.44)
                Capsule()
                    .fill(CalmColors.accentTerracotta.color.opacity(0.55))
                    .frame(width: w * 0.07, height: h * 0.28)
            }
            .rotationEffect(.degrees(-12 - earWiggle), anchor: .bottom)
            .offset(x: -w * 0.14, y: -h * 0.22)

            ZStack {
                Capsule()
                    .fill(CalmColors.illustrationCream)
                    .overlay(Capsule().stroke(CalmColors.borderHairline.color, lineWidth: 1.2))
                    .frame(width: w * 0.16, height: h * 0.44)
                Capsule()
                    .fill(CalmColors.accentTerracotta.color.opacity(0.55))
                    .frame(width: w * 0.07, height: h * 0.28)
            }
            .rotationEffect(.degrees(10 + earWiggle), anchor: .bottom)
            .offset(x: w * 0.04, y: -h * 0.23)

            // Plump hunched bunny body
            OrganicOvalBodyShape()
                .fill(CalmColors.illustrationCream)
                .overlay(
                    OrganicOvalBodyShape()
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1.4)
                )
                .frame(width: w * 0.62, height: h * 0.46)
                .offset(x: w * 0.04, y: h * 0.16)

            // Round head
            Circle()
                .fill(CalmColors.illustrationCream)
                .overlay(Circle().stroke(CalmColors.borderHairline.color, lineWidth: 1.2))
                .frame(width: w * 0.38, height: w * 0.38)
                .offset(x: -w * 0.12, y: h * 0.02)

            // Terracotta nose & calm eye
            Circle()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: max(4, w * 0.08))
                .offset(x: -w * 0.28, y: h * 0.06)

            AnimalSingleEye(
                isHappyClosed: isCelebrating,
                dotSize: max(3.5, w * 0.07)
            )
            .offset(x: -w * 0.16, y: -h * 0.02)
        }
        .frame(width: w, height: h)
    }

    // MARK: Bear

    private func bearPiece(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Rounded ears
            HStack(spacing: w * 0.32) {
                ZStack {
                    Circle().fill(CalmColors.accentOchre.color).frame(width: w * 0.22, height: w * 0.22)
                    Circle().fill(CalmColors.illustrationCream.opacity(0.75)).frame(width: w * 0.10, height: w * 0.10)
                }
                ZStack {
                    Circle().fill(CalmColors.accentOchre.color).frame(width: w * 0.22, height: w * 0.22)
                    Circle().fill(CalmColors.illustrationCream.opacity(0.75)).frame(width: w * 0.10, height: w * 0.10)
                }
            }
            .offset(y: -h * 0.26)

            // Cozy plump bear body/head
            RoundedRectangle(cornerRadius: w * 0.32, style: .continuous)
                .fill(CalmColors.accentOchre.color)
                .frame(width: w * 0.72, height: h * 0.68)
                .offset(y: h * 0.06)

            // Broad cream muzzle
            Ellipse()
                .fill(CalmColors.illustrationCream)
                .frame(width: w * 0.38, height: h * 0.26)
                .offset(y: h * 0.12)

            // Warm espresso nose
            Ellipse()
                .fill(CalmColors.inkPrimary.lightColor)
                .frame(width: w * 0.14, height: h * 0.09)
                .offset(y: h * 0.06)

            // Calm eyes
            AnimalEyesPair(
                isHappyClosed: isCelebrating,
                spacing: w * 0.22,
                dotSize: max(4, w * 0.08)
            )
            .offset(y: -h * 0.06)
        }
        .frame(width: w, height: h)
    }

    // MARK: Squirrel

    private func squirrelPiece(w: CGFloat, h: CGFloat) -> some View {
        let tailFlick: Double = isCelebrating && !reduceMotion ? 12 : 0
        return ZStack {
            // Signature big S-curved bushy tail
            SquirrelTailShape()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: w * 0.44, height: h * 0.70)
                .rotationEffect(.degrees(tailFlick), anchor: .bottomLeading)
                .offset(x: w * 0.20, y: -h * 0.02)

            // Upright body
            OrganicOvalBodyShape()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: w * 0.44, height: h * 0.52)
                .offset(x: -w * 0.06, y: h * 0.14)

            // Cream chest bib
            Ellipse()
                .fill(CalmColors.illustrationCream)
                .frame(width: w * 0.20, height: h * 0.30)
                .offset(x: -w * 0.16, y: h * 0.16)

            // Pointed ear & round head
            Ellipse()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: w * 0.12, height: h * 0.18)
                .offset(x: -w * 0.04, y: -h * 0.28)

            Circle()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: w * 0.34, height: w * 0.34)
                .offset(x: -w * 0.12, y: -h * 0.12)

            // Espresso nose & eye
            Circle()
                .fill(CalmColors.inkPrimary.lightColor)
                .frame(width: max(3.5, w * 0.07))
                .offset(x: -w * 0.28, y: -h * 0.10)

            AnimalSingleEye(
                isHappyClosed: isCelebrating,
                dotSize: max(3.5, w * 0.07)
            )
            .offset(x: -w * 0.17, y: -h * 0.15)
        }
        .frame(width: w, height: h)
    }

    // MARK: Baby Chick

    private func chickPiece(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Tiny feet
            HStack(spacing: w * 0.14) {
                Capsule().fill(CalmColors.accentTerracotta.color).frame(width: w * 0.06, height: h * 0.14)
                Capsule().fill(CalmColors.accentTerracotta.color).frame(width: w * 0.06, height: h * 0.14)
            }
            .offset(y: h * 0.34)

            // Cute 2-feather head tuft
            HStack(spacing: 2) {
                Capsule().fill(CalmColors.accentOchre.color).frame(width: w * 0.07, height: h * 0.15).rotationEffect(.degrees(-18))
                Capsule().fill(CalmColors.accentOchre.color).frame(width: w * 0.07, height: h * 0.13).rotationEffect(.degrees(16))
            }
            .offset(x: -w * 0.04, y: -h * 0.30)

            // Plump round fuzzy baby body + big head
            Circle()
                .fill(CalmColors.accentOchre.color)
                .frame(width: w * 0.56, height: w * 0.56)
                .offset(y: h * 0.04)

            // Stubby cream wing
            TeardropWingShape()
                .fill(CalmColors.illustrationCream)
                .frame(width: w * 0.24, height: h * 0.18)
                .offset(x: w * 0.10, y: h * 0.08)

            // Tiny terracotta beak
            TriangleBeakShape()
                .fill(CalmColors.accentTerracotta.color)
                .rotationEffect(.degrees(90))
                .frame(width: w * 0.14, height: h * 0.12)
                .offset(x: -w * 0.30, y: -h * 0.02)

            // Calm eye
            AnimalSingleEye(
                isHappyClosed: isCelebrating,
                dotSize: max(3.5, w * 0.07)
            )
            .offset(x: -w * 0.12, y: -h * 0.06)
        }
        .frame(width: w, height: h)
    }

    // MARK: Tiny Lamb

    private func lambPiece(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Tiny legs
            HStack(spacing: w * 0.20) {
                Capsule().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.09, height: h * 0.22)
                Capsule().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.09, height: h * 0.22)
            }
            .offset(x: w * 0.06, y: h * 0.26)

            // 6-lobe scalloped wool cloud
            ScallopedFleeceShape()
                .fill(CalmColors.illustrationCream)
                .overlay(
                    ScallopedFleeceShape()
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1.3)
                )
                .frame(width: w * 0.66, height: h * 0.52)
                .offset(x: w * 0.06, y: h * 0.04)

            // Floppy baby ears & warm face
            ZStack {
                HStack(spacing: w * 0.24) {
                    Ellipse().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.14, height: h * 0.08).rotationEffect(.degrees(-25))
                    Ellipse().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.14, height: h * 0.08).rotationEffect(.degrees(25))
                }
                .offset(y: -h * 0.04)

                Circle()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.30, height: w * 0.30)

                // Soft cream eye highlight on dark face
                if isCelebrating {
                    HappyEyeArcShape()
                        .stroke(CalmColors.illustrationCream, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                        .frame(width: w * 0.09, height: h * 0.06)
                        .offset(x: -w * 0.05, y: -h * 0.02)
                } else {
                    Circle()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: max(3.5, w * 0.06))
                        .offset(x: -w * 0.06, y: -h * 0.03)
                }
            }
            .offset(x: -w * 0.22, y: -h * 0.04)
        }
        .frame(width: w, height: h)
    }
}

// MARK: - Board 2 Food Illustrations

private struct CarrotIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // 3-frond leafy sage crown
                HStack(spacing: -w * 0.04) {
                    Capsule().fill(CalmColors.accentSage.color).frame(width: w * 0.18, height: h * 0.34).rotationEffect(.degrees(-26))
                    Capsule().fill(CalmColors.accentSage.color).frame(width: w * 0.20, height: h * 0.38)
                    Capsule().fill(CalmColors.accentSage.color).frame(width: w * 0.18, height: h * 0.34).rotationEffect(.degrees(26))
                }
                .offset(y: -h * 0.30)

                // Tapered organic terracotta carrot root
                CarrotRootShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.56, height: h * 0.72)
                    .offset(y: h * 0.12)

                // Subtle horizontal carrot ridges
                VStack(spacing: h * 0.10) {
                    Capsule().fill(CalmColors.inkPrimary.lightColor.opacity(0.22)).frame(width: w * 0.24, height: 2)
                    Capsule().fill(CalmColors.inkPrimary.lightColor.opacity(0.22)).frame(width: w * 0.18, height: 2)
                }
                .offset(x: -w * 0.04, y: h * 0.08)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct WoodlandBerriesIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Scalloped sage bramble leaves
                Ellipse()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.46, height: h * 0.32)
                    .rotationEffect(.degrees(-32))
                    .offset(x: -w * 0.18, y: -h * 0.18)
                Ellipse()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.46, height: h * 0.32)
                    .rotationEffect(.degrees(30))
                    .offset(x: w * 0.18, y: -h * 0.16)

                // Cluster of 6 plump berries
                let r = min(w, h) * 0.24
                Circle().fill(CalmColors.accentSoftPlum.color).frame(width: r, height: r).offset(x: -r * 0.65, y: 0)
                Circle().fill(CalmColors.accentTerracotta.color).frame(width: r, height: r).offset(x: r * 0.65, y: 0)
                Circle().fill(CalmColors.accentSoftPlum.color).frame(width: r, height: r).offset(x: 0, y: -r * 0.35)
                Circle().fill(CalmColors.accentTerracotta.color).frame(width: r, height: r).offset(x: -r * 0.35, y: r * 0.58)
                Circle().fill(CalmColors.accentSoftPlum.color).frame(width: r, height: r).offset(x: r * 0.40, y: r * 0.56)
                Circle().fill(CalmColors.accentSoftPlum.color).frame(width: r, height: r).offset(x: 0, y: r * 0.16)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct HayBaleIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Bundled ochre hay sheaf
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.88, height: h * 0.62)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(CalmColors.borderHairline.color, lineWidth: 1.2)
                    )

                // Horizontal straw texture lines
                VStack(spacing: h * 0.12) {
                    Capsule().fill(CalmColors.illustrationCream.opacity(0.45)).frame(width: w * 0.70, height: 2)
                    Capsule().fill(CalmColors.illustrationCream.opacity(0.45)).frame(width: w * 0.64, height: 2)
                }

                // Two twine bands
                HStack(spacing: w * 0.26) {
                    Capsule().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.07, height: h * 0.64)
                    Capsule().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.07, height: h * 0.64)
                }
            }
            .frame(width: w, height: h)
        }
    }
}

private struct AcornIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Curved stem
                Capsule()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.10, height: h * 0.22)
                    .rotationEffect(.degrees(14))
                    .offset(x: w * 0.04, y: -h * 0.36)

                // Plump ochre nut body
                AcornNutShape()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.62, height: h * 0.62)
                    .offset(y: h * 0.16)

                // Bark cap
                AcornCapShape()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.74, height: h * 0.34)
                    .offset(y: -h * 0.14)
            }
            .frame(width: w, height: h)
        }
    }
}

// MARK: - Board 3 Parent Illustrations (Hen & Sheep)

private struct MotherHenIllustration: View {
    let isCelebrating: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Warm straw nest
                Ellipse()
                    .fill(CalmColors.accentOchre.color.opacity(0.65))
                    .frame(width: w * 0.88, height: h * 0.26)
                    .offset(y: h * 0.32)

                // Plump terracotta hen body
                DuckBodyCurveShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.76, height: h * 0.56)
                    .scaleEffect(x: -1, y: 1) // Face toward right (toward baby chick)
                    .offset(x: -w * 0.04, y: h * 0.08)

                // Scalloped comb
                HStack(spacing: -w * 0.02) {
                    Circle().fill(CalmColors.accentTerracotta.color).frame(width: w * 0.12)
                    Circle().fill(CalmColors.accentTerracotta.color).frame(width: w * 0.14)
                    Circle().fill(CalmColors.accentTerracotta.color).frame(width: w * 0.11)
                }
                .offset(x: w * 0.12, y: -h * 0.28)

                // Head
                Circle()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.34, height: w * 0.34)
                    .offset(x: w * 0.14, y: -h * 0.14)

                // Folded cream wing
                TeardropWingShape()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.32, height: h * 0.22)
                    .offset(x: -w * 0.08, y: h * 0.08)

                // Ochre beak
                TriangleBeakShape()
                    .fill(CalmColors.accentOchre.color)
                    .rotationEffect(.degrees(-90))
                    .frame(width: w * 0.14, height: h * 0.11)
                    .offset(x: w * 0.33, y: -h * 0.13)

                // Warm eye
                AnimalSingleEye(isHappyClosed: isCelebrating, dotSize: max(3.5, w * 0.07))
                    .offset(x: w * 0.18, y: -h * 0.16)
            }
            .frame(width: w, height: h)
        }
    }
}

private struct MotherSheepIllustration: View {
    let isCelebrating: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Legs
                HStack(spacing: w * 0.26) {
                    Capsule().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.09, height: h * 0.24)
                    Capsule().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.09, height: h * 0.24)
                }
                .offset(x: -w * 0.04, y: h * 0.28)

                // Full-size scalloped fleece
                ScallopedFleeceShape()
                    .fill(CalmColors.illustrationCream)
                    .overlay(
                        ScallopedFleeceShape()
                            .stroke(CalmColors.borderHairline.color, lineWidth: 1.4)
                    )
                    .frame(width: w * 0.74, height: h * 0.56)
                    .offset(x: -w * 0.06, y: h * 0.04)

                // Mother face facing right toward baby lamb
                ZStack {
                    HStack(spacing: w * 0.22) {
                        Ellipse().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.14, height: h * 0.08).rotationEffect(.degrees(-22))
                        Ellipse().fill(CalmColors.inkSecondary.lightColor).frame(width: w * 0.14, height: h * 0.08).rotationEffect(.degrees(22))
                    }
                    .offset(y: -h * 0.05)

                    Circle()
                        .fill(CalmColors.inkSecondary.lightColor)
                        .frame(width: w * 0.30, height: w * 0.30)

                    if isCelebrating {
                        HappyEyeArcShape()
                            .stroke(CalmColors.illustrationCream, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: w * 0.09, height: h * 0.06)
                            .offset(x: w * 0.05, y: -h * 0.02)
                    } else {
                        Circle()
                            .fill(CalmColors.illustrationCream)
                            .frame(width: max(3.5, w * 0.06))
                            .offset(x: w * 0.06, y: -h * 0.03)
                    }
                }
                .offset(x: w * 0.24, y: -h * 0.04)
            }
            .frame(width: w, height: h)
        }
    }
}

// MARK: - Shared Eye Components

private struct AnimalEyesPair: View {
    let isHappyClosed: Bool
    let spacing: CGFloat
    let dotSize: CGFloat

    var body: some View {
        HStack(spacing: spacing) {
            AnimalSingleEye(isHappyClosed: isHappyClosed, dotSize: dotSize)
            AnimalSingleEye(isHappyClosed: isHappyClosed, dotSize: dotSize)
        }
    }
}

private struct AnimalSingleEye: View {
    let isHappyClosed: Bool
    let dotSize: CGFloat

    var body: some View {
        if isHappyClosed {
            HappyEyeArcShape()
                .stroke(
                    CalmColors.inkPrimary.lightColor,
                    style: StrokeStyle(lineWidth: max(1.6, dotSize * 0.32), lineCap: .round)
                )
                .frame(width: dotSize * 1.45, height: dotSize * 0.9)
        } else {
            Circle()
                .fill(CalmColors.inkPrimary.lightColor)
                .frame(width: dotSize, height: dotSize)
        }
    }
}

// MARK: - Organic Bespoke Path Shapes

private struct HappyEyeArcShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

private struct OrganicOvalBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.16, y: h * 0.50))
        path.addCurve(
            to: CGPoint(x: w * 0.84, y: h * 0.50),
            control1: CGPoint(x: w * 0.16, y: h * 0.04),
            control2: CGPoint(x: w * 0.84, y: h * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.16, y: h * 0.50),
            control1: CGPoint(x: w * 0.86, y: h * 0.96),
            control2: CGPoint(x: w * 0.14, y: h * 0.96)
        )
        path.closeSubpath()
        return path
    }
}

private struct OrganicSpotShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.20, y: h * 0.40))
        path.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.15), control: CGPoint(x: w * 0.35, y: h * 0.05))
        path.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.64), control: CGPoint(x: w * 0.98, y: h * 0.32))
        path.addQuadCurve(to: CGPoint(x: w * 0.32, y: h * 0.86), control: CGPoint(x: w * 0.65, y: h * 0.96))
        path.addQuadCurve(to: CGPoint(x: w * 0.20, y: h * 0.40), control: CGPoint(x: w * 0.04, y: h * 0.72))
        path.closeSubpath()
        return path
    }
}

private struct CurvedHornShape: Shape {
    let flipped: Bool
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        if !flipped {
            path.move(to: CGPoint(x: w * 0.75, y: h))
            path.addQuadCurve(to: CGPoint(x: w * 0.20, y: h * 0.10), control: CGPoint(x: w * 0.12, y: h * 0.65))
            path.addQuadCurve(to: CGPoint(x: w * 0.95, y: h * 0.75), control: CGPoint(x: w * 0.65, y: h * 0.30))
        } else {
            path.move(to: CGPoint(x: w * 0.25, y: h))
            path.addQuadCurve(to: CGPoint(x: w * 0.80, y: h * 0.10), control: CGPoint(x: w * 0.88, y: h * 0.65))
            path.addQuadCurve(to: CGPoint(x: w * 0.05, y: h * 0.75), control: CGPoint(x: w * 0.35, y: h * 0.30))
        }
        path.closeSubpath()
        return path
    }
}

private struct DuckBodyCurveShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.10, y: h * 0.46))
        path.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.34), control: CGPoint(x: w * 0.35, y: h * 0.12))
        // Upturned tail
        path.addQuadCurve(to: CGPoint(x: w * 0.96, y: h * 0.12), control: CGPoint(x: w * 0.88, y: h * 0.26))
        path.addQuadCurve(to: CGPoint(x: w * 0.78, y: h * 0.86), control: CGPoint(x: w * 0.98, y: h * 0.62))
        path.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.84), control: CGPoint(x: w * 0.46, y: h * 1.00))
        path.addQuadCurve(to: CGPoint(x: w * 0.10, y: h * 0.46), control: CGPoint(x: 0, y: h * 0.70))
        path.closeSubpath()
        return path
    }
}

private struct RoundedBillShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w, y: h * 0.20))
        path.addQuadCurve(to: CGPoint(x: w * 0.16, y: h * 0.26), control: CGPoint(x: w * 0.52, y: h * 0.06))
        path.addQuadCurve(to: CGPoint(x: w * 0.16, y: h * 0.82), control: CGPoint(x: -w * 0.06, y: h * 0.56))
        path.addQuadCurve(to: CGPoint(x: w, y: h * 0.84), control: CGPoint(x: w * 0.55, y: h * 0.96))
        path.closeSubpath()
        return path
    }
}

private struct TeardropWingShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.08, y: h * 0.48))
        path.addQuadCurve(to: CGPoint(x: w * 0.94, y: h * 0.34), control: CGPoint(x: w * 0.42, y: -h * 0.08))
        path.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.48), control: CGPoint(x: w * 0.56, y: h * 1.08))
        path.closeSubpath()
        return path
    }
}

private struct OwlWingShape: Shape {
    let flipped: Bool
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        if !flipped {
            path.move(to: CGPoint(x: w * 0.90, y: h * 0.08))
            path.addQuadCurve(to: CGPoint(x: w * 0.12, y: h * 0.72), control: CGPoint(x: w * 0.06, y: h * 0.28))
            path.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.92), control: CGPoint(x: w * 0.38, y: h * 1.02))
            path.closeSubpath()
        } else {
            path.move(to: CGPoint(x: w * 0.10, y: h * 0.08))
            path.addQuadCurve(to: CGPoint(x: w * 0.88, y: h * 0.72), control: CGPoint(x: w * 0.94, y: h * 0.28))
            path.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.92), control: CGPoint(x: w * 0.62, y: h * 1.02))
            path.closeSubpath()
        }
        return path
    }
}

private struct HeartFacialDiscShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.28))
        path.addCurve(
            to: CGPoint(x: w * 0.06, y: h * 0.42),
            control1: CGPoint(x: w * 0.38, y: 0),
            control2: CGPoint(x: w * 0.06, y: h * 0.06)
        )
        path.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.96), control: CGPoint(x: w * 0.08, y: h * 0.86))
        path.addQuadCurve(to: CGPoint(x: w * 0.94, y: h * 0.42), control: CGPoint(x: w * 0.92, y: h * 0.86))
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.28),
            control1: CGPoint(x: w * 0.94, y: h * 0.06),
            control2: CGPoint(x: w * 0.62, y: 0)
        )
        path.closeSubpath()
        return path
    }
}

private struct TriangleBeakShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.midX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

private struct SquirrelTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.16, y: h * 0.88))
        path.addCurve(
            to: CGPoint(x: w * 0.42, y: h * 0.06),
            control1: CGPoint(x: w * 0.98, y: h * 0.72),
            control2: CGPoint(x: w * 1.02, y: h * 0.08)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.22, y: h * 0.34),
            control: CGPoint(x: w * 0.06, y: h * 0.06)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.16, y: h * 0.88),
            control1: CGPoint(x: w * 0.56, y: h * 0.46),
            control2: CGPoint(x: w * 0.42, y: h * 0.78)
        )
        path.closeSubpath()
        return path
    }
}

private struct ScallopedFleeceShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let cx = w * 0.50
        let cy = h * 0.50
        let lobes = 8
        var path = Path()
        for i in 0..<lobes {
            let angle = (Double(i) / Double(lobes)) * 2.0 * .pi
            let lx = cx + CGFloat(cos(angle)) * w * 0.27
            let ly = cy + CGFloat(sin(angle)) * h * 0.23
            let r = min(w, h) * 0.26
            path.addEllipse(in: CGRect(x: lx - r, y: ly - r, width: r * 2, height: r * 2))
        }
        path.addEllipse(in: CGRect(x: w * 0.18, y: h * 0.18, width: w * 0.64, height: h * 0.64))
        return path
    }
}

private struct NotchedLilyPadShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        var path = Path()
        path.move(to: CGPoint(x: cx, y: cy))
        path.addArc(
            center: CGPoint(x: cx, y: cy),
            radius: min(rect.width, rect.height) * 0.5,
            startAngle: .degrees(24),
            endAngle: .degrees(336),
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

private struct GambrelBarnRoofShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: 0))
        path.addLine(to: CGPoint(x: w * 0.84, y: h * 0.36))
        path.addLine(to: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.36))
        path.closeSubpath()
        return path
    }
}

private struct GambrelBarnRoofTrimShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: w * 0.16, y: h * 0.36))
        path.addLine(to: CGPoint(x: w * 0.50, y: 0))
        path.addLine(to: CGPoint(x: w * 0.84, y: h * 0.36))
        path.addLine(to: CGPoint(x: w, y: h))
        return path
    }
}

private struct GambrelBarnBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: 0))
        path.addLine(to: CGPoint(x: w * 0.86, y: h * 0.22))
        path.addLine(to: CGPoint(x: w, y: h * 0.44))
        path.addLine(to: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: 0, y: h * 0.44))
        path.addLine(to: CGPoint(x: w * 0.14, y: h * 0.22))
        path.closeSubpath()
        return path
    }
}

private struct TreeTrunkShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.16, y: 0))
        path.addQuadCurve(to: CGPoint(x: w * 0.06, y: h), control: CGPoint(x: w * 0.22, y: h * 0.55))
        path.addLine(to: CGPoint(x: w * 0.94, y: h))
        path.addQuadCurve(to: CGPoint(x: w * 0.84, y: 0), control: CGPoint(x: w * 0.78, y: h * 0.55))
        path.closeSubpath()
        return path
    }
}

private struct ScallopedCanopyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.addEllipse(in: CGRect(x: 0, y: h * 0.16, width: w * 0.46, height: h * 0.76))
        path.addEllipse(in: CGRect(x: w * 0.24, y: 0, width: w * 0.52, height: h * 0.88))
        path.addEllipse(in: CGRect(x: w * 0.54, y: h * 0.16, width: w * 0.46, height: h * 0.76))
        return path
    }
}

private struct HillsideMoundShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: 0, y: h))
        path.addQuadCurve(to: CGPoint(x: w, y: h), control: CGPoint(x: w * 0.50, y: -h * 0.32))
        path.closeSubpath()
        return path
    }
}

private struct HillsideGrassCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.06, y: h))
        path.addQuadCurve(to: CGPoint(x: w * 0.94, y: h), control: CGPoint(x: w * 0.50, y: -h * 0.35))
        path.addQuadCurve(to: CGPoint(x: w * 0.06, y: h), control: CGPoint(x: w * 0.50, y: h * 0.42))
        path.closeSubpath()
        return path
    }
}

private struct BurrowArchShape: InsettableShape {
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> some InsettableShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        var path = Path()
        path.move(to: CGPoint(x: r.minX, y: r.maxY))
        path.addLine(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.46))
        path.addQuadCurve(
            to: CGPoint(x: r.maxX, y: r.minY + r.height * 0.46),
            control: CGPoint(x: r.midX, y: r.minY - r.height * 0.16)
        )
        path.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        path.closeSubpath()
        return path
    }
}

private struct CarrotRootShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.14, y: h * 0.10))
        path.addQuadCurve(to: CGPoint(x: w * 0.86, y: h * 0.10), control: CGPoint(x: w * 0.50, y: -h * 0.04))
        path.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.98), control: CGPoint(x: w * 0.82, y: h * 0.62))
        path.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.10), control: CGPoint(x: w * 0.18, y: h * 0.62))
        path.closeSubpath()
        return path
    }
}

private struct AcornNutShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.10, y: h * 0.14))
        path.addLine(to: CGPoint(x: w * 0.90, y: h * 0.14))
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.98),
            control1: CGPoint(x: w * 0.98, y: h * 0.66),
            control2: CGPoint(x: w * 0.66, y: h * 0.92)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.14),
            control1: CGPoint(x: w * 0.34, y: h * 0.92),
            control2: CGPoint(x: w * 0.02, y: h * 0.66)
        )
        path.closeSubpath()
        return path
    }
}

private struct AcornCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.04, y: h * 0.88))
        path.addQuadCurve(to: CGPoint(x: w * 0.96, y: h * 0.88), control: CGPoint(x: w * 0.50, y: -h * 0.42))
        path.addQuadCurve(to: CGPoint(x: w * 0.04, y: h * 0.88), control: CGPoint(x: w * 0.50, y: h * 1.04))
        path.closeSubpath()
        return path
    }
}

// MARK: - Unmistakable Inset Silhouette Shapes

private struct CowSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Body
        path.addRoundedRect(in: CGRect(x: w * 0.28, y: h * 0.28, width: w * 0.64, height: h * 0.48), cornerSize: CGSize(width: w * 0.18, height: h * 0.18))
        // Head
        path.addRoundedRect(in: CGRect(x: w * 0.04, y: h * 0.16, width: w * 0.34, height: h * 0.36), cornerSize: CGSize(width: w * 0.12, height: h * 0.12))
        // Legs
        path.addRoundedRect(in: CGRect(x: w * 0.34, y: h * 0.68, width: w * 0.12, height: h * 0.24), cornerSize: CGSize(width: 4, height: 4))
        path.addRoundedRect(in: CGRect(x: w * 0.72, y: h * 0.68, width: w * 0.12, height: h * 0.24), cornerSize: CGSize(width: 4, height: 4))
        return path
    }
}

private struct OwlSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Left ear tuft
        path.move(to: CGPoint(x: w * 0.24, y: h * 0.26))
        path.addQuadCurve(to: CGPoint(x: w * 0.16, y: h * 0.04), control: CGPoint(x: w * 0.14, y: h * 0.12))
        path.addQuadCurve(to: CGPoint(x: w * 0.40, y: h * 0.18), control: CGPoint(x: w * 0.30, y: h * 0.08))
        // Top crown
        path.addQuadCurve(to: CGPoint(x: w * 0.60, y: h * 0.18), control: CGPoint(x: w * 0.50, y: h * 0.14))
        // Right ear tuft
        path.addQuadCurve(to: CGPoint(x: w * 0.84, y: h * 0.04), control: CGPoint(x: w * 0.70, y: h * 0.08))
        path.addQuadCurve(to: CGPoint(x: w * 0.76, y: h * 0.26), control: CGPoint(x: w * 0.86, y: h * 0.12))
        // Plump body
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.96),
            control1: CGPoint(x: w * 0.94, y: h * 0.54),
            control2: CGPoint(x: w * 0.84, y: h * 0.96)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.24, y: h * 0.26),
            control1: CGPoint(x: w * 0.16, y: h * 0.96),
            control2: CGPoint(x: w * 0.06, y: h * 0.54)
        )
        path.closeSubpath()
        return path
    }
}

private struct DuckSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Head
        path.addEllipse(in: CGRect(x: w * 0.18, y: h * 0.10, width: w * 0.34, height: h * 0.38))
        // Bill
        path.addRoundedRect(in: CGRect(x: w * 0.02, y: h * 0.22, width: w * 0.22, height: h * 0.14), cornerSize: CGSize(width: 5, height: 5))
        // Floating body with upturned tail
        path.addPath(DuckBodyCurveShape().path(in: CGRect(x: w * 0.16, y: h * 0.38, width: w * 0.82, height: h * 0.52)))
        return path
    }
}

private struct RabbitSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // Tall ears
        path.addRoundedRect(in: CGRect(x: w * 0.24, y: h * 0.04, width: w * 0.18, height: h * 0.44), cornerSize: CGSize(width: w * 0.09, height: w * 0.09))
        path.addRoundedRect(in: CGRect(x: w * 0.48, y: h * 0.04, width: w * 0.18, height: h * 0.44), cornerSize: CGSize(width: w * 0.09, height: w * 0.09))
        // Head & plump body
        path.addEllipse(in: CGRect(x: w * 0.18, y: h * 0.36, width: w * 0.62, height: h * 0.56))
        // Cotton tail
        path.addEllipse(in: CGRect(x: w * 0.72, y: h * 0.60, width: w * 0.20, height: h * 0.22))
        return path
    }
}

private struct BearSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.addEllipse(in: CGRect(x: w * 0.14, y: h * 0.08, width: w * 0.24, height: h * 0.24))
        path.addEllipse(in: CGRect(x: w * 0.62, y: h * 0.08, width: w * 0.24, height: h * 0.24))
        path.addRoundedRect(in: CGRect(x: w * 0.14, y: h * 0.20, width: w * 0.72, height: h * 0.72), cornerSize: CGSize(width: w * 0.30, height: h * 0.30))
        return path
    }
}

private struct SquirrelSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.addEllipse(in: CGRect(x: w * 0.12, y: h * 0.18, width: w * 0.34, height: h * 0.34))
        path.addEllipse(in: CGRect(x: w * 0.16, y: h * 0.42, width: w * 0.42, height: h * 0.48))
        path.addPath(SquirrelTailShape().path(in: CGRect(x: w * 0.44, y: h * 0.10, width: w * 0.50, height: h * 0.78)))
        return path
    }
}

private struct ChickSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.addEllipse(in: CGRect(x: w * 0.20, y: h * 0.18, width: w * 0.62, height: h * 0.62))
        path.addRoundedRect(in: CGRect(x: w * 0.06, y: h * 0.38, width: w * 0.18, height: h * 0.12), cornerSize: CGSize(width: 4, height: 4))
        return path
    }
}

private struct SheepSilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.addPath(ScallopedFleeceShape().path(in: CGRect(x: w * 0.24, y: h * 0.18, width: w * 0.70, height: h * 0.60)))
        path.addEllipse(in: CGRect(x: w * 0.06, y: h * 0.28, width: w * 0.32, height: h * 0.34))
        return path
    }
}
