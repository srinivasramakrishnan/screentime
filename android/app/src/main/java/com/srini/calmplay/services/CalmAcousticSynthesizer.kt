package com.srini.calmplay.services

import com.srini.calmplay.core.minigamekit.CalmAcousticCue
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.exp
import kotlin.math.sin
import kotlin.random.Random

/**
 * Pure-Kotlin offline acoustic cue synthesizer (mirrors iOS `CalmAcousticSynthesizer`).
 * Generates warm, low-stimulation 16-bit mono PCM waveforms cached in memory per cue,
 * peak-normalized well under -12 LUFS with zero external audio files or network calls.
 */
class CalmAcousticSynthesizer {
    private val cache = mutableMapOf<CalmAcousticCue, ShortArray>()

    @Synchronized
    fun pcmSamples(cue: CalmAcousticCue): ShortArray {
        cache[cue]?.let { return it }
        val generated = synthesize(cue)
        cache[cue] = generated
        return generated
    }

    private fun synthesize(cue: CalmAcousticCue): ShortArray {
        val raw = when (cue) {
            CalmAcousticCue.WOODBLOCK_TAP -> tone(0.11, 520.0, decay = 36.0, overtone = 0.25)
            CalmAcousticCue.BARN_DOOR -> sweep(0.28, 170.0, 120.0, decay = 8.0)
            CalmAcousticCue.SHEEP_SOFT -> formantBleat(0.38, 250.0, 290.0)
            CalmAcousticCue.COW_LOW -> sweep(0.55, 130.0, 108.0, decay = 3.2, overtone = 0.35)
            CalmAcousticCue.HEN_CLUCK -> doubleTap(0.22, 620.0, 480.0)
            CalmAcousticCue.TRACTOR_ROLL, CalmAcousticCue.TRACTOR_CHUG -> chug(0.45, 72.0)
            CalmAcousticCue.LEAF_RUSTLE -> softNoise(0.26, decay = 7.5, smoothing = 0.12)
            CalmAcousticCue.OWL_HOOT -> sweep(0.46, 390.0, 340.0, decay = 4.2)
            CalmAcousticCue.SQUIRREL_CHIRP -> doubleTap(0.18, 1180.0, 1340.0)
            CalmAcousticCue.BEAR_HUM -> tone(0.48, 142.0, decay = 4.0, overtone = 0.3)
            CalmAcousticCue.DEER_CHIME -> chime(0.42, 659.25, 987.77)
            CalmAcousticCue.ACORN_DROP -> sweep(0.14, 480.0, 260.0, decay = 22.0)
            CalmAcousticCue.MATCH_SNAP -> tone(0.14, 680.0, decay = 28.0, overtone = 0.2)
            CalmAcousticCue.GENTLE_GLIDE_BACK -> sweep(0.24, 340.0, 240.0, decay = 10.0)
            CalmAcousticCue.BOARD_COMPLETE_CHIME -> arpeggio(listOf(523.25, 659.25, 783.99), noteSec = 0.16)
            CalmAcousticCue.CHICK_PEEP -> sweep(0.15, 1450.0, 1680.0, decay = 16.0)
            CalmAcousticCue.DUCK_QUACK -> formantBleat(0.24, 380.0, 310.0)
            CalmAcousticCue.FOX_YIP -> sweep(0.18, 720.0, 920.0, decay = 14.0)
            CalmAcousticCue.RABBIT_HOP -> sweep(0.12, 320.0, 460.0, decay = 20.0)
            CalmAcousticCue.MUNCH_CRUNCH -> softNoise(0.20, decay = 14.0, smoothing = 0.28)
            CalmAcousticCue.EGG_CRACK -> softNoise(0.11, decay = 28.0, smoothing = 0.45)
            CalmAcousticCue.WATER_SPLASH -> softNoise(0.30, decay = 6.0, smoothing = 0.22)
            CalmAcousticCue.MILK_POUR -> softNoise(0.34, decay = 4.2, smoothing = 0.15)
            CalmAcousticCue.WOOL_FLUFF -> softNoise(0.28, decay = 5.5, smoothing = 0.08)
            CalmAcousticCue.FIREFLY_CHIME -> chime(0.36, 880.0, 1318.5)
            CalmAcousticCue.DAY_TWILIGHT_SHIFT -> chime(0.55, 293.66, 440.0)
            CalmAcousticCue.MARIMBA_C4 -> marimba(261.63)
            CalmAcousticCue.MARIMBA_D4 -> marimba(293.66)
            CalmAcousticCue.MARIMBA_E4 -> marimba(329.63)
            CalmAcousticCue.MARIMBA_G4 -> marimba(392.00)
            CalmAcousticCue.MARIMBA_A4 -> marimba(440.00)
            CalmAcousticCue.MARIMBA_C5 -> marimba(523.25)
            CalmAcousticCue.MARIMBA_D5 -> marimba(587.33)
            CalmAcousticCue.MARIMBA_E5 -> marimba(659.25)
            CalmAcousticCue.MARIMBA_G5 -> marimba(783.99)
            CalmAcousticCue.MARIMBA_A5 -> marimba(880.00)
            CalmAcousticCue.FIRE_TRUCK_WEE_WOO -> arpeggio(listOf(587.33, 440.0, 587.33), noteSec = 0.17)
            CalmAcousticCue.FERRY_HORN -> tone(0.62, 164.81, decay = 2.6, overtone = 0.4)
        }
        return normalizeToShortPcm(raw, peakTarget = PEAK_TARGET)
    }

    private fun marimba(freq: Double): DoubleArray = tone(0.38, freq, decay = 9.0, overtone = 0.22)

