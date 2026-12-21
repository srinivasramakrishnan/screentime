package com.srini.calmplay.services

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Build
import com.srini.calmplay.core.minigamekit.CalmAcousticCue
import com.srini.calmplay.core.minigamekit.CalmAudioService
import com.srini.calmplay.core.minigamekit.MasterAudioMode
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Manages offline PCM acoustic cue playback, Master Audio Modes,
 * headphone-unplug safety stop (`ACTION_AUDIO_BECOMING_NOISY`), and calm fade-outs.
 * Caps polyphony at 4 concurrent tracks so rapid toddler taps never stack loud audio.
 */
class AudioSessionCoordinator(
    private val context: Context,
    private val scope: CoroutineScope,
    initialMode: MasterAudioMode = MasterAudioMode.NORMAL_SOFT
) : CalmAudioService {

    override var masterMode: MasterAudioMode = initialMode
        private set

    var lastStopReason: String? = null
        private set

    private val synthesizer = CalmAcousticSynthesizer()
    private val activeTracks = mutableListOf<AudioTrack>()
    private var fadeJob: Job? = null
    private var receiverRegistered = false

    private val becomingNoisyReceiver = object : BroadcastReceiver() {
        override fun onReceive(ctx: Context?, intent: Intent?) {
            if (intent?.action == AudioManager.ACTION_AUDIO_BECOMING_NOISY) {
                stopAllForCurrentGame()
                lastStopReason = "headphoneUnplugged"
            }
        }
    }

    fun registerRouteSafetyReceiver() {
        if (receiverRegistered) return
        val filter = IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(becomingNoisyReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            context.registerReceiver(becomingNoisyReceiver, filter)
        }
        receiverRegistered = true
    }

    fun unregisterRouteSafetyReceiver() {
        if (!receiverRegistered) return
        runCatching { context.unregisterReceiver(becomingNoisyReceiver) }
        receiverRegistered = false
    }

    fun updateMasterMode(mode: MasterAudioMode) {
        masterMode = mode
        if (mode == MasterAudioMode.MUTED) {
            fadeOutAndStop(durationMs = 150L)
        } else {
            synchronized(activeTracks) {
                activeTracks.forEach { track ->
                    runCatching { track.setVolume(mode.gainMultiplier) }
                }
            }
        }
    }

    override fun playAcousticCue(cue: CalmAcousticCue) {
        val gain = masterMode.gainMultiplier
        if (gain <= 0f) return

        val pcm = synthesizer.pcmSamples(cue)
        val byteCount = pcm.size * 2
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val format = AudioFormat.Builder()
            .setSampleRate(CalmAcousticSynthesizer.SAMPLE_RATE)
            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
            .build()

        runCatching {
            val track = AudioTrack.Builder()
                .setAudioAttributes(attributes)
                .setAudioFormat(format)
                .setBufferSizeInBytes(byteCount)
                .setTransferMode(AudioTrack.MODE_STATIC)
                .build()

            track.write(pcm, 0, pcm.size)
            track.setVolume(gain)
            track.play()

            synchronized(activeTracks) {
                pruneFinishedLocked()
                while (activeTracks.size >= MAX_POLYPHONY) {
                    val oldest = activeTracks.removeAt(0)
                    runCatching {
                        oldest.stop()
                        oldest.release()
                    }
                }
                activeTracks += track
            }
        }
    }

    override fun fadeOutAndStop(durationMs: Long) {
        fadeJob?.cancel()
        val tracksToStop = synchronized(activeTracks) { activeTracks.toList() }
        if (tracksToStop.isEmpty()) {
            lastStopReason = "fadeOutAndStop"
            return
        }

        val clampedMs = durationMs.coerceAtLeast(0L)
        fadeJob = scope.launch {
            val steps = 6
            val startGain = masterMode.gainMultiplier
            if (clampedMs > 0L) {
                val stepDelay = (clampedMs / steps).coerceAtLeast(10L)
                for (i in 1..steps) {
                    val factor = 1f - (i.toFloat() / steps)
                    tracksToStop.forEach { track ->
                        runCatching { track.setVolume(startGain * factor) }
                    }
                    delay(stepDelay)
                }
            }
            tracksToStop.forEach { track ->
                runCatching {
                    track.stop()
                    track.release()
                }
            }
            synchronized(activeTracks) {
                activeTracks.removeAll(tracksToStop)
            }
            lastStopReason = "fadeOutAndStop"
        }
    }

    override fun stopAllForCurrentGame() {
        fadeJob?.cancel()
        fadeJob = null
        val tracksToStop = synchronized(activeTracks) {
            val copy = activeTracks.toList()
            activeTracks.clear()
            copy
        }
        tracksToStop.forEach { track ->
            runCatching {
                track.stop()
                track.release()
            }
        }
        lastStopReason = "stopAllForCurrentGame"
    }

    private fun pruneFinishedLocked() {
        val iterator = activeTracks.iterator()
        while (iterator.hasNext()) {
            val track = iterator.next()
            val finished = runCatching {
                track.playState != AudioTrack.PLAYSTATE_PLAYING
            }.getOrDefault(true)
            if (finished) {
                runCatching { track.release() }
                iterator.remove()
            }
        }
    }

    companion object {
        private const val MAX_POLYPHONY = 4
    }
}
