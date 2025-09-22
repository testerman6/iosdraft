//
//  NewMaintenanceRequestView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import PhotosUI

struct NewMaintenanceRequestView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var title = ""
    @State private var description = ""
    @State private var location = ""
    @State private var roomNumber = ""
    @State private var selectedCareHome: CareHome? = nil
    @State private var selectedCategory: MaintenanceCategory = .other
    @State private var selectedPriority: MaintenancePriority = .medium
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var capturedImages: [UIImage] = []
    @State private var showingCamera = false
    @State private var showingImagePicker = false
    @State private var showingCareHomePicker = false
    @State private var isSubmitting = false
    @State private var showErrorAlert = false
    @State private var errorAlertMessage = ""
    
    private var isFormValid: Bool {
        !title.isEmpty && selectedCareHome != nil && !description.isEmpty && !location.isEmpty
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
                        
                        // Classification Section
                        classificationSection
                        
                        // Photos Section
                        photosSection
                        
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
            .navigationTitle("New Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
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
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorAlertMessage)
            }
            .sheet(isPresented: $showingCamera) {
                CameraView { image in
                    capturedImages.append(image)
                }
            }
            .onChange(of: selectedPhotos) { _, newPhotos in
                Task {
                    for photo in newPhotos {
                        if let data = try? await photo.loadTransferable(type: Data.self),
                           let image = UIImage(data: data) {
                            capturedImages.append(image)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - View Sections
    
    private var heroHeaderSection: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Create New Request")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primary, .primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("Report a maintenance issue quickly and efficiently")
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
                    
                    Image(systemName: "wrench.and.screwdriver.fill")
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
                        .stroke(
                            LinearGradient(
                                colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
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
                    placeholder: "Enter request title",
                    isRequired: true
                )
                
                // Location Field
                UltraModernTextField(
                    title: "Location",
                    text: $location,
                    icon: "location.fill",
                    placeholder: "Where is the issue?",
                    isRequired: true
                )
                
                // Room Number Field
                UltraModernTextField(
                    title: "Room Number",
                    text: $roomNumber,
                    icon: "door.garage.open",
                    placeholder: "Optional room number",
                    isRequired: false
                )
                
                // Description Field
                UltraModernTextEditor(
                    title: "Description",
                    text: $description,
                    icon: "doc.text.fill",
                    placeholder: "Describe the maintenance issue in detail...",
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
    
    private var classificationSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Classification", icon: "tag.fill")
            
            VStack(spacing: 20) {
                UltraModernPicker(
                    title: "Category",
                    selection: $selectedCategory,
                    icon: "folder.fill",
                    options: MaintenanceCategory.allCases
                ) { category in
                    HStack(spacing: 10) {
                        Image(systemName: category.icon)
                            .font(.system(.body, weight: .medium))
                            .foregroundColor(category.color)
                            .frame(width: 20)
                        
                        Text(category.rawValue)
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                }
                
                UltraModernPicker(
                    title: "Priority",
                    selection: $selectedPriority,
                    icon: "exclamationmark.triangle.fill",
                    options: MaintenancePriority.allCases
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
    
    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Photos", icon: "camera.fill")
            
            VStack(spacing: 20) {
                // Photo Action Buttons
                HStack(spacing: 16) {
                    Button(action: { showingCamera = true }) {
                        HStack(spacing: 10) {
                            Image(systemName: "camera.fill")
                                .font(.system(.body, weight: .semibold))
                            Text("Camera")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .blue.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
                        )
                    }
                    .scaleEffect(1.0)
                    .animation(.easeInOut(duration: 0.1), value: showingCamera)
                    
                    PhotosPicker(
                        selection: $selectedPhotos,
                        maxSelectionCount: 5,
                        matching: .images
                    ) {
                        HStack(spacing: 10) {
                            Image(systemName: "photo.on.rectangle")
                                .font(.system(.body, weight: .semibold))
                            Text("Gallery")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [.purple, .purple.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .purple.opacity(0.3), radius: 4, x: 0, y: 2)
                        )
                    }
                    
                    Spacer()
                }
                
                // Photo Grid
                if !capturedImages.isEmpty {
                    PhotoGridView(images: $capturedImages)
                } else {
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "photo.badge.plus")
                                .font(.system(.title, weight: .medium))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        VStack(spacing: 8) {
                            Text("No photos added yet")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Text("Add photos to help describe the issue")
                                .font(.system(.caption, design: .rounded))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.quaternary.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        LinearGradient(
                                            colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        style: StrokeStyle(lineWidth: 1, dash: [8, 4])
                                    )
                            )
                    )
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
            
            MaintenanceRequestPreview(
                title: title,
                description: description,
                location: location,
                roomNumber: roomNumber,
                category: selectedCategory,
                priority: selectedPriority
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
            Button(action: submitRequest) {
                HStack(spacing: 14) {
                    if isSubmitting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.9)
                    } else {
                        Image(systemName: "paperplane.fill")
                            .font(.system(.body, weight: .semibold))
                    }
                    
                    Text(isSubmitting ? "Submitting..." : "Submit Request")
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
                            color: isFormValid && !isSubmitting ? .green.opacity(0.3) : .gray.opacity(0.3),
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
                    
                    Text("Please fill in all required fields")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .multilineTextAlignment(.center)
            }
        }
    }
    
    private func submitRequest() {
        isSubmitting = true
        
        // Create the maintenance request
        let request = MaintenanceRequest(
            title: title,
            description: description,
            location: location,
            roomNumber: roomNumber.isEmpty ? nil : roomNumber,
            careHome: selectedCareHome?.name ?? "Default Care Home",
            category: selectedCategory,
            priority: selectedPriority,
            reportedBy: "Current User" // TODO: Get from user session
        )
        
        // Add photos to the request
        for image in capturedImages {
            if let imageData = image.jpegData(compressionQuality: 0.8) {
                let photo = MaintenancePhoto(
                    imageData: imageData,
                    takenBy: "Current User" // TODO: Get from user session
                )
                request.photos.append(photo)
            }
        }
        
        // Add initial audit log entry
        let initialAuditLog = MaintenanceAuditLog(
            action: .created,
            performedBy: "Current User", // TODO: Get from user session
            notes: "Maintenance request created"
        )
        initialAuditLog.maintenanceRequest = request
        request.auditLog.append(initialAuditLog)
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveMaintenanceRequest(request)
            
            await MainActor.run {
                // Check if there was an error
                if let errorMessage = dataManager.errorMessage {
                    // Show error to user but don't dismiss
                    print("⚠️ Save error: \(errorMessage)")
                    // Show user-friendly error message
                    showErrorAlert = true
                    errorAlertMessage = "Failed to save maintenance request. Please try again."
                } else {
                    // Send notification only if save was successful
                    if request.priority == .urgent || request.priority == .emergency {
                        NotificationService.shared.sendUrgentMaintenanceAlert(request)
                    } else {
                        NotificationService.shared.sendMaintenanceRequestCreated(request)
                    }
                    
                    dismiss()
                }
                
                // Reset submitting state after completion
                isSubmitting = false
            }
        }
    }
}

// MARK: - Ultra Modern Components

struct UltraModernTextField: View {
    let title: String
    @Binding var text: String
    let icon: String
    let placeholder: String
    let isRequired: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(.body, weight: .medium))
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                Text(title)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                if isRequired {
                    Text("*")
                        .font(.system(.body, weight: .bold))
                        .foregroundColor(.red)
                }
                
                Spacer()
            }
            
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.quaternary.opacity(0.2))
                    .frame(height: 52)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                text.isEmpty ? Color.gray.opacity(0.3) : Color.blue.opacity(0.5),
                                lineWidth: text.isEmpty ? 1 : 2
                            )
                    )
                
                HStack(spacing: 12) {
                    if text.isEmpty {
                        Text(placeholder)
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding(.leading, 16)
                    }
                    
                    Spacer()
                }
                
                TextField("", text: $text)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .padding(.horizontal, 16)
                    .background(Color.clear)
            }
        }
    }
}

