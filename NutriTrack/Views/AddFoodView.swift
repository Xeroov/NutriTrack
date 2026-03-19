import SwiftUI
import SwiftData

struct AddFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var name = ""
    @State private var kcal = ""
    @State private var unit: UnitType = .piece
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $name)
                
                TextField("Calories par unité", text: $kcal)
                    .keyboardType(.decimalPad)
                
                Picker("Unité", selection: $unit) {
                    ForEach(UnitType.allCases, id: \.self) { unit in
                        Text(unit.rawValue)
                    }
                }
            }
            .navigationTitle("Nouvel aliment")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") {
                        addFood()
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
    
    func addFood() {
        guard let kcalValue = Double(kcal) else { return }
        
        let food = Food(
            name: name,
            unit: unit,
            kcalPerUnit: kcalValue
        )
        
        context.insert(food)
        dismiss()
    }
}
