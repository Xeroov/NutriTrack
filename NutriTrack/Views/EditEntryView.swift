//
//  EditEntryView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct EditEntryView: View {
    @Environment(\.dismiss) private var dismiss
    
    let entry: FoodEntry
    
    @Query private var foods: [Food]
    
    @State private var selectedFood: Food?
    @State private var quantity: String
    @State private var date: Date
    
    init(entry: FoodEntry) {
        self.entry = entry
        _selectedFood = State(initialValue: entry.food)
        _quantity = State(initialValue: String(entry.quantity))
        _date = State(initialValue: entry.date)
    }
    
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
                
                DatePicker(
                    "Date",
                    selection: $date,
                    displayedComponents: [.date, .hourAndMinute]
                )
                
                if let food = selectedFood,
                   let qty = Double(quantity) {
                    Text("Calories : \(Int(qty * food.kcalPerUnit)) kcal")
                        .foregroundColor(.green)
                }
            }
            .navigationTitle("Modifier entrée")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        saveEntry()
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
    
    func saveEntry() {
        guard let food = selectedFood,
              let qty = Double(quantity) else { return }
        
        entry.food = food
        entry.quantity = qty
        entry.date = date
        
        dismiss()
    }
}
