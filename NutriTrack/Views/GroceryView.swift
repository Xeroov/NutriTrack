//
//  GroceryView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct GroceryView: View {
    enum GrocerySection: String, CaseIterable {
        case groceries = "Courses"
        case recipes = "Recettes"
    }
    
    @State private var selectedSection: GrocerySection = .groceries
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color.yellow.opacity(0.85),
                        Color.orange.opacity(0.72)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 14) {
                    Picker("Section", selection: $selectedSection) {
                        ForEach(GrocerySection.allCases, id: \.self) { section in
                            Text(section.rawValue).tag(section)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    if selectedSection == .groceries {
                        GroceryItemsSectionView()
                    } else {
                        RecipeListView()
                    }
                }
                .padding(.bottom, 12)
            }
            .navigationTitle("Courses")
        }
    }
}
