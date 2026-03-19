//
//  WeekPlannerView.swift
//  NutriTrack
//
//  Created by user287858 on 3/19/26.
//

import SwiftUI
import SwiftData

struct WeekPlannerView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \WeeklyEvent.startDate) private var events: [WeeklyEvent]
    
    @State private var selectedDate = Date()
    @State private var showAddEvent = false
    @State private var selectedEvent: WeeklyEvent?
    
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "fr_FR")
        cal.timeZone = TimeZone(identifier: "Europe/Paris")!
        cal.firstWeekday = 2
        return cal
    }
    
    var weekDays: [Date] {
        let reference = calendar.startOfDay(for: selectedDate)
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: reference) else { return [] }
        
        return (0..<7).compactMap {
            calendar.date(byAdding: .day, value: $0, to: interval.start)
        }
    }
    
    func events(for day: Date) -> [WeeklyEvent] {
        events
            .filter { calendar.isDate($0.startDate, inSameDayAs: day) }
            .sorted { $0.startDate < $1.startDate }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.planningGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        weekHeader
                        
                        ForEach(weekDays, id: \.self) { day in
                            daySection(for: day)
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Planning")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddEvent = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showAddEvent) {
                AddWeeklyEventView(defaultDate: selectedDate)
            }
            .sheet(item: $selectedEvent) { event in
                EditWeeklyEventView(event: event)
            }
        }
    }
    
    var weekHeader: some View {
        HStack {
            Button {
                changeWeek(-1)
            } label: {
                Image(systemName: "chevron.left")
            }
            
            Spacer()
            
            Text(weekTitle)
                .font(.headline)
            
            Spacer()
            
            Button {
                changeWeek(1)
            } label: {
                Image(systemName: "chevron.right")
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal)
        .padding(.top, 10)
    }
    
    var weekTitle: String {
        guard let first = weekDays.first,
              let last = weekDays.last else { return "" }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "d MMM"
        
        return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
    }
    
    func changeWeek(_ value: Int) {
        if let newDate = calendar.date(byAdding: .day, value: value * 7, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    func daySection(for day: Date) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(dayTitle(day))
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal)
            
            let dayEvents = events(for: day)
            
            if dayEvents.isEmpty {
                GlassCard {
                    Text("Aucun événement")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)
            } else {
                List {
                    ForEach(dayEvents) { event in
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(eventTitle(event))
                                    .font(.headline)
                                
                                Text(timeRange(event))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                if let subtitle = eventSubtitle(event), !subtitle.isEmpty {
                                    Text(subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            Text(event.type.rawValue)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(brightBadgeColor(for: event.type))
                                .clipShape(Capsule())
                                .foregroundStyle(.white)
                                .shadow(color: brightBadgeColor(for: event.type).opacity(0.35), radius: 8, x: 0, y: 4)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.08))
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedEvent = event
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                context.delete(event)
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .frame(height: dayListHeight(for: dayEvents.count))
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .listStyle(.plain)
                .padding(.horizontal, 8)
            }
        }
    }
    
    func dayListHeight(for count: Int) -> CGFloat {
        CGFloat(max(count, 1)) * 108
    }
    
    func dayTitle(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "EEEE d MMMM"
        
        let text = formatter.string(from: date)
        return text.prefix(1).uppercased() + text.dropFirst()
    }
    
    func eventTitle(_ event: WeeklyEvent) -> String {
        switch event.type {
        case .course: return event.title.isEmpty ? "Cours" : event.title
        case .workout: return event.workoutTitle.isEmpty ? "Sport" : event.workoutTitle
        case .meal: return event.mealName.isEmpty ? "Repas" : event.mealName
        }
    }
    
    func eventSubtitle(_ event: WeeklyEvent) -> String? {
        switch event.type {
        case .course: return event.subject
        case .workout: return event.workoutExercises
        case .meal: return event.mealIngredients
        }
    }
    
    func timeRange(_ event: WeeklyEvent) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.timeZone = TimeZone(identifier: "Europe/Paris")
        f.dateFormat = "HH:mm"
        return "\(f.string(from: event.startDate)) - \(f.string(from: event.endDate))"
    }
    
    func brightBadgeColor(for type: EventType) -> Color {
        switch type {
        case .course:
            return Color.blue
        case .workout:
            return Color.green
        case .meal:
            return Color.orange
        }
    }
}
