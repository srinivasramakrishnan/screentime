import SwiftUI

/// Spacing, radii, elevation, touch-target floors, and adaptive layout tokens from `tokens.json` v1.1.0.
public enum CalmSpacing {
    public static let outerMarginPortrait: CGFloat = 20
    public static let outerMarginPortraitLarge: CGFloat = 24
    public static let outerMarginLandscape: CGFloat = 24
    public static let gridGutter: CGFloat = 16
    public static let inGameObjectSpacingMin: CGFloat = 16
    public static let inGameObjectSpacingPreferred: CGFloat = 20
    public static let tileArtworkSafeInset: CGFloat = 20
    public static let tileArtworkTitleClearance: CGFloat = 12
    public static let safeCornerInset: CGFloat = 16
    public static let shellHeaderHeightPortrait: CGFloat = 48
    public static let shellHeaderHeightLandscape: CGFloat = 44

    // iPad tray-table ergonomics
    public static let iPadOuterMarginPortrait: CGFloat = 32
    public static let iPadOuterMarginLandscape: CGFloat = 40
    public static let iPadGridGutterPortrait: CGFloat = 20
    public static let iPadGridGutterLandscape: CGFloat = 24
    public static let iPadMaxContentWidth: CGFloat = 960
    public static let iPadSafeCornerInset: CGFloat = 24
    public static let iPadShellHeaderHeight: CGFloat = 56
}

public enum CalmRadii {
    public static let tileCornerRadius: CGFloat = 24
    public static let iPadTileCornerRadius: CGFloat = 28
    public static let sheetCornerRadius: CGFloat = 28
    public static let homeButtonCornerRadius: CGFloat = 28
    public static let illustrationMinCornerRadius: CGFloat = 6
}

public enum CalmElevation {
    public static let tileBorderWidth: CGFloat = 1
    public static let lightShadowColor = CalmColors.inkPrimary.lightColor
    public static let lightShadowOpacity: Double = 0.06
    public static let lightShadowRadius: CGFloat = 8
    public static let lightShadowOffsetY: CGFloat = 3
}

public enum CalmTouchTargets {
    // iPhone floors
    public static let iPhoneTileMin: CGFloat = 140
    public static let iPhoneControlMin: CGFloat = 64
    public static let iPhoneHomeVisual: CGFloat = 56
    public static let iPhoneHomeHit: CGFloat = 64

    // iPad floors
    public static let iPadTileMin: CGFloat = 180
    public static let iPadControlMin: CGFloat = 72
    public static let iPadControlRecommended: CGFloat = 88
    public static let iPadHomeVisual: CGFloat = 64
    public static let iPadHomeHit: CGFloat = 72

    // Shared
    public static let parentGateIcon: CGFloat = 20
    public static let parentGateHit: CGFloat = 44
    public static let dragSnapRadiusMin: CGFloat = 36
}

public enum CalmLayout {
    public static let iPhonePortraitColumns = 2
    public static let iPhoneLandscapeColumns = 3
    public static let iPadPortraitColumns = 3
    public static let iPadLandscapeColumns = 4
    public static let iPadCenteredShelfColumns = 3
    public static let iPadCenteredShelfMaxTiles = 6

    public static let tileAspectRatioPortrait: CGFloat = 1.0 / 1.08
    public static let tileAspectRatioLandscape: CGFloat = 1.0
    public static let iPadTileAspectRatioPortrait: CGFloat = 1.0 / 1.05
    public static let iPadTileAspectRatioLandscape: CGFloat = 1.0

    public static func resolvedColumnCount(
        isRegularWidth: Bool,
        isLandscape: Bool,
        tileCount: Int
    ) -> Int {
        if isRegularWidth {
            if isLandscape {
                return tileCount <= iPadCenteredShelfMaxTiles
                    ? iPadCenteredShelfColumns
                    : iPadLandscapeColumns
            }
            return iPadPortraitColumns
        } else {
            return isLandscape ? iPhoneLandscapeColumns : iPhonePortraitColumns
        }
    }
}

public enum CalmMotion {
    public static let idleMotionAllowed = false

    public static let tactilePressDuration: Double = 0.15
    public static let tactilePressScale: CGFloat = 0.97

    public static let launchCrossDissolveDuration: Double = 0.25
    public static let objectTransitionDuration: Double = 0.35
    public static let windDownFadeInDuration: Double = 0.50
    public static let blockerCrossDissolveDuration: Double = 0.60
    public static let reduceMotionDuration: Double = 0.25

    public static let dampedSpringResponse: Double = 0.45
    public static let dampedSpringDampingFraction: Double = 0.88

    public static let accidentalExitHomeHoldSeconds: Double = 0.60
    public static let parentGateHoldSeconds: Double = 2.00

    public static func tactilePressAnimation(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: reduceMotionDuration)
            : .easeOut(duration: tactilePressDuration)
    }

    public static func objectTransitionAnimation(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: reduceMotionDuration)
            : .easeInOut(duration: objectTransitionDuration)
    }

    public static func dampedSpringAnimation(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: reduceMotionDuration)
            : .spring(response: dampedSpringResponse, dampingFraction: dampedSpringDampingFraction)
    }

    public static func blockerTransitionDuration(reduceMotion: Bool) -> Double {
        reduceMotion ? reduceMotionDuration : blockerCrossDissolveDuration
    }
}

public enum CalmSessionBoundaryTokens {
    public static let windDownTriggerSeconds: TimeInterval = 120
    public static let windDownSymbolName = "moon.zzz"
    public static let windDownSizePt: CGFloat = 24
    public static let windDownOpacity: Double = 0.40

    public static let blockerPrimaryCopy = "All done for now"
    public static let blockerSecondaryCopy = "The animals are resting"
    public static let blockerIllustrationMinWidth: CGFloat = 180
    public static let blockerIllustrationMaxWidth: CGFloat = 220
}
