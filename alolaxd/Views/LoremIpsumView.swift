//
//  LoremIpsumView.swift
//  Randomiser
//
//  Placeholder text by the word, sentence or paragraph.
//

import SwiftUI

enum LoremUnit: String, CaseIterable, Identifiable {
    case words = "Words", sentences = "Sentences", paragraphs = "Paragraphs"
    var id: Self { self }

    var limit: Int {
        switch self {
        case .words: 500
        case .sentences: 50
        case .paragraphs: 20
        }
    }
}

enum LoremIpsum {
    private static let opening = ["lorem", "ipsum", "dolor", "sit", "amet", "consectetur", "adipiscing", "elit"]

    private static let words = opening + [
        "sed", "do", "eiusmod", "tempor", "incididunt", "ut", "labore", "et", "dolore", "magna", "aliqua",
        "enim", "ad", "minim", "veniam", "quis", "nostrud", "exercitation", "ullamco", "laboris", "nisi",
        "aliquip", "ex", "ea", "commodo", "consequat", "duis", "aute", "irure", "in", "reprehenderit",
        "voluptate", "velit", "esse", "cillum", "eu", "fugiat", "nulla", "pariatur", "excepteur", "sint",
        "occaecat", "cupidatat", "non", "proident", "sunt", "culpa", "qui", "officia", "deserunt", "mollit",
        "anim", "id", "est", "laborum",
    ]

    static func make(_ unit: LoremUnit, count: Int, classicStart: Bool) -> String {
        switch unit {
        case .words:
            return capitalised(pick(count, classicStart: classicStart).joined(separator: " "))
        case .sentences:
            return sentences(count, classicStart: classicStart)
        case .paragraphs:
            return (0..<count)
                .map { sentences(.random(in: 4...7), classicStart: classicStart && $0 == 0) }
                .joined(separator: "\n\n")
        }
    }

    private static func pick(_ count: Int, classicStart: Bool) -> [String] {
        let start = classicStart ? Array(opening.prefix(count)) : []
        return start + (0..<(count - start.count)).map { _ in words.randomElement()! }
    }

    private static func sentences(_ count: Int, classicStart: Bool) -> String {
        (0..<count)
            .map { capitalised(pick(.random(in: 8...14), classicStart: classicStart && $0 == 0)
                .joined(separator: " ")) + "." }
            .joined(separator: " ")
    }

    private static func capitalised(_ text: String) -> String {
        text.prefix(1).uppercased() + text.dropFirst()
    }
}

struct LoremIpsumView: View {
    @State private var unit: LoremUnit = .paragraphs
    @State private var count = 3
    @State private var classicStart = true
    @State private var output = ""

    func generate() {
        output = LoremIpsum.make(unit, count: count, classicStart: classicStart)
    }

    var body: some View {
        ToolScreen(title: "Lorem Ipsum",
                   subtitle: "Placeholder text in whatever length you need.",
                   symbol: Tool.lorem.symbol,
                   tint: Tool.lorem.tint) {
            Picker("Unit", selection: $unit) {
                ForEach(LoremUnit.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .onChange(of: unit) { count = min(count, unit.limit) }

            VStack(spacing: 12) {
                StepperRow(label: "How many", value: $count, range: 1...unit.limit)
                Slider(value: Binding(get: { Double(count) }, set: { count = Int($0.rounded()) }),
                       in: 1...Double(unit.limit))
                    .accessibilityLabel("How many")
                HStack {
                    Text("Start with “Lorem ipsum”")
                    Spacer()
                    Toggle("Start with Lorem ipsum", isOn: $classicStart)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .controlSize(.small)
                }
            }

            Button("Generate Text", systemImage: "text.alignleft", action: generate)
                .buttonStyle(.primary(.gray))
                .focusEffectDisabled()
                .keyboardShortcut(.defaultAction)

            if !output.isEmpty {
                CopyButton(label: "Copy text", text: output)
                Text(output)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .panel(cornerRadius: 12)
            }
        }
    }
}

#Preview {
    LoremIpsumView()
}
