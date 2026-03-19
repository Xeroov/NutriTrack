//
//  PlanningView.swift
//  NutriTrack
//
//  Created by user287858 on 3/18/26.
//

import SwiftUI

struct PlanningView: View {
    var body: some View {
        NavigationStack {
            WeekPlannerView()
                .navigationTitle("Planning")
        }
    }
}
