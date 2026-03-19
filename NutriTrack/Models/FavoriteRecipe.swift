//
//  FavoriteRecipe.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import Foundation
import SwiftData

@Model
class FavoriteRecipe {
    var name: String
    var ingredientsText: String
    
    init(name: String, ingredientsText: String) {
        self.name = name
        self.ingredientsText = ingredientsText
    }
}
