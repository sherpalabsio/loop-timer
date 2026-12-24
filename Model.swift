import AVFoundation
import SwiftUI

final class LoopTimer: ObservableObject {
    enum Mode { case idle, running, paused }

    @Published var minutes: Int { didSet { UserDefaults.standard.set(minutes, forKey: "minutes") } }
    @Published var seconds: Int { didSet { UserDefaults.standard.set(seconds, forKey: "seconds") } }
    @Published var volume: Double { didSet { UserDefaults.standard.set(volume, forKey: "volume") } }
    @Published private(set) var mode = Mode.idle
    @Published private(set) var elapsed = 0.0   // seconds counted so far, across loops

    private(set) var chimes = 0
    private var startedAt = Date()
    private var ticker: Timer?
    private var awake: NSObjectProtocol?
    private var players: [AVAudioPlayer] = []

    init() {
        let d = UserDefaults.standard
        d.register(defaults: ["minutes": 1, "seconds": 0, "volume": 0.5])
        minutes = d.integer(forKey: "minutes")
        seconds = d.integer(forKey: "seconds")
        volume = d.double(forKey: "volume")
    }

    var duration: Double { Double(minutes * 60 + seconds) }
    var loop: Int { duration > 0 ? Int(elapsed / duration) : 0 }
    var left: Double { duration > 0 ? duration - elapsed.truncatingRemainder(dividingBy: duration) : 0 }

    func toggle() { mode == .running ? pause() : start() }

    func start() {
        guard duration > 0, mode != .running else { return }
        startedAt = Date().addingTimeInterval(-elapsed)
        mode = .running
        // Stops macOS slowing the app down while its window is hidden.
        awake = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Timer running")
        let t = Timer(timeInterval: 0.05, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        ticker = t
    }

    func pause() {
        tick()
        stop()
        mode = .paused
    }

    // Back to the full time. Running keeps running, paused stays paused.
    func reset() {
        elapsed = 0
        startedAt = Date()
    }

    // From paused, back to setting the time.
    func edit() {
        guard mode == .paused else { return }
        elapsed = 0
        mode = .idle
    }

    private func stop() {
        ticker?.invalidate()
        ticker = nil
        if let awake { ProcessInfo.processInfo.endActivity(awake) }
        awake = nil
    }

    private func tick() {
        let before = loop
        elapsed = max(0, Date().timeIntervalSince(startedAt))
        if loop > before { chime() }
    }

    func chime() {
        chimes += 1
        guard let p = try? AVAudioPlayer(data: Self.sound) else { return }
        p.volume = Float(volume * volume)
        p.play()
        players = players.suffix(4) + [p]
    }

    // One low, round note as a WAV: soft fade in, short fade out.
    // Pushed as loud as it goes: tanh lifts the quiet parts and rounds off the peaks, so no crackle.
    static let sound: Data = {
        let rate = 44100.0, count = Int(rate * 0.6)
        var d = Data()
        func put<T: FixedWidthInteger>(_ v: T) { withUnsafeBytes(of: v.littleEndian) { d.append(contentsOf: $0) } }
        d.append(contentsOf: "RIFF".utf8); put(UInt32(36 + count * 2))
        d.append(contentsOf: "WAVEfmt ".utf8); put(UInt32(16)); put(UInt16(1)); put(UInt16(1))
        put(UInt32(rate)); put(UInt32(rate * 2)); put(UInt16(2)); put(UInt16(16))
        d.append(contentsOf: "data".utf8); put(UInt32(count * 2))
        for i in 0..<count {
            let t = Double(i) / rate
            let fade = min(1, t / 0.05) * exp(-max(0, t - 0.05) / 0.12) * min(1, (0.6 - t) / 0.15)
            let wave = sin(2 * .pi * 396 * t) + 0.25 * sin(2 * .pi * 594 * t)
            put(Int16(0.98 * tanh(4 * fade * wave) * 32767))
        }
        return d
    }()
}
