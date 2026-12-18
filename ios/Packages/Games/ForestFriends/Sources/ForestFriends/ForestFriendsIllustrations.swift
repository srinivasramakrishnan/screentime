import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Calm Tile Artwork

/// Iconic painted wooden fox with pointed dark-tipped ears and bushy cream-tipped tail
/// nestled beside a curved sage fern frond (wordless, centered in safe box).
struct ForestFriendsTileArtwork: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            // Soft sage moss base
            Capsule()
                .fill(CalmColors.accentSage.color.opacity(0.32))
                .frame(width: 82, height: 14)
                .padding(.bottom, 4)

            HStack(alignment: .bottom, spacing: -14) {
                CurvedFernFrondShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: 30, height: 48)
                    .rotationEffect(.degrees(-14))
                    .padding(.bottom, 8)

                SeatedWoodlandFoxArtwork(isTwitching: false, reduceMotion: true)
                    .frame(width: 68, height: 60)
                    .padding(.bottom, 6)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Sun ↔ Moon Sky Toggle Illustration

struct SunMoonSkyToggleIllustration: View {
    let isTwilight: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)

            ZStack {
                if !isTwilight {
                    // Warm painted wooden Muted Ochre Sun with 8 soft rounded rays
                    ZStack {
                        ForEach(0..<8, id: \.self) { idx in
                            Capsule()
                                .fill(CalmColors.accentOchre.color)
                                .frame(width: s * 0.11, height: s * 0.22)
                                .offset(y: -s * 0.36)
                                .rotationEffect(.degrees(Double(idx) * 45))
                        }

                        Circle()
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: s * 0.50, height: s * 0.50)

                        Circle()
                            .strokeBorder(CalmColors.illustrationCream.opacity(0.55), lineWidth: 2)
                            .frame(width: s * 0.38, height: s * 0.38)
                    }
                    .transition(.opacity)
                } else {
                    // Calm Crescent Moon + 2 tiny static stars (zero pulsing)
                    ZStack {
                        CrescentMoonShape()
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: s * 0.58, height: s * 0.58)
                            .overlay(
                                CrescentMoonShape()
                                    .stroke(CalmColors.illustrationCream.opacity(0.45), lineWidth: 1.5)
                            )

                        FourPointStarShape()
                            .fill(CalmColors.illustrationCream.opacity(0.85))
                            .frame(width: s * 0.14, height: s * 0.14)
                            .offset(x: s * 0.24, y: -s * 0.20)

                        FourPointStarShape()
                            .fill(CalmColors.illustrationCream.opacity(0.65))
                            .frame(width: s * 0.10, height: s * 0.10)
                            .offset(x: s * 0.30, y: s * 0.08)
                    }
                    .transition(.opacity)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .animation(
                reduceMotion ? .easeInOut(duration: CalmMotion.reduceMotionDuration) : .easeInOut(duration: 0.45),
                value: isTwilight
            )
        }
    }
}

// MARK: - 1. Sleepy Owl in Scalloped Layered Pine Tree

struct OwlPineTreeIllustration: View {
    let isAwake: Bool
    let isSpreadingWings: Bool
    let isTwilight: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Tapering organic pine trunk
                TaperedTrunkShape()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.22, height: h * 0.28)

                // Three layered scalloped sage pine boughs
                ScallopedPineTierShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        ScallopedPineTierShape()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.14), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.92, height: h * 0.42)
                    .offset(y: -h * 0.17)

                ScallopedPineTierShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        ScallopedPineTierShape()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.14), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.76, height: h * 0.38)
                    .offset(y: -h * 0.40)

                ScallopedPineTierShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        ScallopedPineTierShape()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.14), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.56, height: h * 0.32)
                    .offset(y: -h * 0.61)

                // Warm wooden perch branch under owl
                Capsule()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .frame(width: w * 0.44, height: max(4, h * 0.045))
                    .offset(y: -h * 0.22)

                // Owl perched visibly in the pine bough
                WoodlandOwlArtwork(
                    isAwake: isAwake,
                    isSpreadingWings: isSpreadingWings,
                    reduceMotion: reduceMotion
                )
                .frame(width: w * 0.62, height: h * 0.46)
                .offset(y: -h * 0.24)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct WoodlandOwlArtwork: View {
    let isAwake: Bool
    let isSpreadingWings: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let wingAngle: Double = (isSpreadingWings && !reduceMotion) ? 34 : 0
            let wingOffsetX: CGFloat = (isSpreadingWings && !reduceMotion) ? w * 0.08 : 0

            ZStack {
                // Left & right layered wings (fold against body at rest, spread gently on wake/tap)
                OwlWingShape()
                    .fill(CalmColors.accentSoftPlum.color)
                    .overlay(
                        OwlWingShape()
                            .stroke(CalmColors.illustrationCream.opacity(0.45), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.26, height: h * 0.46)
                    .rotationEffect(.degrees(wingAngle), anchor: .topTrailing)
                    .offset(x: -w * 0.25 - wingOffsetX, y: h * 0.06)

                OwlWingShape()
                    .fill(CalmColors.accentSoftPlum.color)
                    .overlay(
                        OwlWingShape()
                            .stroke(CalmColors.illustrationCream.opacity(0.45), lineWidth: 1.2)
                    )
                    .scaleEffect(x: -1, y: 1)
                    .frame(width: w * 0.26, height: h * 0.46)
                    .rotationEffect(.degrees(-wingAngle), anchor: .topLeading)
                    .offset(x: w * 0.25 + wingOffsetX, y: h * 0.06)

                // Feathered ear tufts
                HStack(spacing: w * 0.22) {
                    OwlEarTuftShape()
                        .fill(CalmColors.accentSoftPlum.color)
                        .frame(width: w * 0.16, height: h * 0.22)
                        .rotationEffect(.degrees(-18))
                    OwlEarTuftShape()
                        .fill(CalmColors.accentSoftPlum.color)
                        .frame(width: w * 0.16, height: h * 0.22)
                        .scaleEffect(x: -1, y: 1)
                        .rotationEffect(.degrees(18))
                }
                .offset(y: -h * 0.34)

                // Plump organic owl body
                OwlBodyShape()
                    .fill(CalmColors.accentSoftPlum.color)
                    .frame(width: w * 0.58, height: h * 0.74)

                // Cream scalloped belly
                Ellipse()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.36, height: h * 0.34)
                    .offset(y: h * 0.12)

                // Scalloped chest feather arcs
                VStack(spacing: h * 0.045) {
                    HStack(spacing: w * 0.05) {
                        SleepingEyeArcShape()
                            .stroke(CalmColors.accentSoftPlum.color.opacity(0.65), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                            .frame(width: w * 0.08, height: h * 0.04)
                        SleepingEyeArcShape()
                            .stroke(CalmColors.accentSoftPlum.color.opacity(0.65), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                            .frame(width: w * 0.08, height: h * 0.04)
                    }
                    SleepingEyeArcShape()
                        .stroke(CalmColors.accentSoftPlum.color.opacity(0.65), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                        .frame(width: w * 0.09, height: h * 0.04)
                }
                .offset(y: h * 0.14)

                // Twin circular cream facial discs
                HStack(spacing: -w * 0.02) {
                    Circle()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.24, height: w * 0.24)
                    Circle()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.24, height: w * 0.24)
                }
                .offset(y: -h * 0.12)

                // Eyes: wide awake (ochre iris + espresso pupil + cream catchlight) vs peaceful sleeping arcs
                HStack(spacing: w * 0.11) {
                    if isAwake {
                        ForEach(0..<2, id: \.self) { _ in
                            ZStack {
                                Circle()
                                    .fill(CalmColors.accentOchre.color)
                                    .frame(width: max(8, w * 0.13), height: max(8, w * 0.13))
                                Circle()
                                    .fill(CalmColors.inkPrimary.lightColor)
                                    .frame(width: max(5, w * 0.085), height: max(5, w * 0.085))
                                Circle()
                                    .fill(CalmColors.illustrationCream)
                                    .frame(width: max(2, w * 0.03), height: max(2, w * 0.03))
                                    .offset(x: -w * 0.018, y: -w * 0.018)
                            }
                        }
                    } else {
                        SleepingEyeArcShape()
                            .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                            .frame(width: w * 0.11, height: h * 0.05)
                        SleepingEyeArcShape()
                            .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                            .frame(width: w * 0.11, height: h * 0.05)
                    }
                }
                .offset(y: -h * 0.12)

                // Curved ochre beak
                OwlBeakShape()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.11, height: h * 0.11)
                    .offset(y: -h * 0.02)

                // Little ochre perched feet
                HStack(spacing: w * 0.14) {
                    Capsule().fill(CalmColors.accentOchre.color).frame(width: w * 0.10, height: max(3, h * 0.05))
                    Capsule().fill(CalmColors.accentOchre.color).frame(width: w * 0.10, height: max(3, h * 0.05))
                }
                .offset(y: h * 0.36)
            }
            .rotationEffect(.degrees(isAwake && !isSpreadingWings && !reduceMotion ? -4 : 0))
            .frame(width: w, height: h)
        }
    }
}

