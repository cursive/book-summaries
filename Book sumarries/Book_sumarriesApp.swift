//
//  Book_sumarriesApp.swift
//  Book sumarries
//
//  Created by Verk on 8/9/25.
//
//  EPUB Reader App - Phase 1
//  Features:
//  • Local EPUB file scanning from iCloud Drive folder
//  • Reading progress tracking with SwiftData
//  • AI-powered summaries using Google Gemini API
//  • Customizable reading themes and typography
//  • VoiceOver accessibility support
//

import SwiftUI
import SwiftData

@main
struct Book_sumarriesApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Book.self,
            Summary.self,
            AppSettings.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(sharedModelContainer)
    }
}
