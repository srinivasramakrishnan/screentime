import XCTest
@testable import CoreDesignSystem

final class CoreDesignSystemTests: XCTestCase {

    func testAll19ColorTokensPresentAndMatchSpec() {
        XCTAssertEqual(CalmColors.allTokens.count, 19, "Expected exactly 19 canonical color tokens from tokens.json v1.1.0")

        let expected: [String: (light: String, dark: String)] = [
            "canvasPrimary": ("#EFE9DD", "#24211E"),
            "surfaceTile": ("#F7F3EB", "#302C28"),
            "surfaceSubtle": ("#E4DCCE", "#3B3631"),
            "borderHairline": ("#D8CFC0", "#47413B"),
            "inkPrimary": ("#38332E", "#E6DFD3"),
            "inkSecondary": ("#635B52", "#B0A79B"),
            "inkMuted": ("#8C8377", "#7D756B"),
            "accentSage": ("#76947D", "#82A189"),
            "accentSageTint": ("#DDE6DF", "#2C362E"),
            "accentDustySky": ("#7393A8", "#81A0B5"),
            "accentDustySkyTint": ("#DCE5EB", "#2A343B"),
            "accentTerracotta": ("#B8806E", "#C28B79"),
            "accentTerracottaTint": ("#EEDCD5", "#3D2E29"),
            "accentOchre": ("#B89D68", "#C2A874"),
            "accentOchreTint": ("#EFE7D4", "#3B3427"),
            "accentSoftPlum": ("#8F7894", "#9E87A3"),
            "accentSoftPlumTint": ("#E5DEE7", "#352E37"),
            "feedbackGentle": ("#76947D", "#82A189"),
            "feedbackCaution": ("#B07C6A", "#BF8C7A")
        ]

        for token in CalmColors.allTokens {
            let pair = try? XCTUnwrap(expected[token.name], "Unexpected token \(token.name)")
            XCTAssertEqual(token.lightHex.uppercased(), pair?.light, "Light hex mismatch for \(token.name)")
            XCTAssertEqual(token.darkHex.uppercased(), pair?.dark, "Dark hex mismatch for \(token.name)")
        }
    }

    func testZeroBannedHexes() {
        for token in CalmColors.allTokens {
            XCTAssertFalse(
                CalmColors.bannedHexColors.contains(token.lightHex.uppercased()),
                "Light hex for \(token.name) is banned"
            )
            XCTAssertFalse(
                CalmColors.bannedHexColors.contains(token.darkHex.uppercased()),
                "Dark hex for \(token.name) is banned"
            )
        }
        XCTAssertFalse(CalmColors.bannedHexColors.contains(CalmColors.blockerBackgroundHex.uppercased()))
        XCTAssertFalse(CalmColors.bannedHexColors.contains(CalmColors.blockerWarmDuskHex.uppercased()))
    }

    func testHSBSaturationAndLuminanceGuardrails() {
        for token in CalmColors.allTokens {
            let limit: Double = token.category == .neutral ? 18.0 : 45.0
            let lightSat = CalmColorMath.hsbSaturationPercent(hex: token.lightHex)
            let darkSat = CalmColorMath.hsbSaturationPercent(hex: token.darkHex)

            XCTAssertLessThanOrEqual(lightSat, limit, "\(token.name) light HSB saturation \(lightSat) exceeds \(limit)%")
            XCTAssertLessThanOrEqual(darkSat, limit, "\(token.name) dark HSB saturation \(darkSat) exceeds \(limit)%")

            if token.category == .accent && !token.name.hasSuffix("Tint") {
                XCTAssertLessThanOrEqual(CalmColorMath.hslSaturationPercent(hex: token.lightHex), 40.0, "\(token.name) light HSL saturation > 40%")
                XCTAssertLessThanOrEqual(CalmColorMath.hslSaturationPercent(hex: token.darkHex), 40.0, "\(token.name) dark HSL saturation > 40%")
            }

            let lightLum = CalmColorMath.relativeLuminance(hex: token.lightHex)
            let darkLum = CalmColorMath.relativeLuminance(hex: token.darkHex)
            XCTAssertLessThanOrEqual(lightLum, 0.90, "\(token.name) light luminance \(lightLum) exceeds 0.90 anti-glare ceiling")
            XCTAssertGreaterThanOrEqual(darkLum, 0.015, "\(token.name) dark luminance \(darkLum) below 0.015 OLED halation floor")
        }

        // Dark mode ink ceiling <= 0.75
        XCTAssertLessThanOrEqual(CalmColorMath.relativeLuminance(hex: CalmColors.inkPrimary.darkHex), 0.75)
        XCTAssertLessThanOrEqual(CalmColorMath.relativeLuminance(hex: CalmColors.inkSecondary.darkHex), 0.75)
    }