// MARK: - 2. Woodland Fox Behind Curved Layered Fern Bush (Peeking Tail Clue!)

struct FoxFernBushIllustration: View {
    let isRevealed: Bool
    let isTwitching: Bool
    let isTwilight: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                if isTwilight {
                    // Twilight: Curled-up sleeping fox nestled beside calm ferns
                    ZStack(alignment: .bottom) {
                        FernClusterBackdrop()
                            .frame(width: w * 0.86, height: h * 0.56)
                            .offset(y: -h * 0.16)
                            .opacity(0.82)

                        CurledSleepingFoxArtwork(isSnuggling: isTwitching && !reduceMotion)
                            .frame(width: w * 0.82, height: h * 0.56)
                    }
                    .transition(.opacity)
                } else {
                    // PEEK-A-BOO CLUE BEFORE TAPPING: Bushy cream-tipped fox tail pokes playfully out the right side!
                    FoxBushyTailArtwork()
                        .frame(width: w * 0.44, height: h * 0.46)
                        .rotationEffect(.degrees(isRevealed && !reduceMotion ? 16 : 26), anchor: .bottomLeading)
                        .offset(
                            x: w * 0.29,
                            y: -h * 0.08
                        )
                        .opacity(isRevealed ? 0.0 : 1.0)

                    // Full Woodland Fox emerging when ferns part
                    SeatedWoodlandFoxArtwork(
                        isTwitching: isTwitching,
                        reduceMotion: reduceMotion
                    )
                    .frame(width: w * 0.86, height: h * 0.78)
                    .offset(y: (isRevealed || reduceMotion) ? -h * 0.14 : h * 0.06)
                    .opacity(isRevealed ? 1.0 : 0.0)

                    // Layered curved sage fern fronds (part smoothly left & right on reveal)
                    HStack(spacing: isRevealed && !reduceMotion ? w * 0.24 : -w * 0.18) {
                        ZStack(alignment: .bottom) {
                            CurvedFernFrondShape()
                                .fill(CalmColors.accentSage.color)
                                .frame(width: w * 0.34, height: h * 0.58)
                                .rotationEffect(.degrees(isRevealed && !reduceMotion ? -38 : -24), anchor: .bottom)
                            CurvedFernFrondShape()
                                .fill(CalmColors.accentSage.color)
                                .overlay(
                                    CurvedFernFrondShape()
                                        .stroke(CalmColors.inkPrimary.lightColor.opacity(0.14), lineWidth: 1)
                                )
                                .frame(width: w * 0.30, height: h * 0.52)
                                .rotationEffect(.degrees(isRevealed && !reduceMotion ? -18 : -6), anchor: .bottom)
                                .offset(x: w * 0.08)
                        }

                        ZStack(alignment: .bottom) {
                            CurvedFernFrondShape()
                                .fill(CalmColors.accentSage.color)
                                .scaleEffect(x: -1, y: 1)
                                .frame(width: w * 0.34, height: h * 0.58)
                                .rotationEffect(.degrees(isRevealed && !reduceMotion ? 38 : 24), anchor: .bottom)
                            CurvedFernFrondShape()
                                .fill(CalmColors.accentSage.color)
                                .overlay(
                                    CurvedFernFrondShape()
                                        .stroke(CalmColors.inkPrimary.lightColor.opacity(0.14), lineWidth: 1)
                                )
                                .scaleEffect(x: -1, y: 1)
                                .frame(width: w * 0.30, height: h * 0.52)
                                .rotationEffect(.degrees(isRevealed && !reduceMotion ? 18 : 6), anchor: .bottom)
                                .offset(x: -w * 0.08)
                        }
                    }
                    .opacity(isRevealed ? 0.90 : 1.0)
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct FernClusterBackdrop: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .bottom) {
                CurvedFernFrondShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.34, height: h * 0.90)
                    .rotationEffect(.degrees(-26), anchor: .bottom)
                    .offset(x: -w * 0.22)
                CurvedFernFrondShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.32, height: h * 0.96)
                    .rotationEffect(.degrees(4), anchor: .bottom)
                CurvedFernFrondShape()
                    .fill(CalmColors.accentSage.color)
                    .scaleEffect(x: -1, y: 1)
                    .frame(width: w * 0.34, height: h * 0.88)
                    .rotationEffect(.degrees(26), anchor: .bottom)
                    .offset(x: w * 0.22)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

/// Unmistakable bushy terracotta fox tail with scalloped cream tip.
private struct FoxBushyTailArtwork: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                FoxTailShape()
                    .fill(CalmColors.accentTerracotta.color)
                FoxTailTipShape()
                    .fill(CalmColors.illustrationCream)
            }
            .frame(width: w, height: h)
        }
    }
}

/// Full seated Woodland Fox: pointed dark-tipped ears, triangular snout, cream cheek mask, bushy cream-tipped tail.
struct SeatedWoodlandFoxArtwork: View {
    let isTwitching: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Large bushy curved tail sweeping out right
                FoxBushyTailArtwork()
                    .frame(width: w * 0.54, height: h * 0.58)
                    .rotationEffect(.degrees(isTwitching && !reduceMotion ? 10 : 0), anchor: .bottomLeading)
                    .offset(x: w * 0.22, y: -h * 0.04)

