import SwiftUI

let pink = Color(red: 1, green: 0.08, blue: 0.55)
let orange = Color(red: 1, green: 0.45, blue: 0.1)
let yellow = Color(red: 1, green: 0.9, blue: 0.15)
let plum = Color(red: 0.17, green: 0.02, blue: 0.2)
let ground = LinearGradient(colors: [pink, orange, Color(red: 1, green: 0.72, blue: 0.1)], startPoint: .top, endPoint: .bottom)
let neon = LinearGradient(colors: [yellow, orange, pink], startPoint: .top, endPoint: .bottom)

@main
struct LoopTimerApp: App {
    @NSApplicationDelegateAdaptor(Delegate.self) var delegate
    @StateObject var timer = LoopTimer()
    var body: some Scene {
        Window("Loop Timer", id: "main") { ContentView(timer: timer) }
            .windowResizability(.contentSize)
            .windowStyle(.hiddenTitleBar)
    }
}

final class Delegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ app: NSApplication) -> Bool { true }
}

struct Pill: ButtonStyle {
    var fill = plum, text = Color.white, big = false
    @Environment(\.isEnabled) var enabled
    func makeBody(configuration c: Configuration) -> some View {
        c.label.fixedSize()
            .font(.system(size: big ? 18 : 13, weight: .bold, design: .rounded))
            .padding(.horizontal, big ? 28 : 12).frame(minWidth: big ? 120 : 0, minHeight: big ? 48 : 30)
            .background(fill, in: Capsule()).foregroundStyle(text)
            .contentShape(Capsule())
            .opacity(!enabled ? 0.45 : c.isPressed ? 0.7 : 1)
    }
}

struct ContentView: View {
    @ObservedObject var timer: LoopTimer
    @FocusState var editing: Bool
    let presets = [30, 60, 180, 300, 600, 1500]
    var idle: Bool { timer.mode == .idle }

    var body: some View {
        VStack(spacing: 22) {
            dial
            HStack(spacing: 12) {
                Button(timer.mode == .running ? "Pause" : idle ? "Start" : "Resume") { editing = false; timer.toggle() }
                    .buttonStyle(Pill(fill: yellow, text: plum, big: true))
                    .keyboardShortcut(.space, modifiers: [])
                    .disabled(timer.duration == 0)
                Button("Reset") { timer.reset() }
                    .buttonStyle(Pill(big: true))
                    .keyboardShortcut("r", modifiers: [])
                    .disabled(idle)
            }
            HStack(spacing: 6) {
                ForEach(presets, id: \.self) { t in
                    Button(t < 60 ? "\(t) sec" : "\(t / 60) min") {
                        editing = false
                        timer.reset()
                        timer.minutes = t / 60
                        timer.seconds = t % 60
                    }.buttonStyle(Pill())
                }
            }.disabled(timer.mode == .running)
            HStack(spacing: 10) {
                Text("Chime volume").font(.system(size: 13, weight: .bold, design: .rounded)).foregroundStyle(plum)
                Slider(value: $timer.volume, in: 0...1).tint(pink).frame(width: 140)
                    .accessibilityLabel("Chime volume")
                Button("Hear it") { timer.chime() }.buttonStyle(Pill())
            }
        }
        .padding(.horizontal, 28).padding(.top, 14).padding(.bottom, 28)
        .frame(width: 480)
        .foregroundStyle(.white)
        .background(ground.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .onAppear { DispatchQueue.main.async { editing = false } }
    }

    var dial: some View {
        ZStack {
            Circle().fill(plum)
            Circle().stroke(neon, lineWidth: 16)
                .shadow(color: yellow.opacity(0.7), radius: 9)
            if idle {
                HStack(spacing: 4) {
                    unit("minutes", $timer.minutes, max: 99, step: 1)
                    Text(":").font(.system(size: 76, weight: .heavy, design: .rounded)).foregroundStyle(yellow).shadow(color: pink, radius: 10).padding(.bottom, 24)
                    unit("seconds", $timer.seconds, max: 59, step: 5)
                }
            } else {
                let s = Int(timer.left.rounded(.up))
                VStack(spacing: 2) {
                    Text(String(format: "%02d:%02d", s / 60, s % 60))
                        .font(.system(size: 84, weight: .heavy, design: .rounded)).monospacedDigit().foregroundStyle(yellow).shadow(color: pink, radius: 10)
                    Text("Paused, click to change time")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .opacity(timer.mode == .paused ? 1 : 0)
                        .accessibilityHidden(timer.mode != .paused)
                }
                .contentShape(Rectangle())
                .onTapGesture { timer.edit() }
            }
        }
        .frame(width: 340, height: 340).padding(8)
    }

    func unit(_ name: String, _ value: Binding<Int>, max: Int, step: Int) -> some View {
        let text = Binding(
            get: { String(format: "%02d", value.wrappedValue) },
            set: { value.wrappedValue = min(max, Int($0.filter(\.isNumber).suffix(2)) ?? 0) })
        func nudge(_ sign: String, _ by: Int) -> some View {
            Button {
                editing = false
                value.wrappedValue = (value.wrappedValue + by + max + 1) % (max + 1)
            } label: {
                Image(systemName: sign).font(.system(size: 18, weight: .bold)).frame(width: 60, height: 36).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityLabel("\(sign == "plus" ? "More" : "Fewer") \(name)")
        }
        return VStack(spacing: 0) {
            nudge("plus", step)
            TextField(name, text: text)
                .textFieldStyle(.plain).multilineTextAlignment(.center).focused($editing)
                .font(.system(size: 76, weight: .heavy, design: .rounded)).monospacedDigit().foregroundStyle(yellow).shadow(color: pink, radius: 10)
                .frame(width: 112)
                .onSubmit { editing = false; timer.start() }
            Text(name).font(.system(size: 13, weight: .medium, design: .rounded))
            nudge("minus", -step)
        }
    }
}
