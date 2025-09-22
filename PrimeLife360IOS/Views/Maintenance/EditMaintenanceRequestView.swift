//
//  EditMaintenanceRequestView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct EditMaintenanceRequestView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    let request: MaintenanceRequest
    
    @State private var title: String
    @State private var description: String
    @State private var location: String
    @State private var roomNumber: String
    @State private var selectedCategory: MaintenanceCategory
    @State private var selectedPriority: MaintenancePriority
    @State private var selectedStatus: MaintenanceStatus
    @State private var assignedTo: String
    @State private var estimatedCost: String
    @State private var actualCost: String
    @State private var isSubmitting = false
    
    init(request: MaintenanceRequest) {
        self.request = request
        self._title = State(initialValue: request.title)
        self._description = State(initialValue: request.requestDescription)
        self._location = State(initialValue: request.location)
        self._roomNumber = State(initialValue: request.roomNumber ?? "")
        self._selectedCategory = State(initialValue: request.category)
        self._selectedPriority = State(initialValue: request.priority)
        self._selectedStatus = State(initialValue: request.status)
        self._assignedTo = State(initialValue: request.assignedTo ?? "")
        self._estimatedCost = State(initialValue: request.estimatedCost?.formatted() ?? "")
        self._actualCost = State(initialValue: request.actualCost?.formatted() ?? "")
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header Section
                    headerSection
                    
                    // Basic Information Section
                    basicInfoSection
                    
                    // Classification Section
                    classificationSection
                    
                    // Assignment Section
                    assignmentSection
                    
                    // Cost Section
                    costSection
                    
                    // Completion Section
                    if selectedStatus == .completed && request.completedAt == nil {
                        completionSection
                    }
                    
                    // Bottom Spacing
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.95)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("Edit Request")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.primary)
                    .font(.system(.body, design: .rounded, weight: .medium))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveChanges) {
                        HStack(spacing: 6) {
                            if isSubmitting {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(.body, weight: .semibold))
                            }
                            Text("Save")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(
                                    isSubmitting ? 
                                    Color.blue.opacity(0.6) : 
                                    Color.blue
                                )
                        )
                    }
                    .disabled(isSubmitting)
                    .animation(.easeInOut(duration: 0.2), value: isSubmitting)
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
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Status Badge
            HStack {
                Spacer()
                HStack(spacing: 8) {
                    Image(systemName: selectedStatus.icon)
                        .font(.system(.caption, weight: .semibold))
                    Text(selectedStatus.rawValue)
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(selectedStatus.color)
                )
                Spacer()
            }
            
            // Title
            Text("Edit Maintenance Request")
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Basic Information Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            EditSectionHeader(title: "Request Details", icon: "doc.text.fill")
            
            VStack(spacing: 16) {
                // Title Field
                EditModernTextField(
                    title: "Title",
                    text: $title,
                    icon: "textformat.abc",
                    placeholder: "Enter request title"
                )
                
                // Location Field
                EditModernTextField(
                    title: "Location",
                    text: $location,
                    icon: "location.fill",
                    placeholder: "Enter location"
                )
                
                // Room Number Field
                EditModernTextField(
                    title: "Room Number",
                    text: $roomNumber,
                    icon: "door.garage.open",
                    placeholder: "Optional room number"
                )
                
                // Description Field
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "text.alignleft")
                            .foregroundColor(.blue)
                            .font(.system(.body, weight: .medium))
                        Text("Description")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                    
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .stroke(Color(.systemGray4), lineWidth: 1)
                            .frame(minHeight: 100)
                        
                        TextEditor(text: $description)
                            .padding(12)
                            .background(Color.clear)
                            .font(.system(.body, design: .rounded))
                            .scrollContentBackground(.hidden)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Classification Section
    private var classificationSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            EditSectionHeader(title: "Classification", icon: "tag.fill")
            
            VStack(spacing: 16) {
                // Category Picker
                EditModernPicker(
                    title: "Category",
                    selection: $selectedCategory,
                    icon: "folder.fill",
                    options: MaintenanceCategory.allCases
                ) { category in
                    HStack(spacing: 12) {
                        Image(systemName: category.icon)
                            .foregroundColor(category.color)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 20)
                        Text(category.rawValue)
                            .font(.system(.body, design: .rounded))
                        Spacer()
                    }
                }
                
                // Priority Picker
                EditModernPicker(
                    title: "Priority",
                    selection: $selectedPriority,
                    icon: "exclamationmark.triangle.fill",
                    options: MaintenancePriority.allCases
                ) { priority in
                    HStack(spacing: 12) {
                        Image(systemName: priority.icon)
                            .foregroundColor(priority.color)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 20)
                        Text(priority.rawValue)
                            .font(.system(.body, design: .rounded))
                        Spacer()
                    }
                }
                
                // Status Picker
                EditModernPicker(
                    title: "Status",
                    selection: $selectedStatus,
                    icon: "circle.fill",
                    options: MaintenanceStatus.allCases
                ) { status in
                    HStack(spacing: 12) {
                        Image(systemName: status.icon)
                            .foregroundColor(status.color)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 20)
                        Text(status.rawValue)
                            .font(.system(.body, design: .rounded))
                        Spacer()
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Assignment Section
    private var assignmentSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            EditSectionHeader(title: "Assignment", icon: "person.fill")
            
            EditModernTextField(
                title: "Assigned To",
                text: $assignedTo,
                icon: "person.circle.fill",
                placeholder: "Optional assignment"
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Cost Section
    private var costSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            EditSectionHeader(title: "Cost Information", icon: "dollarsign.circle.fill")
            
            VStack(spacing: 16) {
                EditModernTextField(
                    title: "Estimated Cost",
                    text: $estimatedCost,
                    icon: "chart.line.uptrend.xyaxis",
                    placeholder: "Optional estimated cost",
                    keyboardType: .decimalPad
                )
                
                EditModernTextField(
                    title: "Actual Cost",
                    text: $actualCost,
                    icon: "checkmark.circle.fill",
                    placeholder: "Optional actual cost",
                    keyboardType: .decimalPad
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Completion Section
    private var completionSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            EditSectionHeader(title: "Completion", icon: "checkmark.seal.fill")
            
            Button(action: markAsCompleted) {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(.title3, weight: .semibold))
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Mark as Completed")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundColor(.white)
                        Text("Set completion date to now")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(.title3, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [.green, .green.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    private func saveChanges() {
        isSubmitting = true
        
        // Track changes for audit log
        var changes: [(String, String?, String?)] = []
        
        if request.title != title {
            changes.append(("title", request.title, title))
            request.title = title
        }
        
        if request.requestDescription != description {
            changes.append(("description", request.requestDescription, description))
            request.requestDescription = description
        }
        
        if request.location != location {
            changes.append(("location", request.location, location))
            request.location = location
        }
        
        let newRoomNumber = roomNumber.isEmpty ? nil : roomNumber
        if request.roomNumber != newRoomNumber {
            changes.append(("roomNumber", request.roomNumber, newRoomNumber))
            request.roomNumber = newRoomNumber
        }
        
        if request.category != selectedCategory {
            changes.append(("category", request.category.rawValue, selectedCategory.rawValue))
            request.category = selectedCategory
        }
        
        if request.priority != selectedPriority {
            changes.append(("priority", request.priority.rawValue, selectedPriority.rawValue))
            request.priority = selectedPriority
        }
        
        if request.status != selectedStatus {
            changes.append(("status", request.status.rawValue, selectedStatus.rawValue))
            request.status = selectedStatus
        }
        
        let newAssignedTo = assignedTo.isEmpty ? nil : assignedTo
        if request.assignedTo != newAssignedTo {
            changes.append(("assignedTo", request.assignedTo, newAssignedTo))
            request.assignedTo = newAssignedTo
        }
        
        // Update costs
        let newEstimatedCost = Double(estimatedCost)
        if request.estimatedCost != newEstimatedCost {
            changes.append(("estimatedCost", request.estimatedCost?.formatted(), newEstimatedCost?.formatted()))
            request.estimatedCost = newEstimatedCost
        }
        
        let newActualCost = Double(actualCost)
        if request.actualCost != newActualCost {
            changes.append(("actualCost", request.actualCost?.formatted(), newActualCost?.formatted()))
            request.actualCost = newActualCost
        }
        
        request.updatedAt = Date()
        
        // Create audit log entries for each change
        for (fieldName, oldValue, newValue) in changes {
            let auditLog = MaintenanceAuditLog(
                action: .updated,
                fieldName: fieldName,
                oldValue: oldValue,
                newValue: newValue,
                performedBy: "Current User", // In a real app, this would be the logged-in user
                notes: "Field updated via edit form"
            )
            auditLog.maintenanceRequest = request
            request.auditLog.append(auditLog)
        }
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveMaintenanceRequest(request)
            
            // Send notification for status changes
            if request.status == .completed {
                NotificationService.shared.sendMaintenanceCompleted(request)
            } else {
                NotificationService.shared.sendMaintenanceRequestUpdated(request)
            }
            
            await MainActor.run {
                dismiss()
            }
        }
    }
    
    private func markAsCompleted() {
        request.status = .completed
        request.completedAt = Date()
        request.updatedAt = Date()
        
        Task {
            await dataManager.saveMaintenanceRequest(request)
            
            await MainActor.run {
                dismiss()
            }
        }
    }
}

// MARK: - Supporting Views

struct EditSectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.system(.title3, weight: .semibold))
                .frame(width: 24)
            
            Text(title)
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

struct EditModernTextField: View {
    let title: String
    @Binding var text: String
    let icon: String
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .font(.system(.body, weight: .medium))
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            TextField(placeholder, text: $text)
                .font(.system(.body, design: .rounded))
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
                .keyboardType(keyboardType)
        }
    }
}

struct EditModernPicker<SelectionValue: Hashable, Content: View>: View {
    let title: String
    @Binding var selection: SelectionValue
    let icon: String
    let options: [SelectionValue]
    @ViewBuilder let content: (SelectionValue) -> Content
    
    @State private var showingPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .font(.system(.body, weight: .medium))
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Button(action: { 
                print("Picker button tapped for: \(title)")
                showingPicker = true 
            }) {
                HStack {
                    content(selection)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.system(.caption, weight: .medium))
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
        }
        .sheet(isPresented: $showingPicker) {
            NavigationView {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(options, id: \.self) { option in
                            Button(action: {
                                print("Option selected: \(option)")
                                selection = option
                                showingPicker = false
                            }) {
                                HStack {
                                    content(option)
                                    Spacer()
                                    if selection == option {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.blue)
                                            .font(.system(.body, weight: .semibold))
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    selection == option ? 
                                    Color.blue.opacity(0.1) : 
                                    Color.clear
                                )
                            }
                            .buttonStyle(.plain)
                            
                            if option != options.last {
                                Divider()
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                }
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            showingPicker = false
                        }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }
}

#Preview {
    EditMaintenanceRequestView(
        request: MaintenanceRequest(
            title: "Broken Light Fixture",
            description: "The light fixture in the main lounge is not working properly.",
            location: "Main Lounge",
            roomNumber: "Lounge A",
            careHome: "PrimeLife Care Home",
            category: .electrical,
            priority: .high,
            reportedBy: "John Smith"
        )
    )
    .modelContainer(for: [MaintenanceRequest.self], inMemory: true)
}
