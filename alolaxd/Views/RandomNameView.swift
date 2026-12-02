//
//  RandomNameView.swift
//  Randomiser
//
//  Made-up names for placeholder data or game characters.
//

import SwiftUI

struct RandomNameView: View {
    enum Style: String, CaseIterable, Identifiable {
        case full = "Full name", first = "First only", last = "Last only"
        var id: Self { self }
    }

    @State private var style: Style = .full
    @State private var count = 5
    @State private var names: [String] = []

    private static let firstNames = [
        "Ada", "Aisha", "Amara", "Ben", "Callum", "Chloe", "Daniel", "Elena", "Eli", "Fatima",
        "Felix", "Grace", "Hana", "Hugo", "Imran", "Isla", "Jack", "Jasmine", "Kai", "Layla",
        "Leo", "Lucia", "Marcus", "Maya", "Mei", "Nadia", "Noah", "Olivia", "Omar", "Priya",
        "Quinn", "Ravi", "Rosa", "Samir", "Sofia", "Theo", "Uma", "Victor", "Willow", "Yuki",
        "Zara", "Zane",
    ]

    private static let lastNames = [
        "Adeyemi", "Ahmed", "Baker", "Bianchi", "Brooks", "Carter", "Chen", "Costa", "Diaz", "Edwards",
        "Fischer", "Foster", "Garcia", "Green", "Haddad", "Hayes", "Ito", "Jensen", "Kaur", "Khan",
        "Kowalski", "Larsen", "Lopez", "Marsh", "Mensah", "Moreau", "Murphy", "Nguyen", "Novak", "Okafor",
        "Park", "Patel", "Quigley", "Reid", "Rossi", "Sato", "Silva", "Stone", "Tanaka", "Turner",
        "Walsh", "Young",
    ]

    func generate() {
        names = (0..<count).map { _ in
            let first = Self.firstNames.randomElement()!
            let last = Self.lastNames.randomElement()!
            switch style {
            case .full: return "\(first) \(last)"
            case .first: return first
            case .last: return last
            }
        }
    }

    var body: some View {
        ToolScreen(title: "Random Name",
                   subtitle: "Made-up names for characters or sample data.",
                   symbol: Tool.name.symbol,
                   tint: Tool.name.tint) {
            Picker("Style", selection: $style) {
                ForEach(Style.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            StepperRow(label: "How many names", value: $count, range: 1...50)

            Button("Generate Names", systemImage: "shuffle", action: generate)
                .buttonStyle(.primary(.blue))
                .focusEffectDisabled()
                .keyboardShortcut(.defaultAction)

            if !names.isEmpty {
                CopyableList(items: names)
                CopyButton(label: "Copy all", text: names.joined(separator: "\n"))
            }
        }
    }
}

#Preview {
    RandomNameView()
}