                // Sleek seated body
                FoxBodyShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.48, height: h * 0.52)
                    .offset(x: -w * 0.04, y: -h * 0.04)

                // Cream chest bib
                Ellipse()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.22, height: h * 0.30)
                    .offset(x: -w * 0.08, y: -h * 0.10)

                // Slender dark-tipped front paws
                HStack(spacing: w * 0.08) {
                    Capsule().fill(CalmColors.inkPrimary.lightColor).frame(width: w * 0.11, height: h * 0.08)
                    Capsule().fill(CalmColors.inkPrimary.lightColor).frame(width: w * 0.11, height: h * 0.08)
                }
                .offset(x: -w * 0.08, y: -h * 0.02)

                // Distinct triangular fox head with dark-tipped pointed ears & cream cheek mask
                ZStack {
                    // Pointed triangular ears with Warm Espresso tips
                    HStack(spacing: w * 0.22) {
                        FoxPointedEarView()
                            .frame(width: w * 0.20, height: h * 0.32)
                            .rotationEffect(.degrees(isTwitching && !reduceMotion ? -14 : -8))
                        FoxPointedEarView()
                            .frame(width: w * 0.20, height: h * 0.32)
                            .rotationEffect(.degrees(isTwitching && !reduceMotion ? 14 : 8))
                    }
                    .offset(y: -h * 0.22)

                    // Triangular fox head
                    FoxHeadShape()
                        .fill(CalmColors.accentTerracotta.color)
                        .frame(width: w * 0.58, height: h * 0.44)

                    // Cream cheek mask curving down to tapered snout
                    FoxCheekMaskShape()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.56, height: h * 0.26)
                        .offset(y: h * 0.09)

                    // Warm espresso eyes
                    HStack(spacing: w * 0.18) {
                        Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(4, w * 0.065))
                        Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(4, w * 0.065))
                    }
                    .offset(y: -h * 0.01)

                    // Tapered dark nose tip
                    Ellipse()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(6, w * 0.11), height: max(4, h * 0.07))
                        .offset(y: h * 0.16)
                }
                .offset(x: -w * 0.08, y: -h * 0.44)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct FoxPointedEarView: View {
    var body: some View {
        ZStack(alignment: .top) {
            PointedEarShape()
                .fill(CalmColors.accentTerracotta.color)
            PointedEarTipShape()
                .fill(CalmColors.inkPrimary.lightColor)
            PointedInnerEarShape()
                .fill(CalmColors.illustrationCream.opacity(0.85))
        }
    }
}

private struct CurledSleepingFoxArtwork: View {
    let isSnuggling: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Curled terracotta body
                Ellipse()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.78, height: h * 0.56)
                    .offset(y: -h * 0.04)

                // Resting head tucked to left
                ZStack {
                    HStack(spacing: w * 0.14) {
                        FoxPointedEarView().frame(width: w * 0.14, height: h * 0.26).rotationEffect(.degrees(-22))
                        FoxPointedEarView().frame(width: w * 0.14, height: h * 0.26).rotationEffect(.degrees(10))
                    }
                    .offset(y: -h * 0.16)

                    FoxHeadShape()
                        .fill(CalmColors.accentTerracotta.color)
                        .frame(width: w * 0.42, height: h * 0.36)

                    FoxCheekMaskShape()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.40, height: h * 0.20)
                        .offset(y: h * 0.08)

                    // Closed peaceful sleeping eyes
                    HStack(spacing: w * 0.12) {
                        SleepingEyeArcShape()
                            .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: w * 0.09, height: h * 0.06)
                        SleepingEyeArcShape()
                            .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: w * 0.09, height: h * 0.06)
                    }
                    .offset(y: 0)

                    Ellipse()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(5, w * 0.08), height: max(4, h * 0.06))
                        .offset(y: h * 0.12)
                }
                .offset(x: -w * 0.16, y: -h * 0.18)

                // Bushy tail wrapped snugly across front
                FoxBushyTailArtwork()
                    .frame(width: w * 0.56, height: h * 0.44)
                    .rotationEffect(.degrees(-72))
                    .offset(x: w * 0.12, y: -h * 0.02)
            }
            .scaleEffect(isSnuggling ? 1.03 : 1.0)
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

// MARK: - 3. Cozy Bear in Knotted Organic Oak Tree Hollow (Peeking Ears & Paws Clue!)

struct BearOakHollowIllustration: View {
    let isRevealed: Bool
    let isWaving: Bool
    let isTwilight: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Knotted organic oak trunk
                OakTrunkShape()
                    .fill(CalmColors.inkSecondary.lightColor)
                    .overlay(
                        OakBarkGrainLines()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.24), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                    )
                    .frame(width: w * 0.80, height: h * 0.80)

                // Scalloped leafy sage oak canopy crowning the trunk
                OakCanopyShape()
                    .fill(CalmColors.accentSage.color)
                    .overlay(
                        OakCanopyShape()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.14), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.96, height: h * 0.34)
                    .offset(y: -h * 0.66)

                // Organic dark tree hollow opening
                OakHollowOpeningShape()
                    .fill(CalmColors.canvasPrimary.darkColor)
                    .overlay(
                        OakHollowOpeningShape()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.35), lineWidth: 2)
                    )
                    .frame(width: w * 0.54, height: h * 0.48)
                    .offset(y: -h * 0.13)

                if isTwilight {
                    // Twilight: Bear resting chin peacefully on paws inside oak hollow, closed eyes
                    BearFaceAndPawsArtwork(
                        isSleeping: true,
                        isWaving: isWaving && !reduceMotion,
                        reduceMotion: reduceMotion
                    )
                    .frame(width: w * 0.52, height: h * 0.44)
                    .offset(y: -h * 0.14)
                    .transition(.opacity)
                } else {
                    // PEEK-A-BOO CLUE BEFORE TAPPING: Two round fuzzy bear ears & paws peeking over rim!
                    ZStack(alignment: .bottom) {
                        // Two fuzzy round ears peeking near lower-center of hollow
                        HStack(spacing: w * 0.16) {
                            BearRoundEarView().frame(width: w * 0.15, height: w * 0.15)
                            BearRoundEarView().frame(width: w * 0.15, height: w * 0.15)
                        }
                        .offset(y: -h * 0.12)

                        // Crown of head peeking softly
                        Circle()
                            .trim(from: 0.5, to: 1.0)
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: w * 0.36, height: w * 0.36)
                            .offset(y: h * 0.04)

                        // Two stubby rounded paws gripping the oak hollow rim
                        HStack(spacing: w * 0.22) {
                            BearPawView().frame(width: w * 0.16, height: h * 0.11)
                            BearPawView().frame(width: w * 0.16, height: h * 0.11)
                        }
                        .offset(y: h * 0.02)
                    }
                    .offset(y: -h * 0.13)
                    .opacity(isRevealed ? 0.0 : 1.0)

                    // Full Friendly Cozy Bear rising calmly out of the hollow
                    BearFaceAndPawsArtwork(
                        isSleeping: false,
                        isWaving: isWaving && !reduceMotion,
                        reduceMotion: reduceMotion
                    )
                    .frame(width: w * 0.58, height: h * 0.54)
                    .offset(y: (isRevealed || reduceMotion) ? -h * 0.16 : -h * 0.08)
                    .opacity(isRevealed ? 1.0 : 0.0)
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct BearRoundEarView: View {
    var body: some View {
        ZStack {
            Circle().fill(CalmColors.accentOchre.color)
            Circle().fill(CalmColors.illustrationCream).scaleEffect(0.54)
        }
    }
}

