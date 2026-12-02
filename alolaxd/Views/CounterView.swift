//
//  CounterView.swift
//  Randomiser
//
//  Tally anything. The count is remembered between launches.
//

import SwiftUI; import AppKit

struct CounterView: View {
    @AppStorage("counter.value") private var value = 0
    @AppStorage("counter.step") private var step = 1

    func change(by amount: Int) {
        let (result, overflow) = value.addingReportingOverflow(amount)
        guard !overflow else { return }
        withAnimation(.snappy(duration: 0.15)) { value = result }
        // Felt on Macs with a Force Touch trackpad.
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
    }

    var body: some View {
        ToolScreen(title: "Counter",
                   subtitle: "Click, or use the up and down arrow keys.",
                   symbol: Tool.counter.symbol,
                   tint: Tool.counter.tint) {
            Card(padding: 28) {
                Text("\(value)")
                    .font(.system(size: 84, weight: .semibold).monospacedDigit())
                    .contentTransition(.numericText(value: Double(value)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
            }

            HStack(spacing: 12) {
                Button { change(by: -step) } label: {
                    Image(systemName: "minus").font(.title2.weight(.semibold)).frame(height: 26)
                }
                .buttonStyle(.primary(.gray))
                .keyboardShortcut(.downArrow, modifiers: [])
                .accessibilityLabel("Decrease")

                Button { change(by: step) } label: {
                    Image(systemName: "plus").font(.title2.weight(.semibold)).frame(height: 26)
                }
                .buttonStyle(.primary(.blue))
                .keyboardShortcut(.upArrow, modifiers: [])
                .accessibilityLabel("Increase")
            }
            .focusEffectDisabled()

            StepperRow(label: "Count by", value: $step, range: 1...100)

            Button("Reset", systemImage: "arrow.counterclockwise") { value = 0 }
                .buttonStyle(.secondaryAction)
                .focusEffectDisabled()
                .disabled(value == 0)
        }
    }
}

#Preview {
    CounterView()
}
