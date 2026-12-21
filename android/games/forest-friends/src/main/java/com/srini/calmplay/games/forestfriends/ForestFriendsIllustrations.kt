package com.srini.calmplay.games.forestfriends

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens

@Composable
fun ForestFriendsTileArtwork(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Trunk
        drawRoundRect(color = palette.inkSecondary, topLeft = Offset(w * 0.43f, h * 0.68f), size = Size(w * 0.14f, h * 0.20f), cornerRadius = CornerRadius(w * 0.03f, w * 0.03f))
        // Layered sage pine silhouette
        val tier1 = Path().apply { moveTo(w * 0.16f, h * 0.72f); lineTo(w * 0.50f, h * 0.34f); lineTo(w * 0.84f, h * 0.72f); close() }
        val tier2 = Path().apply { moveTo(w * 0.24f, h * 0.50f); lineTo(w * 0.50f, h * 0.14f); lineTo(w * 0.76f, h * 0.50f); close() }
        drawPath(tier1, color = palette.accentSage)
        drawPath(tier2, color = palette.accentSage)
        // Friendly owl peeking
        drawCircle(color = palette.accentOchreTint, radius = w * 0.10f, center = Offset(w * 0.50f, h * 0.56f))
        drawCircle(color = palette.inkPrimary, radius = w * 0.018f, center = Offset(w * 0.46f, h * 0.55f))
        drawCircle(color = palette.inkPrimary, radius = w * 0.018f, center = Offset(w * 0.54f, h * 0.55f))
    }
}

@Composable
fun SunMoonSkyToggleIllustration(
    isTwilight: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val cx = w * 0.5f
        val cy = h * 0.5f
        val r = w * 0.30f
        if (isTwilight) {
            drawCircle(color = palette.accentOchreTint, radius = r, center = Offset(cx, cy))
            drawCircle(color = palette.accentDustySkyTint, radius = r * 0.84f, center = Offset(cx + r * 0.38f, cy - r * 0.22f))
        } else {
            drawCircle(color = palette.accentOchre.copy(alpha = 0.25f), radius = r * 1.4f, center = Offset(cx, cy))
            drawCircle(color = palette.accentOchre, radius = r, center = Offset(cx, cy))
        }
    }
}