private struct BearPawView: View {
    var body: some View {
        ZStack {
            Capsule()
                .fill(CalmColors.accentOchre.color)
                .overlay(
                    Capsule()
                        .stroke(CalmColors.inkPrimary.lightColor.opacity(0.28), lineWidth: 1)
                )
            HStack(spacing: 2) {
                Circle().fill(CalmColors.inkPrimary.lightColor.opacity(0.55)).frame(width: 2.5, height: 2.5)
                Circle().fill(CalmColors.inkPrimary.lightColor.opacity(0.55)).frame(width: 2.5, height: 2.5)
                Circle().fill(CalmColors.inkPrimary.lightColor.opacity(0.55)).frame(width: 2.5, height: 2.5)
            }
            .offset(y: 1)
        }
    }
}

private struct BearFaceAndPawsArtwork: View {
    let isSleeping: Bool
    let isWaving: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Broad warm bear shoulders
                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.86, height: h * 0.44)
                    .offset(y: -h * 0.02)

                // Head + ears + cream muzzle
                ZStack {
                    HStack(spacing: w * 0.36) {
                        BearRoundEarView().frame(width: w * 0.26, height: w * 0.26)
                        BearRoundEarView().frame(width: w * 0.26, height: w * 0.26)
                    }
                    .offset(y: -h * 0.22)

                    Circle()
                        .fill(CalmColors.accentOchre.color)
                        .frame(width: w * 0.76, height: w * 0.76)

                    // Rounded cream muzzle
                    Ellipse()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.42, height: w * 0.30)
                        .offset(y: h * 0.11)

                    // Eyes
                    HStack(spacing: w * 0.22) {
                        if isSleeping {
                            SleepingEyeArcShape()
                                .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                                .frame(width: w * 0.14, height: h * 0.06)
                            SleepingEyeArcShape()
                                .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                                .frame(width: w * 0.14, height: h * 0.06)
                        } else {
                            Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(4, w * 0.10))
                            Circle().fill(CalmColors.inkPrimary.lightColor).frame(width: max(4, w * 0.10))
                        }
                    }
                    .offset(y: -h * 0.03)

                    // Wide warm espresso oval nose
                    Ellipse()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(6, w * 0.16), height: max(4, w * 0.11))
                        .offset(y: h * 0.06)

                    // Gentle smile arc
                    SleepingEyeArcShape()
                        .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                        .frame(width: w * 0.16, height: h * 0.05)
                        .offset(y: h * 0.16)
                }
                .rotationEffect(.degrees(isWaving && !isSleeping ? -5 : 0))
                .offset(y: isSleeping ? -h * 0.14 : -h * 0.24)

                // Friendly paws (right paw gently waves when revealed)
                HStack(spacing: w * 0.34) {
                    BearPawView()
                        .frame(width: w * 0.28, height: h * 0.18)
                    BearPawView()
                        .frame(width: w * 0.28, height: h * 0.18)
                        .offset(y: isWaving && !isSleeping ? -h * 0.14 : 0)
                        .rotationEffect(.degrees(isWaving && !isSleeping ? -22 : 0))
                }
                .offset(y: -h * 0.02)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

// MARK: - 4. Gentle Deer Beside Curved Mossy Boulder (Peeking Antlers & Ear Clue!)

struct DeerMossyBoulderIllustration: View {
    let isRevealed: Bool
    let isBowing: Bool
    let isTwilight: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                if isTwilight {
                    // Twilight: Deer resting calmly with tucked legs beside mossy boulder, closed eyes
                    ZStack(alignment: .bottom) {
                        MossyBoulderArtwork()
                            .frame(width: w * 0.84, height: h * 0.44)
                            .offset(x: w * 0.06)

                        RestingSleepingDeerArtwork(
                            isSnuggling: isBowing && !reduceMotion,
                            isTwilight: isTwilight
                        )
                            .frame(width: w * 0.78, height: h * 0.64)
                            .offset(x: -w * 0.06, y: -h * 0.04)
                    }
                    .transition(.opacity)
                } else {
                    // PEEK-A-BOO CLUE BEFORE TAPPING: Branching antlers & leaf-shaped ear above the boulder!
                    ZStack {
                        HStack(spacing: w * 0.08) {
                            DeerAntlerShape()
                                .stroke(isTwilight ? CalmColors.inkSecondary.darkColor : CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
                                .frame(width: w * 0.22, height: h * 0.26)
                            DeerAntlerShape()
                                .stroke(isTwilight ? CalmColors.inkSecondary.darkColor : CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
                                .scaleEffect(x: -1, y: 1)
                                .frame(width: w * 0.22, height: h * 0.26)
                        }
                        .offset(y: -h * 0.06)

                        // One leaf-shaped ear peeking right beside the antlers
                        DeerLeafEarShape()
                            .fill(CalmColors.accentOchre.color)
                            .overlay(
                                DeerLeafEarShape()
                                    .fill(CalmColors.illustrationCream.opacity(0.65))
                                    .scaleEffect(0.55)
                            )
                            .frame(width: w * 0.18, height: h * 0.14)
                            .rotationEffect(.degrees(-24))
                            .offset(x: -w * 0.18, y: h * 0.07)
                    }
                    .offset(y: -h * 0.40)
                    .opacity(isRevealed ? 0.0 : 1.0)

                    // Full Graceful Gentle Deer stepping out above/beside the boulder
                    FullGentleDeerArtwork(
                        isBowing: isBowing && !reduceMotion,
                        isTwilight: isTwilight
                    )
                    .frame(width: w * 0.86, height: h * 0.82)
                    .offset(
                        x: (isRevealed || reduceMotion) ? -w * 0.04 : w * 0.04,
                        y: (isRevealed || reduceMotion) ? -h * 0.14 : h * 0.02
                    )
                    .opacity(isRevealed ? 1.0 : 0.0)

                    // Curved mossy woodland boulder in foreground
                    MossyBoulderArtwork()
                        .frame(width: w * 0.88, height: h * 0.46)
                        .offset(x: isRevealed && !reduceMotion ? w * 0.06 : 0)
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct MossyBoulderArtwork: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .top) {
                MossyBoulderShape()
                    .fill(CalmColors.inkMuted.color)
                    .overlay(
                        MossyBoulderShape()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.18), lineWidth: 1.2)
                    )
                MossCapShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: w * 0.78, height: h * 0.42)
                    .offset(x: -w * 0.02, y: -1)
            }
        }
    }
}

private struct FullGentleDeerArtwork: View {
    let isBowing: Bool
    let isTwilight: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Slender tapered legs with dark hooves
                HStack(spacing: w * 0.09) {
                    DeerLegView().frame(width: w * 0.08, height: h * 0.34)
                    DeerLegView().frame(width: w * 0.08, height: h * 0.34)
                    DeerLegView().frame(width: w * 0.08, height: h * 0.34)
                    DeerLegView().frame(width: w * 0.08, height: h * 0.34)
                }
                .offset(x: w * 0.08)

