//
//  CWTankInspectionFormView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import FirebaseAuth

struct CWTankInspectionFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var location = ""
    @State private var tankReference = ""
    @State private var tankLocation = ""
    @State private var makeUpTemperature: Double = 0
    @State private var storageTemperature: Double = 0
    @State private var waterTurnover: WaterTurnover = .low
    @State private var waterCondition: WaterCondition = .clear
    @State private var sedimentLevel: SedimentLevel = .light
    @State private var internalCondition = ""
    @State private var externalCondition = ""
    @State private var additionalComments = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // Form Header
            FormHeaderView(
                title: "6-monthly CW Tank Inspection",
                description: "Record cold water tank inspection details for Legionella management"
            )
            
            // Form Content
            ScrollView {
                VStack(spacing: 20) {
                    // Location Information
                    FormSectionView(title: "Location Information") {
                        VStack(spacing: 16) {
                            FormTextField(
                                title: "Site Location",
                                text: $location,
                                placeholder: "Enter site location"
                            )
                            
                            FormTextField(
                                title: "Tank Reference",
                                text: $tankReference,
                                placeholder: "e.g., CW tank 1"
                            )
                            
                            FormTextField(
                                title: "Tank Location",
                                text: $tankLocation,
                                placeholder: "e.g., roof-space above dining room"
                            )
                        }
                    }
                    
                    // Temperature Readings
                    FormSectionView(title: "Temperature Readings") {
                        VStack(spacing: 16) {
                            FormNumberField(
                                title: "Make-up CW Temperature (°C)",
                                value: $makeUpTemperature,
                                placeholder: "Enter temperature"
                            )
                            
                            FormNumberField(
                                title: "CW Storage Temperature (°C)",
                                value: $storageTemperature,
                                placeholder: "Enter temperature"
                            )
                            
                            // Temperature Guidelines
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Guidelines")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                
                                Text("Cold water make-up and cold-water storage temperature should be <20°C")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                    
                    // Water Conditions
                    FormSectionView(title: "Water Conditions") {
                        VStack(spacing: 16) {
                            FormPickerField(
                                title: "Perceived Water Turnover",
                                selection: $waterTurnover,
                                options: WaterTurnover.allCases
                            )
                            
                            FormPickerField(
                                title: "Water Condition",
                                selection: $waterCondition,
                                options: WaterCondition.allCases
                            )
                            
                            FormPickerField(
                                title: "Sediment Levels",
                                selection: $sedimentLevel,
                                options: SedimentLevel.allCases
                            )
                            
                            // Water Quality Guidelines
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Guidelines")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                
                                Text("Water should be clear, and no biofilm should be present on water surface")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.green.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                    
                    // Tank Condition
                    FormSectionView(title: "Tank Condition") {
                        VStack(spacing: 16) {
                            FormTextField(
                                title: "Internal Condition",
                                text: $internalCondition,
                                placeholder: "Record any defects or observations"
                            )
                            
                            FormTextField(
                                title: "External Condition",
                                text: $externalCondition,
                                placeholder: "Record any defects or observations"
                            )
                        }
                    }
                    
                    // Additional Comments
                    FormSectionView(title: "Additional Comments") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Action Required")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            TextField("Enter any required actions or additional comments", text: $additionalComments, axis: .vertical)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .lineLimit(3...6)
                        }
                    }
                }
                .padding(20)
            }
            
            // Submit Button
            FormSubmitButton(
                isEnabled: !location.isEmpty && !tankReference.isEmpty && !tankLocation.isEmpty,
                action: submitForm
            )
        }
        .toolbar {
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
    
    private func submitForm() {
        let form = CWTankInspectionForm(
            location: location,
            completedBy: authService.currentUser?.email ?? "Unknown",
            tankReference: tankReference,
            tankLocation: tankLocation
        )
        
        form.makeUpTemperature = makeUpTemperature
        form.storageTemperature = storageTemperature
        form.waterTurnover = waterTurnover
        form.waterCondition = waterCondition
        form.sedimentLevel = sedimentLevel
        form.internalCondition = internalCondition
        form.externalCondition = externalCondition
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
                    print("✅ CW Tank Inspection form saved to Firebase successfully")
                } catch {
                    print("⚠️ Failed to save form to Firebase: \(error.localizedDescription)")
                    // Form is still saved locally, so we continue
                }
            }
            
            dismiss()
        } catch {
            print("Error saving form: \(error)")
        }
    }
}

// MARK: - Form Number Field
struct FormNumberField: View {
    let title: String
    @Binding var value: Double
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            TextField(placeholder, value: $value, format: .number)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.decimalPad)
        }
    }
}

// MARK: - Form Picker Field
struct FormPickerField<T: CaseIterable & Hashable & RawRepresentable>: View where T.RawValue == String {
    let title: String
    @Binding var selection: T
    let options: [T]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Picker(title, selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
    }
}

#Preview {
    CWTankInspectionFormView()
        .modelContainer(for: [CWTankInspectionForm.self], inMemory: true)
}
