import AVFoundation

class AudioManager {
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private let sampleRate: Double = 44100

    init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: .mixWithOthers)
            try session.setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }

    // MARK: - Sound Generation

    /// Phase change: two-tone beep (660Hz → 880Hz, 150ms each)
    func playPhaseChange() {
        let tone1 = generateTone(frequency: 660, duration: 0.15, volume: 0.3)
        let tone2 = generateTone(frequency: 880, duration: 0.15, volume: 0.3)
        let combined = combineTones([tone1, tone2], gap: 0.02)
        playBuffer(combined)
    }

    /// Countdown tick: short 880Hz beep, 80ms
    func playTick() {
        let tone = generateTone(frequency: 880, duration: 0.08, volume: 0.2)
        playBuffer(tone)
    }

    /// Completion: ascending triad (523Hz → 659Hz → 784Hz)
    func playCompletion() {
        let tone1 = generateTone(frequency: 523, duration: 0.2, volume: 0.3)
        let tone2 = generateTone(frequency: 659, duration: 0.2, volume: 0.3)
        let tone3 = generateTone(frequency: 784, duration: 0.3, volume: 0.3)
        let combined = combineTones([tone1, tone2, tone3], gap: 0.05)
        playBuffer(combined)
    }

    // MARK: - Tone Generation

    private func generateTone(frequency: Double, duration: Double, volume: Float) -> [Float] {
        let frameCount = Int(sampleRate * duration)
        var samples = [Float](repeating: 0, count: frameCount)
        let fadeFrames = min(Int(sampleRate * 0.01), frameCount / 4) // 10ms fade

        for i in 0..<frameCount {
            let t = Double(i) / sampleRate
            var sample = Float(sin(2.0 * .pi * frequency * t))

            // Apply envelope (fade in/out)
            if i < fadeFrames {
                sample *= Float(i) / Float(fadeFrames)
            } else if i > frameCount - fadeFrames {
                sample *= Float(frameCount - i) / Float(fadeFrames)
            }

            samples[i] = sample * volume
        }

        return samples
    }

    private func combineTones(_ tones: [[Float]], gap: Double) -> [Float] {
        let gapFrames = Int(sampleRate * gap)
        var combined: [Float] = []

        for (index, tone) in tones.enumerated() {
            combined.append(contentsOf: tone)
            if index < tones.count - 1 {
                combined.append(contentsOf: [Float](repeating: 0, count: gapFrames))
            }
        }

        return combined
    }

    private func playBuffer(_ samples: [Float]) {
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()

        engine.attach(player)

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.connect(player, to: engine.mainMixerNode, format: format)

        let frameCount = AVAudioFrameCount(samples.count)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        let channelData = buffer.floatChannelData![0]
        for i in 0..<Int(frameCount) {
            channelData[i] = samples[i]
        }

        do {
            try engine.start()
            player.play()
            player.scheduleBuffer(buffer) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    engine.stop()
                }
            }
        } catch {
            print("Audio playback failed: \(error)")
        }

        // Keep reference alive
        self.audioEngine = engine
        self.playerNode = player
    }
}
