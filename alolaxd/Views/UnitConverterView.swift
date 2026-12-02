//
//  UnitConverterView.swift
//  Randomiser
//
//  Convert length, weight, temperature and volume.
//

import SwiftUI

struct ConvertibleUnit: Identifiable, Hashable {
    let name: String
    let unit: Dimension
    var id: String { name }
}

enum UnitKind: String, CaseIterable, Identifiable {
    case length = "Length", weight = "Weight", temperature = "Temperature", volume = "Volume"
    var id: Self { self }

    var units: [ConvertibleUnit] {
        let list: [(String, Dimension)] = switch self {
        case .length:
            [("Millimetres", UnitLength.millimeters), ("Centimetres", UnitLength.centimeters),
             ("Metres", UnitLength.meters), ("Kilometres", UnitLength.kilometers),
             ("Inches", UnitLength.inches), ("Feet", UnitLength.feet),
             ("Yards", UnitLength.yards), ("Miles", UnitLength.miles)]
        case .weight:
            [("Milligrams", UnitMass.milligrams), ("Grams", UnitMass.grams),
             ("Kilograms", UnitMass.kilograms), ("Tonnes", UnitMass.metricTons),
             ("Ounces", UnitMass.ounces), ("Pounds", UnitMass.pounds), ("Stone", UnitMass.stones)]
        case .temperature:
            [("Celsius", UnitTemperature.celsius), ("Fahrenheit", UnitTemperature.fahrenheit),
             ("Kelvin", UnitTemperature.kelvin)]
        case .volume:
            [("Millilitres", UnitVolume.milliliters), ("Litres", UnitVolume.liters),
             ("US teaspoons", UnitVolume.teaspoons), ("US tablespoons", UnitVolume.tablespoons),
             ("US cups", UnitVolume.cups), ("US pints", UnitVolume.pints), ("US gallons", UnitVolume.gallons),
             ("UK pints", UnitVolume.imperialPints), ("UK gallons", UnitVolume.imperialGallons)]
        }
        return list.map { ConvertibleUnit(name: $0.0, unit: $0.1) }
    }

    var defaults: (from: String, to: String) {
        switch self {
        case .length: ("Kilometres", "Miles")
        case .weight: ("Kilograms", "Pounds")
        case .temperature: ("Celsius", "Fahrenheit")
        case .volume: ("Litres", "US gallons")
        }
    }

    func convert(_ value: Double, from: String, to: String) -> Double? {
        guard let source = units.first(where: { $0.name == from })?.unit,
              let target = units.first(where: { $0.name == to })?.unit else { return nil }
        return Measurement(value: value, unit: source).converted(to: target).value
    }
}

struct UnitConverterView: View {
    @State private var kind: UnitKind = .length
    @State private var input = "1"
    @State private var from = UnitKind.length.defaults.from
    @State private var to = UnitKind.length.defaults.to

    private var result: Double? {
        parseNumber(input).flatMap { kind.convert($0, from: from, to: to) }
    }

    private var resultText: String {
        result?.formatted(.number.precision(.significantDigits(1...8))) ?? ""
    }

    var body: some View {
        ToolScreen(title: "Unit Converter",
                   subtitle: "Convert length, weight, temperature and volume.",
                   symbol: Tool.units.symbol,
                   tint: Tool.units.tint) {
            Picker("Type", selection: $kind) {
                ForEach(UnitKind.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .onChange(of: kind) { (from, to) = (kind.defaults.from, kind.defaults.to) }

            LabeledInput(label: "Value") {
                TextField("1", text: $input)
            }

            HStack(spacing: 10) {
                unitPicker("From", selection: $from)
                Button {
                    (from, to) = (to, from)
                } label: {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.body.weight(.semibold))
                }
                .buttonStyle(.secondaryAction)
                .focusEffectDisabled()
                .help("Swap units")
                .accessibilityLabel("Swap units")
                unitPicker("To", selection: $to)
            }

            Card(padding: 24) {
                VStack(spacing: 6) {
                    Text(result == nil ? "Enter a number" : resultText)
                        .font(.system(size: 40, weight: .semibold).monospacedDigit())
                        .foregroundStyle(result == nil ? .tertiary : .primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .textSelection(.enabled)
                    Text(to)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            CopyButton(text: resultText)
        }
    }

    private func unitPicker(_ label: String, selection: Binding<String>) -> some View {
        Picker(label, selection: selection) {
            ForEach(kind.units) { Text($0.name).tag($0.name) }
        }
        .labelsHidden()
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    UnitConverterView()
}
