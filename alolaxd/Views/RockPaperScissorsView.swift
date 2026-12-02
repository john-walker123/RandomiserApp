//
//  RockPaperScissorsView.swift
//  Randomiser
//
//  Play rock paper scissors against the app.
//

import SwiftUI

enum Hand: String, CaseIterable, Identifiable {
    case rock = "Rock", paper = "Paper", scissors = "Scissors"

    var id: Self { self }

    var emoji: String {
        switch self {
        case .rock: "✊"
        case .paper: "✋"
        case .scissors: "✌️"
        }
    }

    func beats(_ other: Hand) -> Bool {
        switch (self, other) {
        case (.rock, .scissors), (.paper, .rock), (.scissors, .paper): true
        default: false
        }
    }
}

struct RockPaperScissorsView: View {
    @State private var player: Hand = .rock
    @State private var app: Hand = .rock
    @State private var isThrowing = false
    @State private var lift = 0.0
    @State private var result: String?
    @State private var wins = 0
    @State private var losses = 0
    @State private var draws = 0

    func play(_ choice: Hand) {
        guard !isThrowing else { return }
        isThrowing = true
        result = nil
        player = .rock
        app = .rock

        Task { @MainActor in
            // Shake both fists three times, then show the hands.
            for _ in 0..<3 {
                withAnimation(.easeOut(duration: 0.15)) { lift = -24 }
                try? await Task.sleep(for: .milliseconds(160))
                withAnimation(.easeIn(duration: 0.12)) { lift = 0 }
                try? await Task.sleep(for: .milliseconds(140))
            }

            player = choice
            app = Hand.allCases.randomElement()!
            if player == app {
                result = "It's a draw"
                draws += 1
            } else if player.beats(app) {
                result = "You win!"
                wins += 1
            } else {
                result = "You lose"
                losses += 1
            }
            isThrowing = false
        }
    }

    var body: some View {
        ToolScreen(title: "Rock Paper Scissors",
                   subtitle: "Choose a hand to play against the app.",
                   symbol: Tool.rockPaperScissors.symbol,
                   tint: Tool.rockPaperScissors.tint) {
            Card(padding: 24) {
                VStack(spacing: 18) {
                    HStack {
                        hand(player, label: "You", mirrored: false)
                        Text("vs")
                            .foregroundStyle(.secondary)
                        hand(app, label: "App", mirrored: true)
                    }
                    Text(result ?? (isThrowing ? "Rock, paper, scissors…" : "Make your move"))
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(result == nil ? .secondary : .primary)
                }
            }

            HStack(spacing: 10) {
                ForEach(Hand.allCases) { choice in
                    Button {
                        play(choice)
                    } label: {
                        VStack(spacing: 4) {
                            Text(choice.emoji).font(.title)
                            Text(choice.rawValue)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.secondaryAction)
                    .focusEffectDisabled()
                    .disabled(isThrowing)
                }
            }

            HStack(spacing: 10) {
                score("Wins", wins)
                score("Draws", draws)
                score("Losses", losses)
            }

            if wins + draws + losses > 0 {
                Button("Reset score") {
                    wins = 0
                    draws = 0
                    losses = 0
                }
                .buttonStyle(.secondaryAction)
                .focusEffectDisabled()
                .disabled(isThrowing)
            }
        }
    }

    private func hand(_ hand: Hand, label: String, mirrored: Bool) -> some View {
        VStack(spacing: 8) {
            Text(hand.emoji)
                .font(.system(size: 72))
                .scaleEffect(x: mirrored ? -1 : 1)
                .offset(y: lift)
                .frame(height: 100)
                .accessibilityLabel(hand.rawValue)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func score(_ label: String, _ value: Int) -> some View {
        Card(padding: 12) {
            VStack(spacing: 2) {
                Text("\(value)").font(.title2.weight(.semibold).monospacedDigit())
                Text(label).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    RockPaperScissorsView()
}
