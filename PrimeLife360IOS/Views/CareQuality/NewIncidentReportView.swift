import SwiftUI
import SwiftData
import PhotosUI

struct NewIncidentReportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var incidentType: IncidentType = .fall
    @State private var severity: IncidentSeverity = .minor
    @State private var title = ""
    @State private var description = ""
    @State private var location = ""
    @State private var incidentDate = Date()
    @State private var witnesses: [String] = []
    @State private var newWitness = ""
    @State private var immediateActions: [String] = []
    @State private var newImmediateAction = ""
    @State private var followUpActions: [String] = []
    @State private var newFollowUpAction = ""
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var photoData: [Data] = []
    @State private var showingPhotoPicker = false
    @State private var isSubmitting = false
    
    private var isFormValid: Bool {
        !title.isEmpty && !description.isEmpty && !location.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header with glassmorphism
                    headerSection
                    
                    // Basic Information
                    basicInfoSection
                    
                    // Incident Details
                    incidentDetailsSection
                    
                    // Witnesses
                    witnessesSection
                    
                    // Actions Taken
                    actionsSection
                    
                    // Photo Documentation
                    photoSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("New Incident Report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Submit") {
                        submitIncidentReport()
                    }
                    .disabled(!isFormValid || isSubmitting)
                    .fontWeight(.semibold)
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
        .photosPicker(
            isPresented: $showingPhotoPicker,
            selection: $selectedPhotos,
            maxSelectionCount: 5,
            matching: .images
        )
        .onChange(of: selectedPhotos) { _, newValue in
            Task {
                await loadPhotos()
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Incident Report")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Document and track safety incidents")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Basic Information Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Basic Information", icon: "info.circle.fill")
            
            VStack(spacing: 16) {
                // Incident Type
                VStack(alignment: .leading, spacing: 8) {
                    Text("Incident Type")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Picker("Incident Type", selection: $incidentType) {
                        ForEach(IncidentType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.regularMaterial)
                    )
                }
                
                // Severity
                VStack(alignment: .leading, spacing: 8) {
                    Text("Severity Level")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Picker("Severity", selection: $severity) {
                        ForEach(IncidentSeverity.allCases, id: \.self) { severity in
                            Text(severity.rawValue).tag(severity)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Title
                VStack(alignment: .leading, spacing: 8) {
                    Text("Title")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    TextField("Brief description of the incident", text: $title)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                }
                
                // Location
                VStack(alignment: .leading, spacing: 8) {
                    Text("Location")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    TextField("Where did the incident occur?", text: $location)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                }
                
                // Incident Date
                VStack(alignment: .leading, spacing: 8) {
                    Text("Incident Date & Time")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    DatePicker("", selection: $incidentDate, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Incident Details Section
    private var incidentDetailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Incident Details", icon: "doc.text.fill")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Description")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                TextField("Provide a detailed description of what happened...", text: $description, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(5...10)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.regularMaterial)
                    )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Witnesses Section
    private var witnessesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Witnesses", icon: "person.2.fill")
            
            VStack(spacing: 12) {
                // Add witness
                HStack {
                    TextField("Add witness name", text: $newWitness)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                    
                    Button("Add") {
                        if !newWitness.isEmpty {
                            witnesses.append(newWitness)
                            newWitness = ""
                        }
                    }
                    .disabled(newWitness.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                
                // Witness list
                if !witnesses.isEmpty {
                    LazyVStack(spacing: 8) {
                        ForEach(witnesses.indices, id: \.self) { index in
                            HStack {
                                Text(witnesses[index])
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                
                                Spacer()
                                
                                Button {
                                    witnesses.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.red)
                                }
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.regularMaterial)
                            )
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Actions Section
    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Actions Taken", icon: "checkmark.circle.fill")
            
            VStack(spacing: 16) {
                // Immediate Actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Immediate Actions")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    HStack {
                        TextField("Describe immediate action taken", text: $newImmediateAction)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.regularMaterial)
                            )
                        
                        Button("Add") {
                            if !newImmediateAction.isEmpty {
                                immediateActions.append(newImmediateAction)
                                newImmediateAction = ""
                            }
                        }
                        .disabled(newImmediateAction.isEmpty)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                    
                    if !immediateActions.isEmpty {
                        LazyVStack(spacing: 8) {
                            ForEach(immediateActions.indices, id: \.self) { index in
                                HStack {
                                    Text(immediateActions[index])
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                    
                                    Spacer()
                                    
                                    Button {
                                        immediateActions.remove(at: index)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(.red)
                                    }
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(.regularMaterial)
                                )
                            }
                        }
                    }
                }
                
                // Follow-up Actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Follow-up Actions")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    HStack {
                        TextField("Describe follow-up action needed", text: $newFollowUpAction)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.regularMaterial)
                            )
                        
                        Button("Add") {
                            if !newFollowUpAction.isEmpty {
                                followUpActions.append(newFollowUpAction)
                                newFollowUpAction = ""
                            }
                        }
                        .disabled(newFollowUpAction.isEmpty)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                    
                    if !followUpActions.isEmpty {
                        LazyVStack(spacing: 8) {
                            ForEach(followUpActions.indices, id: \.self) { index in
                                HStack {
                                    Text(followUpActions[index])
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                    
                                    Spacer()
                                    
                                    Button {
                                        followUpActions.remove(at: index)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(.red)
                                    }
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(.regularMaterial)
                                )
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Photo Section
    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Photo Documentation", icon: "camera.fill")
            
            VStack(spacing: 12) {
                Button {
                    showingPhotoPicker = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                        
                        Text("Add Photos")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.blue)
                        
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.regularMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(.blue, lineWidth: 1)
                            )
                    )
                }
                
                if !photoData.isEmpty {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach(photoData.indices, id: \.self) { index in
                            if let image = UIImage(data: photoData[index]) {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 80, height: 80)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(
                                        Button {
                                            photoData.remove(at: index)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.white)
                                                .background(.black.opacity(0.6), in: Circle())
                                        }
                                        .padding(4),
                                        alignment: .topTrailing
                                    )
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Helper Methods
    private func loadPhotos() async {
        photoData.removeAll()
        
        for item in selectedPhotos {
            if let data = try? await item.loadTransferable(type: Data.self) {
                photoData.append(data)
            }
        }
    }
    
    private func submitIncidentReport() {
        isSubmitting = true
        
        let incident = IncidentReport(
            incidentType: incidentType,
            severity: severity,
            title: title,
            description: description,
            location: location,
            incidentDate: incidentDate,
            reportedBy: "Current User", // This would be the actual logged-in user
            witnesses: witnesses,
            immediateActions: immediateActions,
            followUpActions: followUpActions
        )
        
        // Add photos to incident
        for (index, data) in photoData.enumerated() {
            let photo = IncidentPhoto(
                incidentId: incident.id,
                imageData: data,
                caption: "Photo \(index + 1)",
                takenBy: "Current User"
            )
            incident.photos.append(photo)
        }
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveIncidentReport(incident)
            
            await MainActor.run {
                dismiss()
            }
        }
        
        isSubmitting = false
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
            
            Spacer()
        }
    }
}

#Preview {
    NewIncidentReportView()
        .modelContainer(for: [IncidentReport.self, IncidentPhoto.self, IncidentComment.self])
}
