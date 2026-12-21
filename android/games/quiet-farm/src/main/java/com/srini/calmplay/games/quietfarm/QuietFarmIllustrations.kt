package com.srini.calmplay.games.quietfarm

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

/**
 * Wordless Home Grid tile artwork: classic terracotta gambrel barn silhouette with a calm straw peak.
 */
@Composable
fun QuietFarmTileArtwork(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val barnColor = palette.accentTerracotta
        val roofColor = palette.inkPrimary
        val trimColor = palette.illustrationCream

        // Gambrel roof silhouette
        val roof = Path().apply {
            moveTo(w * 0.14f, h * 0.44f)
            lineTo(w * 0.28f, h * 0.24f)
            lineTo(w * 0.50f, h * 0.15f)
            lineTo(w * 0.72f, h * 0.24f)
            lineTo(w * 0.86f, h * 0.44f)
            close()
        }
        drawPath(roof, color = roofColor)

        // Barn body
        val body = Path().apply {
            moveTo(w * 0.20f, h * 0.42f)
            lineTo(w * 0.80f, h * 0.42f)
            lineTo(w * 0.80f, h * 0.84f)
            lineTo(w * 0.20f, h * 0.84f)
            close()
        }
        drawPath(body, color = barnColor)

        // Loft window
        drawRoundRect(
            color = trimColor,
            topLeft = Offset(w * 0.42f, h * 0.31f),
            size = Size(w * 0.16f, h * 0.11f),
            cornerRadius = CornerRadius(w * 0.02f, w * 0.02f)
        )

        // Cross-braced double door outline
        val doorTop = h * 0.50f
        val doorH = h * 0.34f
        val doorX = w * 0.32f
        val doorW = w * 0.36f
        val stroke = Stroke(width = w * 0.032f, cap = StrokeCap.Round, join = StrokeJoin.Round)
        drawRect(
            color = trimColor,
            topLeft = Offset(doorX, doorTop),
            size = Size(doorW, doorH),
            style = stroke
        )
        drawLine(
            color = trimColor,
            start = Offset(w * 0.50f, doorTop),
            end = Offset(w * 0.50f, doorTop + doorH),
            strokeWidth = w * 0.026f
        )
        drawLine(
            color = trimColor,
            start = Offset(doorX, doorTop),
            end = Offset(doorX + doorW, doorTop + doorH),
            strokeWidth = w * 0.022f
        )
        drawLine(
            color = trimColor,
            start = Offset(doorX + doorW, doorTop),
            end = Offset(doorX, doorTop + doorH),
            strokeWidth = w * 0.022f
        )
    }
}

