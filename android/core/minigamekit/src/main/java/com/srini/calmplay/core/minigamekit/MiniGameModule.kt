package com.srini.calmplay.core.minigamekit

import androidx.compose.runtime.Composable
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken

/**
 * Age-3 developmental domain tags shown ONLY inside the Parent Panel (PRD §6.1).
 */
enum class DevelopmentalDomain(val displayTitle: String) {
    CAUSE_AND_EFFECT("Cause & Effect"),
    AUDITORY_RECOGNITION("Auditory Recognition"),
    MATCHING_AND_SORTING("Matching & Sorting"),
    SPATIAL_AND_FINE_MOTOR("Spatial & Fine Motor"),
    EARLY_COUNTING("Early Counting"),
    CALM_IMAGINATION("Calm Imagination")
}

/**
 * Immutable metadata rendered on the calm Home Grid and Parent Panel without instantiating the game.
 */
data class MiniGameDescriptor(
    val id: String,
    val title: String,
    val parentDescription: String,
    val developmentalDomains: List<DevelopmentalDomain>,
    val tileTint: CalmAccentToken,
    val accessibilityLabel: String = title,
    val tileArtworkName: String = "",
    val isEnabled: Boolean = true
)

/**
 * Lifecycle hooks invoked by GameHostView for deterministic cleanup and pause/resume.
 */
interface MiniGameLifecycle {
    fun onEnter()
    fun onPause()
    fun onResume()
    fun onReset() {}
    fun onExit()
}

/**
 * Active mini-game instance created lazily on tile tap and torn down on exit.
 */
data class MiniGameSession(
    val content: @Composable () -> Unit,
    val lifecycle: MiniGameLifecycle? = null
)

/**
 * Capabilities injected by AppShell into every mini-game.
 */
data class MiniGameContext(
    val audio: CalmAudioService,
    val haptics: CalmHapticService,
    val storage: MiniGameStorage,
    val requestExit: () -> Unit
)

/**
 * Single plug-and-play entry point every isolated mini-game Gradle module implements.
 */
interface MiniGameModule {
    val descriptor: MiniGameDescriptor

    /**
     * Lightweight wordless tile artwork rendered on the Home Grid without instantiating the game session.
     */
    @Composable
    fun TileArtwork()

    /**
     * Lazily creates the game's root Compose UI and lifecycle controller ONLY when the child taps the tile.
     */
    fun makeSession(context: MiniGameContext): MiniGameSession
}
