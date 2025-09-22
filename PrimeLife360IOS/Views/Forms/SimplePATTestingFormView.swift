//
//  SimplePATTestingFormView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct SimplePATTestingFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var selectedLocation = ""
    @State private var selectedDate = Date()
    @State private var completedBy = ""
    @State private var applianceEntries: [SimpleApplianceEntry] = []
    
    // Pre-defined options
    private let locations = [
        "The Hollies",
        "Vinegar House", 
        "The Fieldings",
        "Oakdene"
    ]
    
    private let commonAppliances = [
        "TOASTER", "KETTLE", "FRIDGE", "MICROWAVE", "LAMP", "RADIO", "TV", "DVD",
        "IRON", "WASHER", "DRYER", "HOOVER", "HEATER", "FAN", "PRINTER", "PHONE"
    ]
    
    private let commonRooms = [
        "KITCHEN", "OFFICE", "LOUNGE", "BATHROOM", "BEDROOM", "LAUNDRY", "HALLWAY"
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Simple Header
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "bolt.fill")
                        .font(.title)
                        .foregroundColor(.green)
                    
                    VStack(alignment: .leading) {
                        Text("PAT Testing")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Test electrical appliances")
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
                    
                    // Appliance Entries
                    SimpleFormSection(title: "4. Add Appliances Tested") {
                        VStack(spacing: 16) {
                            ForEach(applianceEntries.indices, id: \.self) { index in
                                SimpleApplianceEntryCard(
                                    entry: $applianceEntries[index],
                                    onDelete: { applianceEntries.remove(at: index) }
                                )
                            }
                            
                            // Add New Entry Button
                            Button(action: addNewApplianceEntry) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                    Text("Add Another Appliance")
                                        .font(.headline)
                                }
                                .foregroundColor(.white)
                                .padding(.vertical, 16)
                                .padding(.horizontal, 24)
                                .background(Color.green)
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
        .navigationTitle("PAT Testing")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Add first entry automatically
            if applianceEntries.isEmpty {
                addNewApplianceEntry()
            }
        }
    }
    
    private var canSubmit: Bool {
        !selectedLocation.isEmpty && 
        !completedBy.isEmpty && 
        !applianceEntries.isEmpty &&
        applianceEntries.allSatisfy { !$0.applianceName.isEmpty && !$0.room.isEmpty }
    }
    
    private func addNewApplianceEntry() {
        let newEntry = SimpleApplianceEntry()
        applianceEntries.append(newEntry)
    }
    
    private func submitForm() {
        let form = PATTestingForm(
            location: selectedLocation,
            completedBy: completedBy
        )
        
        for (index, entry) in applianceEntries.enumerated() {
            let applianceEntry = PATTestingEntry(
                itemNumber: "\(index + 1)",
                description: entry.applianceName,
                location: entry.room,
                operative: completedBy
            )
            applianceEntry.visualCheck = entry.visualCheck
            applianceEntry.continuityCheck = entry.continuityCheck
            applianceEntry.insulationCheck = entry.insulationCheck
            applianceEntry.earthBondCheck = entry.earthBondCheck
            applianceEntry.earthBondNA = entry.earthBondNA
            applianceEntry.passFail = entry.passFail ? .pass : .fail
            form.entries.append(applianceEntry)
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
                    print("✅ PAT Testing form saved successfully")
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

// MARK: - Simple Appliance Entry

struct SimpleApplianceEntry {
    var applianceName: String = ""
    var room: String = ""
    var visualCheck: Bool = false
    var continuityCheck: Bool = false
    var insulationCheck: Bool = false
    var earthBondCheck: Bool = false
    var earthBondNA: Bool = false
    var passFail: Bool = true // true = pass, false = fail
}

struct SimpleApplianceEntryCard: View {
    @Binding var entry: SimpleApplianceEntry
    let onDelete: () -> Void
    
    private let commonAppliances = [
        "TOASTER", "KETTLE", "FRIDGE", "MICROWAVE", "LAMP", "RADIO", "TV", "DVD",
        "IRON", "WASHER", "DRYER", "HOOVER", "HEATER", "FAN", "PRINTER", "PHONE"
    ]
    
    private let commonRooms = [
        "KITCHEN", "OFFICE", "LOUNGE", "BATHROOM", "BEDROOM", "LAUNDRY", "HALLWAY"
    ]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Appliance Entry")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash.circle.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
            
            // Appliance Name Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("What appliance?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(commonAppliances, id: \.self) { appliance in
                        Button(action: { entry.applianceName = appliance }) {
                            Text(appliance)
                                .font(.caption)
                                .foregroundColor(entry.applianceName == appliance ? .white : .primary)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(entry.applianceName == appliance ? Color.blue : Color(.systemGray5))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                
                // Custom appliance input
                if !commonAppliances.contains(entry.applianceName) && !entry.applianceName.isEmpty {
                    TextField("Other appliance name", text: $entry.applianceName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .font(.subheadline)
                }
            }
            
            // Room Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Which room?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 8) {
                    ForEach(commonRooms, id: \.self) { room in
                        Button(action: { entry.room = room }) {
                            Text(room)
                                .font(.caption)
                                .foregroundColor(entry.room == room ? .white : .primary)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(entry.room == room ? Color.green : Color(.systemGray5))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            
            // Test Results - Simple Checkboxes
            VStack(alignment: .leading, spacing: 12) {
                Text("Test Results")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                VStack(spacing: 8) {
                    SimpleCheckboxRow(
                        title: "Visual Check",
                        isChecked: $entry.visualCheck
                    )
                    
                    SimpleCheckboxRow(
                        title: "Continuity Test",
                        isChecked: $entry.continuityCheck
                    )
                    
                    SimpleCheckboxRow(
                        title: "Insulation Test",
                        isChecked: $entry.insulationCheck
                    )
                    
                    SimpleCheckboxRow(
                        title: "Earth Bond Test",
                        isChecked: $entry.earthBondCheck
                    )
                    
                    SimpleCheckboxRow(
                        title: "Earth Bond N/A",
                        isChecked: $entry.earthBondNA
                    )
                }
            }
            
            // Pass/Fail - Big Simple Buttons
            VStack(alignment: .leading, spacing: 8) {
                Text("Overall Result")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 16) {
                    Button(action: { entry.passFail = true }) {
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
                                .fill(entry.passFail ? Color.green : Color.gray)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Button(action: { entry.passFail = false }) {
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
                                .fill(!entry.passFail ? Color.red : Color.gray)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Simple Checkbox Row

struct SimpleCheckboxRow: View {
    let title: String
    @Binding var isChecked: Bool
    
    var body: some View {
        Button(action: {
            isChecked.toggle()
        }) {
            HStack {
                Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                    .font(.title2)
                    .foregroundColor(isChecked ? .blue : .gray)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationView {
        SimplePATTestingFormView()
    }
    .modelContainer(for: [PATTestingForm.self], inMemory: true)
}
