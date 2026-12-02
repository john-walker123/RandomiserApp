//
//  StopwatchTimerView.swift
//  Randomiser
//
//  Count up with laps, or count down to zero.
//

import SwiftUI; import AppKit

/// Kept outside the view so it carries on while you use other tools.
@MainActor @Observable
final class Stopwatch {
    static let shared = Stopwatch()

    private var startedAt: Date?
    private var saved: TimeInterval = 0
    private(set) var laps: [TimeInterval] = []

    var isRunning: Bool { startedAt != nil }

    func elapsed(at date: Date = .now) -> TimeInterval {
        saved + (startedAt.map { max(0, date.timeIntervalSince($0)) } ?? 0)
    }

    func toggle() {
        if isRunning {
            saved = elapsed()
            startedAt = nil
        } else {
            startedAt = .now
        }
    }

    func lap() { laps.insert(elapsed(), at: 0) }

    func reset() {
        startedAt = nil
        saved = 0
        laps = []
    }
}

@MainActor @Observable
final class Countdown {
    static let shared = Countdown()

    private var endsAt: Date?
    private var paused: TimeInterval?
    private var alarm: Task<Void, Never>?
    private(set) var isFinished = false

    var isRunning: Bool { endsAt != nil }
    var isActive: Bool { isRunning || paused != nil }

    func remaining(at date: Date = .now) -> TimeInterval {
        if let endsAt { return max(0, endsAt.timeIntervalSince(date)) }
        return paused ?? 0
    }

    func start(_ seconds: TimeInterval) {
        guard seconds > 0 else { return }
        isFinished = false
        paused = nil
        endsAt = .now.addingTimeInterval(seconds)
        alarm?.cancel()
        alarm = Task {
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            endsAt = nil
            isFinished = true
            NSSound(named: "Glass")?.play()
            NSApp.requestUserAttention(.informationalRequest)
        }
    }

    func pause() {
        paused = remaining()
        endsAt = nil
        alarm?.cancel()
    }

    func resume() {
        if let paused { start(paused) }
    }

    func reset() {
        alarm?.cancel()
        endsAt = nil
        paused = nil
        isFinished = false
    }
}

struct StopwatchTimerView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case stopwatch = "Stopwatch", timer = "Timer"
        var id: Self { self }
    }

    @State private var mode: Mode = Countdown.shared.isActive ? .timer : .stopwatch
    @AppStorage("timer.hours") private var hours = 0
    @AppStorage("timer.minutes") private var minutes = 5
    @AppStorage("timer.seconds") private var seconds = 0

    private let stopwatch = Stopwatch.shared
    private let countdown = Countdown.shared
    private var duration: TimeInterval { TimeInterval(hours * 3600 + minutes * 60 + seconds) }

    static func format(_ interval: TimeInterval, showHundredths: Bool) -> String {
        let hundredths = Int((interval * 100).rounded(.down))
        // The timer rounds up so it only reads zero once it is done.
        let total = showHundredths ? hundredths / 100 : Int(interval.rounded(.up))
        let clock = total >= 3600
            ? String(format: "%d:%02d:%02d", total / 3600, total / 60 % 60, total % 60)
            : String(format: "%02d:%02d", total / 60, total % 60)
        return showHundredths ? clock + String(format: ".%02d", hundredths % 100) : clock
    }

    var body: some View {
        ToolScreen(title: "Stopwatch & Timer",
                   subtitle: "Keeps going while you use other tools.",
                   symbol: Tool.timer.symbol,
                   tint: Tool.timer.tint) {
            Picker("Mode", selection: $mode) {
                ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            switch mode {
            case .stopwatch: stopwatchView
            case .timer: timerView
            }
        }
    }

    @ViewBuilder private var stopwatchView: some View {
        Card(padding: 28) {
            TimelineView(.animation(minimumInterval: 0.03, paused: !stopwatch.isRunning)) { _ in
                clock(Self.format(stopwatch.elapsed(), showHundredths: true))
            }
        }

        HStack(spacing: 10) {
            Button(stopwatch.isRunning ? "Stop" : "Start",
                   systemImage: stopwatch.isRunning ? "pause.fill" : "play.fill") { stopwatch.toggle() }
                .buttonStyle(.primary(.orange))
                .keyboardShortcut(.defaultAction)
            Button("Lap") { stopwatch.lap() }
                .buttonStyle(.secondaryAction)
                .disabled(!stopwatch.isRunning)
            Button("Reset") { stopwatch.reset() }
                .buttonStyle(.secondaryAction)
        }
        .focusEffectDisabled()

        if !stopwatch.laps.isEmpty {
            VStack(spacing: 0) {
                ForEach(Array(stopwatch.laps.enumerated()), id: \.offset) { index, lap in
                    let previous = index + 1 < stopwatch.laps.count ? stopwatch.laps[index + 1] : 0
                    HStack {
                        Text("Lap \(stopwatch.laps.count - index)")
                        Spacer()
                        Text(Self.format(lap - previous, showHundredths: true))
                            .monospacedDigit()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    if index < stopwatch.laps.count - 1 { Divider() }
                }
            }
            .panel()
        }
    }

    @ViewBuilder private var timerView: some View {
        Card(padding: 28) {
            TimelineView(.animation(minimumInterval: 0.1, paused: !countdown.isRunning)) { _ in
                VStack(spacing: 6) {
                    clock(Self.format(countdown.isActive ? countdown.remaining()
                                        : countdown.isFinished ? 0 : duration,
                                      showHundredths: false))
                    if countdown.isFinished {
                        Text("Time's up!")
                            .font(.title3.weight(.semibold))
                    }
                }
            }
        }

        if !countdown.isActive {
            VStack(spacing: 10) {
                StepperRow(label: "Hours", value: $hours, range: 0...23)
                StepperRow(label: "Minutes", value: $minutes, range: 0...59)
                StepperRow(label: "Seconds", value: $seconds, range: 0...59)
            }
            .onChange(of: duration) { countdown.reset() }
        }

        HStack(spacing: 10) {
            if countdown.isRunning {
                Button("Pause", systemImage: "pause.fill") { countdown.pause() }
                    .buttonStyle(.primary(.orange))
            } else if countdown.isActive {
                Button("Resume", systemImage: "play.fill") { countdown.resume() }
                    .buttonStyle(.primary(.orange))
            } else {
                Button("Start", systemImage: "play.fill") { countdown.start(duration) }
                    .buttonStyle(.primary(.orange))
                    .disabled(duration == 0)
            }
            Button("Reset") { countdown.reset() }
                .buttonStyle(.secondaryAction)
        }
        .focusEffectDisabled()
    }

    private func clock(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 56, weight: .semibold).monospacedDigit())
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

#Preview {
    StopwatchTimerView()
}
