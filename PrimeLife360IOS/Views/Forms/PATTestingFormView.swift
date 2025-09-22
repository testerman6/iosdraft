//
//  PATTestingFormView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import FirebaseAuth

struct PATTestingFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var location = ""
    @State private var entries: [PATTestingEntryData] = []
    @State private var comments = ""
    @State private var showingAddEntry = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Form Header
            FormHeaderView(
                title: "PAT Testing Log",
                description: "Record Portable Appliance Testing results"
            )
            
            // Form Content
            ScrollView {
                VStack(spacing: 20) {
                    // Location Input
                    FormSectionView(title: "Location Information") {
                        VStack(spacing: 16) {
                            FormTextField(
                                title: "Site Location",
                                text: $location,
                                placeholder: "Enter site location"
                            )
                        }
                    }
                    
                    // Entries Section
                    FormSectionView(title: "PAT Testing Entries") {
                        VStack(spacing: 16) {
                            ForEach(entries.indices, id: \.self) { index in
                                PATTestingEntryView(
                                    entry: $entries[index],
                                    onDelete: {
                                        entries.remove(at: index)
                                    }
                                )
                            }
                            
                            Button(action: {
                                showingAddEntry = true
                            }) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("Add Entry")
                                }
                                .foregroundColor(.blue)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(12)
                            }
                        }
                    }
                    
                    // Comments Section
                    FormSectionView(title: "Comments") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Additional Comments")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            TextField("Enter any additional comments or items not tested", text: $comments, axis: .vertical)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .lineLimit(3...6)
                        }
                    }
                }
                .padding(20)
            }
            
            // Submit Button
            FormSubmitButton(
                isEnabled: !location.isEmpty && !entries.isEmpty,
                action: submitForm
            )
        }
        .sheet(isPresented: $showingAddEntry) {
            AddPATTestingEntryView { entry in
                entries.append(entry)
            }
        }
    }
    
    private func submitForm() {
        let form = PATTestingForm(
            location: location,
            completedBy: authService.currentUser?.email ?? "Unknown"
        )
        
        form.comments = comments
        
        for entryData in entries {
            let entry = PATTestingEntry(
                itemNumber: entryData.itemNumber,
                description: entryData.description,
                location: entryData.location,
                operative: entryData.operative
            )
            entry.visualCheck = entryData.visualCheck
            entry.continuityCheck = entryData.continuityCheck
            entry.insulationCheck = entryData.insulationCheck
            entry.earthBondCheck = entryData.earthBondCheck
            entry.earthBondNA = entryData.earthBondNA
            entry.passFail = entryData.passFail
            form.entries.append(entry)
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
                    print("✅ PAT Testing form saved to Firebase successfully")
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

// MARK: - PAT Testing Entry Data
struct PATTestingEntryData {
    var itemNumber: String = ""
    var description: String = ""
    var location: String = ""
    var visualCheck: Bool = false
    var continuityCheck: Bool = false
    var insulationCheck: Bool = false
    var earthBondCheck: Bool = false
    var earthBondNA: Bool = false
    var passFail: PATTestResult = .pass
    var operative: String = ""
}

// MARK: - PAT Testing Entry View
struct PATTestingEntryView: View {
    @Binding var entry: PATTestingEntryData
    let onDelete: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Entry")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            FormTextField(
                title: "Item Number",
                text: $entry.itemNumber,
                placeholder: "e.g., 1, 2, 3..."
            )
            
            FormTextField(
                title: "Description",
                text: $entry.description,
                placeholder: "e.g., TOASTER, FRIDGE, LAMP"
            )
            
            FormTextField(
                title: "Location",
                text: $entry.location,
                placeholder: "e.g., KITCHEN, OFFICE, LOUNGE"
            )
            
            // Test Results
            VStack(alignment: .leading, spacing: 8) {
                Text("Test Results")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    FormCheckboxField(
                        title: "Visual",
                        isChecked: $entry.visualCheck
                    )
                    
                    FormCheckboxField(
                        title: "Continuity",
                        isChecked: $entry.continuityCheck
                    )
                    
                    FormCheckboxField(
                        title: "Insulation",
                        isChecked: $entry.insulationCheck
                    )
                    
                    FormCheckboxField(
                        title: "Earth Bond",
                        isChecked: $entry.earthBondCheck
                    )
                }
                
                // Earth Bond N/A Option
                FormCheckboxField(
                    title: "Earth Bond N/A",
                    isChecked: $entry.earthBondNA
                )
            }
            
            // Pass/Fail
            VStack(alignment: .leading, spacing: 8) {
                Text("Overall Result")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Picker("Result", selection: $entry.passFail) {
                    Text("Pass").tag(PATTestResult.pass)
                    Text("Fail").tag(PATTestResult.fail)
                }
                .pickerStyle(SegmentedPickerStyle())
            }
            
            FormTextField(
                title: "Operative",
                text: $entry.operative,
                placeholder: "Enter operative initials"
            )
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Form Checkbox Field
struct FormCheckboxField: View {
    let title: String
    @Binding var isChecked: Bool
    
    var body: some View {
        HStack {
            Button(action: {
                isChecked.toggle()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                        .foregroundColor(isChecked ? .blue : .gray)
                    
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
        }
    }
}

// MARK: - Add PAT Testing Entry View
struct AddPATTestingEntryView: View {
    @Environment(\.dismiss) private var dismiss
    let onAdd: (PATTestingEntryData) -> Void
    
    @State private var entry = PATTestingEntryData()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    FormTextField(
                        title: "Item Number",
                        text: $entry.itemNumber,
                        placeholder: "e.g., 1, 2, 3..."
                    )
                    
                    FormTextField(
                        title: "Description",
                        text: $entry.description,
                        placeholder: "e.g., TOASTER, FRIDGE, LAMP"
                    )
                    
                    FormTextField(
                        title: "Location",
                        text: $entry.location,
                        placeholder: "e.g., KITCHEN, OFFICE, LOUNGE"
                    )
                    
                    // Test Results
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Test Results")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            FormCheckboxField(
                                title: "Visual",
                                isChecked: $entry.visualCheck
                            )
                            
                            FormCheckboxField(
                                title: "Continuity",
                                isChecked: $entry.continuityCheck
                            )
                            
                            FormCheckboxField(
                                title: "Insulation",
                                isChecked: $entry.insulationCheck
                            )
                            
                            FormCheckboxField(
                                title: "Earth Bond",
                                isChecked: $entry.earthBondCheck
                            )
                        }
                        
                        // Earth Bond N/A Option
                        FormCheckboxField(
                            title: "Earth Bond N/A",
                            isChecked: $entry.earthBondNA
                        )
                    }
                    
                    // Pass/Fail
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Overall Result")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Picker("Result", selection: $entry.passFail) {
                            Text("Pass").tag(PATTestResult.pass)
                            Text("Fail").tag(PATTestResult.fail)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    
                    FormTextField(
                        title: "Operative",
                        text: $entry.operative,
                        placeholder: "Enter operative initials"
                    )
                }
                .padding(20)
            }
            .navigationTitle("Add Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        onAdd(entry)
                        dismiss()
                    }
                    .disabled(entry.itemNumber.isEmpty || entry.description.isEmpty || entry.location.isEmpty || entry.operative.isEmpty)
                }
            }
        }
    }
}

#Preview {
    PATTestingFormView()
        .modelContainer(for: [PATTestingForm.self], inMemory: true)
}
