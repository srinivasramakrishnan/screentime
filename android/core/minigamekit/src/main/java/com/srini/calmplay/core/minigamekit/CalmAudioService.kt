package com.srini.calmplay.core.minigamekit

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

/**
 * Master audio modes persisted by `AppSettingsStore` and enforced by `AudioSessionCoordinator`.
 */
enum class MasterAudioMode(
    val displayTitle: String,
    val subtitle: String,
    val gainMultiplier: Float
) {
    NORMAL_SOFT(
        displayTitle = "Normal Soft",
        subtitle = "Gentle volume capped at calm levels",
        gainMultiplier = 0.75f
    ),
    QUIET(
        displayTitle = "Quiet",
        subtitle = "Extra-soft attenuation for dim cabins",
        gainMultiplier = 0.35f
    ),
    MUTED(
        displayTitle = "Muted",
        subtitle = "Silent play with 100% visual parity",
        gainMultiplier = 0.0f
    )
}

/**
 * Typed offline calm acoustic cues matching iOS `CalmAcousticCue` 1:1 (39 cues).
 */
enum class CalmAcousticCue(val rawKey: String) {
    WOODBLOCK_TAP("woodblockTap"),
    BARN_DOOR("barnDoor"),
    SHEEP_SOFT("sheepSoft"),
    COW_LOW("cowLow"),
    HEN_CLUCK("henCluck"),
    TRACTOR_ROLL("tractorRoll"),
    LEAF_RUSTLE("leafRustle"),
    OWL_HOOT("owlHoot"),
    SQUIRREL_CHIRP("squirrelChirp"),
    BEAR_HUM("bearHum"),
    DEER_CHIME("deerChime"),
    ACORN_DROP("acornDrop"),
    MATCH_SNAP("matchSnap"),
    GENTLE_GLIDE_BACK("gentleGlideBack"),
    BOARD_COMPLETE_CHIME("boardCompleteChime"),

    // Stage 3.1 expanded acoustic palette
    CHICK_PEEP("chickPeep"),
    DUCK_QUACK("duckQuack"),
    FOX_YIP("foxYip"),
    RABBIT_HOP("rabbitHop"),
    MUNCH_CRUNCH("munchCrunch"),
    EGG_CRACK("eggCrack"),
    WATER_SPLASH("waterSplash"),
    MILK_POUR("milkPour"),
    WOOL_FLUFF("woolFluff"),
    FIREFLY_CHIME("fireflyChime"),
    DAY_TWILIGHT_SHIFT("dayTwilightShift"),

    // Stage 4+ pitched pentatonic marimba counting tones (C4-A4)
    MARIMBA_C4("marimbaC4"),
    MARIMBA_D4("marimbaD4"),
    MARIMBA_E4("marimbaE4"),
    MARIMBA_G4("marimbaG4"),
    MARIMBA_A4("marimbaA4"),

    // Stage 4+ upper-octave pitched pentatonic marimba counting tones (C5-A5)
    MARIMBA_C5("marimbaC5"),
    MARIMBA_D5("marimbaD5"),
    MARIMBA_E5("marimbaE5"),
    MARIMBA_G5("marimbaG5"),
    MARIMBA_A5("marimbaA5"),

    // Stage 4+ warm toybox vehicle cues (Vehicle Jobs)
    FIRE_TRUCK_WEE_WOO("fireTruckWeeWoo"),
    TRACTOR_CHUG("tractorChug"),
    FERRY_HORN("ferryHorn")
}

/**
 * Shared calm audio playback contract injected into mini-games via `MiniGameContext`.
 */
interface CalmAudioService {
    val masterMode: MasterAudioMode

    fun playAcousticCue(cue: CalmAcousticCue)
    fun fadeOutAndStop(durationMs: Long)
    fun stopAllForCurrentGame()
}

/**
 * Soft, optional tactile feedback helper (intensity clamped to 0.5..0.7).
 */
interface CalmHapticService {
    fun playSoftImpact(intensity: Float = 0.6f)
}

class AndroidCalmHapticService(context: Context) : CalmHapticService {
    private val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        context.getSystemService(VibratorManager::class.java)?.defaultVibrator
    } else {
        @Suppress("DEPRECATION")
        context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
    }

    override fun playSoftImpact(intensity: Float) {
        val clamped = intensity.coerceIn(0.5f, 0.7f)
        val vib = vibrator ?: return
        if (!vib.hasVibrator()) return
        val amplitude = (clamped * 120f).toInt().coerceIn(1, 255)
        vib.vibrate(VibrationEffect.createOneShot(18L, amplitude))
    }
}
