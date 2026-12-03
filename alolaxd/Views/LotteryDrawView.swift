//
//  LotteryDrawView.swift
//  Randomiser
//
//  Draw unique numbers from a range, with an optional bonus ball.
//

import SwiftUI

struct LotteryDrawView: View {
    @State private var count = 6
    @State private var minText = "1"
    @State private var maxText = "49"
    @State private var includeBonus = false

    @State private var numbers: [Int] = []
    @State private var bonus: Int?
    @State private var errorMessage: String?

    func draw() {
        let trimmed = [minText, maxText].map { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard let low = trimmed[0], let high = trimmed[1] else {
            errorMessage = "Please enter whole numbers in both boxes."
            return
        }
        guard (0...9999).contains(low), (0...9999).contains(high), low <= high else {
            errorMessage = "Use a range between 0 and 9999, smallest number first."
            return
        }
        let needed = count + (includeBonus ? 1 : 0)
        guard high - low + 1 >= needed else {
            errorMessage = "That range is too small to draw \(needed) different numbers."
            return
        }

        let picks = Array((low...high).shuffled().prefix(needed))
        errorMessage = nil
        withAnimation(.easeOut(duration: 0.25)) {
            numbers = picks.prefix(count).sorted()
            bonus = includeBonus ? picks.last : nil
        }
    }

    var body: some View {
        ToolScreen(title: "Lottery Draw",
                   subtitle: "Pick a set of numbers with no repeats.",
                   symbol: Tool.lottery.symbol,
                   tint: Tool.lottery.tint) {
            Card(padding: 24) {
                if numbers.isEmpty {
                    Text("Your numbers will appear here")
                        .font(.title3)
                        .foregroundStyle(.tertiary)
                        .frame(height: 52)
                } else {
                    VStack(spacing: 14) {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 10)], spacing: 10) {
                            ForEach(numbers, id: \.self) { LotteryBall(number: $0, tint: .orange) }
                        }
                        if let bonus {
                            HStack(spacing: 10) {
                                Text("Bonus")
                                    .foregroundStyle(.secondary)
                                LotteryBall(number: bonus, tint: .purple)
                            }
                        }
                    }
                }
            }

            Button("Draw Numbers", systemImage: "ticket", action: draw)
                .buttonStyle(.primary(.orange))
                .focusEffectDisabled()

            VStack(spacing: 14) {
                HStack(spacing: 16) {
                    LabeledInput(label: "From") {
                        TextField("1", text: $minText).onSubmit(draw)
                    }
                    LabeledInput(label: "To") {
                        TextField("49", text: $maxText).onSubmit(draw)
                    }
                }
                StepperRow(label: "How many numbers", value: $count, range: 1...20)
                HStack {
                    Text("Bonus ball")
                    Spacer()
                    Toggle("Bonus ball", isOn: $includeBonus)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .controlSize(.small)
                }
            }

            if let errorMessage { ErrorLabel(message: errorMessage) }

            if !numbers.isEmpty {
                CopyButton(label: "Copy numbers",
                           text: numbers.map(String.init).joined(separator: ", ")
                               + (bonus.map { " + \($0)" } ?? ""))
            }
        }
    }
}

private struct LotteryBall: View {
    let number: Int
    let tint: Color

    var body: some View {
        Text(String(number))
            .font(.title3.weight(.semibold).monospacedDigit())
            .minimumScaleFactor(0.6)
            .lineLimit(1)
            .foregroundStyle(.white)
            .padding(4)
            .frame(width: 52, height: 52)
            .background(Circle().fill(tint))
    }
}

#Preview {
    LotteryDrawView()
}
