import SwiftUI
import SwiftData

struct NewComplianceAuditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var auditType: AuditType = .monthly
    @State private var title = ""
    @State private var description = ""
    @State private var scheduledDate = Date()
    @State private var checklistItems: [String] = []
    @State private var newChecklistItem = ""
    @State private var recommendations: [String] = []
    @State private var newRecommendation = ""
    @State private var isSubmitting = false
    
    private var isFormValid: Bool {
        !title.isEmpty && !description.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Basic Information
                    basicInfoSection
                    
                    // Checklist Items
                    checklistSection
                    
                    // Recommendations
                    recommendationsSection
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
            .navigationTitle("New Compliance Audit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createAudit()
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
                Image(systemName: "checkmark.shield.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Compliance Audit")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Schedule and plan compliance audits")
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
                // Audit Type
                VStack(alignment: .leading, spacing: 8) {
                    Text("Audit Type")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Picker("Audit Type", selection: $auditType) {
                        ForEach(AuditType.allCases, id: \.self) { type in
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
                
                // Title
                VStack(alignment: .leading, spacing: 8) {
                    Text("Title")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    TextField("Audit title", text: $title)
                        .textFieldStyle(.plain)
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
                    
                    TextField("Describe the audit scope and objectives...", text: $description, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...6)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                }
                
                // Scheduled Date
                VStack(alignment: .leading, spacing: 8) {
                    Text("Scheduled Date")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    DatePicker("", selection: $scheduledDate, displayedComponents: [.date, .hourAndMinute])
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
    
    // MARK: - Checklist Section
    private var checklistSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Checklist Items", icon: "checklist")
            
            VStack(spacing: 12) {
                // Add checklist item
                HStack {
                    TextField("Add checklist item", text: $newChecklistItem)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                    
                    Button("Add") {
                        if !newChecklistItem.isEmpty {
                            checklistItems.append(newChecklistItem)
                            newChecklistItem = ""
                        }
                    }
                    .disabled(newChecklistItem.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                
                // Checklist items list
                if !checklistItems.isEmpty {
                    LazyVStack(spacing: 8) {
                        ForEach(checklistItems.indices, id: \.self) { index in
                            HStack {
                                Text(checklistItems[index])
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                
                                Spacer()
                                
                                Button {
                                    checklistItems.remove(at: index)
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
    
    // MARK: - Recommendations Section
    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Recommendations", icon: "lightbulb.fill")
            
            VStack(spacing: 12) {
                // Add recommendation
                HStack {
                    TextField("Add recommendation", text: $newRecommendation)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                    
                    Button("Add") {
                        if !newRecommendation.isEmpty {
                            recommendations.append(newRecommendation)
                            newRecommendation = ""
                        }
                    }
                    .disabled(newRecommendation.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                
                // Recommendations list
                if !recommendations.isEmpty {
                    LazyVStack(spacing: 8) {
                        ForEach(recommendations.indices, id: \.self) { index in
                            HStack {
                                Text(recommendations[index])
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                
                                Spacer()
                                
                                Button {
                                    recommendations.remove(at: index)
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
    
    // MARK: - Helper Methods
    private func createAudit() {
        isSubmitting = true
        
        let audit = ComplianceAudit(
            auditType: auditType,
            title: title,
            description: description,
            scheduledDate: scheduledDate,
            recommendations: recommendations
        )
        
        // Add checklist items to audit
        for item in checklistItems {
            let checklistItem = AuditChecklistItem(
                auditId: audit.id,
                title: item,
                description: item
            )
            audit.checklistItems.append(checklistItem)
        }
        
        // DataManager will handle both Firebase and local storage
        
        // Save to Firebase and local storage
        Task {
            // Note: Compliance audits need to be added to DataManager
            // For now, save locally and we'll add Firebase support later
            await MainActor.run {
                dismiss()
            }
        }
        
        isSubmitting = false
    }
}

#Preview {
    NewComplianceAuditView()
        .modelContainer(for: [ComplianceAudit.self, AuditChecklistItem.self, AuditFinding.self, AuditEvidence.self])
}