    private fun tone(
        durationSec: Double,
        freq: Double,
        decay: Double,
        overtone: Double = 0.15
    ): DoubleArray {
        val count = (durationSec * SAMPLE_RATE).toInt()
        return DoubleArray(count) { i ->
            val t = i.toDouble() / SAMPLE_RATE
            val env = smoothAttack(t) * exp(-decay * t)
            val body = sin(2.0 * PI * freq * t) + overtone * sin(2.0 * PI * freq * 2.0 * t)
            env * body
        }
    }

    private fun sweep(
        durationSec: Double,
        startFreq: Double,
        endFreq: Double,
        decay: Double,
        overtone: Double = 0.12
    ): DoubleArray {
        val count = (durationSec * SAMPLE_RATE).toInt()
        var phase = 0.0
        return DoubleArray(count) { i ->
            val t = i.toDouble() / SAMPLE_RATE
            val progress = i.toDouble() / count.coerceAtLeast(1)
            val freq = startFreq + (endFreq - startFreq) * progress
            phase += 2.0 * PI * freq / SAMPLE_RATE
            val env = smoothAttack(t) * exp(-decay * t)
            env * (sin(phase) + overtone * sin(phase * 2.0))
        }
    }

    private fun chime(durationSec: Double, f1: Double, f2: Double): DoubleArray {
        val count = (durationSec * SAMPLE_RATE).toInt()
        return DoubleArray(count) { i ->
            val t = i.toDouble() / SAMPLE_RATE
            val env = smoothAttack(t) * exp(-5.0 * t)
            env * (0.65 * sin(2.0 * PI * f1 * t) + 0.35 * sin(2.0 * PI * f2 * t))
        }
    }

    private fun arpeggio(freqs: List<Double>, noteSec: Double): DoubleArray {
        val noteSamples = (noteSec * SAMPLE_RATE).toInt()
        val tailSamples = (0.20 * SAMPLE_RATE).toInt()
        val out = DoubleArray(freqs.size * noteSamples + tailSamples)
        freqs.forEachIndexed { idx, freq ->
            val start = idx * noteSamples
            val note = tone(noteSec + 0.18, freq, decay = 9.5, overtone = 0.2)
            for (i in note.indices) {
                if (start + i < out.size) {
                    out[start + i] += note[i]
                }
            }
        }
        return out
    }

    private fun doubleTap(durationSec: Double, f1: Double, f2: Double): DoubleArray {
        val count = (durationSec * SAMPLE_RATE).toInt()
        val first = tone(durationSec * 0.55, f1, decay = 20.0, overtone = 0.15)
        val second = tone(durationSec * 0.55, f2, decay = 20.0, overtone = 0.15)
        val offset = (count * 0.42).toInt()
        val out = DoubleArray(count)
        for (i in first.indices) if (i < out.size) out[i] += first[i]
        for (i in second.indices) if (offset + i < out.size) out[offset + i] += second[i]
        return out
    }

    private fun formantBleat(durationSec: Double, f1: Double, f2: Double): DoubleArray {
        val count = (durationSec * SAMPLE_RATE).toInt()
        var phase = 0.0
        return DoubleArray(count) { i ->
            val t = i.toDouble() / SAMPLE_RATE
            val vib = 1.0 + 0.04 * sin(2.0 * PI * 6.5 * t)
            val progress = i.toDouble() / count.coerceAtLeast(1)
            val freq = (f1 + (f2 - f1) * progress) * vib
            phase += 2.0 * PI * freq / SAMPLE_RATE
            val env = smoothAttack(t, 0.025) * exp(-4.0 * t)
            env * (sin(phase) + 0.25 * sin(phase * 2.0))
        }
    }

    private fun chug(durationSec: Double, baseFreq: Double): DoubleArray {
        val count = (durationSec * SAMPLE_RATE).toInt()
        return DoubleArray(count) { i ->
            val t = i.toDouble() / SAMPLE_RATE
            val pulse = 0.5 + 0.5 * sin(2.0 * PI * 7.5 * t)
            val env = smoothAttack(t, 0.03) * exp(-2.5 * t)
            env * pulse * (sin(2.0 * PI * baseFreq * t) + 0.3 * sin(2.0 * PI * baseFreq * 2.0 * t))
        }
    }

    private fun softNoise(durationSec: Double, decay: Double, smoothing: Double): DoubleArray {
        val count = (durationSec * SAMPLE_RATE).toInt()
        val rng = Random(42)
        var prev = 0.0
        return DoubleArray(count) { i ->
            val t = i.toDouble() / SAMPLE_RATE
            val white = rng.nextDouble(-1.0, 1.0)
            prev = prev * (1.0 - smoothing) + white * smoothing
            smoothAttack(t, 0.015) * exp(-decay * t) * prev
        }
    }

    private fun smoothAttack(t: Double, attackSec: Double = 0.008): Double =
        (t / attackSec).coerceIn(0.0, 1.0)

    private fun normalizeToShortPcm(samples: DoubleArray, peakTarget: Double): ShortArray {
        var maxAbs = 0.0
        for (s in samples) {
            val a = abs(s)
            if (a > maxAbs) maxAbs = a
        }
        val scale = if (maxAbs > 1e-6) (peakTarget / maxAbs) * Short.MAX_VALUE else 0.0
        return ShortArray(samples.size) { i ->
            (samples[i] * scale).toInt().coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt()).toShort()
        }
    }

    companion object {
        const val SAMPLE_RATE = 22_050
        private const val PEAK_TARGET = 0.42
    }
}
