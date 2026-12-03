//
//  CoinStreakView.swift
//  Randomiser
//
//  Flip a lot of coins at once and look at the results.
//

import SwiftUI

struct CoinStreakView: View {
    @State private var count = 20
    @State private var flips: [Bool] = []

    private var heads: Int { flips.filter { $0 }.count }

    static func longestStreak(in flips: [Bool]) -> (isHeads: Bool, length: Int)? {
        guard let first = flips.first else { return nil }
        var best = (isHeads: first, length: 1)
        var current = 1
        for i in flips.indices.dropFirst() {
            current = flips[i] == flips[i - 1] ? current + 1 : 1
            if current > best.length { best = (flips[i], current) }
        }
        return best
    }

    func flip() {
        withAnimation(.easeOut(duration: 0.2)) {
            flips = (0..<count).map { _ in Bool.random() }
        }
    }

    var body: some View {
        ToolScreen(title: "Coin Toss Streak",
                   subtitle: "Flip lots of coins at once and see how they land.",
                   symbol: Tool.coinStreak.symbol,
                   tint: Tool.coinStreak.tint) {
            VStack(spacing: 10) {
                StepperRow(label: "Coins to flip", value: $count, range: 1...200)
                Slider(value: Binding(get: { Double(count) }, set: { count = Int($0.rounded()) }), in: 1...200)
                    .accessibilityLabel("Coins to flip")
            }

            Button("Flip Coins", systemImage: "arrow.triangle.2.circlepath", action: flip)
                .buttonStyle(.primary(.teal))
                .focusEffectDisabled()
                .keyboardShortcut(.defaultAction)

            if let streak = Self.longestStreak(in: flips) {
                HStack(spacing: 10) {
                    stat("Heads", "\(heads)", percent(heads))
                    stat("Tails", "\(flips.count - heads)", percent(flips.count - heads))
                    stat("Best streak", "\(streak.length)", streak.isHeads ? "Heads" : "Tails")
                }

                Card(padding: 16) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 26), spacing: 6)], spacing: 6) {
                        ForEach(Array(flips.enumerated()), id: \.offset) { _, isHeads in
                            Text(isHeads ? "H" : "T")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(isHeads ? Color.black : Color.primary)
                                .frame(width: 26, height: 26)
                                .background(
                                    Circle().fill(isHeads
                                                  ? Color(red: 0.98, green: 0.80, blue: 0.25)
                                                  : Color.secondary.opacity(0.25))
                                )
                                .accessibilityLabel(isHeads ? "Heads" : "Tails")
                        }
                    }
                }
            }
        }
    }

    private func percent(_ value: Int) -> String {
        (Double(value) / Double(flips.count)).formatted(.percent.precision(.fractionLength(0...1)))
    }

    private func stat(_ label: String, _ value: String, _ detail: String) -> some View {
        Card(padding: 12) {
            VStack(spacing: 2) {
                Text(value).font(.title2.weight(.semibold).monospacedDigit())
                Text(label).font(.subheadline)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            .lineLimit(1)
        }
    }
}

#Preview {
    CoinStreakView()
}
