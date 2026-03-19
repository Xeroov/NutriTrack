//
//  Food.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import Foundation
import SwiftData

enum UnitType: String, CaseIterable, Codable {
    case piece = "Pièce"
    case gram = "Gramme"
    case milliliter = "Millilitre"
}

@Model
class Food {
    var name: String
    var unit: UnitType
    var kcalPerUnit: Double
    
    init(name: String, unit: UnitType, kcalPerUnit: Double) {
        self.name = name
        self.unit = unit
        self.kcalPerUnit = kcalPerUnit
    }
}
