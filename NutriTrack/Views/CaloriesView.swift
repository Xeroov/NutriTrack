//
//  CaloriesView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI
import SwiftData

struct CaloriesView: View {
    @Environment(\.modelContext) private var context
    
    @Query private var calorieEntries: [FoodEntry]
    @Query private var proteinEntries: [ProteinEntry]
    @Query private var profiles: [UserProfile]
    
    @State private var showAddCalorieEntry = false
    @State private var showAddProteinEntry = false
    @State private var selectedCalorieEntry: FoodEntry?
    @State private var selectedProteinEntry: ProteinEntry?
    @State private var showEditWeight = false
    
    var profile: UserProfile {
        if let existingProfile = profiles.first {
            return existingProfile
        } else {
            let newProfile = UserProfile(weight: 70)
            context.insert(newProfile)
            return newProfile
        }
    }
    
    var todayCalorieEntries: [FoodEntry] {
        let calendar = Calendar.current
        return calorieEntries.filter {
            calendar.isDateInToday($0.date)
        }
        .sorted { $0.date > $1.date }
    }
    
    var todayProteinEntries: [ProteinEntry] {
        let calendar = Calendar.current
        return proteinEntries.filter {
            calendar.isDateInToday($0.date)
        }
        .sorted { $0.date > $1.date }
    }
    
    var totalCalories: Double {
        todayCalorieEntries.reduce(0) { $0 + $1.totalCalories }
    }
    
    var totalProteins: Double {
        todayProteinEntries.reduce(0) { $0 + $1.proteinAmount }
    }
    
    var maintenanceCalories: Double {
        profile.maintenanceCalories
    }
    
    var surplusGoalCalories: Double {
        profile.surplusCaloriesGoal
    }
    
    var proteinGoal: Double {
        profile.proteinGoal
    }
    
    var calorieProgressValue: Double {
        min(totalCalories / max(surplusGoalCalories, 1), 1.0)
    }
    
    var proteinProgressValue: Double {
        min(totalProteins / max(proteinGoal, 1), 1.0)
    }
    
    var calorieStatusText: String {
        if totalCalories < maintenanceCalories {
            let remaining = Int(maintenanceCalories - totalCalories)
            return "Il te manque \(remaining) kcal pour atteindre ton maintien."
        }
        
        if totalCalories < surplusGoalCalories {
            let remaining = Int(surplusGoalCalories - totalCalories)
            return "Encore \(remaining) kcal pour atteindre ton objectif."
        }
        
        let extra = Int(totalCalories - surplusGoalCalories)
        return "Tu as dépassé ton objectif de \(extra) kcal."
    }
    
    var calorieStatusColor: Color {
        if totalCalories < maintenanceCalories {
            return .red
        }
        
        if totalCalories < surplusGoalCalories {
            return .green
        }
        
        return .orange
    }
    
    var proteinStatusText: String {
        if totalProteins < proteinGoal {
            let remaining = Int(proteinGoal - totalProteins)
            return "Il te manque \(remaining) g de protéines."
        }
        
        let extra = Int(totalProteins - proteinGoal)
        
        if extra == 0 {
            return "Objectif protéines atteint."
        }
        
        return "Tu dépasses l’objectif de \(extra) g."
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.softBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 18) {
                        calorieCard
                        proteinCard
                        calorieEntriesSection
                        proteinEntriesSection
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Calories")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showAddProteinEntry = true
                    } label: {
                        Image(systemName: "plus.circle")
                            .font(.title3)
                    }
                    
