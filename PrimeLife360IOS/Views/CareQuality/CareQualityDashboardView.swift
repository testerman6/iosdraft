import SwiftUI
import SwiftData

struct CareQualityDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var carePlans: [CarePlan]
    @Query private var incidents: [IncidentReport]
    @Query private var audits: [ComplianceAudit]
    @Query private var riskAssessments: [RiskAssessment]
    
    @State private var selectedTimeframe: TimeframeFilter = .thisMonth
    @State private var showingNewIncident = false
    @State private var showingNewAudit = false
    @State private var showingNewCarePlan = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection
                
                // Metrics
                metricsSection
                
                // Quick Actions
                quickActionsSection
                
                // Recent Activity
                recentActivitySection
                
                // Care Plans Overview
                carePlansSection
                
                // Incidents Overview
                incidentsSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom) {
            // Floating action button
            HStack {
                Spacer()
                Menu {
                    Button("New Incident Report") {
                        showingNewIncident = true
                    }
                    
                    Button("New Compliance Audit") {
                        showingNewAudit = true
                    }
                    
                    Button("New Wellbeing Plan") {
                        showingNewCarePlan = true
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .background(
                            Circle()
                                .fill(Color.accentColor)
                                .frame(width: 56, height: 56)
                        )
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showingNewIncident) {
            NewIncidentReportView()
        }
        .sheet(isPresented: $showingNewAudit) {
            NewComplianceAuditView()
        }
        .sheet(isPresented: $showingNewCarePlan) {
            NewWellbeingPlanView()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Care Quality Dashboard")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Monitor compliance and care standards")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Picker("Timeframe", selection: $selectedTimeframe) {
                    ForEach(TimeframeFilter.allCases, id: \.self) { timeframe in
                        Text(timeframe.rawValue).tag(timeframe)
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }
    
    // MARK: - Metrics Section
    private var metricsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            MetricCard(
                title: "Active Wellbeing Plans",
                value: "\(activeCarePlansCount)",
                icon: "doc.text.fill",
                color: .blue
            )
            
            MetricCard(
                title: "Incidents This Month",
                value: "\(monthlyIncidentsCount)",
                icon: "exclamationmark.triangle.fill",
                color: .orange
            )
            
            MetricCard(
                title: "Compliance Score",
                value: "\(complianceScore)%",
                icon: "checkmark.shield.fill",
                color: .green
            )
            
            MetricCard(
                title: "Risk Assessments",
                value: "\(activeRiskAssessmentsCount)",
                icon: "exclamationmark.octagon.fill",
                color: .red
            )
        }
    }
    
    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                NavigationLink(destination: NewIncidentReportView()) {
                    CareQualityQuickActionCard(
                        title: "Report Incident",
                        subtitle: "New incident",
                        icon: "exclamationmark.triangle.fill",
                        color: .orange
                    )
                }
                .buttonStyle(.plain)
                
                NavigationLink(destination: NewComplianceAuditView()) {
                    CareQualityQuickActionCard(
                        title: "Start Audit",
                        subtitle: "Compliance",
                        icon: "checkmark.shield.fill",
                        color: .green
                    )
                }
                .buttonStyle(.plain)
                
                NavigationLink(destination: WellbeingNavigationView()) {
                    CareQualityQuickActionCard(
                        title: "View Wellbeing Plans",
                        subtitle: "Resident care",
                        icon: "doc.text.fill",
                        color: .blue
                    )
                }
                .buttonStyle(.plain)
                
                NavigationLink(destination: RiskAssessmentListView()) {
                    CareQualityQuickActionCard(
                        title: "Risk Assessment",
                        subtitle: "Safety check",
                        icon: "exclamationmark.octagon.fill",
                        color: .red
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Recent Activity Section
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Activity")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    // Activity feed view
                    Text("Activity Feed - Coming Soon")
                }
                .font(.caption)
                .foregroundColor(Color.accentColor)
            }
            
            VStack(spacing: 12) {
                ForEach(recentActivities.prefix(3), id: \.id) { activity in
                    CareQualityActivityRow(activity: activity)
                }
            }
        }
    }
    
    // MARK: - Care Plans Section
    private var carePlansSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Wellbeing Plans")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    CarePlansListView()
                }
                .font(.caption)
                .foregroundColor(Color.accentColor)
            }
            
            if carePlans.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                VStack(spacing: 12) {
                    ForEach(carePlans.prefix(3), id: \.id) { carePlan in
                        CarePlanRow(carePlan: carePlan)
                    }
                }
            }
        }
    }
    
    // MARK: - Incidents Section
    private var incidentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Incidents")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    IncidentReportsListView()
                }
                .font(.caption)
                .foregroundColor(Color.accentColor)
            }
            
            if incidents.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                VStack(spacing: 12) {
                    ForEach(incidents.prefix(3), id: \.id) { incident in
                        IncidentRow(incident: incident)
                    }
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    private var activeCarePlansCount: Int {
        carePlans.filter { $0.status == .active }.count
    }
    
    private var monthlyIncidentsCount: Int {
        let calendar = Calendar.current
        let now = Date()
        return incidents.filter { incident in
            calendar.isDate(incident.incidentDate, equalTo: now, toGranularity: .month)
        }.count
    }
    
    private var complianceScore: Int {
        guard !audits.isEmpty else { return 0 }
        let totalScore = audits.reduce(into: 0) { $0 += $1.status == .completed ? 100 : 0 }
        return totalScore / audits.count
    }
    
    private var activeRiskAssessmentsCount: Int {
        riskAssessments.filter { $0.isActive }.count
    }
    
    private var recentActivities: [ActivityItem] {
        var activities: [ActivityItem] = []
        
        // Add recent incidents
        for incident in incidents.suffix(5) {
            activities.append(ActivityItem(
                id: incident.id,
                type: .incident,
                title: "New incident reported",
                subtitle: incident.incidentDescription,
                timestamp: incident.incidentDate,
                severity: incident.severity
            ))
        }
        
        // Add recent audits
        for audit in audits.suffix(5) {
            activities.append(ActivityItem(
                id: audit.id,
                type: .audit,
                title: "Compliance audit completed",
                subtitle: "Status: \(audit.status.rawValue)",
                timestamp: audit.scheduledDate,
                severity: .minor
            ))
        }
        
        return activities.sorted { $0.timestamp > $1.timestamp }
    }
}

