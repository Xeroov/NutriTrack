//
//  EditProteinEntryView.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import SwiftUI
import SwiftData

struct EditProteinEntryView: View {
    @Environment(\.dismiss) private var dismiss
    
    let entry: ProteinEntry
    
    @State private var name: String
    @State private var proteinText: String
    
    init(entry: ProteinEntry) {
        self.entry = entry
        _name = State(initialValue: entry.name)
        _proteinText = State(initialValue: String(entry.proteinAmount))
    }
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $name)
                
                TextField("Grammes de protéines", text: $proteinText)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle("Modifier protéines")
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
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty,
              let proteinValue = Double(proteinText) else { return }
        
        entry.name = trimmedName
        entry.proteinAmount = proteinValue
        
        dismiss()
    }
}