                // Short upturned cream-tipped tail
                Ellipse()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.14, height: h * 0.10)
                    .rotationEffect(.degrees(-28))
                    .offset(x: w * 0.36, y: -h * 0.36)

                // Rounded fawn torso
                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.56, height: h * 0.34)
                    .offset(x: w * 0.09, y: -h * 0.24)

                // Cream belly curve
                Ellipse()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.36, height: h * 0.14)
                    .offset(x: w * 0.09, y: -h * 0.18)

                // 3 soft cream dorsal spots
                HStack(spacing: w * 0.04) {
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.075)
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.065).offset(y: -h * 0.03)
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.06)
                }
                .offset(x: w * 0.15, y: -h * 0.38)

                // Graceful curved neck + slender head + branching antlers
                ZStack(alignment: .bottom) {
                    Capsule()
                        .fill(CalmColors.accentOchre.color)
                        .frame(width: w * 0.16, height: h * 0.34)
                        .rotationEffect(.degrees(-12))
                        .offset(x: w * 0.04, y: -h * 0.04)

                    // Head, leaf ears, antlers
                    ZStack {
                        // Branching antlers
                        HStack(spacing: w * 0.06) {
                            DeerAntlerShape()
                                .stroke(isTwilight ? CalmColors.inkSecondary.darkColor : CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                                .frame(width: w * 0.18, height: h * 0.22)
                            DeerAntlerShape()
                                .stroke(isTwilight ? CalmColors.inkSecondary.darkColor : CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                                .scaleEffect(x: -1, y: 1)
                                .frame(width: w * 0.18, height: h * 0.22)
                        }
                        .offset(x: w * 0.04, y: -h * 0.18)

                        // Leaf-shaped ears
                        DeerLeafEarShape()
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: w * 0.15, height: h * 0.11)
                            .rotationEffect(.degrees(24))
                            .offset(x: w * 0.13, y: -h * 0.09)

                        // Slender head
                        Ellipse()
                            .fill(CalmColors.accentOchre.color)
                            .frame(width: w * 0.30, height: h * 0.20)

                        // Warm espresso eye & nose tip
                        Circle()
                            .fill(CalmColors.inkPrimary.lightColor)
                            .frame(width: max(4, w * 0.055))
                            .offset(x: -w * 0.03, y: -h * 0.02)

                        Circle()
                            .fill(CalmColors.inkPrimary.lightColor)
                            .frame(width: max(5, w * 0.065))
                            .offset(x: -w * 0.13, y: h * 0.02)
                    }
                    .rotationEffect(.degrees(isBowing ? -16 : 0), anchor: .bottomTrailing)
                    .offset(x: -w * 0.04, y: -h * 0.28)
                }
                .offset(x: -w * 0.16, y: -h * 0.34)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct DeerLegView: View {
    var body: some View {
        VStack(spacing: 0) {
            Capsule().fill(CalmColors.accentOchre.color)
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(CalmColors.inkPrimary.lightColor)
                .frame(height: 5)
        }
    }
}

private struct RestingSleepingDeerArtwork: View {
    let isSnuggling: Bool
    let isTwilight: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Tucked fawn body
                Ellipse()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.72, height: h * 0.42)
                    .offset(x: w * 0.08, y: -h * 0.04)

                // Cream spots
                HStack(spacing: w * 0.05) {
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.08)
                    Circle().fill(CalmColors.illustrationCream).frame(width: w * 0.07)
                }
                .offset(x: w * 0.14, y: -h * 0.24)

                // Resting head with antlers & closed sleeping eye
                ZStack {
                    HStack(spacing: w * 0.05) {
                        DeerAntlerShape()
                            .stroke(isTwilight ? CalmColors.inkSecondary.darkColor : CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                            .frame(width: w * 0.16, height: h * 0.22)
                        DeerAntlerShape()
                            .stroke(isTwilight ? CalmColors.inkSecondary.darkColor : CalmColors.inkSecondary.color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                            .scaleEffect(x: -1, y: 1)
                            .frame(width: w * 0.16, height: h * 0.22)
                    }
                    .offset(x: w * 0.02, y: -h * 0.18)

                    Ellipse()
                        .fill(CalmColors.accentOchre.color)
                        .frame(width: w * 0.34, height: h * 0.24)

                    SleepingEyeArcShape()
                        .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                        .frame(width: w * 0.10, height: h * 0.06)
                        .offset(x: -w * 0.04, y: -h * 0.01)

                    Circle()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(4, w * 0.06))
                        .offset(x: -w * 0.15, y: h * 0.03)
                }
                .offset(x: -w * 0.20, y: -h * 0.22)
            }
            .scaleEffect(isSnuggling ? 1.03 : 1.0)
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

// MARK: - 5. Chunky Wooden Acorn (Cross-Hatched Cap + Stem + Plump Oak Nut)

struct ChunkyAcornIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .top) {
                // Plump pointed-bottom oak nut body
                AcornNutShape()
                    .fill(CalmColors.accentOchre.color)
                    .overlay(
                        AcornNutShape()
                            .stroke(CalmColors.inkPrimary.lightColor.opacity(0.24), lineWidth: 1.2)
                    )
                    .frame(width: w * 0.78, height: h * 0.64)
                    .offset(y: h * 0.34)

                // Soft wooden matte sheen on nut
                Capsule()
                    .fill(CalmColors.illustrationCream.opacity(0.45))
                    .frame(width: max(3, w * 0.11), height: h * 0.24)
                    .rotationEffect(.degrees(12))
                    .offset(x: -w * 0.16, y: h * 0.48)

                // Short curved wooden stem
                AcornStemShape()
                    .stroke(CalmColors.inkSecondary.lightColor, style: StrokeStyle(lineWidth: max(2.5, w * 0.09), lineCap: .round))
                    .frame(width: w * 0.22, height: h * 0.20)
                    .offset(x: w * 0.04, y: h * 0.01)

                // Dome-shaped overhanging cross-hatched cupule cap
                ZStack {
                    AcornCapShape()
                        .fill(CalmColors.inkSecondary.lightColor)
                    AcornCapCrossHatchShape()
                        .stroke(CalmColors.inkPrimary.lightColor.opacity(0.45), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
                    AcornCapShape()
                        .stroke(CalmColors.illustrationCream.opacity(0.32), lineWidth: 1.0)
                }
                .frame(width: w * 0.94, height: h * 0.36)
                .offset(y: h * 0.14)
            }
            .frame(width: w, height: h, alignment: .top)
        }
    }
}

// MARK: - 6. Foraging Squirrel + Woven Acorn Basket (Real Miniature Acorns 1-2-3!)

struct SquirrelBasketIllustration: View {
    let collectedCount: Int
    let isNibbling: Bool
    let isTwilight: Bool
    let isDropTargetHighlighted: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                if isDropTargetHighlighted {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(CalmColors.feedbackGentle.color.opacity(0.15))
                        .frame(width: w * 1.06, height: h * 1.02)
                        .transition(.opacity)
                }

