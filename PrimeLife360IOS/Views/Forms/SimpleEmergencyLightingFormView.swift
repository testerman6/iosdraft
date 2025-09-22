//
//  SimpleEmergencyLightingFormView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct SimpleEmergencyLightingFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var selectedLocation = ""
    @State private var selectedDate = Date()
    @State private var completedBy = ""
    @State private var testEntries: [SimpleLightingEntry] = []
    
    // Pre-defined options
    private let locations = [
        "The Hollies",
        "Vinegar House", 
        "The Fieldings",
        "Oakdene"
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Simple Header
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .font(.title)
                        .foregroundColor(.yellow)
                    
                    VStack(alignment: .leading) {
                        Text("Emergency Lighting Test")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Test emergency lights")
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
                    SimpleFormSection(title: "3. Who did the testing?") {
                        VStack(spacing: 12) {
                            TextField("Enter your name or initials", text: $completedBy)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.title3)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                        }
                    }
                    
                    // Test Entries
                    SimpleFormSection(title: "4. Add Test Results") {
                        VStack(spacing: 16) {
                            ForEach(testEntries.indices, id: \.self) { index in
                                SimpleLightingEntryCard(
                                    entry: $testEntries[index],
                                    onDelete: { testEntries.remove(at: index) }
                                )
                            }
                            
                            // Add New Entry Button
                            Button(action: addNewTestEntry) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                    Text("Add Another Test")
                                        .font(.headline)
                                }
                                .foregroundColor(.white)
                                .padding(.vertical, 16)
                                .padding(.horizontal, 24)
                                .background(Color.yellow)
                                .cornerRadius(12)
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
        .navigationTitle("Emergency Lighting")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Add first entry automatically
            if testEntries.isEmpty {
                addNewTestEntry()
            }
        }
    }
    
    private var canSubmit: Bool {
        !selectedLocation.isEmpty && 
        !completedBy.isEmpty && 
        !testEntries.isEmpty
    }
    
    private func addNewTestEntry() {
        let newEntry = SimpleLightingEntry()
        testEntries.append(newEntry)
    }
    
    private func submitForm() {
        let form = EmergencyLightingForm(
            location: selectedLocation,
            completedBy: completedBy
        )
        
        for entry in testEntries {
            let lightingEntry = EmergencyLightingEntry(
                monthlyFlashTest: entry.monthlyFlashTest,
                annualFullDischarge: entry.annualFullDischarge,
                result: entry.result,
                actionRequired: entry.actionRequired,
                initials: completedBy
            )
            lightingEntry.date = selectedDate
            form.entries.append(lightingEntry)
        }
        
        form.status = .submitted
        
        // Save to local SwiftData
        modelContext.insert(form)
        
        do {
            try modelContext.save()
            
            // Save to Firebase
            Task {
                do {
                    try await FirebaseDataService.shared.saveMaintenanceForm(form)
                    print("✅ Emergency Lighting form saved successfully")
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

// MARK: - Simple Lighting Entry

struct SimpleLightingEntry {
    var monthlyFlashTest: Bool = true
    var annualFullDischarge: Bool = false
    var result: EmergencyLightingTestResult = .pass
    var actionRequired: String = ""
}

struct SimpleLightingEntryCard: View {
    @Binding var entry: SimpleLightingEntry
    let onDelete: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Test Entry")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash.circle.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
            
            // Test Type
            VStack(alignment: .leading, spacing: 12) {
                Text("What type of test?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                VStack(spacing: 8) {
                    SimpleCheckboxRow(
                        title: "Monthly Flash Test",
                        isChecked: $entry.monthlyFlashTest
                    )
                    
                    SimpleCheckboxRow(
                        title: "Annual Full Discharge Test",
                        isChecked: $entry.annualFullDischarge
                    )
                }
            }
            
            // Test Result
            VStack(alignment: .leading, spacing: 8) {
                Text("Test Result")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 16) {
                    Button(action: { entry.result = .pass }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                            Text("PASS")
                                .font(.headline)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(entry.result == .pass ? Color.green : Color.gray)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Button(action: { entry.result = .fail }) {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                            Text("FAIL")
                                .font(.headline)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(entry.result == .fail ? Color.red : Color.gray)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            // Action Required
            VStack(alignment: .leading, spacing: 8) {
                Text("Action Required")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("What needs to be done? (or 'None')", text: $entry.actionRequired)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.subheadline)
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationView {
        SimpleEmergencyLightingFormView()
    }
    .modelContainer(for: [EmergencyLightingForm.self], inMemory: true)
}
