import SwiftUI
import SwiftData

struct FoodListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Food.name) private var foods: [Food]
    
    @State private var showAdd = false
    @State private var selectedFood: Food?
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color.green.opacity(0.85),
                        Color.mint.opacity(0.7)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if foods.isEmpty {
                    VStack {
                        Spacer()
                        GlassCard {
                            VStack(spacing: 12) {
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 36))
                                    .foregroundStyle(.green)
                                
                                Text("Aucun aliment")
                                    .font(.headline)
                                
                                Text("Ajoute tes aliments personnalisés pour commencer.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                        .padding(.horizontal)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(foods) { food in
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white.opacity(0.18))
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: iconName(for: food.unit))
                                        .font(.title3)
                                        .foregroundStyle(.white)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(food.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    
                                    Text("\(food.kcalPerUnit, specifier: "%.1f") kcal / \(food.unit.rawValue)")
                                        .font(.subheadline)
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
                                selectedFood = food
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    context.delete(food)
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
            .navigationTitle("Aliments")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddFoodView()
            }
            .sheet(item: $selectedFood) { food in
                EditFoodView(food: food)
            }
        }
    }
    
    func iconName(for unit: UnitType) -> String {
        switch unit {
        case .piece:
            return "circle.hexagongrid.fill"
        case .gram:
            return "scalemass.fill"
        case .milliliter:
            return "drop.fill"
        }
    }
}