                    Button {
                        showAddCalorieEntry = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showAddCalorieEntry) {
                AddEntryView()
            }
            .sheet(isPresented: $showAddProteinEntry) {
                AddProteinEntryView()
            }
            .sheet(item: $selectedCalorieEntry) { entry in
                EditEntryView(entry: entry)
            }
            .sheet(item: $selectedProteinEntry) { entry in
                EditProteinEntryView(entry: entry)
            }
            .sheet(isPresented: $showEditWeight) {
                EditWeightView(profile: profile)
            }
        }
    }
    
    var calorieCard: some View {
        Button {
            showEditWeight = true
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(AppTheme.caloriesGradient)
                
                VStack(spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Calories aujourd’hui")
                                .font(.headline)
                                .foregroundStyle(.white.opacity(0.92))
                            
                            Text("\(Int(totalCalories)) kcal")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "flame.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(.white)
                    }
                    
                    VStack(spacing: 8) {
                        ProgressView(value: calorieProgressValue)
                            .tint(.white)
                            .scaleEffect(x: 1, y: 2.2, anchor: .center)
                        
                        HStack {
                            Text("Poids : \(profile.weight, specifier: "%.1f") kg")
                            Spacer()
                            Text("Maintien : \(Int(maintenanceCalories))")
                            Spacer()
                            Text("Objectif : \(Int(surplusGoalCalories))")
                        }
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.95))
                    }
                    
                    Text(calorieStatusText)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(20)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 210)
            .padding(.horizontal)
            .shadow(color: .orange.opacity(0.28), radius: 18, x: 0, y: 10)
        }
        .buttonStyle(.plain)
    }
    
    var proteinCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(AppTheme.proteinsGradient)
            
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Protéines aujourd’hui")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.92))
                        
                        Text("\(totalProteins, specifier: "%.1f") g")
                            .font(.title.weight(.bold))
                            .foregroundStyle(.white)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "dumbbell.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                
                ProgressView(value: proteinProgressValue)
                    .tint(.white)
                    .scaleEffect(x: 1, y: 1.8, anchor: .center)
                
                HStack {
                    Text("Objectif : \(proteinGoal, specifier: "%.1f") g")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.95))
                    
                    Spacer()
                    
                    Button("Ajouter") {
                        showAddProteinEntry = true
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                }
                
                Text(proteinStatusText)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
        }
        .frame(height: 165)
        .padding(.horizontal)
        .shadow(color: .blue.opacity(0.22), radius: 14, x: 0, y: 8)
    }
    
    var calorieEntriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Calories du jour", systemImage: "fork.knife")
                .font(.headline)
                .foregroundStyle(.orange)
                .padding(.horizontal)
            
            if todayCalorieEntries.isEmpty {
                GlassCard {
                    Text("Aucune entrée calorie aujourd’hui")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)
            } else {
                List {
                    ForEach(todayCalorieEntries) { entry in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(entry.food.name)
                                    .font(.headline)
                                
                                Spacer()
                                
                                Text("\(Int(entry.totalCalories)) kcal")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.orange)
                            }
                            
                            Text("\(entry.quantity, specifier: "%.1f") \(entry.food.unit.rawValue)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedCalorieEntry = entry
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                context.delete(entry)
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .frame(height: uniformListHeight(for: todayCalorieEntries.count))
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .listStyle(.plain)
                .padding(.horizontal, 8)
            }
        }
    }
    
    var proteinEntriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Protéines du jour", systemImage: "dumbbell.fill")
                .font(.headline)
                .foregroundStyle(.blue)
                .padding(.horizontal)
            
            if todayProteinEntries.isEmpty {
                GlassCard {
                    Text("Aucune entrée protéine aujourd’hui")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)
            } else {
                List {
                    ForEach(todayProteinEntries) { entry in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(entry.name)
                                    .font(.headline)
                                
                                Spacer()
                                
                                Text("\(entry.proteinAmount, specifier: "%.1f") g")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedProteinEntry = entry
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                context.delete(entry)
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .frame(height: uniformListHeight(for: todayProteinEntries.count))
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .listStyle(.plain)
                .padding(.horizontal, 8)
            }
        }
    }
    
    func uniformListHeight(for count: Int) -> CGFloat {
        let rowHeight: CGFloat = 78
        let visibleRows = min(max(count, 1), 4)
        return CGFloat(visibleRows) * rowHeight
    }
}
