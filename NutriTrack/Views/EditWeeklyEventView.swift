//
//  EditWeeklyEventView.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import SwiftUI
import SwiftData

struct EditWeeklyEventView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    let event: WeeklyEvent
    
    @Query(sort: \FavoriteRecipe.name) private var recipes: [FavoriteRecipe]
    @Query(sort: \GroceryItem.name) private var groceryItems: [GroceryItem]
    
    @State private var type: EventType
    @State private var startDate: Date
    @State private var endDate: Date
    
    @State private var title: String
    @State private var subject: String
    
    @State private var workoutTitle: String
    @State private var workoutExercises: String
    
    @State private var mealName: String
    @State private var mealIngredients: String
    @State private var selectedRecipe: FavoriteRecipe?
    @State private var saveAsFavorite = false
    
    init(event: WeeklyEvent) {
        self.event = event
        
        _type = State(initialValue: event.type)
        _startDate = State(initialValue: event.startDate)
        _endDate = State(initialValue: event.endDate)
        _title = State(initialValue: event.title)
        _subject = State(initialValue: event.subject)
        _workoutTitle = State(initialValue: event.workoutTitle)
        _workoutExercises = State(initialValue: event.workoutExercises)
        _mealName = State(initialValue: event.mealName)
        _mealIngredients = State(initialValue: event.mealIngredients)
        _selectedRecipe = State(initialValue: nil)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(EventType.allCases, id: \.self) { eventType in
                        Text(eventType.rawValue).tag(eventType)
                    }
                }
                
                DatePicker("Début", selection: $startDate, displayedComponents: [.date, .hourAndMinute])
                DatePicker("Fin", selection: $endDate, displayedComponents: [.date, .hourAndMinute])
                
                switch type {
                case .course:
                    Section("Cours") {
                        TextField("Titre", text: $title)
                        TextField("Matière", text: $subject)
                    }
                    
                case .workout:
                    Section("Séance de sport") {
                        TextField("Titre de la séance", text: $workoutTitle)
                        
                        TextEditor(text: $workoutExercises)
                            .frame(minHeight: 140)
                    }
                    
                case .meal:
                    Section("Repas") {
                        if !recipes.isEmpty {
                            Picker("Recette favorite", selection: $selectedRecipe) {
                                Text("Aucune").tag(Optional<FavoriteRecipe>.none)
                                ForEach(recipes) { recipe in
                                    Text(recipe.name).tag(Optional(recipe))
                                }
                            }
                            .onChange(of: selectedRecipe) { _, newRecipe in
                                guard let recipe = newRecipe else { return }
                                mealName = recipe.name
                                mealIngredients = recipe.ingredientsText
                            }
                        }
                        
                        TextField("Nom du repas", text: $mealName)
                        
                        TextEditor(text: $mealIngredients)
                            .frame(minHeight: 140)
                        
                        Toggle("Ajouter aux recettes favorites", isOn: $saveAsFavorite)
                    }
                }
            }
            .environment(\.locale, Locale(identifier: "fr_FR"))
            .environment(\.timeZone, TimeZone(identifier: "Europe/Paris")!)
            .navigationTitle("Modifier événement")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        saveEvent()
                    }
                }
                
                ToolbarItem(placement: .destructiveAction) {
                    Button("Supprimer") {
                        context.delete(event)
                        dismiss()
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
    
    func saveEvent() {
        guard endDate > startDate else { return }
        
        let previousType = event.type
        let previousMealIngredients = event.mealIngredients
        
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSubject = subject.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedWorkoutTitle = workoutTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedWorkoutExercises = workoutExercises.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMealName = mealName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMealIngredients = mealIngredients.trimmingCharacters(in: .whitespacesAndNewlines)
        
        event.type = type
        event.startDate = startDate
        event.endDate = endDate
        event.title = trimmedTitle
        event.subject = trimmedSubject
        event.workoutTitle = trimmedWorkoutTitle
        event.workoutExercises = trimmedWorkoutExercises
        event.mealName = trimmedMealName
        event.mealIngredients = trimmedMealIngredients
        event.favoriteRecipeName = selectedRecipe?.name ?? ""
        
        if type == .meal {
            let ingredientsChanged = previousType != .meal || previousMealIngredients != trimmedMealIngredients
            if ingredientsChanged {
                addMealIngredientsToGroceries(from: trimmedMealIngredients)
            }
        }
        
        if type == .meal && saveAsFavorite {
            if !trimmedMealName.isEmpty {
                let recipeAlreadyExists = recipes.contains {
                    $0.name.lowercased() == trimmedMealName.lowercased()
                }
                
                if !recipeAlreadyExists {
                    let newRecipe = FavoriteRecipe(
                        name: trimmedMealName,
                        ingredientsText: trimmedMealIngredients
                    )
                    context.insert(newRecipe)
                }
            }
        }
        
        dismiss()
    }
    
    func addMealIngredientsToGroceries(from ingredientsText: String) {
        let parsedIngredients = IngredientHelper.parseIngredients(from: ingredientsText)
        
        for ingredient in parsedIngredients {
            let alreadyExists = groceryItems.contains {
                $0.name.lowercased() == ingredient.lowercased()
            }
            
            if !alreadyExists {
                let groceryItem = GroceryItem(name: ingredient)
                context.insert(groceryItem)
            }
        }
    }
}