                HStack(alignment: .bottom, spacing: w * 0.04) {
                    // Woven wooden basket showing 1, 2, 3 REAL miniature acorns!
                    ZStack(alignment: .bottom) {
                        // Subtle manual reset leaf-bud cue above full basket in daytime
                        if collectedCount == 3 && !isTwilight {
                            HStack(spacing: 3) {
                                Circle().fill(CalmColors.accentSage.color).frame(width: max(5, w * 0.05))
                                Circle().fill(CalmColors.accentOchre.color).frame(width: max(5, w * 0.05))
                                Circle().fill(CalmColors.accentSage.color).frame(width: max(5, w * 0.05))
                            }
                            .offset(y: -h * 0.66)
                        }

                        // Real miniature chunky acorns visibly stacked in the basket (NEVER plain dots!)
                        HStack(spacing: -w * 0.02) {
                            ForEach(0..<min(collectedCount, 3), id: \.self) { index in
                                ChunkyAcornIllustration()
                                    .frame(width: w * 0.15, height: h * 0.24)
                                    .rotationEffect(.degrees(index == 0 ? -12 : (index == 2 ? 12 : 0)))
                            }
                        }
                        .offset(y: -h * 0.34)

                        // Woven wooden basket body
                        ZStack {
                            WovenBasketShape()
                                .fill(CalmColors.accentOchre.color)
                            WovenBasketWeaveLines()
                                .stroke(CalmColors.inkSecondary.lightColor.opacity(0.65), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                            WovenBasketShape()
                                .stroke(CalmColors.inkSecondary.lightColor, lineWidth: 2)
                        }
                        .frame(width: w * 0.44, height: h * 0.42)

                        // Rounded wooden basket rim
                        Capsule()
                            .fill(CalmColors.inkSecondary.lightColor)
                            .frame(width: w * 0.48, height: max(5, h * 0.075))
                            .offset(y: -h * 0.38)
                    }
                    .frame(width: w * 0.48, height: h * 0.72, alignment: .bottom)

                    // Foraging Squirrel (awake & nibbling in Daytime, curled up with fluffy tail blanket in Twilight)
                    if isTwilight {
                        CurledSleepingSquirrelArtwork(isSnuggling: isNibbling && !reduceMotion)
                            .frame(width: w * 0.48, height: h * 0.64)
                    } else {
                        AwakeForagingSquirrelArtwork(
                            isNibbling: isNibbling,
                            reduceMotion: reduceMotion
                        )
                        .frame(width: w * 0.48, height: h * 0.84)
                    }
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct AwakeForagingSquirrelArtwork: View {
    let isNibbling: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Iconic large S-curved fluffy tail rising behind squirrel
                SquirrelFluffyTailShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        SquirrelTailHighlightShape()
                            .stroke(CalmColors.illustrationCream.opacity(0.55), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    )
                    .frame(width: w * 0.60, height: h * 0.80)
                    .offset(x: w * 0.24, y: -h * 0.08)

                // Upright sitting body
                Ellipse()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.48, height: h * 0.50)
                    .offset(x: -w * 0.08, y: -h * 0.04)

                // Cream belly
                Ellipse()
                    .fill(CalmColors.illustrationCream)
                    .frame(width: w * 0.24, height: h * 0.32)
                    .offset(x: -w * 0.17, y: -h * 0.09)

                // Head with upright pointy ears
                ZStack {
                    HStack(spacing: w * 0.14) {
                        PointedEarShape()
                            .fill(CalmColors.accentTerracotta.color)
                            .frame(width: w * 0.13, height: h * 0.16)
                            .rotationEffect(.degrees(-12))
                        PointedEarShape()
                            .fill(CalmColors.accentTerracotta.color)
                            .frame(width: w * 0.13, height: h * 0.16)
                            .rotationEffect(.degrees(12))
                    }
                    .offset(x: w * 0.02, y: -h * 0.15)

                    Circle()
                        .fill(CalmColors.accentTerracotta.color)
                        .frame(width: w * 0.40, height: w * 0.40)

                    // Cream cheek
                    Ellipse()
                        .fill(CalmColors.illustrationCream)
                        .frame(width: w * 0.18, height: w * 0.14)
                        .offset(x: -w * 0.08, y: w * 0.05)

                    // Warm espresso eye & nose
                    Circle()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(4, w * 0.075))
                        .offset(x: -w * 0.07, y: -w * 0.03)

                    Circle()
                        .fill(CalmColors.inkPrimary.lightColor)
                        .frame(width: max(4, w * 0.07))
                        .offset(x: -w * 0.19, y: w * 0.03)
                }
                .rotationEffect(.degrees(isNibbling && !reduceMotion ? -10 : 0))
                .offset(x: -w * 0.10, y: isNibbling && !reduceMotion ? -h * 0.44 : -h * 0.48)

                // Front paws holding a chunky acorn when nibbling!
                ZStack {
                    if isNibbling {
                        ChunkyAcornIllustration()
                            .frame(width: w * 0.22, height: h * 0.22)
                            .offset(x: -w * 0.06, y: -h * 0.02)
                    }
                    Capsule()
                        .fill(CalmColors.accentTerracotta.color)
                        .overlay(Capsule().stroke(CalmColors.inkPrimary.lightColor.opacity(0.22), lineWidth: 1))
                        .frame(width: w * 0.20, height: h * 0.08)
                        .rotationEffect(.degrees(isNibbling && !reduceMotion ? -18 : 8))
                }
                .offset(x: -w * 0.26, y: isNibbling && !reduceMotion ? -h * 0.28 : -h * 0.24)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

private struct CurledSleepingSquirrelArtwork: View {
    let isSnuggling: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .bottom) {
                // Curled body
                Ellipse()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.72, height: h * 0.48)
                    .offset(y: -h * 0.04)

                // Fluffy tail wrapped like a cozy blanket
                SquirrelFluffyTailShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .overlay(
                        SquirrelTailHighlightShape()
                            .stroke(CalmColors.illustrationCream.opacity(0.55), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                    )
                    .frame(width: w * 0.52, height: h * 0.62)
                    .rotationEffect(.degrees(-64))
                    .offset(x: w * 0.14, y: -h * 0.02)

                // Resting head with closed eye
                ZStack {
                    PointedEarShape()
                        .fill(CalmColors.accentTerracotta.color)
                        .frame(width: w * 0.13, height: h * 0.16)
                        .offset(x: w * 0.04, y: -h * 0.12)

                    Circle()
                        .fill(CalmColors.accentTerracotta.color)
                        .frame(width: w * 0.36, height: w * 0.36)

                    SleepingEyeArcShape()
                        .stroke(CalmColors.inkPrimary.lightColor, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                        .frame(width: w * 0.10, height: h * 0.06)
                        .offset(x: -w * 0.05, y: 0)
                }
                .offset(x: -w * 0.16, y: -h * 0.18)
            }
            .scaleEffect(isSnuggling ? 1.03 : 1.0)
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

// MARK: - 7. Twilight Tap-Only Calm Firefly (Zero Idle Pulsing!)

struct CalmFireflyIllustration: View {
    let isGlowing: Bool
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            // Soft warm halo ONLY when tapped (<= 35% opacity, settles back to static dim rest)
            Circle()
                .fill(CalmColors.accentOchre.color.opacity(isGlowing ? 0.34 : 0.0))
                .frame(width: 44, height: 44)

            Circle()
                .fill(CalmColors.illustrationCream.opacity(isGlowing ? 0.50 : 0.0))
                .frame(width: 24, height: 24)

            // Tiny delicate folded wings
            HStack(spacing: 4) {
                Ellipse()
                    .fill(CalmColors.illustrationCream.opacity(isGlowing ? 0.75 : 0.45))
                    .frame(width: 9, height: 5)
                    .rotationEffect(.degrees(-24))
                Ellipse()
                    .fill(CalmColors.illustrationCream.opacity(isGlowing ? 0.75 : 0.45))
                    .frame(width: 9, height: 5)
                    .rotationEffect(.degrees(24))
            }
            .offset(y: -5)

            // Warm ochre firefly body
            Circle()
                .fill(isGlowing ? CalmColors.illustrationCream : CalmColors.accentOchre.color)
                .frame(width: 11, height: 11)
                .overlay(
                    Circle()
                        .stroke(CalmColors.accentOchre.color, lineWidth: 2)
                )
        }
        .scaleEffect(isGlowing && !reduceMotion ? 1.12 : 1.0)
    }
}

// MARK: - Organic Curved Path Shapes

private struct SleepingEyeArcShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.4)
        )
        return path
    }
}

