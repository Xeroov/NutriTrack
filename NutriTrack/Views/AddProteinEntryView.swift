//
//  AddProteinEntryView.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import SwiftUI
import SwiftData

struct AddProteinEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var name = ""
    @State private var proteinText = ""
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $name)
                
                TextField("Grammes de protéines", text: $proteinText)
                    .keyboardType(.decimalPad)
                
                if let proteinValue = Double(proteinText) {
                    Text("\(proteinValue, specifier: "%.1f") g de protéines")
                        .foregroundStyle(.green)
                }
            }
            .navigationTitle("Ajouter protéines")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") {
                        addProteinEntry()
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
    
    func addProteinEntry() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty,
              let proteinValue = Double(proteinText) else { return }
        
        let entry = ProteinEntry(
            name: trimmedName,
            proteinAmount: proteinValue,
            date: .now
        )
        
        context.insert(entry)
        dismiss()
    }
}
