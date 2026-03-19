//
//  FoodEntry.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import Foundation
import SwiftData

@Model
class FoodEntry {
    var food: Food
    var quantity: Double
    var date: Date
    
    init(food: Food, quantity: Double, date: Date = .now) {
        self.food = food
        self.quantity = quantity
        self.date = date
    }
    
    var totalCalories: Double {
        quantity * food.kcalPerUnit
    }
}