@Composable
fun WoodenBarnView(
    isOpen: Boolean,
    reveal: BarnRevealKind,
    deliveredHayCount: Int,
    deliveryHighlight: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val roofColor = palette.inkPrimary
        val wallColor = palette.accentTerracotta
        val interiorColor = palette.surfaceSubtle
        val trimColor = palette.illustrationCream

        // Subtle warm highlight aura on hay delivery
        if (deliveryHighlight) {
            drawOval(
                color = palette.accentOchre.copy(alpha = 0.25f),
                topLeft = Offset(w * 0.02f, h * 0.08f),
                size = Size(w * 0.96f, h * 0.88f)
            )
        }

        // Gambrel roof
        val roof = Path().apply {
            moveTo(w * 0.05f, h * 0.42f)
            lineTo(w * 0.22f, h * 0.16f)
            lineTo(w * 0.50f, h * 0.06f)
            lineTo(w * 0.78f, h * 0.16f)
            lineTo(w * 0.95f, h * 0.42f)
            close()
        }
        drawPath(roof, color = roofColor)

        // Barn walls
        drawRoundRect(
            color = wallColor,
            topLeft = Offset(w * 0.11f, h * 0.40f),
            size = Size(w * 0.78f, h * 0.54f),
            cornerRadius = CornerRadius(w * 0.03f, w * 0.03f)
        )

        // Soft vertical plank lines
        val plankStroke = w * 0.008f
        listOf(0.20f, 0.27f, 0.73f, 0.80f).forEach { frac ->
            drawLine(
                color = palette.inkPrimary.copy(alpha = 0.14f),
                start = Offset(w * frac, h * 0.42f),
                end = Offset(w * frac, h * 0.92f),
                strokeWidth = plankStroke
            )
        }

        // Hayloft window
        drawRoundRect(
            color = interiorColor,
            topLeft = Offset(w * 0.41f, h * 0.24f),
            size = Size(w * 0.18f, h * 0.13f),
            cornerRadius = CornerRadius(w * 0.02f, w * 0.02f)
        )
        drawRoundRect(
            color = trimColor,
            topLeft = Offset(w * 0.41f, h * 0.24f),
            size = Size(w * 0.18f, h * 0.13f),
            cornerRadius = CornerRadius(w * 0.02f, w * 0.02f),
            style = Stroke(width = w * 0.02f)
        )

        // Doorway opening
        val doorX = w * 0.30f
        val doorY = h * 0.48f
        val doorW = w * 0.40f
        val doorH = h * 0.46f
        drawRect(color = palette.inkPrimary.copy(alpha = 0.82f), topLeft = Offset(doorX, doorY), size = Size(doorW, doorH))

        if (isOpen) {
            // Cozy hay bedding inside
            drawRoundRect(
                color = palette.accentOchre,
                topLeft = Offset(doorX + doorW * 0.08f, doorY + doorH * 0.66f),
                size = Size(doorW * 0.84f, doorH * 0.28f),
                cornerRadius = CornerRadius(w * 0.04f, w * 0.04f)
            )
            // Delivered hay bale stack
            val stackCount = deliveredHayCount.coerceAtMost(3)
            for (i in 0 until stackCount) {
                drawRoundRect(
                    color = palette.accentOchre,
                    topLeft = Offset(doorX + doorW * 0.12f, doorY + doorH * (0.52f - i * 0.16f)),
                    size = Size(doorW * 0.32f, doorH * 0.16f),
                    cornerRadius = CornerRadius(w * 0.02f, w * 0.02f)
                )
            }
            // Peek-a-boo surprise inside open barn
            when (reveal) {
                BarnRevealKind.HAY_AND_CHICK -> {
                    val cx = doorX + doorW * 0.62f
                    val cy = doorY + doorH * 0.56f
                    drawCircle(color = palette.accentOchreTint, radius = w * 0.075f, center = Offset(cx, cy))
                    drawCircle(color = palette.inkPrimary, radius = w * 0.012f, center = Offset(cx + w * 0.025f, cy - w * 0.01f))
                }

                BarnRevealKind.RESTING_LAMB -> {
                    val lx = doorX + doorW * 0.56f
                    val ly = doorY + doorH * 0.58f
                    drawOval(color = trimColor, topLeft = Offset(lx - w * 0.09f, ly - w * 0.06f), size = Size(w * 0.18f, w * 0.12f))
                    drawCircle(color = palette.inkSecondary, radius = w * 0.042f, center = Offset(lx - w * 0.06f, ly - w * 0.02f))
                }
            }

            // Swung-open barn doors on left & right sides
            val swungW = w * 0.16f
            drawRect(color = wallColor, topLeft = Offset(doorX - swungW, doorY), size = Size(swungW, doorH))
            drawRect(color = trimColor, topLeft = Offset(doorX - swungW, doorY), size = Size(swungW, doorH), style = Stroke(width = w * 0.018f))
            drawRect(color = wallColor, topLeft = Offset(doorX + doorW, doorY), size = Size(swungW, doorH))
            drawRect(color = trimColor, topLeft = Offset(doorX + doorW, doorY), size = Size(swungW, doorH), style = Stroke(width = w * 0.018f))
        } else {
            // Closed double barn doors with cream X braces
            val halfW = doorW / 2f
            val brace = Stroke(width = w * 0.022f, cap = StrokeCap.Round)
            listOf(doorX, doorX + halfW).forEach { left ->
                drawRect(color = wallColor, topLeft = Offset(left, doorY), size = Size(halfW, doorH))
                drawRect(color = trimColor, topLeft = Offset(left, doorY), size = Size(halfW, doorH), style = brace)
                drawLine(color = trimColor, start = Offset(left, doorY), end = Offset(left + halfW, doorY + doorH), strokeWidth = w * 0.018f)
                drawLine(color = trimColor, start = Offset(left + halfW, doorY), end = Offset(left, doorY + doorH), strokeWidth = w * 0.018f)
            }
        }
    }
}

