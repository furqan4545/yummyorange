// Color Touch: the sounds. Short tones made here rather than loaded from files: mallet notes, a rising chord while it
// measures, a drop when a color is copied. M turns them off.
//
// Based on nocamera by Cody Collier (https://github.com/os6/nocamera), MIT License, Copyright (c) 2026 Cody Collier.
import AVFAudio
import Foundation

final class CTSound {
    private let engine = AVAudioEngine()
    private let fmt = AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 2)!
    private var players: [AVAudioPlayerNode] = [], riser = AVAudioPlayerNode(), next = 0, buf: [String: AVAudioPCMBuffer] = [:]
    private var observer: NSObjectProtocol?
    var on = true

    init() {
        for p in (0..<5).map({ _ in AVAudioPlayerNode() }) + [riser] {
            engine.attach(p); engine.connect(p, to: engine.mainMixerNode, format: fmt)
            if p !== riser { players.append(p) }
        }
        engine.mainMixerNode.outputVolume = 0.7
        make("tick", 0.08) { 0.09 * Self.mallet($0, 2_637, 0.02) }                                            // a key
        make("lock", 0.5) { 0.2 * (Self.mallet($0, 1_318.5, 0.12) + 0.8 * Self.mallet($0 - 0.06, 1_975.5, 0.14)) } // found it
        make("blink", 0.3) { t in                                                                                  // the black blink
            let phase = 2 * Double.pi * (170 * t - 300 * t * t)
            return 0.4 * sin(phase) * exp(-t / 0.06) * min(1, t / 0.004)
        }
        make("rise", 2.0) { t in                                                                                   // measuring
            let g = pow(2, t / 1.9), env = min(1, t / 0.35) * max(0, min(1, (1.95 - t) / 0.15))
            let trem = 1 + 0.12 * sin(2 * .pi * 5 * t), k = 2 * Double.pi * 220 * (1.9 / log(2)) * (g - 1)
            return 0.035 * env * trem * (sin(k) + 0.5 * sin(1.5 * k) + 0.35 * sin(2 * k))
        }
        make("done", 1.6) { t in                                                                                   // got it
            let notes: [(Double, Double)] = [(1_046.5, 0), (1_318.5, 0.07), (1_568, 0.14), (2_093, 0.21)]
            var v = 0.0
            for (f, o) in notes { v += 0.17 * Self.mallet(t - o, f, 0.45) }
            let after = max(0, t - 0.2), swell = min(1, after / 0.15) * exp(-after / 0.7)
            for (f, _) in notes.prefix(3) { v += 0.018 * swell * sin(2 * .pi * f * t) }
            return v
        }
        make("pop", 0.12) { t in                                                                                   // copied
            let phase = 2 * Double.pi * (600 * t + 8_000 * t * t)
            return 0.17 * sin(phase) * exp(-t / 0.03) * min(1, t / 0.002)
        }
        make("fail", 0.6) { 0.16 * (Self.mallet($0, 880, 0.15) + Self.mallet($0 - 0.12, 698.5, 0.2)) }             // try again
    }

    /// A wooden bar: a soft attack and partials at 1 : 3.93 : 9.2, each dying away faster than the last.
    private static func mallet(_ t: Double, _ f: Double, _ d: Double) -> Double {
        guard t >= 0 else { return 0 }
        let p1 = sin(2 * .pi * f * t) * exp(-t / d)
        let p2 = 0.32 * sin(2 * .pi * f * 3.93 * t) * exp(-t / (d * 0.35))
        let p3 = 0.08 * sin(2 * .pi * f * 9.2 * t) * exp(-t / (d * 0.12))
        return min(1, t / 0.003) * (p1 + p2 + p3)
    }

    private func make(_ name: String, _ dur: Double, _ f: (Double) -> Double) {
        let n = AVAudioFrameCount(dur * 48_000)
        guard let b = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: n), let ch = b.floatChannelData else { return }
        b.frameLength = n
        for i in 0..<Int(n) { let v = Float(f(Double(i) / 48_000)); ch[0][i] = v; ch[1][i] = v }
        buf[name] = b
    }

    func start() {
        if (try? engine.start()) != nil { (players + [riser]).forEach { $0.play() } }
        // headphones plugged in or out stop the engine, so start it again
        if observer == nil {
            observer = NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
                guard let self, self.observer != nil else { return }
                if (try? self.engine.start()) != nil { (self.players + [self.riser]).forEach { $0.play() } }
            }
        }
    }

    func stop() {
        if let o = observer { NotificationCenter.default.removeObserver(o); observer = nil }
        (players + [riser]).forEach { $0.stop() }
        engine.stop()
    }

    func play(_ name: String) {
        guard on, engine.isRunning, let b = buf[name] else { return }
        let p = players[next]; next = (next + 1) % players.count
        p.scheduleBuffer(b, at: nil, options: .interrupts)
    }
    func rise() {
        guard on, engine.isRunning, let b = buf["rise"] else { return }
        riser.scheduleBuffer(b, at: nil, options: .interrupts)
    }
    func stopRise() { guard engine.isRunning else { return }; riser.stop(); riser.play() }
}
