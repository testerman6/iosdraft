import SwiftUI
import SwiftData

struct IncidentReportsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var incidentReports: [IncidentReport]
    
    @State private var searchText = ""
    @State private var selectedSeverity: IncidentSeverity?
    @State private var selectedStatus: IncidentStatus?
    @State private var selectedType: IncidentType?
    @State private var showingFilters = false
    
    private var filteredIncidents: [IncidentReport] {
        var filtered = incidentReports
        
        // Search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { incident in
                incident.title.localizedCaseInsensitiveContains(searchText) ||
                incident.incidentDescription.localizedCaseInsensitiveContains(searchText) ||
                incident.location.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Severity filter
        if let severity = selectedSeverity {
            filtered = filtered.filter { $0.severity == severity }
        }
        
        // Status filter
        if let status = selectedStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        // Type filter
        if let type = selectedType {
            filtered = filtered.filter { $0.incidentType == type }
        }
        
        return filtered.sorted { $0.incidentDate > $1.incidentDate }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and filter bar
                searchAndFilterBar
                
                // Content
                if filteredIncidents.isEmpty {
                    emptyStateView
                } else {
                    incidentsList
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
            .navigationTitle("Incident Reports")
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
                IncidentFiltersView(
                    selectedSeverity: $selectedSeverity,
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
                
                TextField("Search incidents...", text: $searchText)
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
                if let severity = selectedSeverity {
                    FilterChip(
                        title: "Severity: \(severity.rawValue)",
                        isSelected: true,
                        action: { selectedSeverity = nil }
                    )
                }
                
                if let status = selectedStatus {
                    FilterChip(
                        title: "Status: \(status.rawValue)",
                        isSelected: true,
                        action: { selectedStatus = nil }
                    )
                }
                
                if let type = selectedType {
                    FilterChip(
                        title: "Type: \(type.rawValue)",
                        isSelected: true,
                        action: { selectedType = nil }
                    )
                }
                
                Button("Clear All") {
                    selectedSeverity = nil
                    selectedStatus = nil
                    selectedType = nil
                }
                .font(.caption)
                .foregroundStyle(.blue)
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Incidents List
    private var incidentsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredIncidents) { incident in
                    NavigationLink(destination: IncidentDetailView(incident: incident)) {
                        IncidentListCard(incident: incident)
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
            
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            VStack(spacing: 8) {
                Text("No Incident Reports")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text(hasActiveFilters ? "No incidents match your current filters" : "No incidents have been reported yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if hasActiveFilters {
                Button("Clear Filters") {
                    selectedSeverity = nil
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
        selectedSeverity != nil || selectedStatus != nil || selectedType != nil
    }
}

// MARK: - Supporting Views

struct IncidentListCard: View {
    let incident: IncidentReport
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(incident.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    
                    Text(incident.incidentType.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    SeverityBadge(severity: incident.severity)
                    StatusBadge(status: incident.status)
                }
            }
            
            // Description
            Text(incident.incidentDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            
            // Footer
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(incident.location)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    
                    Text(incident.incidentDate, style: .relative)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Reported by")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    
                    Text(incident.reportedBy)
                        .font(.caption)
                        .foregroundStyle(.secondary)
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

struct SeverityBadge: View {
    let severity: IncidentSeverity
    
    var body: some View {
        Text(severity.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(severityColor)
            )
    }
    
    private var severityColor: Color {
        switch severity {
        case .minor: return .green
        case .moderate: return .orange
        case .major: return .red
        case .critical: return .purple
        }
    }
}

struct StatusBadge: View {
    let status: IncidentStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(statusColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(statusColor.opacity(0.2))
            )
    }
    
    private var statusColor: Color {
        switch status {
        case .reported: return .blue
        case .investigating: return .orange
        case .resolved: return .green
        case .closed: return .gray
        case .escalated: return .red
        }
    }
}


struct IncidentFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedSeverity: IncidentSeverity?
    @Binding var selectedStatus: IncidentStatus?
    @Binding var selectedType: IncidentType?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Severity") {
                    Picker("Severity", selection: $selectedSeverity) {
                        Text("All").tag(nil as IncidentSeverity?)
                        ForEach(IncidentSeverity.allCases, id: \.self) { severity in
                            Text(severity.rawValue).tag(severity as IncidentSeverity?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Status") {
                    Picker("Status", selection: $selectedStatus) {
                        Text("All").tag(nil as IncidentStatus?)
                        ForEach(IncidentStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status as IncidentStatus?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Type") {
                    Picker("Type", selection: $selectedType) {
                        Text("All").tag(nil as IncidentType?)
                        ForEach(IncidentType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type as IncidentType?)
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
    IncidentReportsListView()
        .modelContainer(for: [IncidentReport.self, IncidentPhoto.self, IncidentComment.self])
}
