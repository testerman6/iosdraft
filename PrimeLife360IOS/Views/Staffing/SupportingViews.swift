//
//  SupportingViews.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

// MARK: - Auto Schedule View
struct AutoScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var dataManager = DataManager.shared
    @Query private var shifts: [Shift]
    @Query private var staff: [Staff]
    
    @State private var selectedDateRange = Date()
    @State private var selectedDepartment: Department = .care
    @State private var isGenerating = false
    @State private var generatedShifts: [Shift] = []
    @State private var showingResults = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                if !showingResults {
                    autoScheduleForm
                } else {
                    autoScheduleResults
                }
            }
            .navigationTitle("Auto Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                if showingResults {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            saveGeneratedShifts()
                        }
                    }
                }
            }
        }
    }
    
    private var autoScheduleForm: some View {
        ScrollView {
            VStack(spacing: 24) {
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Schedule Parameters")
                        
                        ModernDatePicker(
                            title: "Start Date",
                            date: $selectedDateRange,
                            displayedComponents: .date
                        )
                        
                        ModernPicker(
                            title: "Department",
                            selection: $selectedDepartment,
                            options: Department.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        GradientButton(
                            title: "Generate Schedule",
                            icon: "wand.and.stars",
                            gradient: LinearGradient(
                                colors: [Color.purple, Color.purple.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        ) {
                            generateSchedule()
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    private var autoScheduleResults: some View {
        ScrollView {
            VStack(spacing: 16) {
                ModernCard {
                    VStack(alignment: .leading, spacing: 16) {
                        ModernSectionHeader(title: "Generated Schedule")
                        
                        Text("Found \(generatedShifts.count) optimal shift assignments")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        LazyVStack(spacing: 12) {
                            ForEach(generatedShifts) { shift in
                                GeneratedShiftCard(shift: shift)
                            }
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    private func generateSchedule() {
        isGenerating = true
        
        // Simulate auto-scheduling algorithm
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            // Generate sample shifts
            generatedShifts = generateSampleShifts()
            isGenerating = false
            showingResults = true
        }
    }
    
    private func generateSampleShifts() -> [Shift] {
        // This would contain the actual auto-scheduling logic
        return []
    }
    
    private func saveGeneratedShifts() {
        // Save shifts to SwiftData
        for shift in generatedShifts {
            modelContext.insert(shift)
        }
        
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Create Schedule View
struct CreateScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var dataManager = DataManager.shared
    
    @State private var weekStarting = Date()
    @State private var location = ""
    @State private var createdBy = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    ModernCard {
                        VStack(spacing: 16) {
                            ModernSectionHeader(title: "Schedule Details")
                            
                            ModernDatePicker(
                                title: "Week Starting",
                                date: $weekStarting,
                                displayedComponents: .date
                            )
                            
                            ModernTextField(
                                title: "Location",
                                placeholder: "Enter location",
                                text: $location
                            )
                            
                            ModernTextField(
                                title: "Created By",
                                placeholder: "Enter your name",
                                text: $createdBy
                            )
                            
                            GradientButton(
                                title: "Create Schedule",
                                icon: "plus.circle.fill"
                            ) {
                                createSchedule()
                            }
                        }
                        .padding()
                    }
                }
                .padding()
            }
            .navigationTitle("Create Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func createSchedule() {
        guard !location.isEmpty && !createdBy.isEmpty else { return }
        
        isLoading = true
        
        let schedule = Schedule(
            weekStarting: weekStarting,
            location: location,
            createdBy: createdBy
        )
        
        // Save schedule to SwiftData
        modelContext.insert(schedule)
        try? modelContext.save()
        
        isLoading = false
        dismiss()
    }
}

// MARK: - Shift Detail View
struct ShiftDetailView: View {
    let shift: Shift
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    ModernCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ModernSectionHeader(title: "Shift Details")
                            
                            VStack(alignment: .leading, spacing: 12) {
                                detailRow("Date", shift.shiftDate.formatted(date: .abbreviated, time: .omitted))
                                detailRow("Time", "\(shift.startTime.formatted(date: .omitted, time: .shortened)) - \(shift.endTime.formatted(date: .omitted, time: .shortened))")
                                detailRow("Duration", "\(Int(shift.durationHours))h \(Int((shift.durationHours.truncatingRemainder(dividingBy: 1)) * 60))m")
                                detailRow("Type", shift.shiftType.rawValue)
                                detailRow("Department", shift.department.rawValue)
                                detailRow("Location", shift.location)
                                detailRow("Status", shift.status.rawValue)
                                
                                if !shift.notes.isEmpty {
                                    detailRow("Notes", shift.notes)
                                }
                            }
                        }
                        .padding()
                    }
                    
                    if shift.isAgencyStaff {
                        ModernCard {
                            VStack(alignment: .leading, spacing: 16) {
                                ModernSectionHeader(title: "Agency Details")
                                
                                VStack(alignment: .leading, spacing: 12) {
                                    detailRow("Agency", shift.agencyName ?? "Unknown")
                                    detailRow("Hourly Rate", "£\(String(format: "%.2f", shift.hourlyRate))")
                                    detailRow("Total Cost", "£\(String(format: "%.2f", shift.totalCost))")
                                }
                            }
                            .padding()
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Shift Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
        }
    }
}

// MARK: - Training Detail View
struct TrainingDetailView: View {
    let training: TrainingRecord
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    ModernCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ModernSectionHeader(title: "Training Details")
                            
                            VStack(alignment: .leading, spacing: 12) {
                                detailRow("Training Name", training.trainingName)
                                detailRow("Provider", training.provider)
                                detailRow("Type", training.trainingType.rawValue)
                                detailRow("Status", training.status.rawValue)
                                detailRow("Start Date", training.startDate.formatted(date: .abbreviated, time: .omitted))
                                detailRow("End Date", training.endDate.formatted(date: .abbreviated, time: .omitted))
                                
                                if let score = training.score {
                                    detailRow("Score", "\(String(format: "%.1f", score))%")
                                }
                                
                                if let expiryDate = training.expiryDate {
                                    detailRow("Expiry Date", expiryDate.formatted(date: .abbreviated, time: .omitted))
                                }
                                
                                if training.isMandatory {
                                    detailRow("Mandatory", "Yes")
                                }
                                
                                if !training.notes.isEmpty {
                                    detailRow("Notes", training.notes)
                                }
                            }
                        }
                        .padding()
                    }
                }
                .padding()
            }
            .navigationTitle("Training Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
        }
    }
}

// MARK: - Shift Request View
struct ShiftRequestView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                EmptyStateView(selectedTab: .active)
            }
            .navigationTitle("Request Time Off")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Update Availability View
struct UpdateAvailabilityView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                EmptyStateView(selectedTab: .active)
            }
            .navigationTitle("Update Availability")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Shift Swap View
struct ShiftSwapView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                EmptyStateView(selectedTab: .active)
            }
            .navigationTitle("Swap Shifts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Add Training Record View
struct AddTrainingRecordView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                EmptyStateView(selectedTab: .active)
            }
            .navigationTitle("Add Training Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Schedule Training Session View
struct ScheduleTrainingSessionView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                EmptyStateView(selectedTab: .active)
            }
            .navigationTitle("Schedule Training Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Generated Shift Card
struct GeneratedShiftCard: View {
    let shift: Shift
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(shiftTypeColor(shift.shiftType))
                .frame(width: 12, height: 12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(shift.shiftType.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(shift.location)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(shift.shiftDate.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                
                Text("\(Int(shift.durationHours))h")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func shiftTypeColor(_ type: ShiftType) -> Color {
        switch type {
        case .early: return .orange
        case .late: return .blue
        case .night: return .purple
        case .longDay: return .green
        case .split: return .yellow
        case .onCall: return .red
        case .other: return .gray
        }
    }
}

#Preview {
    AutoScheduleView()
        .modelContainer(for: [Shift.self, Staff.self, Schedule.self], inMemory: true)
}
