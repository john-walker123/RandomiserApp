//
//  GradientGeneratorView.swift
//  Randomiser
//
//  Blend two random colours.
//

import SwiftUI

struct GradientGeneratorView: View {
    @State private var start = RandomColour.random()
    @State private var end = RandomColour.random()
    @State private var angle = 90.0

    private var css: String {
        "linear-gradient(\(Int(angle))deg, \(start.hex), \(end.hex))"
    }

    /// Start and end points matching CSS angles, where 0 points up and 90 points right.
    private var points: (start: UnitPoint, end: UnitPoint) {
        let radians = angle * .pi / 180
        let x = sin(radians) / 2
        let y = -cos(radians) / 2
        return (UnitPoint(x: 0.5 - x, y: 0.5 - y), UnitPoint(x: 0.5 + x, y: 0.5 + y))
    }

    func generate() {
        withAnimation(.easeInOut(duration: 0.25)) {
            start = .random()
            end = .random()
        }
    }

    var body: some View {
        ToolScreen(title: "Gradient Generator",
                   subtitle: "Two random colours, blended together.",
                   symbol: Tool.gradient.symbol,
                   tint: Tool.gradient.tint) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [start.colour, end.colour],
                                     startPoint: points.start, endPoint: points.end))
                .frame(height: 190)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color(nsColor: .separatorColor))
                )
                .accessibilityLabel("Gradient from \(start.hex) to \(end.hex)")

            VStack(spacing: 10) {
                HStack {
                    Text("Angle")
                    Spacer()
                    Text("\(Int(angle))°")
                        .font(.body.weight(.semibold).monospacedDigit())
                }
                Slider(value: $angle, in: 0...360, step: 15)
                    .accessibilityLabel("Angle")
            }

            CopyableList(items: [start.hex, end.hex], monospaced: true)

            HStack(spacing: 10) {
                Button("New Gradient", systemImage: "shuffle", action: generate)
                    .buttonStyle(.primary(.pink))
                    .focusEffectDisabled()
                    .keyboardShortcut(.defaultAction)
                Button("Swap", systemImage: "arrow.left.arrow.right") {
                    withAnimation(.easeInOut(duration: 0.25)) { (start, end) = (end, start) }
                }
                .buttonStyle(.secondaryAction)
                .focusEffectDisabled()
            }

            HStack(spacing: 10) {
                CopyButton(label: "Copy hex codes", text: "\(start.hex), \(end.hex)")
                CopyButton(label: "Copy CSS", text: css)
            }
        }
    }
}

#Preview {
    GradientGeneratorView()
}
