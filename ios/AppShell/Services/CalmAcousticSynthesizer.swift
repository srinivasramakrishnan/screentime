import Foundation
import MiniGameKit

/// Pure-Swift, zero-dependency 44.1 kHz 16-bit mono PCM WAV synthesizer for calm acoustic cues (ADR-005).
/// Uses multi-formant vocal-tract filtering (RBJ biquad bandpass banks driven by Rosenberg glottal pulses),
/// Paul Kellet bandpass-filtered pink noise for organic foley, and warm wooden/pentatonic harmonics.
/// Every cue is strictly bounded to 0.16s–0.75s and peak-normalized well below -12 LUFS (<= 0.22 peak).
@MainActor
public final class CalmAcousticSynthesizer {
    public static let sampleRate: Int = 44_100
    public static let minDurationSeconds: Double = 0.16
    public static let maxDurationSeconds: Double = 0.75

    /// Conservative peak ceiling (~ -13 dBFS peak, keeping integrated loudness well under -12 LUFS).
    public static let calmPeakAmplitude: Double = 0.22

    private var cache: [CalmAcousticCue: Data] = [:]

    public init() {}

    /// Returns cached 16-bit mono PCM WAV data for `cue`, synthesizing lazily on first request.
    public func wavData(for cue: CalmAcousticCue) -> Data {
        if let existing = cache[cue] {
            return existing
        }
        let samples = synthesizeSamples(for: cue)
        let normalized = normalizeCalm(samples: samples, targetPeak: Self.calmPeakAmplitude)
        let wav = encodeMono16BitWAV(samples: normalized, sampleRate: Self.sampleRate)
        cache[cue] = wav
        return wav
    }

    /// Clears cached audio buffers (optional memory relief).
    public func clearCache() {
        cache.removeAll()
    }

    // MARK: - Cue Routing (39 Calm Cues, 0.16s–0.75s)