private struct CrescentMoonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = min(rect.width, rect.height) * 0.48
        let center = CGPoint(x: rect.midX, y: rect.midY)
        path.addArc(center: center, radius: r, startAngle: .degrees(35), endAngle: .degrees(325), clockwise: false)
        path.addQuadCurve(
            to: CGPoint(
                x: center.x + r * cos(35 * .pi / 180),
                y: center.y + r * sin(35 * .pi / 180)
            ),
            control: CGPoint(x: center.x - r * 0.15, y: center.y)
        )
        path.closeSubpath()
        return path
    }
}

private struct FourPointStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        path.move(to: CGPoint(x: cx, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: cy), control: CGPoint(x: cx, y: cy))
        path.addQuadCurve(to: CGPoint(x: cx, y: rect.maxY), control: CGPoint(x: cx, y: cy))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: cy), control: CGPoint(x: cx, y: cy))
        path.addQuadCurve(to: CGPoint(x: cx, y: rect.minY), control: CGPoint(x: cx, y: cy))
        path.closeSubpath()
        return path
    }
}

private struct TaperedTrunkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.20, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.20, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.midY)
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.20, y: rect.minY),
            control: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.midY)
        )
        path.closeSubpath()
        return path
    }
}

private struct ScallopedPineTierShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY - rect.height * 0.14),
            control: CGPoint(x: rect.maxX * 0.84, y: rect.midY)
        )
        // Three gentle scalloped bottom bough lobes
        let lobeWidth = rect.width / 3.0
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - lobeWidth, y: rect.maxY - rect.height * 0.10),
            control: CGPoint(x: rect.maxX - lobeWidth * 0.5, y: rect.maxY + rect.height * 0.06)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + lobeWidth, y: rect.maxY - rect.height * 0.10),
            control: CGPoint(x: rect.midX, y: rect.maxY + rect.height * 0.10)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - rect.height * 0.14),
            control: CGPoint(x: rect.minX + lobeWidth * 0.5, y: rect.maxY + rect.height * 0.06)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.midY)
        )
        path.closeSubpath()
        return path
    }
}

private struct OwlBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY + rect.height * 0.08),
            control1: CGPoint(x: rect.maxX * 0.92, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.30)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.maxY * 0.92),
            control2: CGPoint(x: rect.maxX * 0.78, y: rect.maxY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.midY + rect.height * 0.08),
            control1: CGPoint(x: rect.width * 0.22, y: rect.maxY),
            control2: CGPoint(x: rect.minX, y: rect.maxY * 0.92)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.30),
            control2: CGPoint(x: rect.width * 0.08, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

private struct OwlWingShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.midY + rect.height * 0.12),
            control: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.18)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX * 0.72, y: rect.maxY),
            control: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.maxY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX, y: rect.midY)
        )
        path.closeSubpath()
        return path
    }
}

private struct OwlEarTuftShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.maxX * 0.85, y: rect.minY + rect.height * 0.22)
        )
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.15, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.midY)
        )
        path.closeSubpath()
        return path
    }
}

private struct OwlBeakShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.midY * 0.8), control: CGPoint(x: rect.maxX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX * 0.8, y: rect.maxY * 0.8))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY * 0.8), control: CGPoint(x: rect.width * 0.2, y: rect.maxY * 0.8))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

private struct CurvedFernFrondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.maxY * 0.74),
            control2: CGPoint(x: rect.minX, y: rect.maxY * 0.28)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.maxY * 0.22),
            control2: CGPoint(x: rect.maxX, y: rect.maxY * 0.72)
        )
        path.closeSubpath()
        return path
    }
}

private struct FoxTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY * 0.86))
        path.addCurve(
            to: CGPoint(x: rect.maxX * 0.94, y: rect.minY + rect.height * 0.08),
            control1: CGPoint(x: rect.width * 0.14, y: rect.height * 0.22),
            control2: CGPoint(x: rect.width * 0.56, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY * 0.86),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.62),
            control2: CGPoint(x: rect.width * 0.55, y: rect.maxY)
        )
        path.closeSubpath()
        return path
    }
}

private struct FoxTailTipShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.58, y: rect.height * 0.14))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX * 0.94, y: rect.height * 0.08),
            control: CGPoint(x: rect.width * 0.80, y: rect.minY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.78, y: rect.height * 0.46),
            control: CGPoint(x: rect.maxX, y: rect.height * 0.28)
        )
        // Scalloped cream seam
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.58, y: rect.height * 0.14),
            control: CGPoint(x: rect.width * 0.60, y: rect.height * 0.34)
        )
        path.closeSubpath()
        return path
    }
}

private struct FoxBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY * 0.84),
            control1: CGPoint(x: rect.maxX * 0.88, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.45)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY * 0.84),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.04)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.45),
            control2: CGPoint(x: rect.width * 0.12, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

private struct FoxHeadShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * 0.52),
            control1: CGPoint(x: rect.width * 0.82, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.24)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control: CGPoint(x: rect.width * 0.86, y: rect.height * 0.88)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.height * 0.52),
            control: CGPoint(x: rect.width * 0.14, y: rect.height * 0.88)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.24),
            control2: CGPoint(x: rect.width * 0.18, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

private struct FoxCheekMaskShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.02, y: rect.height * 0.26))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.height * 0.50),
            control: CGPoint(x: rect.width * 0.30, y: rect.minY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.02, y: rect.height * 0.26),
            control: CGPoint(x: rect.width * 0.70, y: rect.minY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control: CGPoint(x: rect.width * 0.84, y: rect.height * 0.86)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.02, y: rect.height * 0.26),
            control: CGPoint(x: rect.width * 0.16, y: rect.height * 0.86)
        )
        path.closeSubpath()
        return path
    }
}

private struct PointedEarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.maxX * 0.92, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

private struct PointedEarTipShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.width * 0.72, y: rect.height * 0.36))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.28, y: rect.height * 0.36), control: CGPoint(x: rect.midX, y: rect.height * 0.42))
        path.closeSubpath()
        return path
    }
}