struct UltraModernTextEditor: View {
    let title: String
    @Binding var text: String
    let icon: String
    let placeholder: String
    let isRequired: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(.body, weight: .medium))
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                Text(title)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                if isRequired {
                    Text("*")
                        .font(.system(.body, weight: .bold))
                        .foregroundColor(.red)
                }
                
                Spacer()
            }
            
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.quaternary.opacity(0.2))
                    .frame(minHeight: 120)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                text.isEmpty ? Color.gray.opacity(0.3) : Color.blue.opacity(0.5),
                                lineWidth: text.isEmpty ? 1 : 2
                            )
                    )
                
                if text.isEmpty {
                    Text(placeholder)
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                }
                
                TextEditor(text: $text)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.clear)
            }
        }
    }
}

struct UltraModernPicker<SelectionValue: Hashable, Content: View>: View {
    let title: String
    @Binding var selection: SelectionValue
    let icon: String
    let options: [SelectionValue]
    @ViewBuilder let content: (SelectionValue) -> Content
    
    @State private var showingPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(.body, weight: .medium))
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                Text(title)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            Button(action: { showingPicker = true }) {
                HStack(spacing: 12) {
                    content(selection)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(.body, weight: .medium))
                        .foregroundColor(.secondary)
                        .rotationEffect(.degrees(showingPicker ? 180 : 0))
                        .animation(.easeInOut(duration: 0.2), value: showingPicker)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.quaternary.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(.plain)
        }
        .sheet(isPresented: $showingPicker) {
            NavigationView {
                List {
                    ForEach(options, id: \.self) { option in
                        Button(action: {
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
                        }
                        .buttonStyle(.plain)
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
        }
    }
}

// MARK: - Supporting Views

struct PhotoGridView: View {
    @Binding var images: [UIImage]
    
    var body: some View {
        VStack(spacing: 12) {
            if images.count > 0 {
                HStack(spacing: 12) {
                    if images.count > 0 {
                        PhotoGridItem(image: images[0], index: 0, onDelete: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                _ = images.remove(at: 0)
                            }
                        })
                    }
                    if images.count > 1 {
                        PhotoGridItem(image: images[1], index: 1, onDelete: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                _ = images.remove(at: 1)
                            }
                        })
                    }
                    if images.count > 2 {
                        PhotoGridItem(image: images[2], index: 2, onDelete: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                _ = images.remove(at: 2)
                            }
                        })
                    }
                    Spacer()
                }
            }
            
            if images.count > 3 {
                HStack(spacing: 12) {
                    if images.count > 3 {
                        PhotoGridItem(image: images[3], index: 3, onDelete: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                _ = images.remove(at: 3)
                            }
                        })
                    }
                    if images.count > 4 {
                        PhotoGridItem(image: images[4], index: 4, onDelete: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                _ = images.remove(at: 4)
                            }
                        })
                    }
                    Spacer()
                }
            }
        }
    }
}

