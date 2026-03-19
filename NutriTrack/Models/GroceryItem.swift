//
//  GroceryItem.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import Foundation
import SwiftData

@Model
class GroceryItem {
    var name: String
    var isChecked: Bool
    
    init(name: String, isChecked: Bool = false) {
        self.name = name
        self.isChecked = isChecked
    }
}
