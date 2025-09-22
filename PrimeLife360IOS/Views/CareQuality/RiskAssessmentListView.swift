import SwiftUI
import SwiftData

struct RiskAssessmentListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var riskAssessments: [RiskAssessment]
    
    @State private var searchText = ""
    @State private var selectedRiskType: RiskType?
    @State private var selectedRiskLevel: RiskLevel?
    @State private var showingFilters = false
    @State private var showingNewAssessment = false
    
    private var filteredRiskAssessments: [RiskAssessment] {
        var filtered = riskAssessments
        
        // Search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { assessment in
                assessment.riskDescription.localizedCaseInsensitiveContains(searchText) ||
                assessment.riskType.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Risk type filter
        if let riskType = selectedRiskType {
            filtered = filtered.filter { $0.riskType == riskType }
        }
        
        // Risk level filter
        if let riskLevel = selectedRiskLevel {
            filtered = filtered.filter { $0.riskLevel == riskLevel }
        }
        
        return filtered.sorted { $0.assessmentDate > $1.assessmentDate }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and filter bar
                searchAndFilterBar
                
                // Content
                if filteredRiskAssessments.isEmpty {
                    emptyStateView
                } else {
                    riskAssessmentsList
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
            .navigationTitle("Risk Assessments")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingFilters.toggle()
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundStyle(.primary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewAssessment = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                RiskAssessmentFiltersView(
                    selectedRiskType: $selectedRiskType,
                    selectedRiskLevel: $selectedRiskLevel
                )
            }
            .sheet(isPresented: $showingNewAssessment) {
                NewRiskAssessmentView()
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
                
                TextField("Search risk assessments...", text: $searchText)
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
                if let riskType = selectedRiskType {
                    FilterChip(
                        title: "Type: \(riskType.rawValue)",
                        isSelected: selectedRiskType == riskType,
                        action: { selectedRiskType = selectedRiskType == riskType ? nil : riskType }
                    )
                }
                
                if let riskLevel = selectedRiskLevel {
                    FilterChip(
                        title: "Level: \(riskLevel.rawValue)",
                        isSelected: selectedRiskLevel == riskLevel,
                        action: { selectedRiskLevel = selectedRiskLevel == riskLevel ? nil : riskLevel }
                    )
                }
                
                Button("Clear All") {
                    selectedRiskType = nil
                    selectedRiskLevel = nil
                    searchText = ""
                }
                .font(.caption)
                .foregroundStyle(.blue)
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Risk Assessments List
    private var riskAssessmentsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredRiskAssessments) { assessment in
                    NavigationLink(destination: RiskAssessmentDetailView(assessment: assessment)) {
                        RiskAssessmentListCard(assessment: assessment)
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
            
            Image(systemName: "exclamationmark.octagon.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            VStack(spacing: 8) {
                Text("No Risk Assessments")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text(hasActiveFilters ? "No risk assessments match your current filters" : "No risk assessments have been created yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if hasActiveFilters {
                Button("Clear Filters") {
                    selectedRiskType = nil
                    selectedRiskLevel = nil
                    searchText = ""
                }
                .buttonStyle(.borderedProminent)
            } else {
                Button("Create Assessment") {
                    showingNewAssessment = true
                }
                .buttonStyle(.borderedProminent)
            }
            
            Spacer()
        }
        .padding(.horizontal, 40)
    }
    
    // MARK: - Computed Properties
    private var hasActiveFilters: Bool {
        selectedRiskType != nil || selectedRiskLevel != nil
    }
}

// MARK: - Supporting Views

struct RiskAssessmentListCard: View {
    let assessment: RiskAssessment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(assessment.riskType.rawValue)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    
                    Text(assessment.riskDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                RiskLevelBadge(level: assessment.riskLevel)
            }
            
            // Mitigation measures
            if !assessment.mitigationMeasures.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mitigation Measures")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.tertiary)
                    
                    Text(assessment.mitigationMeasures.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            
            // Footer
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Assessed By")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    
                    Text(assessment.assessedBy)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Next Review")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    
                    Text(assessment.nextReviewDate, style: .date)
                        .font(.caption)
                        .foregroundStyle(assessment.nextReviewDate < Date() ? .red : .secondary)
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

struct RiskAssessmentFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedRiskType: RiskType?
    @Binding var selectedRiskLevel: RiskLevel?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Risk Type") {
                    Picker("Risk Type", selection: $selectedRiskType) {
                        Text("All").tag(nil as RiskType?)
                        ForEach(RiskType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type as RiskType?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Risk Level") {
                    Picker("Risk Level", selection: $selectedRiskLevel) {
                        Text("All").tag(nil as RiskLevel?)
                        ForEach(RiskLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level as RiskLevel?)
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

struct RiskAssessmentDetailView: View {
    let assessment: RiskAssessment
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(assessment.riskType.rawValue)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.primary)
                            
                            Text(assessment.riskDescription)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        RiskLevelBadge(level: assessment.riskLevel)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                
                // Assessment Information
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader(title: "Assessment Information", icon: "info.circle.fill")
                    
                    VStack(spacing: 12) {
                        InfoRow(icon: "calendar", title: "Assessment Date", value: assessment.assessmentDate.formatted(date: .abbreviated, time: .shortened), iconColor: .blue)
                        InfoRow(icon: "person.circle", title: "Assessed By", value: assessment.assessedBy, iconColor: .blue)
                        InfoRow(icon: "calendar.badge.clock", title: "Next Review", value: assessment.nextReviewDate.formatted(date: .abbreviated, time: .shortened), iconColor: .blue)
                        InfoRow(icon: "checkmark.circle", title: "Status", value: assessment.isActive ? "Active" : "Inactive", iconColor: assessment.isActive ? .green : .red)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                
                // Mitigation Measures
                if !assessment.mitigationMeasures.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader(title: "Mitigation Measures", icon: "shield.fill")
                        
                        LazyVStack(spacing: 8) {
                            ForEach(assessment.mitigationMeasures, id: \.self) { measure in
                                HStack(alignment: .top) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .font(.caption)
                                    
                                    Text(measure)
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
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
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
        .navigationTitle("Risk Assessment Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RiskLevelBadge: View {
    let level: RiskLevel
    
    var body: some View {
        Text(level.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(level.color)
            )
    }
}

// MARK: - Extensions for Color Support

extension RiskLevel {
    var color: Color {
        switch self {
        case .low:
            return .green
        case .medium:
            return .yellow
        case .high:
            return .orange
        case .critical:
            return .red
        }
    }
}

#Preview {
    RiskAssessmentListView()
        .modelContainer(for: [RiskAssessment.self])
}
