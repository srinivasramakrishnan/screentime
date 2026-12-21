package com.srini.calmplay.games.meadowanimalsorter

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
fun MeadowAnimalSorterTileArtwork(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Four calm wooden inset shapes
        drawRoundRect(palette.accentTerracotta, Offset(w * 0.14f, h * 0.16f), Size(w * 0.30f, w * 0.30f), CornerRadius(w * 0.08f, w * 0.08f))
        drawCircle(palette.accentSage, radius = w * 0.15f, center = Offset(w * 0.71f, h * 0.31f))
        val tri = Path().apply { moveTo(w * 0.29f, h * 0.56f); lineTo(w * 0.44f, h * 0.84f); lineTo(w * 0.14f, h * 0.84f); close() }
        drawPath(tri, color = palette.accentDustySky)
        drawOval(palette.accentOchre, Offset(w * 0.54f, h * 0.58f), Size(w * 0.34f, h * 0.24f))
    }
}

@Composable
fun SorterTargetSceneView(
    slot: SorterSlot,
    isPlaced: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Soft backdrop wash
        drawRect(
            color = when (slot.board) {
                SorterBoard.ANIMAL_HOMES -> palette.accentSageTint
                SorterBoard.FAVORITE_FOODS -> palette.accentOchreTint
                SorterBoard.BABY_TO_PARENT -> palette.accentDustySkyTint
            }
        )

        when (slot.target) {
            SorterTargetKind.BARN -> {
                val roof = Path().apply { moveTo(w * 0.14f, h * 0.46f); lineTo(w * 0.50f, h * 0.18f); lineTo(w * 0.86f, h * 0.46f); close() }
                drawPath(roof, color = palette.inkPrimary)
                drawRect(palette.accentTerracotta, Offset(w * 0.22f, h * 0.44f), Size(w * 0.56f, h * 0.42f))
                drawRect(palette.illustrationCream, Offset(w * 0.38f, h * 0.54f), Size(w * 0.24f, h * 0.32f), style = Stroke(w * 0.03f))
            }

            SorterTargetKind.TREE_HOLLOW -> {
                drawRoundRect(palette.inkSecondary, Offset(w * 0.28f, h * 0.18f), Size(w * 0.44f, h * 0.70f), CornerRadius(w * 0.08f, w * 0.08f))
                drawOval(palette.inkPrimary, Offset(w * 0.36f, h * 0.34f), Size(w * 0.28f, h * 0.34f))
            }

            SorterTargetKind.POND -> {
                drawOval(palette.accentDustySky, Offset(w * 0.10f, h * 0.36f), Size(w * 0.80f, h * 0.48f))
                drawCircle(palette.accentSage, radius = w * 0.11f, center = Offset(w * 0.30f, h * 0.60f))
            }

            SorterTargetKind.BURROW -> {
                drawOval(palette.accentSage, Offset(w * 0.08f, h * 0.32f), Size(w * 0.84f, h * 0.56f))
                drawOval(palette.inkPrimary, Offset(w * 0.30f, h * 0.54f), Size(w * 0.40f, h * 0.28f))
            }

            SorterTargetKind.CARROT -> {
                val carrot = Path().apply { moveTo(w * 0.36f, h * 0.34f); lineTo(w * 0.64f, h * 0.34f); lineTo(w * 0.50f, h * 0.84f); close() }
                drawPath(carrot, color = palette.accentTerracotta)
                drawLine(palette.accentSage, Offset(w * 0.50f, h * 0.34f), Offset(w * 0.50f, h * 0.14f), strokeWidth = w * 0.06f, cap = StrokeCap.Round)
            }

            SorterTargetKind.BERRIES -> {
                listOf(Offset(w * 0.36f, h * 0.56f), Offset(w * 0.50f, h * 0.40f), Offset(w * 0.64f, h * 0.56f), Offset(w * 0.50f, h * 0.66f)).forEach {
                    drawCircle(palette.accentSoftPlum, radius = w * 0.11f, center = it)
                }
            }

            SorterTargetKind.HAY -> {
                drawRoundRect(palette.accentOchre, Offset(w * 0.18f, h * 0.32f), Size(w * 0.64f, h * 0.42f), CornerRadius(w * 0.08f, w * 0.08f))
                drawLine(palette.accentTerracotta, Offset(w * 0.36f, h * 0.32f), Offset(w * 0.36f, h * 0.74f), strokeWidth = w * 0.05f)
                drawLine(palette.accentTerracotta, Offset(w * 0.64f, h * 0.32f), Offset(w * 0.64f, h * 0.74f), strokeWidth = w * 0.05f)
            }

            SorterTargetKind.ACORN -> {
                drawOval(palette.accentOchre, Offset(w * 0.28f, h * 0.36f), Size(w * 0.44f, h * 0.42f))
                drawOval(palette.inkSecondary, Offset(w * 0.24f, h * 0.24f), Size(w * 0.52f, h * 0.22f))
            }

            SorterTargetKind.HEN -> {
                drawOval(palette.accentTerracotta, Offset(w * 0.20f, h * 0.38f), Size(w * 0.60f, h * 0.40f))
                drawCircle(palette.accentTerracotta, radius = w * 0.16f, center = Offset(w * 0.32f, h * 0.32f))
            }

            SorterTargetKind.COW -> {
                drawRoundRect(palette.illustrationCream, Offset(w * 0.18f, h * 0.34f), Size(w * 0.64f, h * 0.42f), CornerRadius(w * 0.14f, w * 0.14f))
                drawOval(palette.inkPrimary, Offset(w * 0.40f, h * 0.40f), Size(w * 0.18f, h * 0.18f))
            }

            SorterTargetKind.DUCK -> {
                drawOval(palette.accentOchre, Offset(w * 0.20f, h * 0.42f), Size(w * 0.60f, h * 0.36f))
                drawCircle(palette.accentOchre, radius = w * 0.15f, center = Offset(w * 0.30f, h * 0.34f))
            }

            SorterTargetKind.SHEEP -> {
                drawCircle(palette.illustrationCream, radius = w * 0.22f, center = Offset(w * 0.44f, h * 0.50f))
                drawCircle(palette.illustrationCream, radius = w * 0.20f, center = Offset(w * 0.62f, h * 0.52f))
                drawCircle(palette.inkPrimary, radius = w * 0.12f, center = Offset(w * 0.28f, h * 0.46f))
            }
        }

        if (isPlaced) {
            drawCircle(
                color = palette.feedbackGentle,
                radius = w * 0.085f,
                center = Offset(w * 0.84f, h * 0.16f)
            )
        }
    }
}

