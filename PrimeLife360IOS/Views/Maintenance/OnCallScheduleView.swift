//
//  OnCallScheduleView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI
import SwiftData

struct OnCallScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var onCallSchedules: [OnCallSchedule]
    @State private var showingEditSchedule = false
    
    private var personOnCallToday: String? {
        OnCallService.shared.getPersonOnCallToday(context: modelContext)
    }
    
    private var todayDayOfWeek: DayOfWeek {
        let today = Calendar.current.component(.weekday, from: Date())
        return DayOfWeek.allCases.first { $0.weekdayNumber == today } ?? .monday
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background with subtle gradient
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemGray6).opacity(0.2),
                        Color(.systemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 24) {
                        // Today's On-Call Header
                        todayOnCallSection
                        
                        // Weekly Schedule
                        weeklyScheduleSection
                        
                        // Schedule Management
                        scheduleManagementSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("On-Call Schedule")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditSchedule = true
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
                }
            }
            .sheet(isPresented: $showingEditSchedule) {
                EditOnCallScheduleView()
            }
        }
    }
    
    // MARK: - View Sections
    
    private var todayOnCallSection: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Today's On-Call")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primary, .primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("Current maintenance person on duty")
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "person.fill")
                        .font(.system(.title, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            
            if let personOnCall = personOnCallToday {
                OnCallPersonCard(
                    name: personOnCall,
                    day: todayDayOfWeek,
                    isToday: true
                )
            } else {
                NoOnCallCard()
            }
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
    
    private var weeklyScheduleSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Weekly Schedule")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "calendar")
                    .font(.system(.title2, weight: .medium))
                    .foregroundColor(.blue)
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(DayOfWeek.allCases, id: \.self) { day in
                    let personOnCall = OnCallService.shared.getPersonOnCallForDay(day, context: modelContext)
                    
                    OnCallDayCard(
                        day: day,
                        personOnCall: personOnCall,
                        isToday: day == todayDayOfWeek
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var scheduleManagementSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Schedule Management")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "gearshape.fill")
                    .font(.system(.title2, weight: .medium))
                    .foregroundColor(.orange)
            }
            
            VStack(spacing: 16) {
                Button(action: { showingEditSchedule = true }) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.orange.opacity(0.1), .red.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 50, height: 50)
                            
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(.title2, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.orange, .red],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Edit Schedule")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Text("Modify on-call assignments for each day")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(.body, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.quaternary.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(.orange.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(.plain)
                
                Button(action: refreshSchedule) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.green.opacity(0.1), .blue.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 50, height: 50)
                            
                            Image(systemName: "arrow.clockwise.circle.fill")
                                .font(.system(.title2, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, .blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Refresh Schedule")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Text("Reload and verify current assignments")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(.body, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.quaternary.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(.green.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    // MARK: - Actions
    
    private func refreshSchedule() {
        // Force refresh by updating the model context
        do {
            try modelContext.save()
            print("✅ On-call schedule refreshed")
        } catch {
            print("❌ Failed to refresh schedule: \(error)")
        }
    }
}

// MARK: - Supporting Views

struct OnCallPersonCard: View {
    let name: String
    let day: DayOfWeek
    let isToday: Bool
    
    private var circleGradient: LinearGradient {
        LinearGradient(
            colors: isToday ? [.blue.opacity(0.1), .purple.opacity(0.1)] : [.gray.opacity(0.1)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var iconGradient: LinearGradient {
        LinearGradient(
            colors: isToday ? [.blue, .purple] : [.gray],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var body: some View {
        HStack(spacing: 16) {
            personIconView
            
            personInfoView
            
            Spacer()
        }
        .padding(20)
        .background(backgroundView)
    }
    
    private var personIconView: some View {
        ZStack {
            Circle()
                .fill(circleGradient)
                .frame(width: 60, height: 60)
            
            Image(systemName: "person.fill")
                .font(.system(.title2, weight: .semibold))
                .foregroundStyle(iconGradient)
        }
    }
    
    private var personInfoView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundColor(.primary)
            
            dayInfoView
        }
    }
    
    private var dayInfoView: some View {
        HStack(spacing: 8) {
            Image(systemName: day.icon)
                .font(.system(.caption, weight: .medium))
                .foregroundColor(day.color)
            
            Text(day.rawValue)
                .font(.system(.body, design: .rounded, weight: .medium))
                .foregroundColor(.secondary)
            
            if isToday {
                Text("• TODAY")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundColor(.blue)
            }
        }
    }
    
    private var backgroundView: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(backgroundFill)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(strokeColor, lineWidth: 1)
            )
    }
    
    private var backgroundFill: Color {
        isToday ? Color.blue.opacity(0.05) : Color(.systemGray6).opacity(0.2)
    }
    
    private var strokeColor: Color {
        isToday ? Color.blue.opacity(0.3) : Color.gray.opacity(0.3)
    }
}

struct NoOnCallCard: View {
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(.red.opacity(0.1))
                    .frame(width: 60, height: 60)
                
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(.title2, weight: .semibold))
                    .foregroundColor(.red)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("No One On Call")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(.red)
                
                Text("No maintenance person assigned for today")
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.red.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.red.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct OnCallDayCard: View {
    let day: DayOfWeek
    let personOnCall: String?
    let isToday: Bool
    
    private var backgroundFill: Color {
        isToday ? Color.blue.opacity(0.05) : Color(.systemGray6).opacity(0.2)
    }
    
    private var strokeColor: Color {
        isToday ? Color.blue.opacity(0.3) : Color.gray.opacity(0.3)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: day.icon)
                    .font(.system(.title3, weight: .semibold))
                    .foregroundColor(day.color)
                
                Text(day.rawValue)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                if isToday {
                    Circle()
                        .fill(.blue)
                        .frame(width: 8, height: 8)
                }
            }
            
            if let person = personOnCall {
                Text(person)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            } else {
                Text("Unassigned")
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.red)
                    .lineLimit(1)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(backgroundFill)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(strokeColor, lineWidth: 1)
                )
        )
    }
}

