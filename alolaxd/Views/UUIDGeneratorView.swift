//
//  UUIDGeneratorView.swift
//  Randomiser
//
//  Generate a UUID and copy it in one click.
//

import SwiftUI

struct UUIDGeneratorView: View {
    @AppStorage("uuid.lowercase") private var lowercase = false
    @State private var history: [UUID] = []

    private func text(_ uuid: UUID) -> String {
        lowercase ? uuid.uuidString.lowercased() : uuid.uuidString
    }

    func generate() {
        let uuid = UUID()
        history.insert(uuid, at: 0)
        if history.count > 10 { history.removeLast() }
        Clipboard.copy(text(uuid))
    }

    var body: some View {
        ToolScreen(title: "UUID Generator",
                   subtitle: "Each new UUID is copied to your clipboard.",
                   symbol: Tool.uuid.symbol,
                   tint: Tool.uuid.tint) {
            Card(padding: 22) {
                VStack(spacing: 8) {
                    Text(history.first.map(text) ?? "Your UUID will appear here")
                        .font(history.isEmpty ? .title3 : .body.monospaced().weight(.semibold))
                        .foregroundStyle(history.isEmpty ? .tertiary : .primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .textSelection(.enabled)
                    if !history.isEmpty {
                        Label("Copied", systemImage: "checkmark")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                    }
                }
                .frame(minHeight: 52)
            }

            Button("Generate and Copy", systemImage: "doc.on.doc", action: generate)
                .buttonStyle(.primary(.indigo))
                .focusEffectDisabled()
                .keyboardShortcut(.defaultAction)

            HStack {
                Text("Lowercase")
                Spacer()
                Toggle("Lowercase", isOn: $lowercase)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
            }

            if history.count > 1 {
                CopyableList(items: history.dropFirst().map(text), monospaced: true)
            }
        }
    }
}

#Preview {
    UUIDGeneratorView()
}
