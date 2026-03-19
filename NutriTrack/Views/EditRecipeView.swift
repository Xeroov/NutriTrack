//
//  EditRecipeView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct EditRecipeView: View {
    @Environment(\.dismiss) private var dismiss
    
    let recipe: FavoriteRecipe
    
    @State private var name: String
    @State private var ingredientsText: String
    
    init(recipe: FavoriteRecipe) {
        self.recipe = recipe
        _name = State(initialValue: recipe.name)
        _ingredientsText = State(initialValue: recipe.ingredientsText)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom de la recette", text: $name)
                
                Section("Ingrédients") {
                    TextEditor(text: $ingredientsText)
                        .frame(minHeight: 140)
                }
            }
            .navigationTitle("Modifier recette")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        saveRecipe()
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
    
    func saveRecipe() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        recipe.name = trimmedName
        recipe.ingredientsText = ingredientsText.trimmingCharacters(in: .whitespacesAndNewlines)
        dismiss()
    }
}
