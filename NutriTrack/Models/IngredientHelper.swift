//
//  IngredientHelper.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import Foundation

enum IngredientHelper {
    static func parseIngredients(from text: String) -> [String] {
        let normalizedText = text.replacingOccurrences(of: "\n", with: ",")
        
        return normalizedText
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}