private struct PointedInnerEarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.height * 0.40))
        path.addLine(to: CGPoint(x: rect.width * 0.74, y: rect.height * 0.86))
        path.addLine(to: CGPoint(x: rect.width * 0.26, y: rect.height * 0.86))
        path.closeSubpath()
        return path
    }
}

private struct OakTrunkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.18, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.width * 0.82, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control1: CGPoint(x: rect.width * 0.86, y: rect.height * 0.56),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.82)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: rect.width * 0.18, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.82),
            control2: CGPoint(x: rect.width * 0.14, y: rect.height * 0.56)
        )
        path.closeSubpath()
        return path
    }
}

private struct OakBarkGrainLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.22, y: rect.height * 0.16))
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.16, y: rect.height * 0.78),
            control: CGPoint(x: rect.width * 0.26, y: rect.height * 0.46)
        )
        path.move(to: CGPoint(x: rect.width * 0.78, y: rect.height * 0.18))
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.84, y: rect.height * 0.82),
            control: CGPoint(x: rect.width * 0.74, y: rect.height * 0.52)
        )
        return path
    }
}

private struct OakCanopyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.08, y: rect.maxY * 0.84))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.24, y: rect.height * 0.18), control: CGPoint(x: rect.minX, y: rect.height * 0.34))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.width * 0.34, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.76, y: rect.height * 0.18), control: CGPoint(x: rect.width * 0.66, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.92, y: rect.maxY * 0.84), control: CGPoint(x: rect.maxX, y: rect.height * 0.34))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.08, y: rect.maxY * 0.84), control: CGPoint(x: rect.midX, y: rect.maxY * 1.06))
        path.closeSubpath()
        return path
    }
}

private struct OakHollowOpeningShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * 0.60),
            control1: CGPoint(x: rect.maxX * 0.90, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.28)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.maxY * 0.90),
            control2: CGPoint(x: rect.width * 0.76, y: rect.maxY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.height * 0.60),
            control1: CGPoint(x: rect.width * 0.24, y: rect.maxY),
            control2: CGPoint(x: rect.minX, y: rect.maxY * 0.90)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.28),
            control2: CGPoint(x: rect.width * 0.10, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

private struct MossyBoulderShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.44, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.44),
            control2: CGPoint(x: rect.width * 0.18, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.06, y: rect.maxY),
            control1: CGPoint(x: rect.width * 0.78, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.42)
        )
        path.closeSubpath()
        return path
    }
}

private struct MossCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.08, y: rect.maxY * 0.80))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.50, y: rect.minY),
            control1: CGPoint(x: rect.width * 0.14, y: rect.height * 0.12),
            control2: CGPoint(x: rect.width * 0.34, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.width * 0.92, y: rect.maxY * 0.76),
            control1: CGPoint(x: rect.width * 0.70, y: rect.minY),
            control2: CGPoint(x: rect.width * 0.88, y: rect.height * 0.24)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.50, y: rect.maxY * 0.72),
            control: CGPoint(x: rect.width * 0.72, y: rect.maxY * 1.08)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.08, y: rect.maxY * 0.80),
            control: CGPoint(x: rect.width * 0.28, y: rect.maxY * 1.06)
        )
        path.closeSubpath()
        return path
    }
}

private struct DeerAntlerShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Main curved antler beam
        path.move(to: CGPoint(x: rect.maxX * 0.85, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.08),
            control: CGPoint(x: rect.width * 0.28, y: rect.height * 0.62)
        )
        // Upper branching tine
        path.move(to: CGPoint(x: rect.width * 0.46, y: rect.height * 0.56))
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.62, y: rect.minY + rect.height * 0.06),
            control: CGPoint(x: rect.width * 0.62, y: rect.height * 0.32)
        )
        // Side tine
        path.move(to: CGPoint(x: rect.width * 0.32, y: rect.height * 0.42))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.height * 0.36))
        return path
    }
}

private struct DeerLeafEarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY), control: CGPoint(x: rect.midX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.midY), control: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct AcornStemShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX - rect.width * 0.15, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        return path
    }
}

private struct AcornCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY * 0.86))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.22),
            control2: CGPoint(x: rect.width * 0.24, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY * 0.86),
            control1: CGPoint(x: rect.width * 0.76, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.22)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY * 0.86),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.06)
        )
        path.closeSubpath()
        return path
    }
}

private struct AcornCapCrossHatchShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Diagonal cross-hatch texture lines
        for fraction in [0.28, 0.50, 0.72] {
            path.move(to: CGPoint(x: rect.width * fraction, y: rect.height * 0.16))
            path.addLine(to: CGPoint(x: rect.width * (fraction - 0.16), y: rect.height * 0.84))
            path.move(to: CGPoint(x: rect.width * fraction, y: rect.height * 0.16))
            path.addLine(to: CGPoint(x: rect.width * (fraction + 0.16), y: rect.height * 0.84))
        }
        return path
    }
}

private struct AcornNutShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.06, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.06, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.58),
            control2: CGPoint(x: rect.width * 0.72, y: rect.height * 0.90)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.06, y: rect.minY),
            control1: CGPoint(x: rect.width * 0.28, y: rect.height * 0.90),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.58)
        )
        path.closeSubpath()
        return path
    }
}

private struct WovenBasketShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.80, y: rect.maxY),
            control: CGPoint(x: rect.maxX * 0.96, y: rect.maxY * 0.78)
        )
        path.addLine(to: CGPoint(x: rect.width * 0.20, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.minY),
            control: CGPoint(x: rect.width * 0.04, y: rect.maxY * 0.78)
        )
        path.closeSubpath()
        return path
    }
}

private struct WovenBasketWeaveLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Horizontal weave bands
        for yFrac in [0.34, 0.66] {
            let y = rect.height * yFrac
            let inset = rect.width * (yFrac * 0.14)
            path.move(to: CGPoint(x: rect.minX + inset, y: y))
            path.addLine(to: CGPoint(x: rect.maxX - inset, y: y))
        }
        // Vertical weave ribs
        for xFrac in [0.30, 0.50, 0.70] {
            path.move(to: CGPoint(x: rect.width * xFrac, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.width * (0.50 + (xFrac - 0.50) * 0.76), y: rect.maxY))
        }
        return path
    }
}

private struct SquirrelFluffyTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.14, y: rect.maxY * 0.88))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.42, y: rect.minY + rect.height * 0.08),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.86),
            control2: CGPoint(x: rect.maxX, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.height * 0.34),
            control1: CGPoint(x: rect.width * 0.10, y: rect.height * 0.08),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.24)
        )
        path.addCurve(
            to: CGPoint(x: rect.width * 0.14, y: rect.maxY * 0.88),
            control1: CGPoint(x: rect.width * 0.48, y: rect.height * 0.40),
            control2: CGPoint(x: rect.width * 0.52, y: rect.height * 0.74)
        )
        path.closeSubpath()
        return path
    }
}

private struct SquirrelTailHighlightShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.34, y: rect.height * 0.76))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.44, y: rect.height * 0.22),
            control1: CGPoint(x: rect.width * 0.74, y: rect.height * 0.64),
            control2: CGPoint(x: rect.width * 0.76, y: rect.height * 0.24)
        )
        return path
    }
}
