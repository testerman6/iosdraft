import SwiftUI
import SwiftData

struct AnalyticsDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var kpis: [KPI]
    @Query private var reports: [Report]
    @Query private var benchmarks: [Benchmark]
    @Query private var alerts: [Alert]
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Analytics & Reporting")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                
                                Text("Performance insights and CQC compliance")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Button(action: {}) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.title2)
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Key Performance Indicators
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Key Performance Indicators")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            ForEach(kpis.prefix(4)) { kpi in
                                KPICard(kpi: kpi)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick Actions")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            NavigationLink(destination: ReportsListView()) {
                                AnalyticsQuickActionCard(
                                    title: "Reports",
                                    subtitle: "Generate reports",
                                    icon: "doc.text",
                                    color: .blue
                                )
                            }
                            
                            NavigationLink(destination: KPIManagementView()) {
                                AnalyticsQuickActionCard(
                                    title: "KPI Management",
                                    subtitle: "Manage KPIs",
                                    icon: "chart.bar",
                                    color: .green
                                )
                            }
                            
                            NavigationLink(destination: BenchmarksView()) {
                                AnalyticsQuickActionCard(
                                    title: "Benchmarks",
                                    subtitle: "View benchmarks",
                                    icon: "target",
                                    color: .orange
                                )
                            }
                            
                            NavigationLink(destination: AlertsView()) {
                                AnalyticsQuickActionCard(
                                    title: "Alerts",
                                    subtitle: "Manage alerts",
                                    icon: "bell",
                                    color: .red
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Recent Reports
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Recent Reports")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                            
                            NavigationLink("View All") {
                                ReportsListView()
                            }
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                        }
                        .padding(.horizontal)
                        
                        if reports.isEmpty {
                            EmptyStateView(selectedTab: .active)
                        } else {
                            LazyVStack(spacing: 8) {
                                ForEach(reports.prefix(5)) { report in
                                    ReportRow(report: report)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Active Alerts
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Active Alerts")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                            
                            NavigationLink("View All") {
                                AlertsView()
                            }
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                        }
                        .padding(.horizontal)
                        
                        if alerts.isEmpty {
                            EmptyStateView(selectedTab: .active)
                        } else {
                            LazyVStack(spacing: 8) {
                                ForEach(alerts.prefix(5)) { alert in
                                    AlertRow(alert: alert)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // CQC Readiness
                    VStack(alignment: .leading, spacing: 12) {
                        Text("CQC Readiness")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        CQCReadinessCard()
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Supporting Views

struct KPICard: View {
    let kpi: KPI
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: kpi.category.icon)
                    .font(.title3)
                    .foregroundColor(.accentColor)
                
                Spacer()
                
                Image(systemName: kpi.trend.icon)
                    .font(.caption)
                    .foregroundColor(kpi.trend.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(kpi.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                HStack(alignment: .bottom, spacing: 4) {
                    Text("\(kpi.value, specifier: "%.1f")")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text(kpi.unit)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let target = kpi.target {
                    Text("Target: \(target, specifier: "%.1f") \(kpi.unit)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
    }
}

struct AnalyticsQuickActionCard: View {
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
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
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

struct ReportRow: View {
    let report: Report
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: report.reportType.icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(report.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(report.reportType.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(report.generatedAt, style: .date)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                ReportStatusBadge(status: report.status)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
        )
    }
}

struct AlertRow: View {
    let alert: Alert
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: alert.alertType.icon)
                .font(.title3)
                .foregroundColor(alert.severity.color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(alert.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(alert.message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(alert.triggeredAt, style: .relative)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                AlertStatusBadge(status: alert.status)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
        )
    }
}

struct CQCReadinessCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "checkmark.shield")
                    .font(.title2)
                    .foregroundColor(.green)
                
                Text("CQC Readiness")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("85%")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(["Safe", "Effective", "Caring", "Responsive", "Well-led"], id: \.self) { domain in
                    HStack {
                        Text(domain)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            ForEach(0..<5) { index in
                                Circle()
                                    .fill(index < 4 ? Color.green : Color.gray.opacity(0.3))
                                    .frame(width: 8, height: 8)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
    }
}

struct ReportStatusBadge: View {
    let status: ReportStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(status.color.opacity(0.2))
            )
            .foregroundColor(status.color)
    }
}

struct AlertStatusBadge: View {
    let status: AlertStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(status.color.opacity(0.2))
            )
            .foregroundColor(status.color)
    }
}

// MARK: - Placeholder Views

struct ReportsListView: View {
    var body: some View {
        Text("Reports List View")
            .navigationTitle("Reports")
    }
}

struct KPIManagementView: View {
    var body: some View {
        Text("KPI Management View")
            .navigationTitle("KPI Management")
    }
}

struct BenchmarksView: View {
    var body: some View {
        Text("Benchmarks View")
            .navigationTitle("Benchmarks")
    }
}

struct AlertsView: View {
    var body: some View {
        Text("Alerts View")
            .navigationTitle("Alerts")
    }
}

#Preview {
    AnalyticsDashboardView()
        .modelContainer(for: [KPI.self, Report.self, Benchmark.self, Alert.self])
}
