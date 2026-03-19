//
//  EditWeightView.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import SwiftUI
import SwiftData

struct EditWeightView: View {
    @Environment(\.dismiss) private var dismiss
    
    let profile: UserProfile
    
    @State private var weightText: String
    
    init(profile: UserProfile) {
        self.profile = profile
        _weightText = State(initialValue: String(profile.weight))
    }
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Poids en kg", text: $weightText)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle("Modifier le poids")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        saveWeight()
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
    
    func saveWeight() {
        guard let newWeight = Double(weightText),
              newWeight > 0 else { return }
        
        profile.weight = newWeight
        dismiss()
    }
}