    private func synthesizeSamples(for cue: CalmAcousticCue) -> [Double] {
        switch cue {
        case .woodblockTap:
            // Short warm hollow woodblock tok (E4 + subtle 2.4x wooden overtone)
            return renderTone(duration: 0.16, attack: 0.012, decayRate: 22.0) { t in
                0.78 * sine(329.63, t) + 0.22 * triangle(791.0, t) * exp(-t * 30.0)
            }

        case .barnDoor:
            // Gentle wooden latch slide: soft descending-to-warm two-step wood tone
            return renderPhaseAccumulatedTone(
                duration: 0.36,
                attack: 0.020,
                decayRate: 7.5,
                frequencyAt: { t in 268.0 - 48.0 * min(t / 0.22, 1.0) },
                waveform: { phase, t in
                    let slide = 0.72 * trianglePhase(phase) + 0.28 * sin(2.0 * .pi * phase * 1.5)
                    let latch = t > 0.20 ? 0.35 * sine(293.66, t - 0.20) * exp(-(t - 0.20) * 24.0) : 0.0
                    return slide + latch
                }
            )

        case .cowLow:
            // Warm nasal "moo": F1~300Hz, F2~750Hz, subtle F3~2200Hz, natural 135->115Hz pitch contour
            return renderFormantVoice(
                duration: 0.68,
                attack: 0.045,
                decayRate: 2.4,
                formants: [
                    FormantSpec(frequency: 300.0, q: 4.5, gain: 1.00),
                    FormantSpec(frequency: 750.0, q: 6.0, gain: 0.58),
                    FormantSpec(frequency: 2200.0, q: 8.0, gain: 0.12)
                ],
                breathAmount: 0.07,
                warmthCutoff: 2600.0,
                seed: 0xC001_B001,
                pitchAt: { t in
                    // Gentle rise into 135Hz then warm settle down to 115Hz
                    let onset = 128.0 + 7.0 * min(t / 0.10, 1.0)
                    let fall = max(0.0, (t - 0.12) / 0.54)
                    return onset - 20.0 * min(fall, 1.0)
                }
            )

        case .sheepSoft:
            // Expressive nasal "baa": F1~650Hz, F2~1350Hz, subtle F3~2450Hz with gentle 6.5Hz throat vibrato
            return renderFormantVoice(
                duration: 0.58,
                attack: 0.028,
                decayRate: 3.4,
                formants: [
                    FormantSpec(frequency: 650.0, q: 5.5, gain: 1.00),
                    FormantSpec(frequency: 1350.0, q: 7.0, gain: 0.68),
                    FormantSpec(frequency: 2450.0, q: 9.0, gain: 0.18)
                ],
                breathAmount: 0.09,
                warmthCutoff: 3200.0,
                seed: 0x5EE9_0002,
                pitchAt: { t in
                    let base = 248.0 - 26.0 * min(t / 0.52, 1.0)
                    let vibrato = 1.0 + 0.032 * sin(2.0 * .pi * 6.5 * t)
                    return base * vibrato
                },
                amplitudeAt: { t in
                    // Subtle tremolo coupled to throat vibrato
                    0.84 + 0.16 * sin(2.0 * .pi * 6.5 * t)
                }
            )

        case .henCluck:
            // Three short warm formant-burst "cluck-cluck-cluck" (F1~700Hz, F2~1600Hz)
            return renderFormantBursts(
                duration: 0.42,
                bursts: [
                    (start: 0.00, length: 0.10, startPitch: 310.0, endPitch: 245.0, gain: 0.92),
                    (start: 0.14, length: 0.10, startPitch: 335.0, endPitch: 255.0, gain: 1.00),
                    (start: 0.28, length: 0.12, startPitch: 295.0, endPitch: 230.0, gain: 0.80)
                ],
                formants: [
                    FormantSpec(frequency: 700.0, q: 5.0, gain: 1.00),
                    FormantSpec(frequency: 1600.0, q: 6.5, gain: 0.65),
                    FormantSpec(frequency: 2550.0, q: 8.5, gain: 0.14)
                ],
                breathAmount: 0.10,
                seed: 0x4E4C_0003
            )

        case .chickPeep:
            // Soft gentle double-peep sweeping 2100->2600->2000Hz with warm air envelope
            return renderChickDoublePeep(duration: 0.34, seed: 0xC41C_0004)

        case .duckQuack:
            // Distinct warm nasal double-quack: F1~900Hz, F2~1950Hz with downward pitch bend
            return renderFormantBursts(
                duration: 0.46,
                bursts: [
                    (start: 0.00, length: 0.19, startPitch: 265.0, endPitch: 190.0, gain: 1.00),
                    (start: 0.23, length: 0.21, startPitch: 245.0, endPitch: 175.0, gain: 0.88)
                ],
                formants: [
                    FormantSpec(frequency: 900.0, q: 5.5, gain: 1.00),
                    FormantSpec(frequency: 1950.0, q: 7.5, gain: 0.72),
                    FormantSpec(frequency: 2800.0, q: 9.0, gain: 0.14)
                ],
                breathAmount: 0.12,
                seed: 0xD0CC_0005
            )

        case .owlHoot:
            // Breathy woodwind flute "hoo-hooo" with soft low-pass pink noise air
            return renderOwlFluteHoot(duration: 0.72, seed: 0x0011_0006)

        case .foxYip:
            // Quick rising-falling warm woodland vocal formant "yip-yip"
            return renderFoxYip(duration: 0.38, seed: 0xF021_0007)

        case .bearHum:
            // Deep resonant low formant chest hum (F1~220Hz, F2~560Hz, 112->94Hz)
            return renderFormantVoice(
                duration: 0.62,
                attack: 0.045,
                decayRate: 2.8,
                formants: [
                    FormantSpec(frequency: 220.0, q: 4.2, gain: 1.00),
                    FormantSpec(frequency: 560.0, q: 5.5, gain: 0.46),
                    FormantSpec(frequency: 1350.0, q: 7.5, gain: 0.10)
                ],
                breathAmount: 0.06,
                warmthCutoff: 1900.0,
                seed: 0xBEA2_0008,
                pitchAt: { t in
                    112.0 - 18.0 * min(t / 0.54, 1.0)
                }
            )

        case .squirrelChirp:
            // Lively soft woodland three-step formant-flute chirp
            return renderSquirrelChirp(duration: 0.34, seed: 0x5A01_0009)

        case .rabbitHop:
            // Soft muffled wooden double-thump (two warm low-passed organic thumps)
            return renderRabbitHop(duration: 0.32, seed: 0x2AB1_000A)

        case .tractorRoll:
            // Soft low wooden-wheel roll pulse (C3 + G3 gentle cadence)
            return renderTone(duration: 0.44, attack: 0.025, decayRate: 4.5) { t in
                let cadence = 0.65 + 0.35 * sin(2.0 * .pi * 6.0 * t)
                return cadence * (0.72 * triangle(130.81, t) + 0.28 * sine(196.0, t))
            }

        case .leafRustle:
            // Bandpass-filtered pink noise organic leaf rustle (never white noise over sine chords)
            return renderFilteredPinkNoiseFoley(
                duration: 0.38,
                attack: 0.030,
                decayRate: 5.5,
                bands: [
                    FormantSpec(frequency: 1150.0, q: 2.2, gain: 0.65),
                    FormantSpec(frequency: 2350.0, q: 2.8, gain: 0.45)
                ],
                seed: 0x1EAF_000B,
                modulationAt: { t in
                    // Soft double-flutter leaf shimmer
                    0.55 + 0.45 * sin(2.0 * .pi * 7.5 * t) * sin(2.0 * .pi * 2.1 * t + 0.4)
                }
            )

        case .munchCrunch:
            // Filtered soft hay/acorn crunch: rhythmic bandpass-filtered pink noise bursts
            return renderMunchCrunch(duration: 0.38, seed: 0xC20C_000C)

        case .eggCrack:
            // Crisp soft shell tap (bandpass pink-noise crack) + warm pentatonic bloom
            return renderEggCrack(duration: 0.42, seed: 0xE66C_000D)

        case .waterSplash:
            // Filtered gentle pond plop & pink-noise ripple
            return renderWaterSplash(duration: 0.44, seed: 0xAA7E_000E)

        case .milkPour:
            // Soft warm liquid trickle (bandpass pink noise) + gentle rising resonant bell drops
            return renderMilkPour(duration: 0.48, seed: 0xA11C_000F)

        case .woolFluff:
            // Soft brushed felt swoosh: warm mid-bandpass pink noise with gentle swell
            return renderFilteredPinkNoiseFoley(
                duration: 0.36,
                attack: 0.065,
                decayRate: 5.0,
                bands: [
                    FormantSpec(frequency: 620.0, q: 1.6, gain: 0.80),
                    FormantSpec(frequency: 1280.0, q: 2.2, gain: 0.35)
                ],
                seed: 0xF10F_0010,
                modulationAt: { t in
                    sin(.pi * min(t / 0.36, 1.0))
                }
            )

        case .deerChime:
            // Delicate warm kalimba fifth (G4 + D5)
            return renderTone(duration: 0.46, attack: 0.018, decayRate: 6.2) { t in
                0.65 * sine(392.0, t) + 0.35 * sine(587.33, t) * exp(-t * 2.5)
            }

        case .acornDrop:
            // Soft wooden plop with gentle rising resonance (C4 -> E4)
            return renderPhaseAccumulatedTone(
                duration: 0.22,
                attack: 0.014,
                decayRate: 15.0,
                frequencyAt: { t in 261.63 + 85.0 * min(t / 0.14, 1.0) },
                waveform: { phase, _ in
                    0.80 * sin(2.0 * .pi * phase) + 0.20 * trianglePhase(phase * 2.0)
                }
            )

        case .matchSnap:
            // Tactile wooden-inset snap + warm pentatonic marimba fifth (C4 + G4)
            return renderTone(duration: 0.34, attack: 0.015, decayRate: 10.0) { t in
                let tok = 0.35 * triangle(523.25, t) * exp(-t * 36.0)
                let chime = 0.65 * sine(261.63, t) + 0.35 * sine(392.0, t)
                return tok + chime
            }

        case .gentleGlideBack:
            // Soft, neutral descending wool-brush tone (never a buzzer or error)
            return renderPhaseAccumulatedTone(
                duration: 0.26,
                attack: 0.020,
                decayRate: 11.0,
                frequencyAt: { t in 293.66 - 45.0 * min(t / 0.24, 1.0) },
                waveform: { phase, _ in
                    0.85 * sin(2.0 * .pi * phase) + 0.15 * trianglePhase(phase * 1.5)
                }
            )

        case .fireflyChime:
            // Delicate high pentatonic kalimba harmonic shimmer (A5 + E6 gentle pluck)
            return renderNotes(
                duration: 0.58,
                notes: [
                    (start: 0.00, freq: 880.00, decay: 6.8, gain: 0.72),
                    (start: 0.09, freq: 1174.66, decay: 6.2, gain: 0.56),
                    (start: 0.18, freq: 1318.51, decay: 5.5, gain: 0.45)
                ],
                attack: 0.014,
                overtoneMix: 0.12
            )

        case .dayTwilightShift:
            // Slow warm 2-note descending/ascending wooden chime (G4 -> D4, with soft A4 harmonic)
            return renderNotes(
                duration: 0.72,
                notes: [
                    (start: 0.00, freq: 392.00, decay: 4.2, gain: 0.85),
                    (start: 0.24, freq: 293.66, decay: 3.8, gain: 0.95),
                    (start: 0.26, freq: 440.00, decay: 4.5, gain: 0.32)
                ],
                attack: 0.028,
                overtoneMix: 0.18
            )

        case .boardCompleteChime:
            // Calm ascending pentatonic wooden marimba arpeggio (C4 -> E4 -> G4 -> C5)
            return renderNotes(
                duration: 0.68,
                notes: [
                    (start: 0.00, freq: 261.63, decay: 6.5, gain: 0.82),
                    (start: 0.11, freq: 329.63, decay: 6.5, gain: 0.86),
                    (start: 0.22, freq: 392.00, decay: 6.2, gain: 0.92),
                    (start: 0.34, freq: 523.25, decay: 5.5, gain: 1.00)
                ],
                attack: 0.016,
                overtoneMix: 0.24
            )

        case .marimbaC4:
            return renderMarimbaNote(frequency: 261.63)

        case .marimbaD4:
            return renderMarimbaNote(frequency: 293.66)

        case .marimbaE4:
            return renderMarimbaNote(frequency: 329.63)

        case .marimbaG4:
            return renderMarimbaNote(frequency: 392.00)

        case .marimbaA4:
            return renderMarimbaNote(frequency: 440.00)

        case .marimbaC5:
            return renderMarimbaNote(frequency: 523.25)

        case .marimbaD5:
            return renderMarimbaNote(frequency: 587.33)

        case .marimbaE5:
            return renderMarimbaNote(frequency: 659.25)

        case .marimbaG5:
            return renderMarimbaNote(frequency: 783.99)

        case .marimbaA5:
            return renderMarimbaNote(frequency: 880.00)

        case .fireTruckWeeWoo:
            // Warm mellow two-tone wooden-flute/chime "wee-woo" (C5 -> G4), never a harsh siren
            return renderFireTruckWeeWoo(duration: 0.68, seed: 0xF12E_0011)

        case .tractorChug:
            // Soft rhythmic low wooden engine "chug-chug-chug" (filtered pink noise + warm low pulse)
            return renderTractorChug(duration: 0.64, seed: 0x72AC_0012)

        case .ferryHorn:
            // Warm mellow low-brass/woodwind double boat horn "tooo-tooo" (fundamental + gentle 2nd/3rd harmonics)
            return renderFerryHorn(duration: 0.72, seed: 0xFE22_0013)
        }
    }

