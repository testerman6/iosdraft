import SwiftUI
import SwiftData

struct ComplianceAuditsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var audits: [ComplianceAudit]
    
    @State private var searchText = ""
    @State private var selectedStatus: AuditStatus?
    @State private var selectedType: AuditType?
    @State private var showingFilters = false
    
    private var filteredAudits: [ComplianceAudit] {
        var filtered = audits
        
        // Search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { audit in
                audit.title.localizedCaseInsensitiveContains(searchText) ||
                audit.riskDescription.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Status filter
        if let status = selectedStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        // Type filter
        if let type = selectedType {
            filtered = filtered.filter { $0.auditType == type }
        }
        
        return filtered.sorted { $0.scheduledDate > $1.scheduledDate }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and filter bar
                searchAndFilterBar
                
                // Content
                if filteredAudits.isEmpty {
                    emptyStateView
                } else {
                    auditsList
                }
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
            .navigationTitle("Compliance Audits")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingFilters.toggle()
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundStyle(.primary)
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                AuditFiltersView(
                    selectedStatus: $selectedStatus,
                    selectedType: $selectedType
                )
            }
        }
    }
    
    // MARK: - Search and Filter Bar
    private var searchAndFilterBar: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                
                TextField("Search audits...", text: $searchText)
                    .textFieldStyle(.plain)
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(.regularMaterial)
            )
            
            // Active filters
            if hasActiveFilters {
                activeFiltersView
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Active Filters View
    private var activeFiltersView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let status = selectedStatus {
                    FilterChip(
                        title: "Status: \(status.rawValue)",
                        isSelected: selectedStatus == status,
                        action: { selectedStatus = selectedStatus == status ? nil : status }
                    )
                }
                
                if let type = selectedType {
                    FilterChip(
                        title: "Type: \(type.rawValue)",
                        isSelected: selectedType == type,
                        action: { selectedType = selectedType == type ? nil : type }
                    )
                }
                
                Button("Clear All") {
                    selectedStatus = nil
                    selectedType = nil
                }
                .font(.caption)
                .foregroundStyle(.blue)
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Audits List
    private var auditsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredAudits) { audit in
                    NavigationLink(destination: AuditDetailView(audit: audit)) {
                        AuditListCard(audit: audit)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
        }
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "checkmark.shield")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            VStack(spacing: 8) {
                Text("No Compliance Audits")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text(hasActiveFilters ? "No audits match your current filters" : "No compliance audits have been scheduled yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if hasActiveFilters {
                Button("Clear Filters") {
                    selectedStatus = nil
                    selectedType = nil
                    searchText = ""
                }
                .buttonStyle(.borderedProminent)
            }
            
            Spacer()
        }
        .padding(.horizontal, 40)
    }
    
    // MARK: - Computed Properties
    private var hasActiveFilters: Bool {
        selectedStatus != nil || selectedType != nil
    }
}

// MARK: - Supporting Views

struct AuditListCard: View {
    let audit: ComplianceAudit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(audit.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    
                    Text(audit.auditType.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                AuditStatusBadge(status: audit.status)
            }
            
            // Description
            Text(audit.riskDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            
            // Footer
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Scheduled")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    
                    Text(audit.scheduledDate, style: .date)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                
                Spacer()
                
                if audit.scheduledDate < Date() && audit.status == .scheduled {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Status")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                        
                        Text("Overdue")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
}

struct AuditFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedStatus: AuditStatus?
    @Binding var selectedType: AuditType?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Status") {
                    Picker("Status", selection: $selectedStatus) {
                        Text("All").tag(nil as AuditStatus?)
                        ForEach(AuditStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status as AuditStatus?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Type") {
                    Picker("Type", selection: $selectedType) {
                        Text("All").tag(nil as AuditType?)
                        ForEach(AuditType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type as AuditType?)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}


#Preview {
    ComplianceAuditsListView()
        .modelContainer(for: [ComplianceAudit.self, AuditChecklistItem.self, AuditFinding.self, AuditEvidence.self])
}
