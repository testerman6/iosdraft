import SwiftUI
import SwiftData

struct EditIncidentReportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    let incident: IncidentReport
    
    @State private var incidentType: IncidentType
    @State private var severity: IncidentSeverity
    @State private var title: String
    @State private var description: String
    @State private var location: String
    @State private var incidentDate: Date
    @State private var status: IncidentStatus
    @State private var assignedTo: String
    @State private var resolutionNotes: String
    @State private var isSubmitting = false
    
    init(incident: IncidentReport) {
        self.incident = incident
        self._incidentType = State(initialValue: incident.incidentType)
        self._severity = State(initialValue: incident.severity)
        self._title = State(initialValue: incident.title)
        self._description = State(initialValue: incident.incidentDescription)
        self._location = State(initialValue: incident.location)
        self._incidentDate = State(initialValue: incident.incidentDate)
        self._status = State(initialValue: incident.status)
        self._assignedTo = State(initialValue: incident.assignedTo ?? "")
        self._resolutionNotes = State(initialValue: incident.resolutionNotes ?? "")
    }
    
    private var isFormValid: Bool {
        !title.isEmpty && !description.isEmpty && !location.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Basic Information
                    basicInfoSection
                    
                    // Status and Assignment
                    statusSection
                    
                    // Resolution Notes
                    if status == .resolved || status == .closed {
                        resolutionSection
                    }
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
            .navigationTitle("Edit Incident")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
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
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "pencil.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Edit Incident Report")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Update incident details and status")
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
                
                // Description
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
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Status Section
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Status & Assignment", icon: "person.circle.fill")
            
            VStack(spacing: 16) {
                // Status
                VStack(alignment: .leading, spacing: 8) {
                    Text("Status")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Picker("Status", selection: $status) {
                        ForEach(IncidentStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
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
                
                // Assigned To
                VStack(alignment: .leading, spacing: 8) {
                    Text("Assigned To")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    TextField("Assign to staff member", text: $assignedTo)
                        .textFieldStyle(.plain)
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
    
    // MARK: - Resolution Section
    private var resolutionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Resolution Notes", icon: "checkmark.circle.fill")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Resolution Details")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                TextField("Describe how the incident was resolved...", text: $resolutionNotes, axis: .vertical)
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
    
    // MARK: - Helper Methods
    private func saveChanges() {
        isSubmitting = true
        
        incident.incidentType = incidentType
        incident.severity = severity
        incident.title = title
        incident.incidentDescription = description
        incident.location = location
        incident.incidentDate = incidentDate
        incident.status = status
        incident.assignedTo = assignedTo.isEmpty ? nil : assignedTo
        incident.resolutionNotes = resolutionNotes.isEmpty ? nil : resolutionNotes
        
        if status == .resolved || status == .closed {
            incident.resolutionDate = Date()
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

#Preview {
    let incident = IncidentReport(
        incidentType: .fall,
        severity: .moderate,
        title: "Resident Fall in Common Area",
        description: "Resident fell while walking to the dining room. No visible injuries but resident was shaken.",
        location: "Main Corridor",
        incidentDate: Date(),
        reportedBy: "Sarah Johnson",
        witnesses: ["John Smith", "Mary Brown"],
        immediateActions: ["Assisted resident to chair", "Checked for injuries", "Notified nurse"],
        followUpActions: ["Review mobility assessment", "Consider additional support"]
    )
    
    return EditIncidentReportView(incident: incident)
        .modelContainer(for: [IncidentReport.self, IncidentPhoto.self, IncidentComment.self])
}
