//
//  GroceryItemsSectionView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct GroceryItemsSectionView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \GroceryItem.name) private var items: [GroceryItem]
    
    @State private var newItem = ""
    @State private var selectedItem: GroceryItem?
    
    var body: some View {
        VStack(spacing: 14) {
            addBar
            
            if items.isEmpty {
                Spacer()
                GlassCard {
                    VStack(spacing: 12) {
                        Image(systemName: "cart.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(.green)
                        
                        Text("Aucune course")
                            .font(.headline)
                        
                        Text("Ajoute des éléments pour préparer ta semaine.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .padding(.horizontal)
                Spacer()
            } else {
                List {
                    ForEach(items) { item in
                        HStack(spacing: 14) {
                            Button {
                                item.isChecked.toggle()
                            } label: {
                                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(item.isChecked ? .green : .black)
                            }
                            .buttonStyle(.plain)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .strikethrough(item.isChecked)
                                
                                Text(item.isChecked ? "Déjà pris" : "À acheter")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedItem = item
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                context.delete(item)
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .listStyle(.plain)
                .padding(.horizontal, 8)
            }
        }
        .sheet(item: $selectedItem) { item in
            EditGroceryItemView(item: item)
        }
    }
    
    var addBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "cart.badge.plus")
                    .foregroundStyle(.secondary)
                
                TextField("Ajouter un élément...", text: $newItem)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            
            Button {
                addItem()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.22))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "plus")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
            }
            .disabled(newItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(newItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
        }
        .padding(.horizontal)
        .padding(.top, 6)
    }
    
    func addItem() {
        let trimmedName = newItem.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let item = GroceryItem(name: trimmedName)
        context.insert(item)
        newItem = ""
    }
}
