import SwiftUI
import SwiftData

struct TestingDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var equipment: [PreventiveEquipment]
    @Query private var testingRecords: [TestingRecord]
    @State private var selectedTestType: ServiceType?
    @State private var selectedTimeRange: TimeRange = .month
    
    var filteredEquipment: [PreventiveEquipment] {
        if let testType = selectedTestType {
            return equipment.filter { equipment in
                getTestTypesForCategory(equipment.category).contains(testType)
            }
        }
        return equipment
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Testing Dashboard")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Fire safety, emergency lighting, and compliance testing")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Test Type Filter
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Test Type Filter")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                TestTypeFilterButton(
                                    title: "All Tests",
                                    isSelected: selectedTestType == nil
                                ) {
                                    selectedTestType = nil
                                }
                                
                                ForEach(getAllTestTypes(), id: \.self) { testType in
                                    TestTypeFilterButton(
                                        title: testType.rawValue,
                                        isSelected: selectedTestType == testType
                                    ) {
                                        selectedTestType = testType
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Key Metrics
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        TestingMetricCard(
                            title: "Total Tests",
                            value: "\(testingRecords.count)",
                            icon: "checkmark.shield",
                            color: .blue
                        )
                        
                        TestingMetricCard(
                            title: "Passed Tests",
                            value: "\(testingRecords.filter { $0.testResult == .passed }.count)",
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                        
                        TestingMetricCard(
                            title: "Failed Tests",
                            value: "\(testingRecords.filter { $0.testResult == .failed }.count)",
                            icon: "xmark.circle.fill",
                            color: .red
                        )
                        
                        TestingMetricCard(
                            title: "Compliant",
                            value: "\(testingRecords.filter { $0.complianceStatus == .compliant }.count)",
                            icon: "checkmark.shield.fill",
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                    
                    // Critical Testing Categories
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Critical Testing Categories")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            CriticalTestCard(
                                title: "Fire Testing",
                                subtitle: "Fire alarms, smoke detectors",
                                icon: "flame.fill",
                                color: .red,
                                testType: .fireTesting
                            ) {
                                selectedTestType = .fireTesting
                            }
                            
                            CriticalTestCard(
                                title: "Emergency Lighting",
                                subtitle: "Exit signs, emergency lights",
                                icon: "lightbulb.fill",
                                color: .yellow,
                                testType: .emergencyLightTesting
                            ) {
                                selectedTestType = .emergencyLightTesting
                            }
                            
                            CriticalTestCard(
                                title: "Water Testing",
                                subtitle: "Water systems, pressure",
                                icon: "drop.fill",
                                color: .blue,
                                testType: .waterTesting
                            ) {
                                selectedTestType = .waterTesting
                            }
                            
                            CriticalTestCard(
                                title: "Legionella Testing",
                                subtitle: "Water safety, temperature",
                                icon: "drop.circle.fill",
                                color: .orange,
                                testType: .legionellaTesting
                            ) {
                                selectedTestType = .legionellaTesting
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Equipment by Test Type
                    if let testType = selectedTestType {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Equipment for \(testType.rawValue)")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .padding(.horizontal)
                            
                            if filteredEquipment.isEmpty {
                                EmptyTestEquipmentView()
                                    .padding(.horizontal)
                            } else {
                                LazyVGrid(columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ], spacing: 12) {
                                    ForEach(filteredEquipment, id: \.id) { equipment in
                                        TestEquipmentCard(equipment: equipment, testType: testType)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    // Recent Test Results
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Test Results")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        if testingRecords.isEmpty {
                            EmptyTestResultsView()
                                .padding(.horizontal)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(testingRecords.sorted(by: { $0.testDate > $1.testDate }).prefix(10), id: \.id) { test in
                                        RecentTestResultCard(test: test)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    // Compliance Overview
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Compliance Overview")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        ComplianceOverviewGrid(testingRecords: testingRecords)
                            .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 100)
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    private func getAllTestTypes() -> [ServiceType] {
        return [.fireTesting, .emergencyLightTesting, .waterTesting, .legionellaTesting, .smokeAlarmTesting, .fireAlarmTesting]
    }
    
    private func getTestTypesForCategory(_ category: PreventiveEquipmentCategory) -> [ServiceType] {
        switch category {
        case .fireSafety, .emergencyLighting:
            return [.fireTesting, .emergencyLightTesting, .inspection]
        case .waterSystem, .plumbing:
            return [.waterTesting, .legionellaTesting, .inspection]
        case .smokeAlarm, .fireAlarm:
            return [.smokeAlarmTesting, .fireAlarmTesting, .inspection]
        case .boiler, .radiator:
            return [.boilerService, .radiatorService, .inspection]
        default:
            return [.inspection, .preventive, .calibration]
        }
    }
}

// MARK: - Testing Metric Card
struct TestingMetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Spacer()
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

// MARK: - Test Type Filter Button
struct TestTypeFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color.accentColor : Color(.systemGray5))
                )
                .foregroundColor(isSelected ? .white : .primary)
        }
    }
}

// MARK: - Critical Test Card
struct CriticalTestCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let testType: ServiceType
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(color)
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Test Equipment Card
struct TestEquipmentCard: View {
    let equipment: PreventiveEquipment
    let testType: ServiceType
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: equipment.category.icon)
                    .foregroundColor(equipment.category.color)
                    .font(.title2)
                
                Spacer()
                
                if let lastTest = equipment.testingHistory.last(where: { $0.testType == testType }) {
                    Image(systemName: lastTest.testResult.icon)
                        .foregroundColor(lastTest.testResult.color)
                        .font(.caption)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(equipment.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Text(equipment.location)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                if let lastTest = equipment.testingHistory.last(where: { $0.testType == testType }) {
                    Text("Last: \(lastTest.testDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                } else {
                    Text("Never tested")
                        .font(.caption2)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
}

// MARK: - Recent Test Result Card
struct RecentTestResultCard: View {
    let test: TestingRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: test.testType.icon)
                    .foregroundColor(test.testType.color)
                
                Spacer()
                
                Image(systemName: test.testResult.icon)
                    .foregroundColor(test.testResult.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(test.testType.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(test.equipmentId)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(test.testDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
        .frame(width: 120)
    }
}

// MARK: - Compliance Overview Grid
struct ComplianceOverviewGrid: View {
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
                ComplianceOverviewCard(
                    status: data.status,
                    count: data.count,
                    percentage: Double(data.count) / Double(testingRecords.count) * 100
                )
            }
        }
    }
}

// MARK: - Compliance Overview Card
struct ComplianceOverviewCard: View {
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

// MARK: - Empty Views
struct EmptyTestEquipmentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "wrench.and.screwdriver")
                .font(.title)
                .foregroundColor(.secondary)
            
            Text("No equipment found for this test type")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
}

struct EmptyTestResultsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.shield")
                .font(.title)
                .foregroundColor(.secondary)
            
            Text("No test results available")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
}

#Preview {
    TestingDashboardView()
        .modelContainer(for: [PreventiveEquipment.self, TestingRecord.self])
}