@Composable
fun WoodenCowIllustration(
    isHappy: Boolean,
    isEating: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val bodyColor = palette.illustrationCream
        val spotColor = palette.inkPrimary
        val muzzleColor = palette.accentTerracottaTint
        val headDip = if (isEating) h * 0.10f else if (isHappy) -h * 0.04f else 0f

        // Legs
        val legW = w * 0.10f
        listOf(0.24f, 0.40f, 0.56f, 0.70f).forEach { x ->
            drawRoundRect(
                color = bodyColor,
                topLeft = Offset(w * x, h * 0.62f),
                size = Size(legW, h * 0.28f),
                cornerRadius = CornerRadius(w * 0.04f, w * 0.04f)
            )
            drawRoundRect(
                color = spotColor,
                topLeft = Offset(w * x, h * 0.82f),
                size = Size(legW, h * 0.08f),
                cornerRadius = CornerRadius(w * 0.02f, w * 0.02f)
            )
        }

        // Body
        drawRoundRect(
            color = bodyColor,
            topLeft = Offset(w * 0.18f, h * 0.34f),
            size = Size(w * 0.64f, h * 0.36f),
            cornerRadius = CornerRadius(h * 0.16f, h * 0.16f)
        )
        // Friendly cow spots
        drawOval(color = spotColor, topLeft = Offset(w * 0.38f, h * 0.38f), size = Size(w * 0.18f, h * 0.16f))
        drawOval(color = spotColor, topLeft = Offset(w * 0.60f, h * 0.46f), size = Size(w * 0.14f, h * 0.14f))

        // Tail
        drawLine(
            color = spotColor,
            start = Offset(w * 0.81f, h * 0.42f),
            end = Offset(w * 0.90f, h * 0.60f),
            strokeWidth = w * 0.03f,
            cap = StrokeCap.Round
        )

        // Head
        val hx = w * 0.06f
        val hy = h * 0.24f + headDip
        drawRoundRect(color = bodyColor, topLeft = Offset(hx, hy), size = Size(w * 0.28f, h * 0.28f), cornerRadius = CornerRadius(w * 0.10f, w * 0.10f))
        // Small wooden horns + ears
        drawRoundRect(color = palette.accentOchre, topLeft = Offset(hx + w * 0.03f, hy - h * 0.06f), size = Size(w * 0.05f, h * 0.08f), cornerRadius = CornerRadius(w * 0.02f, w * 0.02f))
        drawRoundRect(color = palette.accentOchre, topLeft = Offset(hx + w * 0.20f, hy - h * 0.06f), size = Size(w * 0.05f, h * 0.08f), cornerRadius = CornerRadius(w * 0.02f, w * 0.02f))
        // Muzzle
        drawRoundRect(color = muzzleColor, topLeft = Offset(hx - w * 0.02f, hy + h * 0.16f), size = Size(w * 0.26f, h * 0.13f), cornerRadius = CornerRadius(w * 0.07f, w * 0.07f))
        // Eyes
        drawCircle(color = spotColor, radius = w * 0.022f, center = Offset(hx + w * 0.09f, hy + h * 0.10f))
        drawCircle(color = spotColor, radius = w * 0.022f, center = Offset(hx + w * 0.20f, hy + h * 0.10f))
        // Soft collar bell
        drawCircle(color = palette.accentOchre, radius = w * 0.032f, center = Offset(hx + w * 0.22f, hy + h * 0.29f))
    }
}

