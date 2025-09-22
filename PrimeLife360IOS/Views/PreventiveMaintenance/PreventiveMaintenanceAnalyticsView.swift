import SwiftUI
import SwiftData
import Charts

struct PreventiveMaintenanceAnalyticsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var equipment: [PreventiveEquipment]
    @Query private var serviceSchedules: [ServiceSchedule]
    @Query private var maintenanceRecords: [MaintenanceRecord]
    @Query private var testingRecords: [TestingRecord]
    
    @State private var selectedTimeRange: TimeRange = .month
    @State private var selectedCategory: PreventiveEquipmentCategory?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Analytics Dashboard")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Equipment performance and maintenance insights")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Time Range Selector
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Time Range")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        Picker("Time Range", selection: $selectedTimeRange) {
                            ForEach(TimeRange.allCases, id: \.self) { range in
                                Text(range.rawValue).tag(range)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(.horizontal)
                    }
                    
                    // Key Metrics
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        AnalyticsMetricCard(
                            title: "Total Equipment",
                            value: "\(equipment.count)",
                            change: "+12%",
                            changeType: .positive,
                            icon: "wrench.and.screwdriver",
                            color: .blue
                        )
                        
                        AnalyticsMetricCard(
                            title: "Active Services",
                            value: "\(serviceSchedules.filter { $0.status == .scheduled }.count)",
                            change: "+5%",
                            changeType: .positive,
                            icon: "calendar",
                            color: .green
                        )
                        
                        AnalyticsMetricCard(
                            title: "Completed Tests",
                            value: "\(testingRecords.filter { $0.testResult == .passed }.count)",
                            change: "+8%",
                            changeType: .positive,
                            icon: "checkmark.shield",
                            color: .green
                        )
                        
                        AnalyticsMetricCard(
                            title: "Overdue Items",
                            value: "\(serviceSchedules.filter { $0.status == .overdue }.count)",
                            change: "-3%",
                            changeType: .negative,
                            icon: "exclamationmark.triangle",
                            color: .red
                        )
                    }
                    .padding(.horizontal)
                    
                    // Equipment by Category Chart
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Equipment by Category")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        EquipmentCategoryChart(equipment: equipment)
                            .frame(height: 200)
                            .padding(.horizontal)
                    }
                    
                    // Service Status Overview
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Service Status Overview")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        ServiceStatusChart(serviceSchedules: serviceSchedules)
                            .frame(height: 200)
                            .padding(.horizontal)
                    }
                    
                    // Testing Results
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Testing Results")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        TestingResultsChart(testingRecords: testingRecords)
                            .frame(height: 200)
                            .padding(.horizontal)
                    }
                    
                    // Recent Activity
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Activity")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        RecentActivityList(
                            maintenanceRecords: maintenanceRecords,
                            testingRecords: testingRecords
                        )
                        .padding(.horizontal)
                    }
                    
                    // Compliance Status
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Compliance Status")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        ComplianceStatusGrid(testingRecords: testingRecords)
                            .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 100)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Analytics Metric Card
struct AnalyticsMetricCard: View {
    let title: String
    let value: String
    let change: String
    let changeType: ChangeType
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: changeType.icon)
                        .font(.caption)
                        .foregroundColor(changeType.color)
                    
                    Text(change)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(changeType.color)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Equipment Category Chart
struct EquipmentCategoryChart: View {
    let equipment: [PreventiveEquipment]
    
    var categoryData: [CategoryData] {
        let grouped = Dictionary(grouping: equipment, by: { $0.category })
        return grouped.map { category, items in
            CategoryData(category: category, count: items.count)
        }.sorted { $0.count > $1.count }
    }
    