struct EditOnCallScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var onCallSchedules: [OnCallSchedule]
    
    @State private var editedSchedules: [DayOfWeek: String] = [:]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(DayOfWeek.allCases, id: \.self) { day in
                    HStack {
                        Image(systemName: day.icon)
                            .foregroundColor(day.color)
                            .frame(width: 30)
                        
                        Text(day.rawValue)
                            .font(.system(.body, design: .rounded, weight: .medium))
                        
                        Spacer()
                        
                        TextField("Person on call", text: Binding(
                            get: { editedSchedules[day] ?? getCurrentPersonForDay(day) ?? "" },
                            set: { editedSchedules[day] = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 150)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Edit Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveSchedule()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            loadCurrentSchedule()
        }
    }
    
    private func getCurrentPersonForDay(_ day: DayOfWeek) -> String? {
        return onCallSchedules.first { $0.dayOfWeek == day && $0.isActive }?.maintenancePerson
    }
    
    private func loadCurrentSchedule() {
        for day in DayOfWeek.allCases {
            if let person = getCurrentPersonForDay(day) {
                editedSchedules[day] = person
            }
        }
    }
    
    private func saveSchedule() {
        for (day, person) in editedSchedules {
            if !person.isEmpty {
                // Find existing schedule for this day
                if let existingSchedule = onCallSchedules.first(where: { $0.dayOfWeek == day }) {
                    existingSchedule.maintenancePerson = person
                    existingSchedule.updatedAt = Date()
                } else {
                    // Create new schedule
                    let newSchedule = OnCallSchedule(maintenancePerson: person, dayOfWeek: day)
                    modelContext.insert(newSchedule)
                }
            }
        }
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("❌ Failed to save schedule: \(error)")
        }
    }
}

#Preview {
    OnCallScheduleView()
        .modelContainer(for: [OnCallSchedule.self], inMemory: true)
}
