//
//  UserProfile.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import Foundation
import SwiftData

@Model
class UserProfile {
    var weight: Double
    
    init(weight: Double = 70) {
        self.weight = weight
    }
    
    var maintenanceCalories: Double {
        weight * 2.2 * 15
    }
    
    var surplusCaloriesGoal: Double {
        maintenanceCalories + 750
    }
    
    var proteinGoal: Double {
        weight * 2
    }
}
