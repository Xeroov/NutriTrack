//
//  ContentView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            CaloriesView()
                .tabItem {
                    Label("Calories", systemImage: "flame.fill")
                }
            
            FoodListView()
                .tabItem {
                    Label("Aliments", systemImage: "leaf.fill")
                }
            
            PlanningView()
                .tabItem {
                    Label("Planning", systemImage: "calendar.badge.clock")
                }
            
            GroceryView()
                .tabItem {
                    Label("Courses", systemImage: "cart.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}
