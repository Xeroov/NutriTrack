//
//  AddWeeklyEventView.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//

import SwiftUI
import SwiftData

struct AddWeeklyEventView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    let defaultDate: Date
    
    @Query(sort: \FavoriteRecipe.name) private var recipes: [FavoriteRecipe]
    @Query(sort: \GroceryItem.name) private var groceryItems: [GroceryItem]
    
    @State private var type: EventType = .course
    @State private var startDate: Date
    @State private var endDate: Date
    
    @State private var title = ""
    @State private var subject = ""
    
    @State private var workoutTitle = ""
    @State private var workoutExercises = ""
    
    @State private var mealName = ""
    @State private var mealIngredients = ""
    @State private var selectedRecipe: FavoriteRecipe?
    @State private var saveAsFavorite = false
    
    init(defaultDate: Date) {
        self.defaultDate = defaultDate
        
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "fr_FR")
        calendar.timeZone = TimeZone(identifier: "Europe/Paris")!
        calendar.firstWeekday = 2
        
        let start = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: defaultDate) ?? defaultDate
        let end = calendar.date(byAdding: .hour, value: 1, to: start) ?? start
        
        _startDate = State(initialValue: start)
        _endDate = State(initialValue: end)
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
            .navigationTitle("Nouvel événement")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") {
                        addEvent()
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
    
    func addEvent() {
        guard endDate > startDate else { return }
        
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSubject = subject.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedWorkoutTitle = workoutTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedWorkoutExercises = workoutExercises.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMealName = mealName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMealIngredients = mealIngredients.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let event = WeeklyEvent(
            type: type,
            startDate: startDate,
            endDate: endDate,
            title: trimmedTitle,
            subject: trimmedSubject,
            workoutTitle: trimmedWorkoutTitle,
            workoutExercises: trimmedWorkoutExercises,
            mealName: trimmedMealName,
            mealIngredients: trimmedMealIngredients,
            favoriteRecipeName: selectedRecipe?.name ?? ""
        )
        
        context.insert(event)
        
        if type == .meal {
            addMealIngredientsToGroceries(from: trimmedMealIngredients)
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