@Composable
fun SorterAnimalPieceView(
    kind: SorterPieceKind,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val color = when (kind) {
            SorterPieceKind.COW, SorterPieceKind.CALF, SorterPieceKind.LAMB -> palette.illustrationCream
            SorterPieceKind.OWL, SorterPieceKind.DUCK, SorterPieceKind.DUCKLING, SorterPieceKind.CHICK -> palette.accentOchre
            SorterPieceKind.RABBIT -> palette.inkMuted
            SorterPieceKind.BEAR, SorterPieceKind.SQUIRREL -> palette.accentTerracotta
        }
        drawCircle(color = color, radius = w * 0.36f, center = Offset(w * 0.50f, h * 0.54f))
        // Distinctive ears/plume hint
        when (kind) {
            SorterPieceKind.RABBIT -> {
                drawOval(color, Offset(w * 0.30f, h * 0.08f), Size(w * 0.14f, h * 0.34f))
                drawOval(color, Offset(w * 0.56f, h * 0.08f), Size(w * 0.14f, h * 0.34f))
            }

            SorterPieceKind.COW, SorterPieceKind.CALF -> {
                drawOval(palette.inkPrimary, Offset(w * 0.52f, h * 0.42f), Size(w * 0.20f, h * 0.18f))
            }

            SorterPieceKind.BEAR, SorterPieceKind.SQUIRREL -> {
                drawCircle(color, radius = w * 0.12f, center = Offset(w * 0.28f, h * 0.24f))
                drawCircle(color, radius = w * 0.12f, center = Offset(w * 0.72f, h * 0.24f))
            }

            else -> Unit
        }
        // Calm eyes
        drawCircle(palette.inkPrimary, radius = w * 0.045f, center = Offset(w * 0.38f, h * 0.48f))
        drawCircle(palette.inkPrimary, radius = w * 0.045f, center = Offset(w * 0.62f, h * 0.48f))
    }
}