@Composable
fun WoodenSheepIllustration(
    isHappy: Boolean,
    isEating: Boolean,
    hasWoolTuft: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val woolColor = palette.illustrationCream
        val faceColor = palette.inkPrimary
        val headDip = if (isEating) h * 0.08f else if (isHappy) -h * 0.04f else 0f

        // Legs
        listOf(0.28f, 0.42f, 0.56f, 0.68f).forEach { x ->
            drawRoundRect(
                color = faceColor,
                topLeft = Offset(w * x, h * 0.66f),
                size = Size(w * 0.08f, h * 0.24f),
                cornerRadius = CornerRadius(w * 0.03f, w * 0.03f)
            )
        }

        // Scalloped fluffy wool cloud body
        val puffs = listOf(
            Triple(0.32f, 0.50f, 0.18f),
            Triple(0.48f, 0.42f, 0.20f),
            Triple(0.66f, 0.48f, 0.19f),
            Triple(0.42f, 0.58f, 0.17f),
            Triple(0.58f, 0.58f, 0.17f)
        )
        puffs.forEach { (px, py, r) ->
            drawCircle(color = woolColor, radius = w * r, center = Offset(w * px, h * py))
        }

        // Extra fluffy ready-to-gather wool tuft cue
        if (hasWoolTuft) {
            drawCircle(color = palette.accentOchreTint, radius = w * 0.13f, center = Offset(w * 0.56f, h * 0.24f))
            drawCircle(
                color = palette.accentOchre,
                radius = w * 0.13f,
                center = Offset(w * 0.56f, h * 0.24f),
                style = Stroke(width = w * 0.025f)
            )
        }

        // Gentle dark wooden face + drooping ears
        val fx = w * 0.22f
        val fy = h * 0.48f + headDip
        drawOval(color = faceColor, topLeft = Offset(fx - w * 0.14f, fy - h * 0.13f), size = Size(w * 0.24f, h * 0.26f))
        drawOval(color = faceColor, topLeft = Offset(fx - w * 0.18f, fy - h * 0.06f), size = Size(w * 0.08f, h * 0.14f))
        drawCircle(color = woolColor, radius = w * 0.02f, center = Offset(fx - w * 0.04f, fy - h * 0.02f))
    }
}

@Composable
fun WoodenHenIllustration(
    isPecking: Boolean,
    isHappy: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val tilt = if (isPecking) -16f else if (isHappy) 6f else 0f

        rotate(degrees = tilt, pivot = Offset(w * 0.5f, h * 0.65f)) {
            // Legs
            drawLine(color = palette.accentOchre, start = Offset(w * 0.44f, h * 0.72f), end = Offset(w * 0.42f, h * 0.90f), strokeWidth = w * 0.04f, cap = StrokeCap.Round)
            drawLine(color = palette.accentOchre, start = Offset(w * 0.58f, h * 0.72f), end = Offset(w * 0.60f, h * 0.90f), strokeWidth = w * 0.04f, cap = StrokeCap.Round)

            // Tail plume
            val tail = Path().apply {
                moveTo(w * 0.66f, h * 0.50f)
                quadraticTo(w * 0.88f, h * 0.26f, w * 0.84f, h * 0.58f)
                close()
            }
            drawPath(tail, color = palette.accentTerracotta)

            // Body
            drawOval(color = palette.accentTerracotta, topLeft = Offset(w * 0.20f, h * 0.36f), size = Size(w * 0.58f, h * 0.44f))
            // Cream wing
            drawOval(color = palette.illustrationCream, topLeft = Offset(w * 0.34f, h * 0.48f), size = Size(w * 0.30f, h * 0.20f))

            // Head & comb
            drawCircle(color = palette.accentTerracotta, radius = w * 0.16f, center = Offset(w * 0.30f, h * 0.32f))
            drawCircle(color = palette.feedbackCaution, radius = w * 0.06f, center = Offset(w * 0.28f, h * 0.17f))
            drawCircle(color = palette.feedbackCaution, radius = w * 0.05f, center = Offset(w * 0.36f, h * 0.19f))

            // Beak
            val beak = Path().apply {
                moveTo(w * 0.15f, h * 0.31f)
                lineTo(w * 0.05f, h * 0.36f)
                lineTo(w * 0.16f, h * 0.40f)
                close()
            }
            drawPath(beak, color = palette.accentOchre)

            // Eye
            drawCircle(color = palette.inkPrimary, radius = w * 0.025f, center = Offset(w * 0.26f, h * 0.30f))
        }
    }
}

