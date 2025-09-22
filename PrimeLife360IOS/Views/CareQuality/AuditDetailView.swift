import SwiftUI
import SwiftData

struct AuditDetailView: View {
    let audit: ComplianceAudit
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditSheet = false
    @State private var showingAddFinding = false
    @State private var showingAddEvidence = false
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                // Header
                headerSection
                
                // Audit Information
                auditInformationSection
                
                // Checklist Items
                checklistItemsSection
                
                // Findings
                findingsSection
                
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
        .navigationTitle("Audit Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Edit Audit") {
                        showingEditSheet = true
                    }
                    
                    Button("Add Finding") {
                        showingAddFinding = true
                    }
                    
                    Button("Mark Complete") {
                        markAuditComplete()
                    }
                    .disabled(audit.status == .completed)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(.primary)
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditAuditView(audit: audit)
        }
        .sheet(isPresented: $showingAddFinding) {
            AddAuditFindingView(audit: audit)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(audit.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text(audit.auditType.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                AuditStatusBadge(status: audit.status)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Audit Information Section
    private var auditInformationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Audit Information", icon: "info.circle.fill")
            
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    Image(systemName: "doc.text")
                        .foregroundColor(.blue)
                        .font(.system(.body, weight: .medium))
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Type")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(audit.auditType.rawValue)
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                HStack(spacing: 16) {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                        .font(.system(.body, weight: .medium))
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Scheduled Date")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(audit.scheduledDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                if let completedDate = audit.completedDate {
                    HStack(spacing: 16) {
                        Image(systemName: "checkmark.circle")
                            .foregroundColor(.green)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Completed Date")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(completedDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                    }
                }
                
                if let completedBy = audit.completedBy {
                    HStack(spacing: 16) {
                        Image(systemName: "person.circle")
                            .foregroundColor(.blue)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Completed By")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(completedBy)
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                    }
                }
                
                if let nextAuditDate = audit.nextAuditDate {
                    HStack(spacing: 16) {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundColor(.orange)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Next Audit")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(nextAuditDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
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
    
    // MARK: - Description Section
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Description", icon: "doc.text.fill")
            
            Text(audit.riskDescription)
                .font(.body)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Checklist Items Section
    private var checklistItemsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Checklist Items", icon: "checklist")
            
            if audit.checklistItems.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "checklist")
                        .font(.system(size: 40))
                        .foregroundStyle(.blue)
                    
                    VStack(spacing: 8) {
                        Text("No Checklist Items")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        
                        Text("No checklist items have been added to this audit")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(audit.checklistItems, id: \.id) { item in
                        ChecklistItemCard(item: item)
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
    
    // MARK: - Findings Section
    private var findingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Findings", icon: "exclamationmark.triangle.fill")
                
                Spacer()
                
                Button("Add Finding") {
                    showingAddFinding = true
                }
                .font(.caption)
                .foregroundStyle(.blue)
            }
            
            if audit.findings.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundStyle(.green)
                    
                    VStack(spacing: 8) {
                        Text("No Findings")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        
                        Text("No findings have been recorded for this audit")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    Button("Add Finding") {
                        showingAddFinding = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(audit.findings, id: \.id) { finding in
                        FindingCard(finding: finding)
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
            
            if audit.recommendations.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: 40))
                        .foregroundStyle(.yellow)
                    
                    VStack(spacing: 8) {
                        Text("No Recommendations")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        
                        Text("No recommendations have been added to this audit")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(audit.recommendations, id: \.self) { recommendation in
                        RecommendationCard(recommendation: recommendation)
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
    private func markAuditComplete() {
        audit.status = .completed
        audit.completedDate = Date()
        audit.completedBy = "Current User" // This would be the actual logged-in user
        
        // Save to Firebase and local storage
        Task {
            // Note: Compliance audits need to be added to DataManager
            // For now, save locally
            await MainActor.run {
                // Audit updated locally
            }
        }
    }
}

// MARK: - Supporting Views

struct AuditStatusBadge: View {
    let status: AuditStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(status.color)
            )
    }
}

struct ChecklistItemCard: View {
    let item: AuditChecklistItem
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(item.isCompleted ? .green : .secondary)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                Text(item.riskDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            if item.isCompleted {
                VStack(alignment: .trailing, spacing: 2) {
                    if let completedBy = item.completedBy {
                        Text(completedBy)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    if let completedDate = item.completedDate {
                        Text(completedDate, style: .date)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.regularMaterial)
        )
    }
}

struct FindingCard: View {
    let finding: AuditFinding
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(finding.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Text(finding.findingType.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                FindingSeverityBadge(severity: finding.severity)
            }
            
            Text(finding.riskDescription)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            
            if !finding.recommendation.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recommendation")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.tertiary)
                    
                    Text(finding.recommendation)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            
            HStack {
                Text("Status: \(finding.status.rawValue)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                
                Spacer()
                
                if let dueDate = finding.dueDate {
                    Text("Due: \(dueDate, style: .date)")
                        .font(.caption2)
                        .foregroundStyle(dueDate < Date() ? .red : .secondary)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.regularMaterial)
        )
    }
}

struct FindingSeverityBadge: View {
    let severity: FindingSeverity
    
    var body: some View {
        Text(severity.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(severity.color)
            )
    }
}

struct RecommendationCard: View {
    let recommendation: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(.yellow)
                .font(.caption)
            
            Text(recommendation)
                .font(.subheadline)
                .foregroundStyle(.primary)
            
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.regularMaterial)
        )
    }
}

// MARK: - Extensions for Color Support

extension AuditStatus {
    var color: Color {
        switch self {
        case .scheduled:
            return .blue
        case .inProgress:
            return .orange
        case .completed:
            return .green
        case .overdue:
            return .red
        case .cancelled:
            return .gray
        }
    }
}

extension FindingSeverity {
    var color: Color {
        switch self {
        case .minor:
            return .green
        case .moderate:
            return .yellow
        case .major:
            return .orange
        case .critical:
            return .red
        }
    }
}

// MARK: - Placeholder Views for Edit Functions

struct EditAuditView: View {
    let audit: ComplianceAudit
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Edit Audit - Coming Soon")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Edit Audit")
            .navigationBarTitleDisplayMode(.inline)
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

struct AddAuditFindingView: View {
    let audit: ComplianceAudit
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Add Finding - Coming Soon")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Add Finding")
            .navigationBarTitleDisplayMode(.inline)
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

#Preview {
    NavigationView {
        AuditDetailView(audit: ComplianceAudit(
            auditType: .monthly,
            title: "Monthly Safety Audit",
            description: "Routine monthly safety inspection of common areas and emergency procedures",
            scheduledDate: Date(),
            recommendations: ["Install additional safety signage", "Update emergency procedures"]
        ))
    }
    .modelContainer(for: [ComplianceAudit.self, AuditChecklistItem.self, AuditFinding.self, AuditEvidence.self])
}
