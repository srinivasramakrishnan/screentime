package com.srini.calmplay.services

import com.srini.calmplay.core.minigamekit.CalmAcousticCue
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.math.abs

class CalmAcousticSynthesizerTest {
    @Test
    fun synthesizesBoundedPcmForAll39Cues() {
        val synth = CalmAcousticSynthesizer()
        assertTrue("Expected 39 acoustic cues", CalmAcousticCue.entries.size == 39)

        for (cue in CalmAcousticCue.entries) {
            val pcm = synth.pcmSamples(cue)
            assertTrue("Cue ${cue.rawKey} produced empty PCM", pcm.isNotEmpty())
            val maxAbs = pcm.maxOf { abs(it.toInt()) }
            assertTrue("Cue ${cue.rawKey} should be audible", maxAbs > 1000)
            assertTrue("Cue ${cue.rawKey} should stay well below clipping", maxAbs <= 20_000)
        }
    }
}