@Composable
fun WoodenMilkPailView(
    isFilled: Boolean,
    isSwirling: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Handle arch
        drawArc(
            color = palette.inkSecondary,
            startAngle = 180f,
            sweepAngle = 180f,
            useCenter = false,
            topLeft = Offset(w * 0.20f, h * 0.10f),
            size = Size(w * 0.60f, h * 0.34f),
            style = Stroke(width = w * 0.05f, cap = StrokeCap.Round)
        )
        // Pail body
        val body = Path().apply {
            moveTo(w * 0.18f, h * 0.34f)
            lineTo(w * 0.82f, h * 0.34f)
            lineTo(w * 0.74f, h * 0.88f)
            lineTo(w * 0.26f, h * 0.88f)
            close()
        }
        drawPath(body, color = palette.surfaceSubtle)
        drawPath(body, color = palette.inkSecondary, style = Stroke(width = w * 0.04f, join = StrokeJoin.Round))
        // Rim
        drawOval(
            color = if (isFilled) palette.illustrationCream else palette.borderHairline,
            topLeft = Offset(w * 0.18f, h * 0.27f),
            size = Size(w * 0.64f, h * 0.15f)
        )
        if (isSwirling) {
            drawOval(
                color = palette.illustrationCream.copy(alpha = 0.7f),
                topLeft = Offset(w * 0.28f, h * 0.30f),
                size = Size(w * 0.44f, h * 0.09f),
                style = Stroke(width = w * 0.03f)
            )
        }
    }
}

@Composable
fun WovenWoolBasketView(
    count: Int,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height

        // Stacked wool puffs (0..3)
        val positions = listOf(
            Offset(w * 0.36f, h * 0.40f),
            Offset(w * 0.62f, h * 0.40f),
            Offset(w * 0.50f, h * 0.26f)
        )
        for (i in 0 until count.coerceIn(0, 3)) {
            drawCircle(color = palette.illustrationCream, radius = w * 0.15f, center = positions[i])
        }

        // Woven basket trapezoid
        val basket = Path().apply {
            moveTo(w * 0.12f, h * 0.46f)
            lineTo(w * 0.88f, h * 0.46f)
            lineTo(w * 0.78f, h * 0.88f)
            lineTo(w * 0.22f, h * 0.88f)
            close()
        }
        drawPath(basket, color = palette.accentOchre)
        drawPath(basket, color = palette.inkSecondary, style = Stroke(width = w * 0.03f, join = StrokeJoin.Round))
        listOf(0.58f, 0.72f).forEach { y ->
            drawLine(
                color = palette.inkPrimary.copy(alpha = 0.22f),
                start = Offset(w * 0.17f, h * y),
                end = Offset(w * 0.83f, h * y),
                strokeWidth = w * 0.02f
            )
        }
    }
}

