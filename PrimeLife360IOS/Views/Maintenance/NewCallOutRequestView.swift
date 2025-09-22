//
//  NewCallOutRequestView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import MapKit

struct NewCallOutRequestView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var title = ""
    @State private var description = ""
    @State private var careHome = ""
    @State private var room = ""
    @State private var issue = ""
    @State private var selectedPriority: CallOutPriority = .medium
    @State private var isSubmitting = false
    @State private var showingLocationPicker = false
    @State private var selectedLocation: CallOutLocation?
    
    private var isFormValid: Bool {
        !title.isEmpty && !description.isEmpty && !careHome.isEmpty && !room.isEmpty && !issue.isEmpty && selectedLocation != nil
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
                        // Hero Header
                        heroHeaderSection
                        
                        // Request Details Section
                        requestDetailsSection
                        
                        // Location Section
                        locationSection
                        
                        // Priority Section
                        prioritySection
                        
                        // Preview Section
                        if isFormValid {
                            previewSection
                        }
                        
                        // Submit Button
                        submitButtonSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 50)
                }
            }
            .navigationTitle("Call Out Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
                }
                
                // Removed problematic keyboard accessory view to prevent AutoLayout constraint conflicts
            }
            .onTapGesture {
                hideKeyboard()
            }
            .sheet(isPresented: $showingLocationPicker) {
                LocationPickerView(selectedLocation: $selectedLocation)
            }
        }
    }
    
    // MARK: - View Sections
    
    private var heroHeaderSection: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Emergency Call Out")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primary, .primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("Request immediate maintenance assistance for urgent issues")
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.red.opacity(0.1), .orange.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "phone.fill")
                        .font(.system(.title, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.red, .orange],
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
                        .stroke(
                            LinearGradient(
                                colors: [.red.opacity(0.2), .orange.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
    
    private var requestDetailsSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Request Details", icon: "doc.text.fill")
            
            VStack(spacing: 20) {
                // Title Field
                UltraModernTextField(
                    title: "Title",
                    text: $title,
                    icon: "textformat.abc",
                    placeholder: "Brief description of the issue",
                    isRequired: true
                )
                
                // Care Home Field
                UltraModernTextField(
                    title: "Care Home",
                    text: $careHome,
                    icon: "building.2.fill",
                    placeholder: "Name of the care home",
                    isRequired: true
                )
                
                // Room Field
                UltraModernTextField(
                    title: "Room",
                    text: $room,
                    icon: "door.garage.open",
                    placeholder: "Room number or location",
                    isRequired: true
                )
                
                // Issue Field
                UltraModernTextField(
                    title: "Issue",
                    text: $issue,
                    icon: "exclamationmark.triangle.fill",
                    placeholder: "What is the problem?",
                    isRequired: true
                )
                
                // Description Field
                UltraModernTextEditor(
                    title: "Description",
                    text: $description,
                    icon: "doc.text.fill",
                    placeholder: "Detailed description of the maintenance issue...",
                    isRequired: true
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
    
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Location", icon: "location.fill")
            
            VStack(spacing: 20) {
                Button(action: { showingLocationPicker = true }) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 50, height: 50)
                            
                            Image(systemName: "location.fill")
                                .font(.system(.title2, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Select Location")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            if let location = selectedLocation {
                                Text(location.name)
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundColor(.secondary)
                            } else {
                                Text("Choose the care home location")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(.body, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.quaternary.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        selectedLocation != nil ? Color.blue.opacity(0.5) : Color.gray.opacity(0.3),
                                        lineWidth: selectedLocation != nil ? 2 : 1
                                    )
                            )
                    )
                }
                .buttonStyle(.plain)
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
    
    private var prioritySection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Priority Level", icon: "exclamationmark.triangle.fill")
            
            VStack(spacing: 20) {
                UltraModernPicker(
                    title: "Priority",
                    selection: $selectedPriority,
                    icon: "exclamationmark.triangle.fill",
                    options: CallOutPriority.allCases
                ) { priority in
                    HStack(spacing: 10) {
                        Image(systemName: priority.icon)
                            .font(.system(.body, weight: .medium))
                            .foregroundColor(priority.color)
                            .frame(width: 20)
                        
                        Text(priority.rawValue)
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Spacer()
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
    
    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            EditSectionHeader(title: "Preview", icon: "eye.fill")
            
            CallOutRequestPreview(
                title: title,
                description: description,
                careHome: careHome,
                room: room,
                issue: issue,
                priority: selectedPriority,
                location: selectedLocation
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    private var submitButtonSection: some View {
        VStack(spacing: 20) {
            Button(action: submitCallOutRequest) {
                HStack(spacing: 14) {
                    if isSubmitting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.9)
                    } else {
                        Image(systemName: "phone.fill")
                            .font(.system(.body, weight: .semibold))
                    }
                    
                    Text(isSubmitting ? "Submitting..." : "Request Call Out")
                        .font(.system(.body, design: .rounded, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            isFormValid && !isSubmitting ?
                            LinearGradient(
                                colors: [.red, .red.opacity(0.8)],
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
                            color: isFormValid && !isSubmitting ? .red.opacity(0.3) : .gray.opacity(0.3),
                            radius: 8,
                            x: 0,
                            y: 4
                        )
                )
            }
            .disabled(!isFormValid || isSubmitting)
            .scaleEffect(isFormValid && !isSubmitting ? 1.0 : 0.98)
            .animation(.easeInOut(duration: 0.15), value: isFormValid)
            
            if !isFormValid {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(.caption, weight: .medium))
                        .foregroundColor(.orange)
                    
                    Text("Please fill in all required fields and select a location")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .multilineTextAlignment(.center)
            }
        }
    }
    
    private func submitCallOutRequest() {
        guard let location = selectedLocation else { return }
        
        isSubmitting = true
        
        // Create the call-out request
        let callOutRequest = CallOutRequest(
            title: title,
            description: description,
            careHome: careHome,
            room: room,
            issue: issue,
            priority: selectedPriority,
            requestedBy: "Current User", // TODO: Get from user session
            headOfficeUsers: ["headoffice@primelife.com"], // TODO: Get from settings
            location: location
        )
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveCallOutRequest(callOutRequest)
            
            await MainActor.run {
                // Check if there was an error
                if let errorMessage = dataManager.errorMessage {
                    print("⚠️ Save error: \(errorMessage)")
                } else {
                    // Process the call-out request with automatic assignment and notifications
                    OnCallService.shared.processCallOutRequest(callOutRequest, context: modelContext)
                    
                    // Also send the existing notification for compatibility
                    NotificationService.shared.sendCallOutRequestCreated(callOutRequest)
                    
                    // Force a small delay to ensure data is saved
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        dismiss()
                    }
                }
            }
        }
        
        isSubmitting = false
    }
}

// MARK: - Supporting Views

struct CallOutRequestPreview: View {
    let title: String
    let description: String
    let careHome: String
    let room: String
    let issue: String
    let priority: CallOutPriority
    let location: CallOutLocation?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with title and badges
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "building.2.fill")
                            .font(.system(.caption, weight: .medium))
                            .foregroundColor(.blue)
                        
                        Text("\(careHome) - Room \(room)")
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    // Priority Badge
                    HStack(spacing: 6) {
                        Image(systemName: priority.icon)
                            .font(.system(.caption, weight: .semibold))
                        Text(priority.rawValue)
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(priority.color)
                    )
                    
                    // Call Out Badge
                    HStack(spacing: 6) {
                        Image(systemName: "phone.fill")
                            .font(.system(.caption, weight: .semibold))
                        Text("Call Out")
                            .font(.system(.caption, design: .rounded, weight: .medium))
                    }
                    .foregroundColor(.red)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.red.opacity(0.1))
                            .overlay(
                                Capsule()
                                    .stroke(.red.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
            }
            
            // Issue
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(.caption, weight: .medium))
                        .foregroundColor(.orange)
                    
                    Text("Issue")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                
                Text(issue)
                    .font(.system(.body, design: .rounded))
                    .foregroundColor(.primary)
                    .lineLimit(2)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.orange.opacity(0.1))
            )
            
            // Description
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "doc.text.fill")
                        .font(.system(.caption, weight: .medium))
                        .foregroundColor(.blue)
                    
                    Text("Description")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                
                Text(description)
                    .font(.system(.body, design: .rounded))
                    .foregroundColor(.primary)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.quaternary.opacity(0.3))
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [.red.opacity(0.2), .orange.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

struct LocationPickerView: View {
    @Binding var selectedLocation: CallOutLocation?
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var locations: [CallOutLocation] = []
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search locations...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.quaternary.opacity(0.3))
                )
                .padding(.horizontal)
                
                // Locations List
                List {
                    ForEach(filteredLocations, id: \.id) { location in
                        LocationRowView(
                            location: location,
                            isSelected: selectedLocation?.id == location.id
                        ) {
                            selectedLocation = location
                            dismiss()
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Select Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadSampleLocations()
            }
        }
    }
    
    private var filteredLocations: [CallOutLocation] {
        if searchText.isEmpty {
            return locations
        } else {
            return locations.filter { location in
                location.name.localizedCaseInsensitiveContains(searchText) ||
                location.address.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    private func loadSampleLocations() {
        // Convert PrimeLife care homes to CallOutLocation objects
        locations = PrimeLifeCareHomes.allCareHomes.map { careHome in
            CallOutLocation(
                name: careHome.name,
                address: careHome.fullAddress,
                latitude: 51.5074, // Default London coordinates - can be updated with actual coordinates
                longitude: -0.1278,
                careHomeId: careHome.id
            )
        }
    }
}

struct LocationRowView: View {
    let location: CallOutLocation
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "location.fill")
                        .font(.system(.title2, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(location.name)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Text(location.address)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(.title2, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NewCallOutRequestView()
        .modelContainer(for: [CallOutRequest.self, CallOutLocation.self], inMemory: true)
}
