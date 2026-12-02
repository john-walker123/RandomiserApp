//
//  RandomiserApp.swift
//  Randomiser
//
//  Created by Pradyumna Bharadwaj on 09/11/2026.
//

import SwiftUI

enum SettingsKey {
    static let useFolders = "menu.useFolders"
    static let hasSeenOnboarding = "onboarding.seen"
}

@main
struct RandomiserApp: App {
    var body: some Scene {
        WindowGroup {
            MenuView()
        }
        .defaultSize(width: 820, height: 640)
        .commands { ViewMenuCommands() }
    }
}

/// Extra items in the View menu.
struct ViewMenuCommands: Commands {
    @AppStorage(SettingsKey.useFolders) private var useFolders = true
    @AppStorage(SettingsKey.hasSeenOnboarding) private var hasSeenOnboarding = false

    var body: some Commands {
        CommandGroup(after: .toolbar) {
            Button(useFolders ? "Use Cards" : "Use Folders") { useFolders.toggle() }
            Button("Replay Onboarding") { hasSeenOnboarding = false }
            Divider()
        }
    }
}