@Composable
fun WarmStrawNestView(
    state: HenNestState,
    isChickHopping: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val hopOffset = if (isChickHopping) -h * 0.12f else 0f

        when (state) {
            HenNestState.EMPTY -> Unit
            HenNestState.SPECKLED_EGG -> {
                drawOval(color = palette.illustrationCream, topLeft = Offset(w * 0.34f, h * 0.26f), size = Size(w * 0.32f, h * 0.40f))
                drawCircle(color = palette.accentTerracotta.copy(alpha = 0.55f), radius = w * 0.03f, center = Offset(w * 0.44f, h * 0.42f))
                drawCircle(color = palette.accentOchre.copy(alpha = 0.65f), radius = w * 0.025f, center = Offset(w * 0.56f, h * 0.48f))
            }

            HenNestState.HATCHED_CHICK -> {
                val cy = h * 0.40f + hopOffset
                drawCircle(color = palette.accentOchreTint, radius = w * 0.18f, center = Offset(w * 0.50f, cy))
                drawCircle(color = palette.inkPrimary, radius = w * 0.022f, center = Offset(w * 0.44f, cy - h * 0.03f))
                drawCircle(color = palette.inkPrimary, radius = w * 0.022f, center = Offset(w * 0.56f, cy - h * 0.03f))
                val beak = Path().apply {
                    moveTo(w * 0.46f, cy + h * 0.02f)
                    lineTo(w * 0.50f, cy + h * 0.08f)
                    lineTo(w * 0.54f, cy + h * 0.02f)
                    close()
                }
                drawPath(beak, color = palette.accentTerracotta)
            }
        }

        // Cozy woven straw nest bowl
        drawOval(color = palette.accentOchre, topLeft = Offset(w * 0.10f, h * 0.52f), size = Size(w * 0.80f, h * 0.34f))
        drawOval(color = palette.inkPrimary.copy(alpha = 0.22f), topLeft = Offset(w * 0.10f, h * 0.52f), size = Size(w * 0.80f, h * 0.34f), style = Stroke(width = w * 0.03f))
    }
}

@Composable
fun FarmFoodIllustration(
    food: FarmFood,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        when (food) {
            FarmFood.HAY -> {
                drawRoundRect(
                    color = palette.accentOchre,
                    topLeft = Offset(w * 0.12f, h * 0.26f),
                    size = Size(w * 0.76f, h * 0.48f),
                    cornerRadius = CornerRadius(w * 0.10f, w * 0.10f)
                )
                listOf(0.34f, 0.66f).forEach { x ->
                    drawLine(color = palette.accentTerracotta, start = Offset(w * x, h * 0.26f), end = Offset(w * x, h * 0.74f), strokeWidth = w * 0.06f)
                }
            }

            FarmFood.GRAIN -> {
                listOf(
                    Offset(w * 0.32f, h * 0.62f),
                    Offset(w * 0.50f, h * 0.66f),
                    Offset(w * 0.68f, h * 0.60f),
                    Offset(w * 0.42f, h * 0.46f),
                    Offset(w * 0.58f, h * 0.44f),
                    Offset(w * 0.50f, h * 0.30f)
                ).forEach { pos ->
                    drawOval(color = palette.accentOchre, topLeft = Offset(pos.x - w * 0.08f, pos.y - h * 0.06f), size = Size(w * 0.16f, h * 0.12f))
                }
            }

            FarmFood.CLOVER -> {
                drawLine(color = palette.accentSage, start = Offset(w * 0.50f, h * 0.50f), end = Offset(w * 0.50f, h * 0.84f), strokeWidth = w * 0.07f, cap = StrokeCap.Round)
                drawCircle(color = palette.accentSage, radius = w * 0.18f, center = Offset(w * 0.50f, h * 0.32f))
                drawCircle(color = palette.accentSage, radius = w * 0.18f, center = Offset(w * 0.32f, h * 0.48f))
                drawCircle(color = palette.accentSage, radius = w * 0.18f, center = Offset(w * 0.68f, h * 0.48f))
            }
        }
    }
}

@Composable
fun MeadowHaystackView(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val dome = Path().apply {
            moveTo(w * 0.08f, h * 0.90f)
            quadraticTo(w * 0.50f, h * 0.02f, w * 0.92f, h * 0.90f)
            close()
        }
        drawPath(dome, color = palette.accentOchre)
        drawPath(dome, color = palette.inkPrimary.copy(alpha = 0.2f), style = Stroke(width = w * 0.03f))
    }
}