    private func renderFireTruckWeeWoo(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var airFilter = BiquadFilter.bandpass(centerFrequency: 980.0, q: 2.0, sampleRate: sr)
        var warmth = BiquadFilter.lowpass(cutoff: 1650.0, q: 0.707, sampleRate: sr)
        var phase = 0.0

        // Gentle two-tone flute intervals: soft "wee" (523.25 Hz) -> warm "woo" (392.00 Hz)
        let tones: [(start: Double, length: Double, fStart: Double, fEnd: Double, gain: Double)] = [
            (0.00, 0.30, 510.0, 523.25, 0.92),
            (0.28, 0.38, 405.0, 392.00, 1.00)
        ]

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0
            for tone in tones where t >= tone.start && t <= tone.start + tone.length {
                let localT = t - tone.start
                let u = min(localT / tone.length, 1.0)
                let vibrato = 1.0 + 0.006 * sin(2.0 * .pi * 4.8 * localT)
                let freq = (tone.fStart + (tone.fEnd - tone.fStart) * min(u * 2.5, 1.0)) * vibrato
                phase += freq / sr

                let env = smoothEnvelope(t: localT, duration: tone.length, attack: 0.032, decayRate: 2.8)
                let body = 0.58 * sin(2.0 * .pi * phase)
                    + 0.30 * trianglePhase(phase)
                    + 0.12 * sin(4.0 * .pi * phase) * exp(-localT * 4.0)
                let breath = airFilter.process(noise.nextPink()) * 0.10
                sample += (body + breath) * env * tone.gain
            }
            buffer[i] = warmth.process(sample)
        }
        return buffer
    }

    private func renderTractorChug(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var chugNoiseFilter = BiquadFilter.bandpass(centerFrequency: 310.0, q: 1.6, sampleRate: sr)
        var warmth = BiquadFilter.lowpass(cutoff: 720.0, q: 0.707, sampleRate: sr)
        var phase = 0.0

        // Three cozy rhythmic wooden engine "chug-chug-chug" puffs
        let chugs: [(start: Double, length: Double, pitch: Double, gain: Double)] = [
            (0.00, 0.18, 98.0, 0.90),
            (0.21, 0.18, 104.0, 1.00),
            (0.42, 0.20, 96.0, 0.86)
        ]

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0
            for chug in chugs where t >= chug.start && t <= chug.start + chug.length {
                let localT = t - chug.start
                let freq = chug.pitch - 14.0 * min(localT / chug.length, 1.0)
                phase += freq / sr

                let env = smoothEnvelope(t: localT, duration: chug.length, attack: 0.018, decayRate: 9.0)
                let body = 0.56 * trianglePhase(phase) + 0.28 * sin(2.0 * .pi * phase) + 0.16 * sin(4.0 * .pi * phase)
                let puff = chugNoiseFilter.process(noise.nextPink()) * 0.42
                sample += (body + puff) * env * chug.gain
            }
            buffer[i] = warmth.process(sample)
        }
        return buffer
    }

    private func renderFerryHorn(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var airFilter = BiquadFilter.bandpass(centerFrequency: 340.0, q: 1.5, sampleRate: sr)
        var warmth = BiquadFilter.lowpass(cutoff: 680.0, q: 0.707, sampleRate: sr)
        var phase = 0.0

        // Two mellow low-brass/woodwind blasts: warm "tooo-tooo" (D3 with gentle 2nd & 3rd harmonics)
        let blasts: [(start: Double, length: Double, f0: Double, gain: Double)] = [
            (0.00, 0.30, 146.83, 0.90),
            (0.35, 0.36, 146.83, 1.00)
        ]

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0
            for blast in blasts where t >= blast.start && t <= blast.start + blast.length {
                let localT = t - blast.start
                let u = min(localT / blast.length, 1.0)
                let pitch = blast.f0 * (1.0 - 0.015 * u)
                phase += pitch / sr

                let env = smoothEnvelope(t: localT, duration: blast.length, attack: 0.048, decayRate: 2.0)
                // Fundamental + warm 2nd harmonic + gentle 3rd harmonic
                let brass = 0.62 * sin(2.0 * .pi * phase)
                    + 0.28 * sin(4.0 * .pi * phase)
                    + 0.14 * sin(6.0 * .pi * phase) * (0.7 + 0.3 * sin(.pi * u))
                let air = airFilter.process(noise.nextPink()) * 0.09
                sample += (brass + air) * env * blast.gain
            }
            buffer[i] = warmth.process(sample)
        }
        return buffer
    }

    private func renderMarimbaNote(frequency: Double) -> [Double] {
        // 0.22s warm sine + wooden triangle overtone decay (peak-normalized <= 0.22 / <= -12 LUFS)
        renderTone(duration: 0.22, attack: 0.012, decayRate: 13.5) { t in
            0.78 * sine(frequency, t) + 0.22 * triangle(frequency * 2.0, t) * exp(-t * 16.0)
        }
    }

    // MARK: - Multi-Formant Vocal-Tract Synthesis

    private struct FormantSpec {
        let frequency: Double
        let q: Double
        let gain: Double
    }

    private func renderFormantVoice(
        duration: Double,
        attack: Double,
        decayRate: Double,
        formants: [FormantSpec],
        breathAmount: Double,
        warmthCutoff: Double,
        seed: UInt64,
        pitchAt: (Double) -> Double,
        amplitudeAt: ((Double) -> Double)? = nil
    ) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var filters = formants.map {
            BiquadFilter.bandpass(centerFrequency: $0.frequency, q: $0.q, sampleRate: sr)
        }
        var breathFilter = BiquadFilter.bandpass(centerFrequency: 1400.0, q: 1.2, sampleRate: sr)
        var warmthFilter = BiquadFilter.lowpass(cutoff: warmthCutoff, q: 0.707, sampleRate: sr)
        var noise = PinkNoiseGenerator(seed: seed)
        var phase = 0.0

        for i in 0..<frameCount {
            let t = Double(i) / sr
            let freq = pitchAt(t)
            phase += freq / sr

            let glottal = glottalPulse(phase: phase)
            let breathEnv = 0.45 + 0.55 * exp(-t * 14.0)
            let breath = breathFilter.process(noise.nextPink()) * breathAmount * breathEnv
            let excitation = glottal + breath

            var tractSum = 0.0
            for idx in filters.indices {
                tractSum += filters[idx].process(excitation) * formants[idx].gain
            }

            let env = smoothEnvelope(t: t, duration: duration, attack: attack, decayRate: decayRate)
            let ampMod = amplitudeAt?(t) ?? 1.0
            buffer[i] = warmthFilter.process(tractSum) * env * ampMod
        }
        return buffer
    }

    private func renderFormantBursts(
        duration: Double,
        bursts: [(start: Double, length: Double, startPitch: Double, endPitch: Double, gain: Double)],
        formants: [FormantSpec],
        breathAmount: Double,
        seed: UInt64
    ) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var filters = formants.map {
            BiquadFilter.bandpass(centerFrequency: $0.frequency, q: $0.q, sampleRate: sr)
        }
        var breathFilter = BiquadFilter.bandpass(centerFrequency: 1650.0, q: 1.4, sampleRate: sr)
        var warmthFilter = BiquadFilter.lowpass(cutoff: 3200.0, q: 0.707, sampleRate: sr)
        var noise = PinkNoiseGenerator(seed: seed)
        var phase = 0.0

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var excitation = 0.0

            for burst in bursts where t >= burst.start && t <= burst.start + burst.length {
                let localT = t - burst.start
                let progress = min(localT / max(burst.length, 0.001), 1.0)
                let pitch = burst.startPitch + (burst.endPitch - burst.startPitch) * progress
                phase += pitch / sr

                let burstEnv = smoothEnvelope(t: localT, duration: burst.length, attack: 0.012, decayRate: 10.0)
                let breath = breathFilter.process(noise.nextPink()) * breathAmount * exp(-localT * 18.0)
                excitation += (glottalPulse(phase: phase) + breath) * burstEnv * burst.gain
            }

            var tractSum = 0.0
            for idx in filters.indices {
                tractSum += filters[idx].process(excitation) * formants[idx].gain
            }
            buffer[i] = warmthFilter.process(tractSum)
        }
        return buffer
    }

    private func renderChickDoublePeep(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var airFilter = BiquadFilter.bandpass(centerFrequency: 2400.0, q: 2.0, sampleRate: sr)
        var warmthFilter = BiquadFilter.lowpass(cutoff: 3400.0, q: 0.707, sampleRate: sr)

        let peeps: [(start: Double, length: Double, gain: Double)] = [
            (0.00, 0.13, 1.00),
            (0.17, 0.15, 0.88)
        ]
        var phase = 0.0

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0

            for peep in peeps where t >= peep.start && t <= peep.start + peep.length {
                let localT = t - peep.start
                let u = min(localT / peep.length, 1.0)
                // Arch sweep: 2100 -> 2600 -> 2000 Hz
                let freq: Double
                if u < 0.45 {
                    freq = 2100.0 + 500.0 * (u / 0.45)
                } else {
                    freq = 2600.0 - 600.0 * ((u - 0.45) / 0.55)
                }
                phase += freq / sr
                let env = smoothEnvelope(t: localT, duration: peep.length, attack: 0.012, decayRate: 11.0)
                let air = airFilter.process(noise.nextPink()) * 0.08 * exp(-localT * 18.0)
                let body = 0.84 * sin(2.0 * .pi * phase) + 0.16 * sin(4.0 * .pi * phase)
                sample += (body + air) * env * peep.gain
            }
            buffer[i] = warmthFilter.process(sample)
        }
        return buffer
    }

    private func renderOwlFluteHoot(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var airLowpass = BiquadFilter.lowpass(cutoff: 950.0, q: 0.8, sampleRate: sr)
        var airBandpass = BiquadFilter.bandpass(centerFrequency: 520.0, q: 2.2, sampleRate: sr)

        let hoots: [(start: Double, length: Double, startFreq: Double, endFreq: Double, gain: Double)] = [
            (0.00, 0.21, 340.0, 326.0, 0.88),
            (0.27, 0.43, 286.0, 258.0, 1.00)
        ]
        var phase = 0.0

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0

            for hoot in hoots where t >= hoot.start && t <= hoot.start + hoot.length {
                let localT = t - hoot.start
                let u = min(localT / hoot.length, 1.0)
                let vibrato = 1.0 + 0.008 * sin(2.0 * .pi * 4.5 * localT)
                let freq = (hoot.startFreq + (hoot.endFreq - hoot.startFreq) * u) * vibrato
                phase += freq / sr

                let env = smoothEnvelope(t: localT, duration: hoot.length, attack: 0.036, decayRate: 3.4)
                let pink = noise.nextPink()
                let breathAir = (0.65 * airLowpass.process(pink) + 0.35 * airBandpass.process(pink)) * 0.22
                let fluteTone = 0.86 * sin(2.0 * .pi * phase) + 0.14 * sin(4.0 * .pi * phase) * 0.45
                sample += (fluteTone + breathAir) * env * hoot.gain
            }
            buffer[i] = sample
        }
        return buffer
    }

    private func renderFoxYip(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)

        let formants = [
            FormantSpec(frequency: 780.0, q: 5.2, gain: 1.00),
            FormantSpec(frequency: 1850.0, q: 6.8, gain: 0.62),
            FormantSpec(frequency: 2700.0, q: 8.5, gain: 0.14)
        ]
        var filters = formants.map {
            BiquadFilter.bandpass(centerFrequency: $0.frequency, q: $0.q, sampleRate: sr)
        }
        var breathFilter = BiquadFilter.bandpass(centerFrequency: 1800.0, q: 1.5, sampleRate: sr)
        var warmthFilter = BiquadFilter.lowpass(cutoff: 3200.0, q: 0.707, sampleRate: sr)
        var noise = PinkNoiseGenerator(seed: seed)
        var phase = 0.0

        let yips: [(start: Double, length: Double, gain: Double)] = [
            (0.00, 0.15, 1.00),
            (0.19, 0.17, 0.86)
        ]

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var excitation = 0.0

            for yip in yips where t >= yip.start && t <= yip.start + yip.length {
                let localT = t - yip.start
                let u = min(localT / yip.length, 1.0)
                // Quick rising-falling playful vocal contour: 340 -> 560 -> 360 Hz
                let pitch: Double
                if u < 0.38 {
                    pitch = 340.0 + 220.0 * (u / 0.38)
                } else {
                    pitch = 560.0 - 200.0 * ((u - 0.38) / 0.62)
                }
                phase += pitch / sr
                let env = smoothEnvelope(t: localT, duration: yip.length, attack: 0.014, decayRate: 10.5)
                let breath = breathFilter.process(noise.nextPink()) * 0.10 * exp(-localT * 20.0)
                excitation += (glottalPulse(phase: phase) + breath) * env * yip.gain
            }

            var tractSum = 0.0
            for idx in filters.indices {
                tractSum += filters[idx].process(excitation) * formants[idx].gain
            }
            buffer[i] = warmthFilter.process(tractSum)
        }
        return buffer
    }

    private func renderSquirrelChirp(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var airFilter = BiquadFilter.bandpass(centerFrequency: 1800.0, q: 1.8, sampleRate: sr)
        var formant = BiquadFilter.bandpass(centerFrequency: 1250.0, q: 3.5, sampleRate: sr)

        let chirps: [(start: Double, length: Double, f0: Double, f1: Double, gain: Double)] = [
            (0.00, 0.09, 520.0, 680.0, 0.85),
            (0.11, 0.09, 600.0, 780.0, 0.95),
            (0.22, 0.11, 660.0, 880.0, 0.80)
        ]
        var phase = 0.0

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0
            for chirp in chirps where t >= chirp.start && t <= chirp.start + chirp.length {
                let localT = t - chirp.start
                let u = min(localT / chirp.length, 1.0)
                let freq = chirp.f0 + (chirp.f1 - chirp.f0) * u
                phase += freq / sr
                let env = smoothEnvelope(t: localT, duration: chirp.length, attack: 0.010, decayRate: 14.0)
                let raw = 0.72 * sin(2.0 * .pi * phase) + 0.28 * formant.process(glottalPulse(phase: phase))
                let air = airFilter.process(noise.nextPink()) * 0.08 * exp(-localT * 22.0)
                sample += (raw + air) * env * chirp.gain
            }
            buffer[i] = sample
        }
        return buffer
    }

    // MARK: - Filtered Pink-Noise Organic Foley & Tactile Cues

    private func renderFilteredPinkNoiseFoley(
        duration: Double,
        attack: Double,
        decayRate: Double,
        bands: [FormantSpec],
        seed: UInt64,
        modulationAt: (Double) -> Double
    ) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var filters = bands.map {
            BiquadFilter.bandpass(centerFrequency: $0.frequency, q: $0.q, sampleRate: sr)
        }
        var warmthFilter = BiquadFilter.lowpass(cutoff: 3200.0, q: 0.707, sampleRate: sr)

        for i in 0..<frameCount {
            let t = Double(i) / sr
            let pink = noise.nextPink()
            var sum = 0.0
            for idx in filters.indices {
                sum += filters[idx].process(pink) * bands[idx].gain
            }
            let env = smoothEnvelope(t: t, duration: duration, attack: attack, decayRate: decayRate)
            buffer[i] = warmthFilter.process(sum) * env * modulationAt(t)
        }
        return buffer
    }

    private func renderRabbitHop(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var thudNoiseFilter = BiquadFilter.bandpass(centerFrequency: 280.0, q: 1.5, sampleRate: sr)
        var lowpass = BiquadFilter.lowpass(cutoff: 650.0, q: 0.707, sampleRate: sr)

        let thumps: [(start: Double, length: Double, fStart: Double, fEnd: Double, gain: Double)] = [
            (0.00, 0.13, 165.0, 92.0, 0.90),
            (0.15, 0.15, 190.0, 102.0, 1.00)
        ]
        var phase = 0.0

        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0
            for thump in thumps where t >= thump.start && t <= thump.start + thump.length {
                let localT = t - thump.start
                let u = min(localT / thump.length, 1.0)
                let freq = thump.fStart + (thump.fEnd - thump.fStart) * u
                phase += freq / sr
                let env = smoothEnvelope(t: localT, duration: thump.length, attack: 0.010, decayRate: 18.0)
                let body = sin(2.0 * .pi * phase)
                let felt = thudNoiseFilter.process(noise.nextPink()) * 0.30 * exp(-localT * 24.0)
                sample += (body + felt) * env * thump.gain
            }
            buffer[i] = lowpass.process(sample)
        }
        return buffer
    }

    private func renderMunchCrunch(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var lowCrunch = BiquadFilter.bandpass(centerFrequency: 980.0, q: 2.0, sampleRate: sr)
        var crispCrunch = BiquadFilter.bandpass(centerFrequency: 2150.0, q: 2.4, sampleRate: sr)
        var warmth = BiquadFilter.lowpass(cutoff: 3000.0, q: 0.707, sampleRate: sr)

        let bites: [(start: Double, length: Double, gain: Double)] = [
            (0.00, 0.11, 0.92),
            (0.13, 0.11, 1.00),
            (0.26, 0.11, 0.78)
        ]

        for i in 0..<frameCount {
            let t = Double(i) / sr
            let pink = noise.nextPink()
            let texture = 0.65 * lowCrunch.process(pink) + 0.45 * crispCrunch.process(pink)
            var env = 0.0
            for bite in bites where t >= bite.start && t <= bite.start + bite.length {
                let localT = t - bite.start
                env += smoothEnvelope(t: localT, duration: bite.length, attack: 0.012, decayRate: 18.0) * bite.gain
            }
            buffer[i] = warmth.process(texture * env)
        }
        return buffer
    }

    private func renderEggCrack(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var shellFilter = BiquadFilter.bandpass(centerFrequency: 2450.0, q: 3.2, sampleRate: sr)
        var warmth = BiquadFilter.lowpass(cutoff: 3400.0, q: 0.707, sampleRate: sr)

        for i in 0..<frameCount {
            let t = Double(i) / sr
            let pink = noise.nextPink()
            // Soft crisp double-tap shell crack in first 0.11s
            let crack1 = smoothEnvelope(t: t, duration: 0.055, attack: 0.004, decayRate: 45.0)
            let crack2 = t >= 0.055 ? smoothEnvelope(t: t - 0.055, duration: 0.060, attack: 0.004, decayRate: 40.0) : 0.0
            let shell = shellFilter.process(pink) * (crack1 * 0.85 + crack2 * 0.65)

            // Warm pentatonic bloom entering softly at 0.08s
            let bloom: Double
            if t >= 0.08 {
                let bt = t - 0.08
                let bEnv = smoothEnvelope(t: bt, duration: duration - 0.08, attack: 0.025, decayRate: 6.5)
                bloom = bEnv * (0.62 * sine(392.0, bt) + 0.38 * sine(523.25, bt)) * 0.65
            } else {
                bloom = 0.0
            }
            buffer[i] = warmth.process(shell + bloom)
        }
        return buffer
    }

    private func renderWaterSplash(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var rippleLow = BiquadFilter.bandpass(centerFrequency: 820.0, q: 2.2, sampleRate: sr)
        var rippleMid = BiquadFilter.bandpass(centerFrequency: 1750.0, q: 2.6, sampleRate: sr)
        var warmth = BiquadFilter.lowpass(cutoff: 2800.0, q: 0.707, sampleRate: sr)
        var plopPhase = 0.0

        for i in 0..<frameCount {
            let t = Double(i) / sr
            // Gentle pond bubble plop (rising pitch 280 -> 580 Hz over 0.13s)
            var plop = 0.0
            if t <= 0.15 {
                let u = min(t / 0.13, 1.0)
                let freq = 280.0 + 300.0 * u * u
                plopPhase += freq / sr
                let pEnv = smoothEnvelope(t: t, duration: 0.15, attack: 0.010, decayRate: 18.0)
                plop = sin(2.0 * .pi * plopPhase) * pEnv * 0.75
            }

            // Soft pink-noise water ripple trailing from 0.04s to end
            var ripple = 0.0
            if t >= 0.04 {
                let rt = t - 0.04
                let pink = noise.nextPink()
                let rEnv = smoothEnvelope(t: rt, duration: duration - 0.04, attack: 0.030, decayRate: 6.8)
                ripple = (0.60 * rippleLow.process(pink) + 0.40 * rippleMid.process(pink)) * rEnv * 0.90
            }
            buffer[i] = warmth.process(plop + ripple)
        }
        return buffer
    }

    private func renderMilkPour(duration: Double, seed: UInt64) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var noise = PinkNoiseGenerator(seed: seed)
        var trickleFilter = BiquadFilter.bandpass(centerFrequency: 1100.0, q: 2.4, sampleRate: sr)
        var warmth = BiquadFilter.lowpass(cutoff: 2600.0, q: 0.707, sampleRate: sr)

        let drops: [(start: Double, freq: Double, gain: Double)] = [
            (0.04, 440.00, 0.35),
            (0.14, 523.25, 0.42),
            (0.25, 587.33, 0.48),
            (0.35, 659.25, 0.40)
        ]

        for i in 0..<frameCount {
            let t = Double(i) / sr
            let pink = noise.nextPink()
            let trickleEnv = smoothEnvelope(t: t, duration: duration, attack: 0.040, decayRate: 3.6)
            let trickle = trickleFilter.process(pink) * trickleEnv * 0.55

            var bells = 0.0
            for drop in drops where t >= drop.start {
                let dt = t - drop.start
                let dEnv = smoothEnvelope(t: dt, duration: min(0.14, duration - drop.start), attack: 0.010, decayRate: 18.0)
                bells += sine(drop.freq, dt) * dEnv * drop.gain
            }
            buffer[i] = warmth.process(trickle + bells)
        }
        return buffer
    }

    // MARK: - Core Tone & Envelope Primitives

    private func renderTone(
        duration: Double,
        attack: Double,
        decayRate: Double,
        waveform: (Double) -> Double
    ) -> [Double] {
        let frameCount = max(1, Int(duration * Double(Self.sampleRate)))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        for i in 0..<frameCount {
            let t = Double(i) / Double(Self.sampleRate)
            let env = smoothEnvelope(t: t, duration: duration, attack: attack, decayRate: decayRate)
            buffer[i] = env * waveform(t)
        }
        return buffer
    }

    private func renderPhaseAccumulatedTone(
        duration: Double,
        attack: Double,
        decayRate: Double,
        frequencyAt: (Double) -> Double,
        waveform: (Double, Double) -> Double
    ) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        var phase = 0.0
        for i in 0..<frameCount {
            let t = Double(i) / sr
            phase += frequencyAt(t) / sr
            let env = smoothEnvelope(t: t, duration: duration, attack: attack, decayRate: decayRate)
            buffer[i] = env * waveform(phase, t)
        }
        return buffer
    }

    private func renderNotes(
        duration: Double,
        notes: [(start: Double, freq: Double, decay: Double, gain: Double)],
        attack: Double,
        overtoneMix: Double
    ) -> [Double] {
        let sr = Double(Self.sampleRate)
        let frameCount = max(1, Int(duration * sr))
        var buffer = [Double](repeating: 0.0, count: frameCount)
        let fundamentalMix = 1.0 - overtoneMix
        for i in 0..<frameCount {
            let t = Double(i) / sr
            var sample = 0.0
            for note in notes where t >= note.start {
                let localT = t - note.start
                let env = smoothEnvelope(
                    t: localT,
                    duration: duration - note.start,
                    attack: attack,
                    decayRate: note.decay
                )
                let body = fundamentalMix * sine(note.freq, localT)
                    + overtoneMix * triangle(note.freq * 2.0, localT) * exp(-localT * 10.0)
                sample += env * body * note.gain
            }
            buffer[i] = sample
        }
        return buffer
    }

    private func smoothEnvelope(t: Double, duration: Double, attack: Double, decayRate: Double) -> Double {
        guard t >= 0, t <= duration else { return 0 }
        let attackGain = attack > 0 ? min(t / attack, 1.0) : 1.0
        let releaseWindow = min(0.025, duration * 0.2)
        let remaining = duration - t
        let releaseGain = remaining < releaseWindow ? max(remaining / releaseWindow, 0.0) : 1.0
        return attackGain * releaseGain * exp(-t * decayRate)
    }

    /// Rosenberg-style soft glottal pulse with rich vocal harmonics and natural high-frequency rolloff.
    private func glottalPulse(phase: Double) -> Double {
        let p = phase - floor(phase)
        if p < 0.45 {
            let x = p / 0.45
            return 0.5 * (1.0 - cos(.pi * x)) - 0.32
        } else if p < 0.65 {
            let x = (p - 0.45) / 0.20
            return cos(0.5 * .pi * x) - 0.32
        } else {
            return -0.32
        }
    }

    private func sine(_ frequency: Double, _ t: Double) -> Double {
        sin(2.0 * .pi * frequency * t)
    }

    private func triangle(_ frequency: Double, _ t: Double) -> Double {
        trianglePhase(frequency * t)
    }

    private func trianglePhase(_ phase: Double) -> Double {
        let p = phase - floor(phase)
        return 4.0 * abs(p - 0.5) - 1.0
    }

    private func normalizeCalm(samples: [Double], targetPeak: Double) -> [Double] {
        guard !samples.isEmpty else { return samples }
        // Remove any residual DC offset before peak normalization to avoid speaker clicks.
        let mean = samples.reduce(0.0, +) / Double(samples.count)
        let centered = samples.map { $0 - mean }
        let maxAbs = centered.reduce(0.0) { max($0, abs($1)) }
        guard maxAbs > 0 else { return centered }
        let scale = targetPeak / maxAbs
        return centered.map { $0 * scale }
    }

    // MARK: - DSP Building Blocks (RBJ Biquad + Paul Kellet Pink Noise)

    private struct BiquadFilter {
        private var b0: Double = 1.0
        private var b1: Double = 0.0
        private var b2: Double = 0.0
        private var a1: Double = 0.0
        private var a2: Double = 0.0
        private var z1: Double = 0.0
        private var z2: Double = 0.0

        static func bandpass(centerFrequency: Double, q: Double, sampleRate: Double) -> BiquadFilter {
            var filter = BiquadFilter()
            let f = min(max(centerFrequency, 40.0), sampleRate * 0.45)
            let clampedQ = max(q, 0.3)
            let omega = 2.0 * .pi * f / sampleRate
            let sinW = sin(omega)
            let cosW = cos(omega)
            let alpha = sinW / (2.0 * clampedQ)
            let a0 = 1.0 + alpha
            // Constant 0 dB peak gain bandpass (RBJ Audio EQ Cookbook)
            filter.b0 = alpha / a0
            filter.b1 = 0.0
            filter.b2 = -alpha / a0
            filter.a1 = (-2.0 * cosW) / a0
            filter.a2 = (1.0 - alpha) / a0
            return filter
        }

        static func lowpass(cutoff: Double, q: Double = 0.707, sampleRate: Double) -> BiquadFilter {
            var filter = BiquadFilter()
            let f = min(max(cutoff, 40.0), sampleRate * 0.45)
            let clampedQ = max(q, 0.3)
            let omega = 2.0 * .pi * f / sampleRate
            let sinW = sin(omega)
            let cosW = cos(omega)
            let alpha = sinW / (2.0 * clampedQ)
            let a0 = 1.0 + alpha
            filter.b0 = ((1.0 - cosW) * 0.5) / a0
            filter.b1 = (1.0 - cosW) / a0
            filter.b2 = ((1.0 - cosW) * 0.5) / a0
            filter.a1 = (-2.0 * cosW) / a0
            filter.a2 = (1.0 - alpha) / a0
            return filter
        }

        mutating func process(_ x: Double) -> Double {
            let y = b0 * x + z1
            z1 = b1 * x - a1 * y + z2
            z2 = b2 * x - a2 * y
            return y
        }
    }

    private struct PinkNoiseGenerator {
        private var state: UInt64
        private var b0 = 0.0
        private var b1 = 0.0
        private var b2 = 0.0
        private var b3 = 0.0
        private var b4 = 0.0
        private var b5 = 0.0
        private var b6 = 0.0

        init(seed: UInt64) {
            self.state = seed
        }

        mutating func nextWhite() -> Double {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return (Double((state >> 33) & 0xFFFF) / 32768.0) - 1.0
        }

        mutating func nextPink() -> Double {
            let white = nextWhite()
            b0 = 0.99886 * b0 + white * 0.0555179
            b1 = 0.99332 * b1 + white * 0.0750759
            b2 = 0.96900 * b2 + white * 0.1538520
            b3 = 0.86650 * b3 + white * 0.3104856
            b4 = 0.55000 * b4 + white * 0.5329522
            b5 = -0.7616 * b5 - white * 0.0168980
            let pink = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.11
            b6 = white * 0.115926
            return pink
        }
    }

    // MARK: - 16-bit Mono PCM WAV Encoding

    private func encodeMono16BitWAV(samples: [Double], sampleRate: Int) -> Data {
        let numChannels: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let byteRate = UInt32(sampleRate) * UInt32(numChannels) * UInt32(bitsPerSample / 8)
        let blockAlign = numChannels * (bitsPerSample / 8)
        let dataSize = UInt32(samples.count * Int(blockAlign))
        let chunkSize = 36 + dataSize

        var data = Data(capacity: 44 + Int(dataSize))
        data.append(contentsOf: [0x52, 0x49, 0x46, 0x46]) // "RIFF"
        appendLittleEndian(chunkSize, to: &data)
        data.append(contentsOf: [0x57, 0x41, 0x56, 0x45]) // "WAVE"
        data.append(contentsOf: [0x66, 0x6D, 0x74, 0x20]) // "fmt "
        appendLittleEndian(UInt32(16), to: &data)         // Subchunk1Size (PCM)
        appendLittleEndian(UInt16(1), to: &data)          // AudioFormat (1 = PCM)
        appendLittleEndian(numChannels, to: &data)
        appendLittleEndian(UInt32(sampleRate), to: &data)
        appendLittleEndian(byteRate, to: &data)
        appendLittleEndian(blockAlign, to: &data)
        appendLittleEndian(bitsPerSample, to: &data)
        data.append(contentsOf: [0x64, 0x61, 0x74, 0x61]) // "data"
        appendLittleEndian(dataSize, to: &data)

        for sample in samples {
            let clamped = min(max(sample, -1.0), 1.0)
            let pcm = Int16((clamped * 32767.0).rounded())
            appendLittleEndian(pcm, to: &data)
        }
        return data
    }

    private func appendLittleEndian<T: FixedWidthInteger>(_ value: T, to data: inout Data) {
        var le = value.littleEndian
        withUnsafeBytes(of: &le) { bytes in
            data.append(contentsOf: bytes)
        }
    }
}
