//
//  OnboardingView.swift
//  Randomiser
//
//  A short intro shown on first launch. Replay it from View > Replay Onboarding.
//

import SwiftUI; import AppKit

struct OnboardingView: View {
    var onFinish: () -> Void

    private struct Page {
        let symbol: String?
        let title: String
        let text: String
    }

    private let pages = [
        Page(symbol: nil,
             title: "Welcome to Randomiser",
             text: "Small, handy tools for making random picks and getting everyday things done."),
        Page(symbol: "folder.fill",
             title: "Open a folder",
             text: "Tools are sorted into Chance, Generators and Utilities. Click a folder, then pick a tool."),
        Page(symbol: "chevron.left",
             title: "Go back any time",
             text: "Use the back button at the top of the window to return to your folders."),
        Page(symbol: "square.grid.2x2.fill",
             title: "Make it yours",
             text: "Prefer everything on one page? Choose View > Use Cards. You can watch this again with View > Replay Onboarding."),
    ]

    @State private var index = 0
    private var isLast: Bool { index == pages.count - 1 }

    var body: some View {
        let page = pages[index]

        VStack(spacing: 24) {
            VStack(spacing: 14) {
                Group {
                    if let symbol = page.symbol {
                        IconBadge(symbol: symbol, tint: Color(red: 0x63 / 255, green: 0, blue: 0x1F / 255), size: 60)
                    } else {
                        Image(nsImage: NSApp.applicationIconImage)
                            .resizable()
                            .frame(width: 72, height: 72)
                    }
                }
                .frame(height: 76)
                .accessibilityHidden(true)

                Text(page.title)
                    .font(.title2.weight(.semibold))
                Text(page.text)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(height: 66, alignment: .top)
            }

            HStack(spacing: 6) {
                ForEach(pages.indices, id: \.self) { i in
                    Circle()
                        .fill(i == index ? Color.primary : Color.secondary.opacity(0.35))
                        .frame(width: 6, height: 6)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Page \(index + 1) of \(pages.count)")

            HStack {
                if index == 0 {
                    Button("Skip", action: onFinish)
                } else {
                    Button("Back") { index -= 1 }
                }
                Spacer()
                Button(isLast ? "Get Started" : "Next") {
                    if isLast { onFinish() } else { index += 1 }
                }
                .keyboardShortcut(.defaultAction)
            }
            .controlSize(.large)
        }
        .padding(28)
        .frame(width: 400)
    }
}

#Preview {
    OnboardingView {}
}