struct PhotoGridItem: View {
    let image: UIImage
    let index: Int
    let onDelete: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
                )
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(.title3, weight: .semibold))
                    .foregroundColor(.white)
                    .background(
                        Circle()
                            .fill(.black.opacity(0.6))
                            .frame(width: 24, height: 24)
                    )
            }
            .offset(x: 8, y: -8)
        }
    }
}

struct MaintenanceRequestPreview: View {
    let title: String
    let description: String
    let location: String
    let roomNumber: String
    let category: MaintenanceCategory
    let priority: MaintenancePriority
    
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
                        Image(systemName: "location.fill")
                            .font(.system(.caption, weight: .medium))
                            .foregroundColor(.blue)
                        
                        Text(location + (roomNumber.isEmpty ? "" : " - Room \(roomNumber)"))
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
                    
                    // Category Badge
                    HStack(spacing: 6) {
                        Image(systemName: category.icon)
                            .font(.system(.caption, weight: .semibold))
                        Text(category.rawValue)
                            .font(.system(.caption, design: .rounded, weight: .medium))
                    }
                    .foregroundColor(category.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(category.color.opacity(0.1))
                            .overlay(
                                Capsule()
                                    .stroke(category.color.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
            }
            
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
                                colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

struct CameraView: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage {
                parent.onImageCaptured(image)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    NewMaintenanceRequestView()
        .modelContainer(for: [MaintenanceRequest.self], inMemory: true)
}
