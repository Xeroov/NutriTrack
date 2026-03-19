//
//  WeeklyEvent.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//

import Foundation
import SwiftData

enum EventType: String, CaseIterable, Codable {
    case course = "Cours"
    case workout = "Sport"
    case meal = "Repas"
}

@Model
class WeeklyEvent {
    var type: EventType
    var startDate: Date
    var endDate: Date
    
    // Champs communs
    var title: String
    
    // Cours
    var subject: String
    
    // Sport
    var workoutTitle: String
    var workoutExercises: String
    
    // Repas
    var mealName: String
    var mealIngredients: String
    var favoriteRecipeName: String
    
    init(
        type: EventType,
        startDate: Date,
        endDate: Date,
        title: String = "",
        subject: String = "",
        workoutTitle: String = "",
        workoutExercises: String = "",
        mealName: String = "",
        mealIngredients: String = "",
        favoriteRecipeName: String = ""
    ) {
        self.type = type
        self.startDate = startDate
        self.endDate = endDate
        self.title = title
        self.subject = subject
        self.workoutTitle = workoutTitle
        self.workoutExercises = workoutExercises
        self.mealName = mealName
        self.mealIngredients = mealIngredients
        self.favoriteRecipeName = favoriteRecipeName
    }
}
