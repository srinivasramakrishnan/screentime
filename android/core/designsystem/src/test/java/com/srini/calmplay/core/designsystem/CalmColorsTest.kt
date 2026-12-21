package com.srini.calmplay.core.designsystem

import com.srini.calmplay.core.designsystem.tokens.CalmColorCategory
import com.srini.calmplay.core.designsystem.tokens.CalmColorMath
import com.srini.calmplay.core.designsystem.tokens.CalmColors
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CalmColorsTest {
    @Test
    fun hasAllCanonical19Tokens() {
        assertEquals(19, CalmColors.allTokens.size)
    }

    @Test
    fun noBannedHexColorsUsed() {
        for (token in CalmColors.allTokens) {
            assertFalse("${token.name} light uses banned hex", token.lightHex.uppercase() in CalmColors.bannedHexColors)
            assertFalse("${token.name} dark uses banned hex", token.darkHex.uppercase() in CalmColors.bannedHexColors)
        }
    }

    @Test
    fun saturationGuardrailsPass() {
        for (token in CalmColors.allTokens) {
            val maxHsb = if (token.category == CalmColorCategory.NEUTRAL) 18.0 else 45.0
            assertTrue(
                "${token.name} light HSB > $maxHsb",
                CalmColorMath.hsbSaturationPercent(token.lightHex) <= maxHsb
            )
            assertTrue(
                "${token.name} dark HSB > $maxHsb",
                CalmColorMath.hsbSaturationPercent(token.darkHex) <= maxHsb
            )
        }
    }

    @Test
    fun wcagPrimaryInkContrastPasses() {
        val lightRatio = CalmColorMath.contrastRatio(CalmColors.inkPrimary.lightHex, CalmColors.canvasPrimary.lightHex)
        val darkRatio = CalmColorMath.contrastRatio(CalmColors.inkPrimary.darkHex, CalmColors.canvasPrimary.darkHex)
        assertTrue("Light inkPrimary contrast $lightRatio should be >= 7.0", lightRatio >= 7.0)
        assertTrue("Dark inkPrimary contrast $darkRatio should be >= 7.0", darkRatio >= 7.0)
    }
}
