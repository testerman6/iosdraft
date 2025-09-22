//
//  SimpleShowerDescalingFormView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct SimpleShowerDescalingFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var selectedLocation = ""
    @State private var selectedDate = Date()
    @State private var completedBy = ""
    @State private var showerEntries: [SimpleShowerEntry] = []
    
    // Pre-defined options for easy selection
    private let locations = [
        "The Hollies",
        "Vinegar House", 
        "The Fieldings",
        "Oakdene"
    ]
    
    private let showerTypes = [
        "Electric Shower",
        "Mixer Shower"
    ]
    
    private let roomTypes = [
        "Bathroom",
        "En-suite",
        "Laundry",
        "Staff Shower",
        "Kitchen"
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Simple Header
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "shower.fill")
                        .font(.title)
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading) {
                        Text("Shower Descaling")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Fill in the details below")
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
                    SimpleFormSection(title: "3. Who completed this?") {
                        VStack(spacing: 12) {
                            TextField("Enter your name or initials", text: $completedBy)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.title3)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                        }
                    }
                    
                    // Shower Entries
                    SimpleFormSection(title: "4. Add Showers Cleaned") {
                        VStack(spacing: 16) {
                            ForEach(showerEntries.indices, id: \.self) { index in
                                SimpleShowerEntryCard(
                                    entry: $showerEntries[index],
                                    onDelete: { showerEntries.remove(at: index) }
                                )
                            }
                            
                            // Add New Entry Button
                            Button(action: addNewShowerEntry) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                    Text("Add Another Shower")
                                        .font(.headline)
                                }
                                .foregroundColor(.white)
                                .padding(.vertical, 16)
                                .padding(.horizontal, 24)
                                .background(Color.blue)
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
        .navigationTitle("Shower Descaling")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Add first entry automatically
            if showerEntries.isEmpty {
                addNewShowerEntry()
            }
        }
    }
    
    private var canSubmit: Bool {
        !selectedLocation.isEmpty && 
        !completedBy.isEmpty && 
        !showerEntries.isEmpty &&
        showerEntries.allSatisfy { !$0.showerType.isEmpty && !$0.roomNumber.isEmpty }
    }
    
    private func addNewShowerEntry() {
        let newEntry = SimpleShowerEntry()
        showerEntries.append(newEntry)
    }
    
    private func submitForm() {
        let form = ShowerDescalingForm(
            location: selectedLocation,
            completedBy: completedBy
        )
        
        for entry in showerEntries {
            let showerEntry = ShowerDescalingEntry(
                reference: "\(entry.showerType) \(entry.roomNumber)",
                location: "\(entry.roomType) - \(entry.showerType.lowercased())",
                completedBy: completedBy
            )
            showerEntry.date = selectedDate
            form.entries.append(showerEntry)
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
                    print("✅ Shower Descaling form saved successfully")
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

// MARK: - Simple Form Components

struct SimpleFormSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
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

struct SimpleSelectionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(isSelected ? .white : .primary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue : Color(.systemGray6))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Simple Shower Entry

struct SimpleShowerEntry {
    var showerType: String = ""
    var roomType: String = ""
    var roomNumber: String = ""
}

struct SimpleShowerEntryCard: View {
    @Binding var entry: SimpleShowerEntry
    let onDelete: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Shower Entry")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash.circle.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
            
            // Shower Type Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("What type of shower?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 12) {
                    ForEach(["Electric Shower", "Mixer Shower"], id: \.self) { type in
                        Button(action: { entry.showerType = type }) {
                            Text(type)
                                .font(.subheadline)
                                .foregroundColor(entry.showerType == type ? .white : .primary)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(entry.showerType == type ? Color.blue : Color(.systemGray5))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            
            // Room Type Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("What type of room?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 8) {
                    ForEach(["Bathroom", "En-suite", "Laundry", "Staff Shower", "Kitchen"], id: \.self) { room in
                        Button(action: { entry.roomType = room }) {
                            Text(room)
                                .font(.caption)
                                .foregroundColor(entry.roomType == room ? .white : .primary)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(entry.roomType == room ? Color.green : Color(.systemGray5))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            
            // Room Number
            VStack(alignment: .leading, spacing: 8) {
                Text("Room number or name?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("e.g., Room 1, Flat 2, Kitchen", text: $entry.roomNumber)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.headline)
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationView {
        SimpleShowerDescalingFormView()
    }
    .modelContainer(for: [ShowerDescalingForm.self], inMemory: true)
}