    var body: some View {
        VStack {
            if #available(iOS 16.0, *) {
                Chart(categoryData, id: \.category) { data in
                    BarMark(
                        x: .value("Count", data.count),
                        y: .value("Category", data.category.rawValue)
                    )
                    .foregroundStyle(data.category.color)
                }
                .chartXAxis {
                    AxisMarks(position: .bottom)
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
            } else {
                // Fallback for older iOS versions
                VStack(spacing: 8) {
                    ForEach(categoryData, id: \.category) { data in
                        HStack {
                            Text(data.category.rawValue)
                                .font(.subheadline)
                                .frame(width: 100, alignment: .leading)
                            
                            GeometryReader { geometry in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(data.category.color)
                                    .frame(width: max(0, min(geometry.size.width, geometry.size.width * CGFloat(data.count) / CGFloat(max(categoryData.first?.count ?? 1, 1)))))
                            }
                            .frame(height: 20)
                            
                            Text("\(data.count)")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Service Status Chart
struct ServiceStatusChart: View {
    let serviceSchedules: [ServiceSchedule]
    
    var statusData: [StatusData] {
        let grouped = Dictionary(grouping: serviceSchedules, by: { $0.status })
        return grouped.map { status, items in
            StatusData(status: status, count: items.count)
        }
    }
    
    var body: some View {
        VStack {
            if #available(iOS 16.0, *) {
                Chart(statusData, id: \.status) { data in
                    SectorMark(
                        angle: .value("Count", data.count),
                        innerRadius: .ratio(0.4),
                        angularInset: 2
                    )
                    .foregroundStyle(data.status.color)
                }
                .chartBackground { chartProxy in
                    Text("Services")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            } else {
                // Fallback for older iOS versions
                VStack(spacing: 8) {
                    ForEach(statusData, id: \.status) { data in
                        HStack {
                            Circle()
                                .fill(data.status.color)
                                .frame(width: 12, height: 12)
                            
                            Text(data.status.rawValue)
                                .font(.subheadline)
                            
                            Spacer()
                            
                            Text("\(data.count)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Testing Results Chart
struct TestingResultsChart: View {
    let testingRecords: [TestingRecord]
    
    var resultsData: [TestResultData] {
        let grouped = Dictionary(grouping: testingRecords, by: { $0.testResult })
        return grouped.map { result, items in
            TestResultData(result: result, count: items.count)
        }
    }
    
    var body: some View {
        VStack {
            if #available(iOS 16.0, *) {
                Chart(resultsData, id: \.result) { data in
                    BarMark(
                        x: .value("Result", data.result.rawValue),
                        y: .value("Count", data.count)
                    )
                    .foregroundStyle(data.result.color)
                }
                .chartXAxis {
                    AxisMarks(position: .bottom)
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
            } else {
                // Fallback for older iOS versions
                VStack(spacing: 8) {
                    ForEach(resultsData, id: \.result) { data in
                        HStack {
                            Image(systemName: data.result.icon)
                                .foregroundColor(data.result.color)
                                .frame(width: 20)
                            
                            Text(data.result.rawValue)
                                .font(.subheadline)
                            
                            Spacer()
                            
                            Text("\(data.count)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Recent Activity List
struct RecentActivityList: View {
    let maintenanceRecords: [MaintenanceRecord]
    let testingRecords: [TestingRecord]
    
    var recentActivity: [PreventiveActivityItem] {
        var activities: [PreventiveActivityItem] = []
        
        // Add maintenance records
        for record in maintenanceRecords.prefix(5) {
            activities.append(PreventiveActivityItem(
                id: record.id.uuidString,
                title: "\(record.serviceType.rawValue) - \(record.equipmentId)",
                subtitle: record.serviceDescription,
                date: record.serviceDate,
                type: .maintenance,
                icon: record.serviceType.icon,
                color: record.serviceType.color
            ))
        }
        
        // Add testing records
        for test in testingRecords.prefix(5) {
            activities.append(PreventiveActivityItem(
                id: test.id.uuidString,
                title: "\(test.testType.rawValue) - \(test.equipmentId)",
                subtitle: test.testDetails,
                date: test.testDate,
                type: .testing,
                icon: test.testType.icon,
                color: test.testResult.color
            ))
        }
        
        return activities.sorted { $0.date > $1.date }.prefix(10).map { $0 }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ForEach(recentActivity, id: \.id) { activity in
                ActivityRow(
                    title: activity.title,
                    subtitle: activity.subtitle,
                    date: activity.date,
                    icon: activity.icon,
                    color: activity.color
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Compliance Status Grid
struct ComplianceStatusGrid: View {
    let testingRecords: [TestingRecord]
    
    var complianceData: [ComplianceData] {
        let grouped = Dictionary(grouping: testingRecords, by: { $0.complianceStatus })
        return grouped.map { status, items in
            ComplianceData(status: status, count: items.count)
        }
    }
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            ForEach(complianceData, id: \.status) { data in
                ComplianceCard(
                    status: data.status,
                    count: data.count,
                    percentage: Double(data.count) / Double(testingRecords.count) * 100
                )
            }
        }
    }
}

// MARK: - Compliance Card
struct ComplianceCard: View {
    let status: ComplianceStatus
    let count: Int
    let percentage: Double
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: status.icon)
                .font(.title2)
                .foregroundColor(status.color)
            
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(status.rawValue)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Text("\(percentage, specifier: "%.1f")%")
                .font(.caption2)
                .foregroundColor(status.color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(status.color.opacity(0.1))
        )
    }
}

// MARK: - Supporting Data Structures
struct CategoryData {
    let category: PreventiveEquipmentCategory
    let count: Int
}

struct StatusData {
    let status: ScheduleStatus
    let count: Int
}

struct TestResultData {
    let result: TestResult
    let count: Int
}

struct ComplianceData {
    let status: ComplianceStatus
    let count: Int
}

struct PreventiveActivityItem {
    let id: String
    let title: String
    let subtitle: String
    let date: Date
    let type: PreventiveActivityType
    let icon: String
    let color: Color
}

enum PreventiveActivityType {
    case maintenance
    case testing
}

enum TimeRange: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case quarter = "Quarter"
    case year = "Year"
}

enum ChangeType {
    case positive
    case negative
    case neutral
    
    var icon: String {
        switch self {
        case .positive: return "arrow.up"
        case .negative: return "arrow.down"
        case .neutral: return "minus"
        }
    }
    
    var color: Color {
        switch self {
        case .positive: return .green
        case .negative: return .red
        case .neutral: return .gray
        }
    }
}

#Preview {
    PreventiveMaintenanceAnalyticsView()
        .modelContainer(for: [PreventiveEquipment.self, ServiceSchedule.self, MaintenanceRecord.self, TestingRecord.self])
}
