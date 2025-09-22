//
//  StatusUpdateView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct StatusUpdateView: View {
    let callOutRequest: CallOutRequest
    @Binding var currentStatus: CallOutStatus
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var dataManager = DataManager.shared
    
    @State private var selectedStatus: CallOutStatus
    @State private var notes = ""
    @State private var estimatedDuration: TimeInterval?
    @State private var isSubmitting = false
    
    init(callOutRequest: CallOutRequest, currentStatus: Binding<CallOutStatus>) {
        self.callOutRequest = callOutRequest
        self._currentStatus = currentStatus
        self._selectedStatus = State(initialValue: callOutRequest.status)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background with subtle gradient
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemGray6).opacity(0.2),
                        Color(.systemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 28) {
                        // Header Section
                        headerSection
                        
                        // Status Selection Section
                        statusSelectionSection
                        
                        // Additional Info Section
                        if selectedStatus == .inProgress {
                            durationSection
                        }
                        
                        // Notes Section
                        notesSection
                        
                        // Submit Button
                        submitButtonSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 50)
                }
            }
            .navigationTitle("Update Status")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
                }
            }
        }
    }
    
    // MARK: - View Sections
    
    private var headerSection: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Update Call Out Status")
                        .font(.system(.title, design: .rounded, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primary, .primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("Update the current status of this call out request")
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.system(.title, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var statusSelectionSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Select New Status", icon: "arrow.clockwise.circle.fill")
            
            VStack(spacing: 16) {
                ForEach(CallOutStatus.allCases, id: \.self) { status in
                    StatusOptionView(
                        status: status,
                        isSelected: selectedStatus == status,
                        isDisabled: !canSelectStatus(status)
                    ) {
                        selectedStatus = status
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Estimated Duration", icon: "clock.fill")
            
            VStack(spacing: 20) {
                HStack(spacing: 16) {
                    Image(systemName: "clock.fill")
                        .font(.system(.body, weight: .semibold))
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text("How long will this take?")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                HStack(spacing: 12) {
                    ForEach([15, 30, 60, 120, 240], id: \.self) { minutes in
                        Button(action: {
                            estimatedDuration = TimeInterval(minutes * 60)
                        }) {
                            Text("\(minutes)m")
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(estimatedDuration == TimeInterval(minutes * 60) ? .white : .primary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(
                                            estimatedDuration == TimeInterval(minutes * 60) ?
                                            LinearGradient(
                                                colors: [.blue, .blue.opacity(0.8)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ) :
                                            LinearGradient(
                                                colors: [.clear, .clear],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(.blue.opacity(0.3), lineWidth: 1)
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Additional Notes", icon: "note.text.fill")
            
            VStack(spacing: 20) {
                UltraModernTextEditor(
                    title: "Notes",
                    text: $notes,
                    icon: "note.text.fill",
                    placeholder: "Add any additional notes about the status update...",
                    isRequired: false
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var submitButtonSection: some View {
        VStack(spacing: 20) {
            Button(action: updateStatus) {
                HStack(spacing: 14) {
                    if isSubmitting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.9)
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(.body, weight: .semibold))
                    }
                    
                    Text(isSubmitting ? "Updating..." : "Update Status")
                        .font(.system(.body, design: .rounded, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            !isSubmitting ?
                            LinearGradient(
                                colors: [.green, .green.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ) :
                            LinearGradient(
                                colors: [.gray, .gray.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(
                            color: !isSubmitting ? .green.opacity(0.3) : .gray.opacity(0.3),
                            radius: 8,
                            x: 0,
                            y: 4
                        )
                )
            }
            .disabled(isSubmitting)
            .scaleEffect(!isSubmitting ? 1.0 : 0.98)
            .animation(.easeInOut(duration: 0.15), value: isSubmitting)
        }
    }
    
    // MARK: - Helper Functions
    
    private func canSelectStatus(_ status: CallOutStatus) -> Bool {
        // Define the valid status transitions
        switch currentStatus {
        case .requested:
            return [.assigned, .cancelled].contains(status)
        case .assigned:
            return [.enRoute, .cancelled].contains(status)
        case .enRoute:
            return [.arrived, .cancelled].contains(status)
        case .arrived:
            return [.inProgress, .cancelled].contains(status)
        case .inProgress:
            return [.completed, .cancelled].contains(status)
        case .completed, .cancelled:
            return false
        }
    }
    
    private func updateStatus() {
        isSubmitting = true
        
        // Update the call out request
        callOutRequest.status = selectedStatus
        callOutRequest.updatedAt = Date()
        
        // Set specific timestamps based on status
        switch selectedStatus {
        case .assigned:
            callOutRequest.assignedAt = Date()
        case .enRoute:
            callOutRequest.startedAt = Date()
        case .arrived:
            callOutRequest.actualArrival = Date()
        case .completed:
            callOutRequest.completedAt = Date()
            if let duration = estimatedDuration {
                callOutRequest.actualDuration = duration
            }
        default:
            break
        }
        
        // Add note if provided
        if !notes.isEmpty {
            let note = CallOutNote(content: notes, author: "Current User") // TODO: Get from user session
            callOutRequest.notes.append(note)
        }
        
        // Save to database
        Task {
            await dataManager.saveCallOutRequest(callOutRequest)
            
            await MainActor.run {
                currentStatus = selectedStatus
                dismiss()
            }
        }
        
        isSubmitting = false
    }
}

// MARK: - Supporting Views

struct StatusOptionView: View {
    let status: CallOutStatus
    let isSelected: Bool
    let isDisabled: Bool
    let onTap: () -> Void
    
    private var circleFillColor: Color {
        let selectedColor = status.color
        let disabledColor = Color.gray.opacity(0.3)
        let defaultColor = Color.gray.opacity(0.1)
        
        if isSelected {
            return selectedColor
        } else if isDisabled {
            return disabledColor
        } else {
            return defaultColor
        }
    }
    
    private var iconForegroundColor: Color {
        let selectedColor = Color.white
        let disabledColor = Color.gray
        let defaultColor = status.color
        
        if isSelected {
            return selectedColor
        } else if isDisabled {
            return disabledColor
        } else {
            return defaultColor
        }
    }
    
    private var backgroundFillColor: Color {
        let selectedColor = status.color.opacity(0.1)
        let disabledColor = Color.gray.opacity(0.05)
        let defaultColor = Color.clear
        
        if isSelected {
            return selectedColor
        } else if isDisabled {
            return disabledColor
        } else {
            return defaultColor
        }
    }
    
    private var strokeColor: Color {
        let selectedColor = status.color.opacity(0.3)
        let disabledColor = Color.gray.opacity(0.2)
        let defaultColor = Color.gray.opacity(0.3)
        
        if isSelected {
            return selectedColor
        } else if isDisabled {
            return disabledColor
        } else {
            return defaultColor
        }
    }
    
    private var textForegroundColor: Color {
        let disabledColor = Color.gray
        let defaultColor = Color.primary
        
        if isDisabled {
            return disabledColor
        } else {
            return defaultColor
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(circleFillColor)
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: status.icon)
                        .font(.system(.body, weight: .semibold))
                        .foregroundColor(iconForegroundColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(status.rawValue)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundColor(textForegroundColor)
                    
                    Text(statusDescription(status))
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(.title2, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(backgroundFillColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(strokeColor, lineWidth: isSelected ? 2 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
    
    private func statusDescription(_ status: CallOutStatus) -> String {
        switch status {
        case .requested:
            return "Initial request created"
        case .assigned:
            return "Assigned to maintenance technician"
        case .enRoute:
            return "Technician is on the way"
        case .arrived:
            return "Technician has arrived at location"
        case .inProgress:
            return "Work is currently in progress"
        case .completed:
            return "All work has been completed"
        case .cancelled:
            return "Request has been cancelled"
        }
    }
}

#Preview {
    let sampleLocation = CallOutLocation(
        name: "PrimeLife Care Home - Central",
        address: "123 Main Street, London, SW1A 1AA",
        latitude: 51.5074,
        longitude: -0.1278,
        careHomeId: "central-001"
    )
    
    let sampleRequest = CallOutRequest(
        title: "Emergency Plumbing Issue",
        description: "Water leak in room 205",
        careHome: "PrimeLife Central",
        room: "205",
        issue: "Water leak",
        priority: .urgent,
        requestedBy: "Manager",
        headOfficeUsers: ["headoffice@primelife.com"],
        location: sampleLocation
    )
    
    return StatusUpdateView(callOutRequest: sampleRequest, currentStatus: .constant(.assigned))
        .modelContainer(for: [CallOutRequest.self], inMemory: true)
}