@Composable
fun WoodenTractorWithTrailerView(
    wheelDegrees: Float,
    cargo: TrailerCargo,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height

        // Hitch bar
        drawLine(
            color = palette.inkPrimary,
            start = Offset(w * 0.42f, h * 0.68f),
            end = Offset(w * 0.54f, h * 0.68f),
            strokeWidth = h * 0.08f,
            cap = StrokeCap.Round
        )

        // Tractor body (left-facing toward barn)
        drawRoundRect(color = palette.accentSage, topLeft = Offset(w * 0.06f, h * 0.36f), size = Size(w * 0.28f, h * 0.34f), cornerRadius = CornerRadius(h * 0.08f, h * 0.08f))
        drawRoundRect(color = palette.accentSage, topLeft = Offset(w * 0.22f, h * 0.14f), size = Size(w * 0.20f, h * 0.40f), cornerRadius = CornerRadius(h * 0.07f, h * 0.07f))
        // Cab window
        drawRoundRect(color = palette.accentDustySkyTint, topLeft = Offset(w * 0.25f, h * 0.20f), size = Size(w * 0.13f, h * 0.18f), cornerRadius = CornerRadius(h * 0.04f, h * 0.04f))
        // Smoke stack
        drawRoundRect(color = palette.inkPrimary, topLeft = Offset(w * 0.12f, h * 0.18f), size = Size(w * 0.05f, h * 0.20f), cornerRadius = CornerRadius(h * 0.02f, h * 0.02f))

        // Wheels helper
        fun drawWheel(cx: Float, cy: Float, r: Float) {
            drawCircle(color = palette.inkPrimary, radius = r, center = Offset(cx, cy))
            drawCircle(color = palette.accentOchreTint, radius = r * 0.48f, center = Offset(cx, cy))
            val rad = wheelDegrees * (PI / 180.0)
            val dx = (cos(rad) * r * 0.72f).toFloat()
            val dy = (sin(rad) * r * 0.72f).toFloat()
            drawLine(color = palette.inkPrimary, start = Offset(cx - dx, cy - dy), end = Offset(cx + dx, cy + dy), strokeWidth = r * 0.18f, cap = StrokeCap.Round)
        }

        drawWheel(w * 0.14f, h * 0.74f, h * 0.17f)
        drawWheel(w * 0.34f, h * 0.68f, h * 0.24f)

        // Trailer bed
        drawRoundRect(color = palette.accentTerracotta, topLeft = Offset(w * 0.54f, h * 0.46f), size = Size(w * 0.40f, h * 0.24f), cornerRadius = CornerRadius(h * 0.06f, h * 0.06f))
        drawWheel(w * 0.64f, h * 0.74f, h * 0.15f)
        drawWheel(w * 0.84f, h * 0.74f, h * 0.15f)

        // Cargo inside trailer
        when (cargo) {
            TrailerCargo.HAY_BALE -> {
                drawRoundRect(color = palette.accentOchre, topLeft = Offset(w * 0.58f, h * 0.22f), size = Size(w * 0.32f, h * 0.26f), cornerRadius = CornerRadius(h * 0.05f, h * 0.05f))
            }

            TrailerCargo.CHICK_PASSENGER -> {
                drawCircle(color = palette.accentOchreTint, radius = h * 0.14f, center = Offset(w * 0.74f, h * 0.34f))
                drawCircle(color = palette.inkPrimary, radius = h * 0.025f, center = Offset(w * 0.70f, h * 0.32f))
            }

            TrailerCargo.LAMB_PASSENGER -> {
                drawOval(color = palette.illustrationCream, topLeft = Offset(w * 0.60f, h * 0.24f), size = Size(w * 0.28f, h * 0.24f))
                drawCircle(color = palette.inkPrimary, radius = h * 0.08f, center = Offset(w * 0.62f, h * 0.34f))
            }

            TrailerCargo.EMPTY -> Unit
        }
    }
}
