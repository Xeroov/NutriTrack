//
//  AddRecipeView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct AddRecipeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var name = ""
    @State private var ingredientsText = ""
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom de la recette", text: $name)
                
                Section("Ingrédients") {
                    TextEditor(text: $ingredientsText)
                        .frame(minHeight: 140)
                }
            }
            .navigationTitle("Nouvelle recette")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") {
                        addRecipe()
                    }
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    func addRecipe() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let recipe = FavoriteRecipe(
            name: trimmedName,
            ingredientsText: ingredientsText.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        context.insert(recipe)
        dismiss()
    }
}
