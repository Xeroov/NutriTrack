//
//  EditFoodView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct EditFoodView: View {
    @Environment(\.dismiss) private var dismiss
    
    let food: Food
    
    @State private var name: String
    @State private var kcal: String
    @State private var unit: UnitType
    
    init(food: Food) {
        self.food = food
        _name = State(initialValue: food.name)
        _kcal = State(initialValue: String(food.kcalPerUnit))
        _unit = State(initialValue: food.unit)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $name)
                
                TextField("Calories par unité", text: $kcal)
                    .keyboardType(.decimalPad)
                
                Picker("Unité", selection: $unit) {
                    ForEach(UnitType.allCases, id: \.self) { currentUnit in
                        Text(currentUnit.rawValue).tag(currentUnit)
                    }
                }
            }
            .navigationTitle("Modifier aliment")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        saveFood()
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
    
    func saveFood() {
        guard let kcalValue = Double(kcal) else { return }
        
        food.name = name
        food.kcalPerUnit = kcalValue
        food.unit = unit
        
        dismiss()
    }
}
