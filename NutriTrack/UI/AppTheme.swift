//
//  AppTheme.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import SwiftUI

enum AppTheme {
    static let caloriesGradient = LinearGradient(
        colors: [
            Color.orange.opacity(0.9),
            Color.red.opacity(0.8)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let proteinsGradient = LinearGradient(
        colors: [
            Color.blue.opacity(0.9),
            Color.cyan.opacity(0.8)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let groceryGradient = LinearGradient(
        colors: [
            Color.yellow.opacity(0.85),
            Color.orange.opacity(0.75)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let planningGradient = LinearGradient(
        colors: [
            Color.purple.opacity(0.85),
            Color.indigo.opacity(0.8)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let softBackground = LinearGradient(
        colors: [
            Color(.systemGroupedBackground),
            Color(.secondarySystemGroupedBackground)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}
