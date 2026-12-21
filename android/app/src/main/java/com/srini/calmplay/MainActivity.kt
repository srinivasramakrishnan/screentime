package com.srini.calmplay

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.lifecycleScope
import com.srini.calmplay.core.designsystem.tokens.CalmMotion
import com.srini.calmplay.core.designsystem.tokens.CalmTheme
import com.srini.calmplay.core.minigamekit.AndroidCalmHapticService
import com.srini.calmplay.registry.GameRegistry
import com.srini.calmplay.services.AppSettingsStore
import com.srini.calmplay.services.AudioSessionCoordinator
import com.srini.calmplay.services.SessionTimerCoordinator
import com.srini.calmplay.services.SessionTimerState
import com.srini.calmplay.services.SharedPreferencesKeyValueStore
import com.srini.calmplay.ui.GameHostView
import com.srini.calmplay.ui.HomeGridView
import com.srini.calmplay.ui.ParentPanelSheet
import com.srini.calmplay.ui.SessionBlockerOverlay

class MainActivity : ComponentActivity() {
    private lateinit var keyValueStore: SharedPreferencesKeyValueStore
    private lateinit var settingsStore: AppSettingsStore
    private lateinit var audioCoordinator: AudioSessionCoordinator
    private lateinit var timerCoordinator: SessionTimerCoordinator
    private lateinit var hapticService: AndroidCalmHapticService

    override fun onCreate(savedInstanceState: Bundle?) {
        installSplashScreen()
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        keyValueStore = SharedPreferencesKeyValueStore(applicationContext)
        settingsStore = AppSettingsStore(keyValueStore)
        audioCoordinator = AudioSessionCoordinator(
            context = applicationContext,
            scope = lifecycleScope,
            initialMode = settingsStore.masterAudioMode.value
        )
        audioCoordinator.registerRouteSafetyReceiver()
        timerCoordinator = SessionTimerCoordinator(
            store = keyValueStore,
            scope = lifecycleScope
        )
        timerCoordinator.onSessionEnded = {
            audioCoordinator.fadeOutAndStop(durationMs = CalmMotion.BLOCKER_CROSS_DISSOLVE_MS.toLong())
        }
        hapticService = AndroidCalmHapticService(applicationContext)

        setContent {
            CalmTheme(dynamicColor = false) {
                CalmPlayShellRoot(
                    settingsStore = settingsStore,
                    audioCoordinator = audioCoordinator,
                    timerCoordinator = timerCoordinator,
                    hapticService = hapticService,
                    keyValueStore = keyValueStore
                )
            }
        }
    }

    override fun onDestroy() {
        audioCoordinator.unregisterRouteSafetyReceiver()
        audioCoordinator.stopAllForCurrentGame()
        timerCoordinator.dispose()
        super.onDestroy()
    }
}

@Composable
private fun CalmPlayShellRoot(
    settingsStore: AppSettingsStore,
    audioCoordinator: AudioSessionCoordinator,
    timerCoordinator: SessionTimerCoordinator,
    hapticService: AndroidCalmHapticService,
    keyValueStore: SharedPreferencesKeyValueStore
) {
    val registeredModules = remember { GameRegistry.enabledModules }
    val timerState by timerCoordinator.state.collectAsStateWithLifecycle()
    var activeModuleId by remember { mutableStateOf<String?>(null) }
    var isParentPanelOpen by remember { mutableStateOf(false) }

    val lifecycleOwner = LocalLifecycleOwner.current
    var isAppForeground by remember { mutableStateOf(true) }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            when (event) {
                Lifecycle.Event.ON_START -> {
                    isAppForeground = true
                    timerCoordinator.evaluateNow()
                }
                Lifecycle.Event.ON_STOP -> {
                    isAppForeground = false
                    audioCoordinator.fadeOutAndStop(durationMs = 150L)
                }
                else -> Unit
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    val activeModule = registeredModules.firstOrNull { it.descriptor.id == activeModuleId }
    val isGameplayPaused = !isAppForeground || timerState == SessionTimerState.SESSION_ENDED || isParentPanelOpen

    BoxWithConstraints(modifier = Modifier.fillMaxSize()) {
        val isExpandedWidth = maxWidth >= 600.dp

        Crossfade(
            targetState = when {
                timerState == SessionTimerState.SESSION_ENDED -> "blocker"
                activeModule != null -> "game:${activeModule.descriptor.id}"
                else -> "home"
            },
            animationSpec = tween(
                durationMillis = if (timerState == SessionTimerState.SESSION_ENDED) {
                    CalmMotion.BLOCKER_CROSS_DISSOLVE_MS
                } else {
                    CalmMotion.OBJECT_TRANSITION_MS
                }
            ),
            label = "CalmShellNavigation"
        ) { destination ->
            when {
                destination == "blocker" -> SessionBlockerOverlay(
                    isExpandedWidth = isExpandedWidth,
                    onOpenParentPanel = { isParentPanelOpen = true }
                )

                activeModule != null -> GameHostView(
                    module = activeModule,
                    audioService = audioCoordinator,
                    hapticService = hapticService,
                    keyValueStore = keyValueStore,
                    timerState = timerState,
                    isSessionPausedByOverlay = isGameplayPaused,
                    isExpandedWidth = isExpandedWidth,
                    onExit = { activeModuleId = null }
                )

                else -> HomeGridView(
                    modules = settingsStore.visibleModules(registeredModules),
                    timerState = timerState,
                    onSelectModule = { module ->
                        hapticService.playSoftImpact(0.55f)
                        activeModuleId = module.descriptor.id
                    },
                    onOpenParentPanel = { isParentPanelOpen = true }
                )
            }
        }
    }

    if (isParentPanelOpen) {
        ParentPanelSheet(
            settings = settingsStore,
            audioCoordinator = audioCoordinator,
            timerCoordinator = timerCoordinator,
            registeredModules = registeredModules,
            onDismiss = { isParentPanelOpen = false }
        )
    }
}
