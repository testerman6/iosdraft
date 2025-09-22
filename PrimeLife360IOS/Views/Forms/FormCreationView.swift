//
//  FormCreationView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import FirebaseAuth
import FirebaseCore

struct FormCreationView: View {
    let formType: MaintenanceFormType
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @ViewBuilder
    private var formView: some View {
        switch formType {
        case .showerDescaling:
            SimpleShowerDescalingFormView()
        case .asbestosCondition:
            AsbestosConditionFormView()
        case .ladderInspection:
            LadderInspectionFormView()
        case .emergencyLighting:
            SimpleEmergencyLightingFormView()
        case .fireDetection:
            FireDetectionFormView()
        case .cwTankInspection:
            SimpleCWTankFormView()
        case .patTesting:
            SimplePATTestingFormView()
        }
    }
    
    var body: some View {
        NavigationView {
            formView
                .navigationTitle(formType.rawValue)
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                }
        }
    }
}

// MARK: - Shower Descaling Form View
struct ShowerDescalingFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var location = ""
    @State private var entries: [ShowerDescalingEntryData] = []
    @State private var showingAddEntry = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Form Header
            FormHeaderView(
                title: "Shower Descaling Log",
                description: "Record shower descaling activities for Legionella management"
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
                    FormSectionView(title: "Shower Descaling Entries") {
                        VStack(spacing: 16) {
                            ForEach(entries.indices, id: \.self) { index in
                                ShowerDescalingEntryView(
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
            AddShowerDescalingEntryView { entry in
                entries.append(entry)
            }
        }
    }
    
    private func submitForm() {
        let form = ShowerDescalingForm(
            location: location,
            completedBy: authService.currentUser?.email ?? "Unknown"
        )
        
        for entryData in entries {
            let entry = ShowerDescalingEntry(
                reference: entryData.reference,
                location: entryData.location,
                completedBy: entryData.completedBy
            )
            entry.date = entryData.date.dateValue()
            form.entries.append(entry)
        }
        
        // Save to local SwiftData
        modelContext.insert(form)
        
        do {
            try modelContext.save()
            
            // Save to Firebase
            Task {
                do {
                    try await FirebaseDataService.shared.saveMaintenanceForm(form)
                    print("✅ Form saved to Firebase successfully")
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

// MARK: - Shower Descaling Entry Data
// ShowerDescalingEntryData is now defined in FirebaseFormModels.swift

// MARK: - Shower Descaling Entry View
struct ShowerDescalingEntryView: View {
    @Binding var entry: ShowerDescalingEntryData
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
                title: "Reference",
                text: $entry.reference,
                placeholder: "e.g., Electric Shower 01"
            )
            
            FormTextField(
                title: "Location",
                text: $entry.location,
                placeholder: "e.g., Buxton laundry toilet - electric shower"
            )
            
                FormDateField(
                    title: "Date",
                    date: Binding(
                        get: { entry.date.dateValue() },
                        set: { entry.date = Timestamp(date: $0) }
                    )
                )
            
            FormTextField(
                title: "Completed By",
                text: $entry.completedBy,
                placeholder: "Enter initials or name"
            )
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Add Shower Descaling Entry View
struct AddShowerDescalingEntryView: View {
    @Environment(\.dismiss) private var dismiss
    let onAdd: (ShowerDescalingEntryData) -> Void
    
    @State private var entry = ShowerDescalingEntryData()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                FormTextField(
                    title: "Reference",
                    text: $entry.reference,
                    placeholder: "e.g., Electric Shower 01"
                )
                
                FormTextField(
                    title: "Location",
                    text: $entry.location,
                    placeholder: "e.g., Buxton laundry toilet - electric shower"
                )
                
                FormDateField(
                    title: "Date",
                    date: Binding(
                        get: { entry.date.dateValue() },
                        set: { entry.date = Timestamp(date: $0) }
                    )
                )
                
                FormTextField(
                    title: "Completed By",
                    text: $entry.completedBy,
                    placeholder: "Enter initials or name"
                )
                
                Spacer()
            }
            .padding(20)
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
                    .disabled(entry.reference.isEmpty || entry.location.isEmpty || entry.completedBy.isEmpty)
                }
            }
        }
    }
}

// MARK: - Form Components
struct FormHeaderView: View {
    let title: String
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
    }
}

struct FormSectionView<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            content
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

struct FormTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
    }
}

struct FormDateField: View {
    let title: String
    @Binding var date: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            DatePicker("", selection: $date, displayedComponents: .date)
                .datePickerStyle(CompactDatePickerStyle())
                .labelsHidden()
        }
    }
}

struct FormSubmitButton: View {
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("Submit Form")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isEnabled ? Color.blue : Color.gray)
                )
        }
        .disabled(!isEnabled)
        .padding(20)
        .background(Color(.systemBackground))
    }
}

// MARK: - Placeholder Views for Other Form Types
struct AsbestosConditionFormView: View {
    var body: some View {
        Text("Asbestos Condition Form - Coming Soon")
            .foregroundColor(.secondary)
    }
}

struct LadderInspectionFormView: View {
    var body: some View {
        Text("Ladder Inspection Form - Coming Soon")
            .foregroundColor(.secondary)
    }
}

struct EmergencyLightingFormView: View {
    var body: some View {
        Text("Emergency Lighting Form - Coming Soon")
            .foregroundColor(.secondary)
    }
}

struct FireDetectionFormView: View {
    var body: some View {
        Text("Fire Detection Form - Coming Soon")
            .foregroundColor(.secondary)
    }
}

// CWTankInspectionFormView is now implemented in its own file

// PATTestingFormView is now implemented in its own file

#Preview {
    FormCreationView(formType: .showerDescaling)
        .modelContainer(for: [ShowerDescalingForm.self], inMemory: true)
}
