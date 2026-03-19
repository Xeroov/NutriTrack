//
//  RecipeListView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct RecipeListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \FavoriteRecipe.name) private var recipes: [FavoriteRecipe]
    
    @State private var showAddRecipe = false
    @State private var selectedRecipe: FavoriteRecipe?
    
    var body: some View {
        VStack {
            if recipes.isEmpty {
                Spacer()
                GlassCard {
                    VStack(spacing: 12) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(.red)
                        
                        Text("Aucune recette favorite")
                            .font(.headline)
                        
                        Text("Ajoute tes recettes préférées pour les réutiliser facilement.")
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
                    ForEach(recipes) { recipe in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color.red.opacity(0.14))
                                        .frame(width: 46, height: 46)
                                    
                                    Image(systemName: "fork.knife")
                                        .foregroundStyle(.red)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(recipe.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    
                                    Text("Recette favorite")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            if !recipe.ingredientsText.isEmpty {
                                Text(recipe.ingredientsText)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedRecipe = recipe
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                context.delete(recipe)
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
        .sheet(isPresented: $showAddRecipe) {
            AddRecipeView()
        }
        .sheet(item: $selectedRecipe) { recipe in
            EditRecipeView(recipe: recipe)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddRecipe = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                }
            }
        }
    }
}
