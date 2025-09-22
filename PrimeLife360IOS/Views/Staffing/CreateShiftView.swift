//
//  CreateShiftView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct CreateShiftView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var dataManager = DataManager.shared
    
    // MARK: - Form State
    @State private var shiftDate = Date()
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var selectedShiftType: ShiftType = .early
    @State private var location = ""
    @State private var selectedDepartment: Department = .care
    @State private var notes = ""
    @State private var breakDuration = 0
    @State private var isAgencyStaff = false
    @State private var agencyName = ""
    @State private var hourlyRate = ""
    
    // MARK: - Requirements
    @State private var requiredQualifications: [String] = []
    @State private var requiredSkills: [String] = []
    @State private var selectedGenderPreference: GenderPreference = .any
    @State private var languageRequirements: [String] = []
    @State private var selectedExperienceLevel: ExperienceLevel = .entry
    @State private var specialRequirements: [String] = []
    
    // MARK: - Recurring Options
    @State private var isRecurring = false
    @State private var selectedRecurringPattern: RecurringPattern = .weekly
    @State private var recurringEndDate = Date()
    @State private var numberOfOccurrences = 1
    
    // MARK: - Template Options
    @State private var useTemplate = false
    @State private var selectedTemplate: ShiftTemplate?
    
    // MARK: - UI State
    @State private var currentStep = 0
    @State private var isLoading = false
    @State private var showingSuccessAlert = false
    @State private var errorMessage = ""
    @State private var showingErrorAlert = false
    
    private let steps = [
        "Basic Details",
        "Requirements",
        "Recurring",
        "Review & Create"
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Indicator
                progressIndicator
                
                // Form Content
                TabView(selection: $currentStep) {
                    basicDetailsStep
                        .tag(0)
                    
                    requirementsStep
                        .tag(1)
                    
                    recurringStep
                        .tag(2)
                    
                    reviewStep
                        .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Navigation Buttons
                navigationButtons
            }
            .navigationTitle("Create Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        hideKeyboard()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(Color("PrimaryGreen"))
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
        }
        .alert("Success", isPresented: $showingSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Shift has been created successfully!")
        }
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Progress Indicator
    private var progressIndicator: some View {
        VStack(spacing: 8) {
            HStack {
                ForEach(0..<steps.count, id: \.self) { index in
                    Circle()
                        .fill(index <= currentStep ? Color.blue : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                        .animation(.easeInOut(duration: 0.3), value: currentStep)
                }
            }
            
            Text(steps[currentStep])
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Basic Details Step
    private var basicDetailsStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Date and Time
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Date & Time")
                        
                        ModernDatePicker(
                            title: "Shift Date",
                            date: $shiftDate,
                            displayedComponents: .date
                        )
                        
                        HStack(spacing: 16) {
                            ModernDatePicker(
                                title: "Start Time",
                                date: $startTime,
                                displayedComponents: .hourAndMinute
                            )
                            
                            ModernDatePicker(
                                title: "End Time",
                                date: $endTime,
                                displayedComponents: .hourAndMinute
                            )
                        }
                        
                        // Duration Display
                        durationDisplay
                    }
                    .padding()
                }
                
                // Shift Details
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Shift Details")
                        
                        ModernPicker(
                            title: "Shift Type",
                            selection: $selectedShiftType,
                            options: ShiftType.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        ModernPicker(
                            title: "Department",
                            selection: $selectedDepartment,
                            options: Department.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        ModernTextField(
                            title: "Location",
                            placeholder: "Enter shift location",
                            text: $location
                        )
                        
                        ModernTextField(
                            title: "Notes",
                            placeholder: "Enter any additional notes",
                            text: $notes
                        )
                        
                        HStack {
                            Text("Break Duration (minutes)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Stepper(value: $breakDuration, in: 0...120, step: 15) {
                                Text("\(breakDuration) min")
                                    .font(.system(size: 16, weight: .medium))
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    }
                    .padding()
                }
                
                // Agency Staff Options
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Staffing Options")
                        
                        ModernToggle(
                            title: "Agency Staff",
                            isOn: $isAgencyStaff,
                            description: "Check if this shift requires agency staff"
                        )
                        
                        if isAgencyStaff {
                            ModernTextField(
                                title: "Agency Name",
                                placeholder: "Enter agency name",
                                text: $agencyName
                            )
                            
                            ModernTextField(
                                title: "Hourly Rate (£)",
                                placeholder: "Enter hourly rate",
                                text: $hourlyRate,
                                keyboardType: .decimalPad
                            )
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Requirements Step
    private var requirementsStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Qualifications & Skills
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Required Qualifications")
                        
                        MultiSelectField(
                            title: "Qualifications",
                            items: ["NVQ Level 2", "NVQ Level 3", "First Aid", "Manual Handling", "Dementia Care", "Medication Administration"],
                            selectedItems: $requiredQualifications
                        )
                        
                        MultiSelectField(
                            title: "Required Skills",
                            items: ["Personal Care", "Medication Support", "Dementia Care", "Palliative Care", "Mobility Support", "Communication"],
                            selectedItems: $requiredSkills
                        )
                    }
                    .padding()
                }
                
                // Staff Preferences
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Staff Preferences")
                        
                        ModernPicker(
                            title: "Gender Preference",
                            selection: $selectedGenderPreference,
                            options: GenderPreference.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        ModernPicker(
                            title: "Experience Level",
                            selection: $selectedExperienceLevel,
                            options: ExperienceLevel.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        MultiSelectField(
                            title: "Language Requirements",
                            items: ["English", "Spanish", "French", "German", "Italian", "Portuguese", "Polish", "Other"],
                            selectedItems: $languageRequirements
                        )
                    }
                    .padding()
                }
                
                // Special Requirements
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Special Requirements")
                        
                        MultiSelectField(
                            title: "Special Requirements",
                            items: ["Dementia Care", "Palliative Care", "Challenging Behavior", "Physical Disability", "Learning Disability", "Mental Health", "End of Life Care"],
                            selectedItems: $specialRequirements
                        )
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Recurring Step
    private var recurringStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Recurring Options")
                        
                        ModernToggle(
                            title: "Make Recurring",
                            isOn: $isRecurring,
                            description: "Create multiple shifts with the same pattern"
                        )
                        
                        if isRecurring {
                            ModernPicker(
                                title: "Recurring Pattern",
                                selection: $selectedRecurringPattern,
                                options: RecurringPattern.allCases,
                                displayText: { $0.rawValue }
                            )
                            
                            if selectedRecurringPattern == .custom {
                                HStack {
                                    Text("Number of Occurrences")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    Stepper(value: $numberOfOccurrences, in: 1...52) {
                                        Text("\(numberOfOccurrences)")
                                            .font(.system(size: 16, weight: .medium))
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                            } else {
                                ModernDatePicker(
                                    title: "End Date",
                                    date: $recurringEndDate,
                                    displayedComponents: .date
                                )
                            }
                            
                            // Preview
                            recurringPreview
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Review Step
    private var reviewStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Shift Summary")
                        
                        VStack(alignment: .leading, spacing: 12) {
                            reviewRow("Date", shiftDate.formatted(date: .abbreviated, time: .omitted))
                            reviewRow("Time", "\(startTime.formatted(date: .omitted, time: .shortened)) - \(endTime.formatted(date: .omitted, time: .shortened))")
                            reviewRow("Duration", "\(Int(durationHours))h \(Int((durationHours.truncatingRemainder(dividingBy: 1)) * 60))m")
                            reviewRow("Type", selectedShiftType.rawValue)
                            reviewRow("Department", selectedDepartment.rawValue)
                            reviewRow("Location", location)
                            reviewRow("Break Duration", "\(breakDuration) minutes")
                            
                            if isAgencyStaff {
                                reviewRow("Agency Staff", "Yes")
                                if !agencyName.isEmpty {
                                    reviewRow("Agency", agencyName)
                                }
                                if !hourlyRate.isEmpty {
                                    reviewRow("Hourly Rate", "£\(hourlyRate)")
                                }
                            }
                            
                            if isRecurring {
                                reviewRow("Recurring", "Yes")
                                reviewRow("Pattern", selectedRecurringPattern.rawValue)
                            }
                        }
                    }
                    .padding()
                }
                
                if isLoading {
                    LoadingView(message: "Creating shift...")
                } else {
                    GradientButton(
                        title: isRecurring ? "Create Recurring Shifts" : "Create Shift",
                        icon: "plus.circle.fill",
                        gradient: LinearGradient(
                            colors: [Color.green, Color.green.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    ) {
                        createShift()
                    }
                    .padding(.horizontal)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Duration Display
    private var durationDisplay: some View {
        HStack {
            Text("Duration")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text("\(Int(durationHours))h \(Int((durationHours.truncatingRemainder(dividingBy: 1)) * 60))m")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isOvertime ? .red : .primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(isOvertime ? Color.red.opacity(0.1) : Color(.systemGray6))
        .cornerRadius(10)
    }
    
    // MARK: - Recurring Preview
    private var recurringPreview: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Preview")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
            
            Text("This will create \(numberOfShiftsToCreate) shift(s) starting from \(shiftDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
    
    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentStep > 0 {
                GradientButton(
                    title: "Previous",
                    icon: "chevron.left",
                    gradient: LinearGradient(
                        colors: [Color.gray, Color.gray.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                ) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep -= 1
                    }
                }
            }
            
            Spacer()
            
            if currentStep < steps.count - 1 {
                GradientButton(title: "Next", icon: "chevron.right") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep += 1
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 16)
    }
    
    // MARK: - Helper Methods
    private var durationHours: Double {
        let duration = endTime.timeIntervalSince(startTime) - TimeInterval(breakDuration * 60)
        return duration / 3600
    }
    
    private var isOvertime: Bool {
        durationHours > 8.0
    }
    
    private var numberOfShiftsToCreate: Int {
        if !isRecurring { return 1 }
        
        switch selectedRecurringPattern {
        case .daily:
            return Calendar.current.dateComponents([.day], from: shiftDate, to: recurringEndDate).day ?? 0
        case .weekly:
            return Calendar.current.dateComponents([.weekOfYear], from: shiftDate, to: recurringEndDate).weekOfYear ?? 0
        case .biWeekly:
            return (Calendar.current.dateComponents([.weekOfYear], from: shiftDate, to: recurringEndDate).weekOfYear ?? 0) / 2
        case .monthly:
            return Calendar.current.dateComponents([.month], from: shiftDate, to: recurringEndDate).month ?? 0
        case .custom:
            return numberOfOccurrences
        }
    }
    
    private func reviewRow(_ title: String, _ value: String) -> some View {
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
    
    private func createShift() {
        guard validateForm() else { return }
        
        isLoading = true
        
        let shiftsToCreate = isRecurring ? numberOfShiftsToCreate : 1
        
        for i in 0..<shiftsToCreate {
            let currentShiftDate = calculateShiftDate(for: i)
            
            let shift = Shift(
                shiftDate: currentShiftDate,
                startTime: startTime,
                endTime: endTime,
                shiftType: selectedShiftType,
                location: location,
                department: selectedDepartment,
                notes: notes,
                isAgencyStaff: isAgencyStaff,
                agencyName: agencyName.isEmpty ? nil : agencyName,
                hourlyRate: Double(hourlyRate) ?? 0.0
            )
            
            // Set additional properties
            shift.breakDuration = breakDuration
            shift.requiredQualifications = requiredQualifications
            shift.requiredSkills = requiredSkills
            shift.genderPreference = selectedGenderPreference
            shift.languageRequirements = languageRequirements
            shift.experienceLevel = selectedExperienceLevel
            shift.specialRequirements = specialRequirements
            shift.isRecurring = isRecurring
            shift.recurringPattern = isRecurring ? selectedRecurringPattern : nil
            
            // Calculate total cost
            shift.totalCost = shift.durationHours * shift.hourlyRate
            
            // Save shift to SwiftData
            modelContext.insert(shift)
        }
        
        // Save to SwiftData
        try? modelContext.save()
        
        isLoading = false
        showingSuccessAlert = true
    }
    
    private func calculateShiftDate(for index: Int) -> Date {
        guard isRecurring else { return shiftDate }
        
        let calendar = Calendar.current
        
        switch selectedRecurringPattern {
        case .daily:
            return calendar.date(byAdding: .day, value: index, to: shiftDate) ?? shiftDate
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: index, to: shiftDate) ?? shiftDate
        case .biWeekly:
            return calendar.date(byAdding: .weekOfYear, value: index * 2, to: shiftDate) ?? shiftDate
        case .monthly:
            return calendar.date(byAdding: .month, value: index, to: shiftDate) ?? shiftDate
        case .custom:
            return calendar.date(byAdding: .day, value: index, to: shiftDate) ?? shiftDate
        }
    }
    
    private func validateForm() -> Bool {
        if location.isEmpty {
            errorMessage = "Location is required"
            showingErrorAlert = true
            return false
        }
        
        if startTime >= endTime {
            errorMessage = "End time must be after start time"
            showingErrorAlert = true
            return false
        }
        
        if isAgencyStaff && agencyName.isEmpty {
            errorMessage = "Agency name is required for agency staff"
            showingErrorAlert = true
            return false
        }
        
        if isAgencyStaff && hourlyRate.isEmpty {
            errorMessage = "Hourly rate is required for agency staff"
            showingErrorAlert = true
            return false
        }
        
        return true
    }
}

// MARK: - Multi Select Field
struct MultiSelectField: View {
    let title: String
    let items: [String]
    @Binding var selectedItems: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(items, id: \.self) { item in
                    Button(action: {
                        if selectedItems.contains(item) {
                            selectedItems.removeAll { $0 == item }
                        } else {
                            selectedItems.append(item)
                        }
                    }) {
                        HStack {
                            Text(item)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedItems.contains(item) ? .white : .primary)
                            
                            Spacer()
                            
                            if selectedItems.contains(item) {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selectedItems.contains(item) ? Color.blue : Color(.systemGray6))
                        .cornerRadius(8)
                    }
                }
            }
        }
    }
}

#Preview {
    CreateShiftView()
        .modelContainer(for: [Shift.self], inMemory: true)
}
