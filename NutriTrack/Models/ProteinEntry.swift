//
//  ProteinEntry.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//


import Foundation
import SwiftData

@Model
class ProteinEntry {
    var name: String
    var proteinAmount: Double
    var date: Date
    
    init(name: String, proteinAmount: Double, date: Date = .now) {
        self.name = name
        self.proteinAmount = proteinAmount
        self.date = date
    }
}