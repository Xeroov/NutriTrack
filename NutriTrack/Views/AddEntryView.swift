//
//  AddEntryView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct AddEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @Query private var foods: [Food]
    
    @State private var selectedFood: Food?
    @State private var quantity = ""
    
    var body: some View {
        NavigationStack {
            Form {
                
                Picker("Aliment", selection: $selectedFood) {
                    ForEach(foods) { food in
                        Text(food.name).tag(Optional(food))
                    }
                }
                
                TextField("Quantité", text: $quantity)
                    .keyboardType(.decimalPad)
                
                if let food = selectedFood,
                   let qty = Double(quantity) {
                    
                    Text("Calories : \(Int(qty * food.kcalPerUnit)) kcal")
                        .foregroundColor(.green)
                }
            }
            .navigationTitle("Ajouter")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Valider") {
                        addEntry()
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
    
    func addEntry() {
        guard let food = selectedFood,
              let qty = Double(quantity) else { return }
        
        let entry = FoodEntry(
            food: food,
            quantity: qty
        )
        
        context.insert(entry)
        dismiss()
    }
}
