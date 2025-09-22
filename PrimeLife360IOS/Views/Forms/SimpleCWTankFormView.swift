//
//  SimpleCWTankFormView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct SimpleCWTankFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var selectedLocation = ""
    @State private var selectedDate = Date()
    @State private var completedBy = ""
    @State private var tankReference = ""
    @State private var tankLocation = ""
    @State private var makeUpTemp: Double = 0
    @State private var storageTemp: Double = 0
    @State private var waterTurnover: WaterTurnover = .low
    @State private var waterCondition: WaterCondition = .clear
    @State private var sedimentLevel: SedimentLevel = .light
    @State private var needsCleaning = false
    @State private var additionalComments = ""
    
    // Pre-defined options
    private let locations = [
        "The Hollies",
        "Vinegar House", 
        "The Fieldings",
        "Oakdene"
    ]
    
    private let tankReferences = [
        "CW tank 1", "CW tank 2", "CW tank 3", "CW tank 4", "CW tank 5"
    ]
    
    private let tankLocations = [
        "roof-space above dining room",
        "roof-space above lounge",
        "roof-space above bedroom",
        "roof-space above bathroom",
        "roof-space above kitchen"
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Simple Header
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "drop.fill")
                        .font(.title)
                        .foregroundColor(.cyan)
                    
                    VStack(alignment: .leading) {
                        Text("Water Tank Inspection")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Check cold water tank")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .background(Color(.systemBackground))
            
            ScrollView {
                VStack(spacing: 24) {
                    // Location Selection
                    SimpleFormSection(title: "1. Choose Location") {
                        VStack(spacing: 12) {
                            ForEach(locations, id: \.self) { location in
                                SimpleSelectionButton(
                                    title: location,
                                    isSelected: selectedLocation == location,
                                    action: { selectedLocation = location }
                                )
                            }
                        }
                    }
                    
                    // Date Selection
                    SimpleFormSection(title: "2. Choose Date") {
                        VStack(spacing: 16) {
                            DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                                .datePickerStyle(GraphicalDatePickerStyle())
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }
                    }
                    
                    // Who completed it
                    SimpleFormSection(title: "3. Who did the inspection?") {
                        VStack(spacing: 12) {
                            TextField("Enter your name or initials", text: $completedBy)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.title3)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                        }
                    }
                    
                    // Tank Details
                    SimpleFormSection(title: "4. Tank Information") {
                        VStack(spacing: 16) {
                            // Tank Reference
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Which tank?")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                HStack(spacing: 8) {
                                    ForEach(tankReferences, id: \.self) { ref in
                                        Button(action: { tankReference = ref }) {
                                            Text(ref)
                                                .font(.subheadline)
                                                .foregroundColor(tankReference == ref ? .white : .primary)
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 12)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(tankReference == ref ? Color.blue : Color(.systemGray5))
                                                )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                            
                            // Tank Location
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Where is the tank?")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                HStack(spacing: 8) {
                                    ForEach(tankLocations, id: \.self) { location in
                                        Button(action: { tankLocation = location }) {
                                            Text(location)
                                                .font(.caption)
                                                .foregroundColor(tankLocation == location ? .white : .primary)
                                                .padding(.vertical, 6)
                                                .padding(.horizontal, 10)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 6)
                                                        .fill(tankLocation == location ? Color.green : Color(.systemGray5))
                                                )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }
                    }
                    
                    // Temperature Readings
                    SimpleFormSection(title: "5. Temperature Readings") {
                        VStack(spacing: 16) {
                            // Make-up Temperature
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Make-up Water Temperature")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                HStack {
                                    TextField("Temperature", value: $makeUpTemp, format: .number)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .keyboardType(.decimalPad)
                                        .font(.title2)
                                        .multilineTextAlignment(.center)
                                    
                                    Text("°C")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                }
                                
                                Text("Should be less than 20°C")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            // Storage Temperature
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Storage Water Temperature")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                HStack {
                                    TextField("Temperature", value: $storageTemp, format: .number)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .keyboardType(.decimalPad)
                                        .font(.title2)
                                        .multilineTextAlignment(.center)
                                    
                                    Text("°C")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                }
                                
                                Text("Should be less than 20°C")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // Water Conditions
                    SimpleFormSection(title: "6. Water Conditions") {
                        VStack(spacing: 16) {
                            // Water Turnover
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Water Turnover")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                HStack(spacing: 12) {
                                    ForEach(WaterTurnover.allCases, id: \.self) { turnover in
                                        Button(action: { waterTurnover = turnover }) {
                                            Text(turnover.rawValue)
                                                .font(.subheadline)
                                                .foregroundColor(waterTurnover == turnover ? .white : .primary)
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(waterTurnover == turnover ? Color.blue : Color(.systemGray5))
                                                )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                            
                            // Water Condition
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Water Condition")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                HStack(spacing: 12) {
                                    ForEach(WaterCondition.allCases, id: \.self) { condition in
                                        Button(action: { waterCondition = condition }) {
                                            Text(condition.rawValue)
                                                .font(.subheadline)
                                                .foregroundColor(waterCondition == condition ? .white : .primary)
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(waterCondition == condition ? Color.green : Color(.systemGray5))
                                                )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                            
                            // Sediment Level
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Sediment Level")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                HStack(spacing: 12) {
                                    ForEach(SedimentLevel.allCases, id: \.self) { level in
                                        Button(action: { sedimentLevel = level }) {
                                            Text(level.rawValue)
                                                .font(.subheadline)
                                                .foregroundColor(sedimentLevel == level ? .white : .primary)
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(sedimentLevel == level ? Color.orange : Color(.systemGray5))
                                                )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }
                    }
                    
                    // Action Required
                    SimpleFormSection(title: "7. Action Required") {
                        VStack(spacing: 16) {
                            SimpleCheckboxRow(
                                title: "Tank needs cleaning",
                                isChecked: $needsCleaning
                            )
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Additional Comments")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                TextField("Any other observations or actions needed", text: $additionalComments, axis: .vertical)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .lineLimit(3...6)
                            }
                        }
                    }
                }
                .padding(20)
            }
            
            // Submit Button
            VStack(spacing: 0) {
                Divider()
                
                Button(action: submitForm) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title2)
                        Text("Submit Form")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(canSubmit ? Color.green : Color.gray)
                    )
                }
                .disabled(!canSubmit)
                .padding(20)
            }
            .background(Color(.systemBackground))
        }
        .navigationTitle("Water Tank Inspection")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var canSubmit: Bool {
        !selectedLocation.isEmpty && 
        !completedBy.isEmpty && 
        !tankReference.isEmpty &&
        !tankLocation.isEmpty
    }
    
    private func submitForm() {
        let form = CWTankInspectionForm(
            location: selectedLocation,
            completedBy: completedBy,
            tankReference: tankReference,
            tankLocation: tankLocation
        )
        
        form.makeUpTemperature = makeUpTemp
        form.storageTemperature = storageTemp
        form.waterTurnover = waterTurnover
        form.waterCondition = waterCondition
        form.sedimentLevel = sedimentLevel
        form.internalCondition = needsCleaning ? "Requires cleaning" : "Good condition"
        form.externalCondition = "Good condition"
        form.additionalComments = additionalComments
        form.status = .submitted
        
        // Save to local SwiftData
        modelContext.insert(form)
        
        do {
            try modelContext.save()
            
            // Save to Firebase
            Task {
                do {
                    try await FirebaseDataService.shared.saveMaintenanceForm(form)
                    print("✅ CW Tank Inspection form saved successfully")
                } catch {
                    print("⚠️ Failed to save to Firebase: \(error.localizedDescription)")
                }
            }
            
            dismiss()
        } catch {
            print("Error saving form: \(error)")
        }
    }
}

#Preview {
    NavigationView {
        SimpleCWTankFormView()
    }
    .modelContainer(for: [CWTankInspectionForm.self], inMemory: true)
}
