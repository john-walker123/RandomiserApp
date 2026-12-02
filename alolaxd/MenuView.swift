//
//  MenuView.swift
//  Randomiser
//
//  Created by Pradyumna Bharadwaj on 09/11/2026.
//

import SwiftUI

enum Route: Hashable {
    case category(ToolCategory)
    case tool(Tool)
}

struct MenuView: View {
    @AppStorage(SettingsKey.useFolders) private var useFolders = true
    @AppStorage(SettingsKey.hasSeenOnboarding) private var hasSeenOnboarding = false
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            MenuPage(title: "Randomiser", subtitle: "Useful everyday tools, all in one place.") {
                if useFolders {
                    LazyVGrid(columns: MenuPage<EmptyView>.columns, spacing: 14) {
                        ForEach(ToolCategory.allCases) { category in
                            NavigationLink(value: Route.category(category)) {
                                FolderCard(category: category)
                            }
                        }
                    }
                } else {
                    ForEach(ToolCategory.allCases) { category in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(category.title)
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            ToolGrid(tools: category.tools)
                        }
                    }
                }
            }
            .navigationTitle("Randomiser")
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .category(let category):
                    MenuPage(title: category.title, subtitle: category.subtitle) {
                        ToolGrid(tools: category.tools)
                    }
                    .navigationTitle(category.title)
                case .tool(let tool):
                    tool.destination
                }
            }
        }
        .frame(minWidth: 520, minHeight: 460)
        .onChange(of: useFolders) {
            // Card view has no folder pages, so drop any that are open.
            path.removeAll { if case .category = $0 { true } else { false } }
        }
        .sheet(isPresented: Binding(get: { !hasSeenOnboarding },
                                    set: { hasSeenOnboarding = !$0 })) {
            OnboardingView { hasSeenOnboarding = true }
        }
    }
}

/// The scrolling page used by the home screen and by each folder.
private struct MenuPage<Content: View>: View {
    static var columns: [GridItem] {
        [GridItem(.adaptive(minimum: 220, maximum: 320), spacing: 14)]
    }

    let title: String
    let subtitle: String
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.largeTitle.weight(.bold))
                    Text(subtitle)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                content
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .frame(maxWidth: 960, alignment: .leading)
            .padding(32)
            .frame(maxWidth: .infinity)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

private struct ToolGrid: View {
    let tools: [Tool]

    var body: some View {
        LazyVGrid(columns: MenuPage<EmptyView>.columns, spacing: 14) {
            ForEach(tools) { tool in
                NavigationLink(value: Route.tool(tool)) {
                    ToolCard(tool: tool)
                }
            }
        }
    }
}

/// A folder tile showing a preview of the tools inside it.
private struct FolderCard: View {
    let category: ToolCategory

    var body: some View {
        MenuTile {
            VStack(alignment: .leading, spacing: 14) {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(34), spacing: 8), count: 3),
                          alignment: .leading, spacing: 8) {
                    ForEach(category.tools.prefix(9)) { tool in
                        IconBadge(symbol: tool.symbol, tint: tool.tint, size: 34)
                    }
                }
                .frame(height: 118, alignment: .topLeading)
                .accessibilityHidden(true)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Label(category.title, systemImage: "folder.fill")
                            .font(.headline)
                        Text("\(category.tools.count) tools")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
}

/// A clickable tile for a single tool.
private struct ToolCard: View {
    let tool: Tool

    var body: some View {
        MenuTile {
            HStack(spacing: 14) {
                IconBadge(symbol: tool.symbol, tint: tool.tint, size: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text(tool.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(tool.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

private struct MenuTile<Content: View>: View {
    @ViewBuilder var content: Content
    @State private var isHovered = false

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isHovered
                          ? Color(nsColor: .unemphasizedSelectedContentBackgroundColor)
                          : Color(nsColor: .controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color(nsColor: .separatorColor))
            )
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .onHover { isHovered = $0 }
    }
}

#Preview {
    MenuView()
}
