//
//  TipCalculatorView.swift
//  Randomiser
//
//  Work out a tip and split the bill.
//

import SwiftUI

struct TipCalculatorView: View {
    @State private var billText = ""
    @AppStorage("tip.percent") private var tipPercent = 15
    @State private var people = 1

    private var bill: Double? {
        guard let value = parseNumber(billText), value >= 0 else { return nil }
        return value
    }

    private var tip: Double { (bill ?? 0) * Double(tipPercent) / 100 }
    private var total: Double { (bill ?? 0) + tip }

    private func money(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))
    }

    var body: some View {
        ToolScreen(title: "Tip Calculator",
                   subtitle: "Add a tip and split the bill.",
                   symbol: Tool.tip.symbol,
                   tint: Tool.tip.tint) {
            LabeledInput(label: "Bill") {
                TextField("0.00", text: $billText)
            }

            VStack(spacing: 12) {
                Picker("Tip", selection: $tipPercent) {
                    ForEach([0, 10, 15, 20, 25], id: \.self) { Text("\($0)%").tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()

                StepperRow(label: "Tip %", value: $tipPercent, range: 0...100)
                StepperRow(label: "People", value: $people, range: 1...50)
            }

            if !billText.isEmpty && bill == nil {
                ErrorLabel(message: "Please enter the bill as a number.")
            }

            Card(padding: 24) {
                VStack(spacing: 14) {
                    VStack(spacing: 4) {
                        Text(money(total / Double(people)))
                            .font(.system(size: 40, weight: .semibold).monospacedDigit())
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)
                            .textSelection(.enabled)
                        Text(people == 1 ? "Total" : "Each person pays")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Divider()
                    row("Tip", money(tip))
                    row("Total with tip", money(total))
                }
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).monospacedDigit()
        }
    }
}

#Preview {
    TipCalculatorView()
}
