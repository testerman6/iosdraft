import SwiftUI
import SwiftData

struct CarePlansListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var carePlans: [CarePlan]
    
    @State private var searchText = ""
    @State private var selectedStatus: CarePlanStatus?
    @State private var showingFilters = false
    
    private var filteredCarePlans: [CarePlan] {
        var filtered = carePlans
        
        // Search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { plan in
                plan.title.localizedCaseInsensitiveContains(searchText) ||
                plan.careDescription.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Status filter
        if let status = selectedStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        return filtered.sorted { $0.createdDate > $1.createdDate }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and filter bar
                searchAndFilterBar
                
                // Content
                if filteredCarePlans.isEmpty {
                    emptyStateView
                } else {
                    carePlansList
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
            .navigationTitle("Wellbeing Plans")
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
                CarePlanFiltersView(selectedStatus: $selectedStatus)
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
                
                TextField("Search care plans...", text: $searchText)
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
                
                Button("Clear All") {
                    selectedStatus = nil
                    searchText = ""
                }
                .font(.caption)
                .foregroundStyle(.blue)
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Care Plans List
    private var carePlansList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredCarePlans) { plan in
                    NavigationLink(destination: WellbeingPlanDetailView(carePlan: plan)) {
                        CarePlanListCard(carePlan: plan)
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
            
            Image(systemName: "doc.text.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            VStack(spacing: 8) {
                Text("No Wellbeing Plans")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text(hasActiveFilters ? "No care plans match your current filters" : "No care plans have been created yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if hasActiveFilters {
                Button("Clear Filters") {
                    selectedStatus = nil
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
        selectedStatus != nil
    }
}

// MARK: - Supporting Views

struct CarePlanListCard: View {
    let carePlan: CarePlan
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(carePlan.residentName)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    
                    Text(carePlan.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    
                    Text("Version \(carePlan.version)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                
                Spacer()
                
                CarePlanStatusBadge(status: carePlan.status)
            }
            
            // Description
            Text(carePlan.careDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            
            // Footer
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Created")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    
                    Text(carePlan.createdDate, style: .date)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Next Review")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    
                    Text(carePlan.nextReviewDate, style: .date)
                        .font(.caption)
                        .foregroundStyle(carePlan.nextReviewDate < Date() ? .red : .secondary)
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

struct CarePlanFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedStatus: CarePlanStatus?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Status") {
                    Picker("Status", selection: $selectedStatus) {
                        Text("All").tag(nil as CarePlanStatus?)
                        ForEach(CarePlanStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status as CarePlanStatus?)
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

struct CarePlanDetailView: View {
    let carePlan: CarePlan
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 12) {
                    Text(carePlan.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text(carePlan.careDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    HStack {
                        CarePlanStatusBadge(status: carePlan.status)
                        Spacer()
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                
                // Basic Information
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader(title: "Care Plan Information", icon: "info.circle.fill")
                    
                    VStack(spacing: 12) {
                        InfoRow(icon: "doc.text", title: "Version", value: "\(carePlan.version)", iconColor: .blue)
                        InfoRow(icon: "calendar", title: "Created Date", value: carePlan.createdDate.formatted(date: .abbreviated, time: .shortened), iconColor: .blue)
                        InfoRow(icon: "person.circle", title: "Created By", value: carePlan.createdBy, iconColor: .blue)
                        
                        if let lastReviewDate = carePlan.lastReviewDate {
                            InfoRow(icon: "clock", title: "Last Review", value: lastReviewDate.formatted(date: .abbreviated, time: .shortened), iconColor: .blue)
                        }
                        
                        InfoRow(icon: "calendar.badge.clock", title: "Next Review", value: carePlan.nextReviewDate.formatted(date: .abbreviated, time: .shortened), iconColor: .blue)
                        
                        if let reviewedBy = carePlan.reviewedBy {
                            InfoRow(icon: "person.circle", title: "Reviewed By", value: reviewedBy, iconColor: .blue)
                        }
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                
                // Care Goals
                if !carePlan.careGoals.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader(title: "Care Goals", icon: "target")
                        
                        LazyVStack(spacing: 8) {
                            ForEach(carePlan.careGoals, id: \.self) { goal in
                                HStack(alignment: .top) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .font(.caption)
                                    
                                    Text(goal)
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
        .navigationTitle("Wellbeing Plan Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CarePlanStatusBadge: View {
    let status: CarePlanStatus
    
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

#Preview {
    CarePlansListView()
        .modelContainer(for: [CarePlan.self, RiskAssessment.self, MedicationRequirement.self])
}
