//
//  EditGroceryItemView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct EditGroceryItemView: View {
    @Environment(\.dismiss) private var dismiss
    
    let item: GroceryItem
    
    @State private var name: String
    
    init(item: GroceryItem) {
        self.item = item
        _name = State(initialValue: item.name)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom de l’article", text: $name)
            }
            .navigationTitle("Modifier course")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        saveItem()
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
    
    func saveItem() {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        item.name = name
        dismiss()
    }
}
