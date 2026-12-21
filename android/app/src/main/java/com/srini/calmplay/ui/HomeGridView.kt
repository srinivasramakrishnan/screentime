package com.srini.calmplay.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.srini.calmplay.core.designsystem.components.CalmCanvasBackground
import com.srini.calmplay.core.designsystem.components.CalmTileCard
import com.srini.calmplay.core.designsystem.tokens.CalmLayout
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTypography
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.services.SessionTimerState

/**
 * Wordless, adaptive toddler Tile Grid supporting phones and tablets (tray-table Landscape posture).
 */
@Composable
fun HomeGridView(
    modules: List<MiniGameModule>,
    timerState: SessionTimerState,
    onSelectModule: (MiniGameModule) -> Unit,
    onOpenParentPanel: () -> Unit,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette

    BoxWithConstraints(modifier = modifier.fillMaxSize()) {
        val isLandscape = maxWidth > maxHeight
        val isExpandedWidth = maxWidth >= 600.dp

        val columnsCount = CalmLayout.resolvedColumnCount(
            isExpandedWidth = isExpandedWidth,
            isLandscape = isLandscape,
            tileCount = modules.size
        )
        val horizontalMargin = when {
            isExpandedWidth && isLandscape -> CalmSpacing.tabletOuterMarginLandscape
            isExpandedWidth -> CalmSpacing.tabletOuterMarginPortrait
            isLandscape -> CalmSpacing.outerMarginLandscape
            maxWidth >= 414.dp -> CalmSpacing.outerMarginPortraitLarge
            else -> CalmSpacing.outerMarginPortrait
        }
        val gutter = when {
            isExpandedWidth && isLandscape -> CalmSpacing.tabletGridGutterLandscape
            isExpandedWidth -> CalmSpacing.tabletGridGutterPortrait
            else -> CalmSpacing.gridGutter
        }
        val headerHeight = when {
            isExpandedWidth -> CalmSpacing.tabletShellHeaderHeight
            isLandscape -> CalmSpacing.shellHeaderHeightLandscape
            else -> CalmSpacing.shellHeaderHeightPortrait
        }
        val tileAspectRatio = when {
            isExpandedWidth && isLandscape -> CalmLayout.TABLET_TILE_ASPECT_RATIO_LANDSCAPE
            isExpandedWidth -> CalmLayout.TABLET_TILE_ASPECT_RATIO_PORTRAIT
            isLandscape -> CalmLayout.TILE_ASPECT_RATIO_LANDSCAPE
            else -> CalmLayout.TILE_ASPECT_RATIO_PORTRAIT
        }

        CalmCanvasBackground()

        Column(
            modifier = Modifier
                .fillMaxSize()
                .safeDrawingPadding(),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(headerHeight)
                    .padding(
                        horizontal = if (isExpandedWidth) CalmSpacing.tabletSafeCornerInset else CalmSpacing.safeCornerInset
                    )
            ) {
                WindDownIndicatorView(
                    isVisible = timerState == SessionTimerState.WINDING_DOWN,
                    modifier = Modifier.align(Alignment.Center)
                )
                Row(
                    modifier = Modifier.align(Alignment.CenterEnd),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    ParentGateView(onUnlock = onOpenParentPanel)
                }
            }

            if (modules.isEmpty()) {
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth()
                        .padding(horizontal = horizontalMargin),
                    contentAlignment = Alignment.Center
                ) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = "CalmPlay",
                            style = CalmTypography.inGamePrompt,
                            color = palette.inkPrimary,
                            textAlign = TextAlign.Center
                        )
                        Spacer(modifier = Modifier.height(8.dp))
                        Text(
                            text = "Android shell ready. Mini-game modules plug in here.",
                            style = CalmTypography.parentBody,
                            color = palette.inkSecondary,
                            textAlign = TextAlign.Center
                        )
                    }
                }
            } else {
                LazyVerticalGrid(
                    columns = GridCells.Fixed(columnsCount),
                    horizontalArrangement = Arrangement.spacedBy(gutter),
                    verticalArrangement = Arrangement.spacedBy(gutter),
                    contentPadding = PaddingValues(
                        start = horizontalMargin,
                        end = horizontalMargin,
                        top = 8.dp,
                        bottom = horizontalMargin
                    ),
                    modifier = Modifier
                        .weight(1f)
                        .then(
                            if (isExpandedWidth && isLandscape) {
                                Modifier.widthIn(max = CalmSpacing.tabletMaxContentWidth)
                            } else {
                                Modifier.fillMaxWidth()
                            }
                        )
                ) {
                    items(modules, key = { it.descriptor.id }) { module ->
                        CalmTileCard(
                            title = module.descriptor.title,
                            accentToken = module.descriptor.tileTint,
                            isExpandedWidth = isExpandedWidth,
                            aspectRatio = tileAspectRatio,
                            accessibilityLabel = module.descriptor.accessibilityLabel,
                            onClick = { onSelectModule(module) },
                            artwork = { module.TileArtwork() }
                        )
                    }
                }
            }
        }
    }
}