@Composable
fun OwlPineTreeIllustration(
    isAwake: Boolean,
    isSpreadingWings: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Pine trunk & tiers
        drawRoundRect(color = palette.inkSecondary, topLeft = Offset(w * 0.42f, h * 0.72f), size = Size(w * 0.16f, h * 0.22f), cornerRadius = CornerRadius(w * 0.03f, w * 0.03f))
        val lower = Path().apply { moveTo(w * 0.08f, h * 0.74f); lineTo(w * 0.50f, h * 0.32f); lineTo(w * 0.92f, h * 0.74f); close() }
        val upper = Path().apply { moveTo(w * 0.18f, h * 0.46f); lineTo(w * 0.50f, h * 0.08f); lineTo(w * 0.82f, h * 0.46f); close() }
        drawPath(lower, color = palette.accentSage)
        drawPath(upper, color = palette.accentSage)

        // Owl hollow
        val ox = w * 0.50f
        val oy = h * 0.58f
        drawOval(color = palette.inkPrimary.copy(alpha = 0.65f), topLeft = Offset(ox - w * 0.16f, oy - h * 0.14f), size = Size(w * 0.32f, h * 0.28f))

        // Spread wings cue
        if (isSpreadingWings) {
            drawOval(color = palette.accentTerracotta, topLeft = Offset(ox - w * 0.28f, oy - h * 0.06f), size = Size(w * 0.18f, h * 0.12f))
            drawOval(color = palette.accentTerracotta, topLeft = Offset(ox + w * 0.10f, oy - h * 0.06f), size = Size(w * 0.18f, h * 0.12f))
        }
        // Owl body & face
        drawOval(color = palette.accentOchre, topLeft = Offset(ox - w * 0.13f, oy - h * 0.11f), size = Size(w * 0.26f, h * 0.24f))
        if (isAwake) {
            drawCircle(color = palette.illustrationCream, radius = w * 0.045f, center = Offset(ox - w * 0.05f, oy - h * 0.02f))
            drawCircle(color = palette.illustrationCream, radius = w * 0.045f, center = Offset(ox + w * 0.05f, oy - h * 0.02f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.022f, center = Offset(ox - w * 0.05f, oy - h * 0.02f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.022f, center = Offset(ox + w * 0.05f, oy - h * 0.02f))
        } else {
            val stroke = Stroke(width = w * 0.02f, cap = StrokeCap.Round)
            drawLine(palette.inkPrimary, Offset(ox - w * 0.08f, oy - h * 0.02f), Offset(ox - w * 0.02f, oy - h * 0.02f), strokeWidth = stroke.width)
            drawLine(palette.inkPrimary, Offset(ox + w * 0.02f, oy - h * 0.02f), Offset(ox + w * 0.08f, oy - h * 0.02f), strokeWidth = stroke.width)
        }
        // Beak
        val beak = Path().apply { moveTo(ox - w * 0.025f, oy + h * 0.02f); lineTo(ox, oy + h * 0.065f); lineTo(ox + w * 0.025f, oy + h * 0.02f); close() }
        drawPath(beak, color = palette.accentTerracotta)
    }
}

@Composable
fun FoxFernBushIllustration(
    isRevealed: Boolean,
    isTwilight: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Bushy fox tail clue peeking out
        drawOval(color = palette.accentTerracotta, topLeft = Offset(w * 0.56f, h * 0.36f), size = Size(w * 0.34f, h * 0.22f))
        drawCircle(color = palette.illustrationCream, radius = w * 0.075f, center = Offset(w * 0.85f, h * 0.46f))

        if (isRevealed && !isTwilight) {
            // Fox face + pointed ears peeking above ferns
            val fx = w * 0.44f
            val fy = h * 0.34f
            val leftEar = Path().apply { moveTo(fx - w * 0.16f, fy); lineTo(fx - w * 0.12f, fy - h * 0.22f); lineTo(fx - w * 0.02f, fy - h * 0.06f); close() }
            val rightEar = Path().apply { moveTo(fx + w * 0.16f, fy); lineTo(fx + w * 0.12f, fy - h * 0.22f); lineTo(fx + w * 0.02f, fy - h * 0.06f); close() }
            drawPath(leftEar, color = palette.accentTerracotta)
            drawPath(rightEar, color = palette.accentTerracotta)
            drawOval(color = palette.accentTerracotta, topLeft = Offset(fx - w * 0.19f, fy - h * 0.10f), size = Size(w * 0.38f, h * 0.28f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.025f, center = Offset(fx - w * 0.07f, fy))
            drawCircle(color = palette.inkPrimary, radius = w * 0.025f, center = Offset(fx + w * 0.07f, fy))
            drawCircle(color = palette.inkPrimary, radius = w * 0.03f, center = Offset(fx, fy + h * 0.08f))
        }

        // Foreground fern bush
        drawCircle(color = palette.accentSage, radius = w * 0.22f, center = Offset(w * 0.28f, h * 0.68f))
        drawCircle(color = palette.accentSage, radius = w * 0.24f, center = Offset(w * 0.50f, h * 0.64f))
        drawCircle(color = palette.accentSage, radius = w * 0.20f, center = Offset(w * 0.70f, h * 0.70f))
    }
}

@Composable
fun BearOakHollowIllustration(
    isRevealed: Boolean,
    isWaving: Boolean,
    isTwilight: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Oak trunk
        drawRoundRect(color = palette.inkSecondary, topLeft = Offset(w * 0.16f, h * 0.12f), size = Size(w * 0.68f, h * 0.80f), cornerRadius = CornerRadius(w * 0.12f, w * 0.12f))
        // Dark cozy hollow
        drawOval(color = palette.inkPrimary.copy(alpha = 0.78f), topLeft = Offset(w * 0.26f, h * 0.26f), size = Size(w * 0.48f, h * 0.56f))

        // Rounded bear ears clue
        drawCircle(color = palette.accentTerracotta, radius = w * 0.08f, center = Offset(w * 0.38f, h * 0.36f))
        drawCircle(color = palette.accentTerracotta, radius = w * 0.08f, center = Offset(w * 0.62f, h * 0.36f))

        if (isRevealed && !isTwilight) {
            drawCircle(color = palette.accentTerracotta, radius = w * 0.19f, center = Offset(w * 0.50f, h * 0.52f))
            drawOval(color = palette.accentOchreTint, topLeft = Offset(w * 0.40f, h * 0.50f), size = Size(w * 0.20f, h * 0.14f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.025f, center = Offset(w * 0.43f, h * 0.46f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.025f, center = Offset(w * 0.57f, h * 0.46f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.032f, center = Offset(w * 0.50f, h * 0.54f))
            if (isWaving) {
                drawCircle(color = palette.accentTerracotta, radius = w * 0.075f, center = Offset(w * 0.74f, h * 0.48f))
            }
        }
    }
}

@Composable
fun DeerMossyBoulderIllustration(
    isRevealed: Boolean,
    isTwilight: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Antler silhouette clue above boulder
        val stroke = Stroke(width = w * 0.032f, cap = StrokeCap.Round)
        drawLine(palette.inkPrimary, Offset(w * 0.42f, h * 0.34f), Offset(w * 0.32f, h * 0.14f), strokeWidth = stroke.width)
        drawLine(palette.inkPrimary, Offset(w * 0.58f, h * 0.34f), Offset(w * 0.68f, h * 0.14f), strokeWidth = stroke.width)

        if (isRevealed && !isTwilight) {
            drawOval(color = palette.accentOchre, topLeft = Offset(w * 0.32f, h * 0.28f), size = Size(w * 0.36f, h * 0.30f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.022f, center = Offset(w * 0.42f, h * 0.40f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.022f, center = Offset(w * 0.58f, h * 0.40f))
            drawCircle(color = palette.inkPrimary, radius = w * 0.028f, center = Offset(w * 0.50f, h * 0.48f))
        }

        // Mossy boulder
        drawOval(color = palette.inkMuted, topLeft = Offset(w * 0.08f, h * 0.46f), size = Size(w * 0.84f, h * 0.46f))
        drawOval(color = palette.accentSage.copy(alpha = 0.6f), topLeft = Offset(w * 0.18f, h * 0.46f), size = Size(w * 0.42f, h * 0.16f))
    }
}

@Composable
fun SquirrelBasketIllustration(
    collectedCount: Int,
    isNibbling: Boolean,
    isDropTargetHighlighted: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        if (isDropTargetHighlighted) {
            drawOval(
                color = palette.accentOchre.copy(alpha = 0.25f),
                topLeft = Offset(w * 0.02f, h * 0.04f),
                size = Size(w * 0.96f, h * 0.92f)
            )
        }
        // Squirrel tail curl
        drawOval(color = palette.accentTerracotta, topLeft = Offset(w * 0.06f, h * 0.18f), size = Size(w * 0.26f, h * 0.56f))
        // Squirrel body & head
        val nibbleShift = if (isNibbling) -h * 0.04f else 0f
        drawOval(color = palette.accentTerracotta, topLeft = Offset(w * 0.22f, h * 0.34f + nibbleShift), size = Size(w * 0.30f, h * 0.48f))
        drawCircle(color = palette.accentTerracotta, radius = w * 0.12f, center = Offset(w * 0.40f, h * 0.28f + nibbleShift))
        drawCircle(color = palette.inkPrimary, radius = w * 0.02f, center = Offset(w * 0.44f, h * 0.26f + nibbleShift))

        // Woven basket
        val basket = Path().apply {
            moveTo(w * 0.52f, h * 0.52f)
            lineTo(w * 0.94f, h * 0.52f)
            lineTo(w * 0.88f, h * 0.88f)
            lineTo(w * 0.58f, h * 0.88f)
            close()
        }
        drawPath(basket, color = palette.accentOchre)
        drawPath(basket, color = palette.inkSecondary, style = Stroke(width = w * 0.025f))

        // Stacked collected acorns (0..3)
        val positions = listOf(Offset(w * 0.66f, h * 0.46f), Offset(w * 0.80f, h * 0.46f), Offset(w * 0.73f, h * 0.34f))
        for (i in 0 until collectedCount.coerceIn(0, 3)) {
            drawCircle(color = palette.inkSecondary, radius = w * 0.07f, center = positions[i])
        }
    }
}

@Composable
fun ChunkyAcornIllustration(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        drawLine(palette.inkPrimary, Offset(w * 0.5f, h * 0.10f), Offset(w * 0.5f, h * 0.26f), strokeWidth = w * 0.09f, cap = StrokeCap.Round)
        drawOval(color = palette.accentOchre, topLeft = Offset(w * 0.22f, h * 0.34f), size = Size(w * 0.56f, h * 0.54f))
        drawOval(color = palette.inkSecondary, topLeft = Offset(w * 0.16f, h * 0.20f), size = Size(w * 0.68f, h * 0.26f))
    }
}

@Composable
fun CalmFireflyIllustration(
    isGlowing: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val center = Offset(size.width * 0.5f, size.height * 0.5f)
        val r = size.minDimension * 0.20f
        if (isGlowing) {
            drawCircle(color = palette.accentOchre.copy(alpha = 0.32f), radius = r * 2.2f, center = center)
        }
        drawCircle(
            color = if (isGlowing) palette.accentOchreTint else palette.inkMuted,
            radius = r * 0.6f,
            center = center
        )
    }
}
