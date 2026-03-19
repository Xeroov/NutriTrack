//
//  NutriTrackApp.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

@main
struct NutriTrackApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Food.self,
            FoodEntry.self,
            GroceryItem.self,
            FavoriteRecipe.self,
            WeeklyEvent.self,
            UserProfile.self,
            ProteinEntry.self
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
