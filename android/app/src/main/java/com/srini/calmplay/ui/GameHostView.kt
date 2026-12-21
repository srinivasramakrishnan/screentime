package com.srini.calmplay.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.GridView
import androidx.compose.material3.Icon
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.srini.calmplay.core.designsystem.components.CalmCanvasBackground
import com.srini.calmplay.core.designsystem.components.CalmHoldRing
import com.srini.calmplay.core.designsystem.tokens.CalmElevation
import com.srini.calmplay.core.designsystem.tokens.CalmMotion
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTouchTargets
import com.srini.calmplay.core.minigamekit.CalmAudioService
import com.srini.calmplay.core.minigamekit.CalmHapticService
import com.srini.calmplay.core.minigamekit.KeyValueStore
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.core.minigamekit.MiniGameStorage
import com.srini.calmplay.services.SessionTimerState

/**
 * Hosts a single active `MiniGameSession` with an accidental-tap-resistant
 * 600ms hold Back-to-Tiles control and deterministic lifecycle teardown.
 */
@Composable
fun GameHostView(
    module: MiniGameModule,
    audioService: CalmAudioService,
    hapticService: CalmHapticService,
    keyValueStore: KeyValueStore,
    timerState: SessionTimerState,
    isSessionPausedByOverlay: Boolean,
    isExpandedWidth: Boolean,
    onExit: () -> Unit,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    val session = remember(module.descriptor.id) {
        val context = MiniGameContext(
            audio = audioService,
            haptics = hapticService,
            storage = MiniGameStorage(gameID = module.descriptor.id, store = keyValueStore),
            requestExit = {
                audioService.stopAllForCurrentGame()
                onExit()
            }
        )
        module.makeSession(context)
    }

    DisposableEffect(session) {
        session.lifecycle?.onEnter()
        onDispose {
            session.lifecycle?.onExit()
            audioService.stopAllForCurrentGame()
        }
    }

    LaunchedEffect(isSessionPausedByOverlay, session) {
        if (isSessionPausedByOverlay) {
            session.lifecycle?.onPause()
        } else {
            session.lifecycle?.onResume()
        }
    }

    val homeVisualSize = if (isExpandedWidth) CalmTouchTargets.tabletHomeVisual else CalmTouchTargets.phoneHomeVisual
    val homeHitSize = if (isExpandedWidth) CalmTouchTargets.tabletHomeHit else CalmTouchTargets.phoneHomeHit

    Box(modifier = modifier.fillMaxSize()) {
        CalmCanvasBackground()

        Box(
            modifier = Modifier
                .fillMaxSize()
                .safeDrawingPadding()
        ) {
            session.content()

            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(
                        horizontal = if (isExpandedWidth) CalmSpacing.tabletSafeCornerInset else CalmSpacing.safeCornerInset,
                        vertical = 8.dp
                    )
            ) {
                WindDownIndicatorView(
                    isVisible = timerState == SessionTimerState.WINDING_DOWN,
                    modifier = Modifier.align(Alignment.Center)
                )

                CalmHoldRing(
                    holdDurationMs = CalmMotion.ACCIDENTAL_EXIT_HOME_HOLD_MS,
                    hitTargetSize = homeHitSize,
                    ringDiameter = homeVisualSize - 4.dp,
                    ringColor = palette.inkSecondary,
                    accessibilityLabel = "Back to games. Hold briefly to return.",
                    onComplete = {
                        hapticService.playSoftImpact(0.55f)
                        audioService.stopAllForCurrentGame()
                        onExit()
                    },
                    modifier = Modifier.align(Alignment.CenterStart)
                ) {
                    Surface(
                        shape = CircleShape,
                        color = palette.surfaceSubtle.copy(alpha = 0.85f),
                        border = BorderStroke(CalmElevation.tileBorderWidth, palette.borderHairline),
                        modifier = Modifier.size(homeVisualSize)
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(
                                imageVector = Icons.Rounded.GridView,
                                contentDescription = null,
                                tint = palette.inkSecondary,
                                modifier = Modifier.size(if (isExpandedWidth) 24.dp else 20.dp)
                            )
                        }
                    }
                }
            }
        }
    }
}