// MARK: - Supporting Views

struct CareQualityQuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
    }
}

struct CareQualityActivityRow: View {
    let activity: ActivityItem
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activity.type.icon)
                .foregroundColor(activity.severity.color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(activity.subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text(activity.timestamp, style: .relative)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
    }
}

struct CarePlanRow: View {
    let carePlan: CarePlan
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text.fill")
                .foregroundColor(carePlan.status.color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(carePlan.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(carePlan.status.rawValue.capitalized)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("Next Review")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(carePlan.nextReviewDate, style: .date)
                    .font(.caption)
                    .fontWeight(.medium)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
    }
}

struct IncidentRow: View {
    let incident: IncidentReport
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(incident.severity.color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(incident.incidentType.rawValue.capitalized)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(incident.incidentDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(incident.severity.rawValue.capitalized)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(incident.severity.color)
                
                Text(incident.incidentDate, style: .date)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
    }
}

// MARK: - Supporting Models

struct ActivityItem: Identifiable {
    let id: UUID
    let type: ActivityType
    let title: String
    let subtitle: String
    let timestamp: Date
    let severity: IncidentSeverity
    
    init(id: UUID, type: ActivityType, title: String, subtitle: String, timestamp: Date, severity: IncidentSeverity) {
        self.id = id
        self.type = type
        self.title = title
        self.subtitle = subtitle
        self.timestamp = timestamp
        self.severity = severity
    }
}

enum ActivityType {
    case incident, audit, carePlan, riskAssessment
    
    var icon: String {
        switch self {
        case .incident:
            return "exclamationmark.triangle.fill"
        case .audit:
            return "checkmark.shield.fill"
        case .carePlan:
            return "doc.text.fill"
        case .riskAssessment:
            return "exclamationmark.octagon.fill"
        }
    }
}

// TimeframeFilter is now defined in StaffingModels.swift

// MARK: - Extensions for Color Support

extension IncidentSeverity {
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

extension CarePlanStatus {
    var color: Color {
        switch self {
        case .active:
            return .green
        case .underReview:
            return .yellow
        case .archived:
            return .gray
        case .suspended:
            return .orange
        }
    }
}

#Preview {
    CareQualityDashboardView()
        .modelContainer(for: [CarePlan.self, IncidentReport.self, ComplianceAudit.self, RiskAssessment.self, MedicationRequirement.self, IncidentPhoto.self, IncidentComment.self, AuditChecklistItem.self, AuditFinding.self, AuditEvidence.self, Resident.self])
}
