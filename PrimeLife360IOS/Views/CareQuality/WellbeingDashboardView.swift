import SwiftUI
import SwiftData

struct WellbeingDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var carePlans: [CarePlan]
    @Query private var residents: [Resident]
    
    @State private var showingResidentSelection = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            headerSection
            
            // Quick Stats
            quickStatsSection
            
            // Recent Activity
            recentActivitySection
            
            // Select Resident Button
            selectResidentSection
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 20)
        .sheet(isPresented: $showingResidentSelection) {
            ResidentSelectionView { resident in
                showingResidentSelection = false
                // Navigate to resident-specific dashboard
                // This would typically be handled by navigation
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Wellbeing Dashboard")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Person-centered care and family connection")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("📊 Overview")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 12) {
                StatCard(
                    title: "Total Residents",
                    value: "\(residents.filter { $0.isActive }.count)",
                    icon: "person.2.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Active Plans",
                    value: "\(carePlans.filter { $0.status == .active }.count)",
                    icon: "doc.text.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Needs Review",
                    value: "\(carePlans.filter { $0.nextReviewDate <= Date() }.count)",
                    icon: "clock.fill",
                    color: .orange
                )
            }
        }
    }
    
    // MARK: - Recent Activity Section
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("📝 Recent Activity")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                if carePlans.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        
                        Text("No wellbeing plans yet")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        Text("Create personalized wellbeing plans for residents")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                } else {
                    ForEach(carePlans.prefix(3), id: \.id) { plan in
                        RecentPlanCard(plan: plan)
                    }
                }
            }
        }
    }
    
    // MARK: - Select Resident Section
    private var selectResidentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("👥 Resident Care")
                .font(.headline)
                .fontWeight(.semibold)
            
            Button {
                showingResidentSelection = true
            } label: {
                HStack(spacing: 16) {
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Select Resident")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text("View and manage individual wellbeing plans")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.title3)
                        .foregroundColor(.white)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                )
            }
            .buttonStyle(.plain)
        }
    }
    
}

// MARK: - Supporting Views


struct RecentPlanCard: View {
    let plan: CarePlan
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text.fill")
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.residentName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("Version \(plan.version) • \(plan.status.rawValue)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(plan.createdDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                if plan.nextReviewDate <= Date() {
                    Text("Review Due")
                        .font(.caption2)
                        .foregroundColor(.orange)
                        .fontWeight(.medium)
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


#Preview {
    WellbeingDashboardView()
        .modelContainer(for: [CarePlan.self, RiskAssessment.self, MedicationRequirement.self, Resident.self])
}