    func testWCAGContrastTargets() {
        let lightSurfaces = [
            CalmColors.canvasPrimary.lightHex,
            CalmColors.surfaceTile.lightHex,
            CalmColors.accentSageTint.lightHex,
            CalmColors.accentDustySkyTint.lightHex,
            CalmColors.accentTerracottaTint.lightHex,
            CalmColors.accentOchreTint.lightHex,
            CalmColors.accentSoftPlumTint.lightHex
        ]
        for bg in lightSurfaces {
            let ratio = CalmColorMath.contrastRatio(hex1: CalmColors.inkPrimary.lightHex, hex2: bg)
            XCTAssertGreaterThanOrEqual(ratio, 7.0, "Light inkPrimary contrast on \(bg) = \(ratio) < 7.0")
            XCTAssertLessThanOrEqual(ratio, 14.0, "Light inkPrimary contrast on \(bg) = \(ratio) > 14.0")
        }

        let darkSurfaces = [
            CalmColors.canvasPrimary.darkHex,
            CalmColors.surfaceTile.darkHex,
            CalmColors.accentSageTint.darkHex,
            CalmColors.accentDustySkyTint.darkHex,
            CalmColors.accentTerracottaTint.darkHex,
            CalmColors.accentOchreTint.darkHex,
            CalmColors.accentSoftPlumTint.darkHex
        ]
        for bg in darkSurfaces {
            let ratio = CalmColorMath.contrastRatio(hex1: CalmColors.inkPrimary.darkHex, hex2: bg)
            XCTAssertGreaterThanOrEqual(ratio, 7.0, "Dark inkPrimary contrast on \(bg) = \(ratio) < 7.0")
            XCTAssertLessThanOrEqual(ratio, 14.0, "Dark inkPrimary contrast on \(bg) = \(ratio) > 14.0")
        }

        for bg in [CalmColors.canvasPrimary.lightHex, CalmColors.surfaceTile.lightHex] {
            let ratio = CalmColorMath.contrastRatio(hex1: CalmColors.inkSecondary.lightHex, hex2: bg)
            XCTAssertGreaterThanOrEqual(ratio, 4.5)
        }
        for bg in [CalmColors.canvasPrimary.darkHex, CalmColors.surfaceTile.darkHex] {
            let ratio = CalmColorMath.contrastRatio(hex1: CalmColors.inkSecondary.darkHex, hex2: bg)
            XCTAssertGreaterThanOrEqual(ratio, 4.5)
        }
    }

    func testTouchTargetFloorsAndMotionBounds() {
        XCTAssertGreaterThanOrEqual(CalmTouchTargets.iPhoneControlMin, 64)
        XCTAssertGreaterThanOrEqual(CalmTouchTargets.iPadControlMin, 72)
        XCTAssertGreaterThanOrEqual(CalmTouchTargets.iPhoneTileMin, 140)
        XCTAssertGreaterThanOrEqual(CalmTouchTargets.iPadTileMin, 180)
        XCTAssertEqual(CalmRadii.tileCornerRadius, 24)
        XCTAssertEqual(CalmRadii.iPadTileCornerRadius, 28)

        XCTAssertFalse(CalmMotion.idleMotionAllowed)
        XCTAssertEqual(CalmMotion.accidentalExitHomeHoldSeconds, 0.60, accuracy: 0.001)
        XCTAssertEqual(CalmMotion.parentGateHoldSeconds, 2.00, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(CalmMotion.dampedSpringDampingFraction, 0.85)
    }

    func testAdaptiveColumnResolution() {
        XCTAssertEqual(CalmLayout.resolvedColumnCount(isRegularWidth: false, isLandscape: false, tileCount: 2), 2)
        XCTAssertEqual(CalmLayout.resolvedColumnCount(isRegularWidth: false, isLandscape: true, tileCount: 2), 3)
        XCTAssertEqual(CalmLayout.resolvedColumnCount(isRegularWidth: true, isLandscape: false, tileCount: 2), 3)
        XCTAssertEqual(CalmLayout.resolvedColumnCount(isRegularWidth: true, isLandscape: true, tileCount: 6), 3)
        XCTAssertEqual(CalmLayout.resolvedColumnCount(isRegularWidth: true, isLandscape: true, tileCount: 7), 4)
    }
}
