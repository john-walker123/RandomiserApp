//
//  Components.swift
//  Randomiser
//
//  Small helpers shared by several tools.
//

import SwiftUI; import AppKit

extension View {
    /// The flat bordered background used for lists and result boxes.
    func panel(cornerRadius: CGFloat = 10) -> some View {
        background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color(nsColor: .separatorColor))
        )
    }
}

enum Clipboard {
    static func copy(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}

/// Copies some text and briefly confirms it.
struct CopyButton: View {
    var label = "Copy"
    let text: String
    @State private var copiedText: String?

    var body: some View {
        let copied = copiedText == text && !text.isEmpty
        Button {
            Clipboard.copy(text)
            copiedText = text
        } label: {
            Label(copied ? "Copied!" : label, systemImage: copied ? "checkmark" : "doc.on.doc")
                .foregroundStyle(copied ? Color.green : Color.primary)
        }
        .buttonStyle(.secondaryAction)
        .focusEffectDisabled()
        .disabled(text.isEmpty)
    }
}

/// A list of results where each row can be copied.
struct CopyableList: View {
    let items: [String]
    var monospaced = false

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack {
                    Text(item)
                        .font(monospaced ? .callout.monospaced() : .body)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .textSelection(.enabled)
                    Spacer()
                    Button {
                        Clipboard.copy(item)
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .foregroundStyle(.secondary)
                            .frame(width: 24, height: 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("Copy \(item)")
                    .accessibilityLabel("Copy \(item)")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)

                if index < items.count - 1 { Divider() }
            }
        }
        .panel()
    }
}

/// A row with a label, a value and a stepper.
struct StepperRow: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text("\(value)")
                .font(.body.weight(.semibold).monospacedDigit())
            Stepper(label, value: $value, in: range)
                .labelsHidden()
        }
    }
}

struct ErrorLabel: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.subheadline)
            .foregroundStyle(.red)
    }
}

/// Reads a number the way the user's region writes it, falling back to plain "1.5" style.
func parseNumber(_ text: String) -> Double? {
    let trimmed = text.trimmingCharacters(in: .whitespaces)
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    let value = formatter.number(from: trimmed)?.doubleValue ?? Double(trimmed)
    guard let value, value.isFinite else { return nil }
    return value
}
