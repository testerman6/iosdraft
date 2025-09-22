//
//  MaintenanceAnalyticsView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import Charts

struct MaintenanceAnalyticsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var maintenanceRequests: [MaintenanceRequest]
    @Query private var equipment: [Equipment]
    
    @State private var selectedTimeRange: TimeRange = .last30Days
    @State private var selectedMetric: AnalyticsMetric = .requestsByStatus
    
    enum TimeRange: String, CaseIterable {
        case last7Days = "Last 7 Days"
        case last30Days = "Last 30 Days"
        case last90Days = "Last 90 Days"
        case lastYear = "Last Year"
        
        var days: Int {
            switch self {
            case .last7Days: return 7
            case .last30Days: return 30
            case .last90Days: return 90
            case .lastYear: return 365
            }
        }
    }
    
    enum AnalyticsMetric: String, CaseIterable {
        case requestsByStatus = "Requests by Status"
        case requestsByPriority = "Requests by Priority"
        case requestsByCategory = "Requests by Category"
        case requestsOverTime = "Requests Over Time"
        case averageResolutionTime = "Average Resolution Time"
        case costAnalysis = "Cost Analysis"
    }
    
    private var filteredRequests: [MaintenanceRequest] {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -selectedTimeRange.days, to: Date()) ?? Date()
        return maintenanceRequests.filter { $0.createdAt >= cutoffDate }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Time Range Selector
                    timeRangeSelector
                    
                    // Key Metrics Cards
                    keyMetricsSection
                    
                    // Chart Section
                    chartSection
                    
                    // Detailed Analytics
                    detailedAnalyticsSection
                }
                .padding()
            }
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Time Range Selector
    private var timeRangeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time Range")
                .font(.headline)
                .fontWeight(.semibold)
            
            Picker("Time Range", selection: $selectedTimeRange) {
                ForEach(TimeRange.allCases, id: \.self) { range in
                    Text(range.rawValue).tag(range)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    // MARK: - Key Metrics Section
    private var keyMetricsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Key Metrics")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                MetricCard(
                    title: "Total Requests",
                    value: "\(filteredRequests.count)",
                    icon: "wrench.and.screwdriver.fill",
                    color: .blue
                )
                
                MetricCard(
                    title: "Completed",
                    value: "\(completedRequests.count)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                
                MetricCard(
                    title: "In Progress",
                    value: "\(inProgressRequests.count)",
                    icon: "clock.fill",
                    color: .orange
                )
                
                MetricCard(
                    title: "Urgent",
                    value: "\(urgentRequests.count)",
                    icon: "exclamationmark.triangle.fill",
                    color: .red
                )
            }
        }
    }
    
    // MARK: - Chart Section
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Analytics")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Picker("Metric", selection: $selectedMetric) {
                    ForEach(AnalyticsMetric.allCases, id: \.self) { metric in
                        Text(metric.rawValue).tag(metric)
                    }
                }
                .pickerStyle(.menu)
            }
            
            VStack {
                switch selectedMetric {
                case .requestsByStatus:
                    requestsByStatusChart
                case .requestsByPriority:
                    requestsByPriorityChart
                case .requestsByCategory:
                    requestsByCategoryChart
                case .requestsOverTime:
                    requestsOverTimeChart
                case .averageResolutionTime:
                    averageResolutionTimeView
                case .costAnalysis:
                    costAnalysisView
                }
            }
            .frame(height: 300)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .stroke(.separator, lineWidth: 0.5)
            )
        }
    }
    
    // MARK: - Detailed Analytics Section
    private var detailedAnalyticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Detailed Analytics")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                AnalyticsRow(
                    title: "Average Resolution Time",
                    value: averageResolutionTime,
                    icon: "clock.fill",
                    color: .blue
                )
                
                AnalyticsRow(
                    title: "Most Common Category",
                    value: mostCommonCategory,
                    icon: "chart.bar.fill",
                    color: .green
                )
                
                AnalyticsRow(
                    title: "Total Cost",
                    value: totalCost,
                    icon: "poundsign.circle.fill",
                    color: .orange
                )
                
                AnalyticsRow(
                    title: "Equipment Count",
                    value: "\(equipment.count)",
                    icon: "wrench.and.screwdriver.fill",
                    color: .purple
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator, lineWidth: 0.5)
        )
    }
    
    // MARK: - Chart Views
    
    private var requestsByStatusChart: some View {
        let statusData = MaintenanceStatus.allCases.map { status in
            (status: status.rawValue, count: filteredRequests.filter { $0.status == status }.count, color: status.color)
        }
        
        return Charts.Chart(statusData, id: \.status) { data in
            Charts.BarMark(
                x: .value("Status", data.status),
                y: .value("Count", data.count)
            )
            .foregroundStyle(data.color)
        }
        .chartYAxisLabel("Number of Requests")
    }
    
    private var requestsByPriorityChart: some View {
        let priorityData = MaintenancePriority.allCases.map { priority in
            (priority: priority.rawValue, count: filteredRequests.filter { $0.priority == priority }.count, color: priority.color)
        }
        
        return Charts.Chart(priorityData, id: \.priority) { data in
            Charts.BarMark(
                x: .value("Priority", data.priority),
                y: .value("Count", data.count)
            )
            .foregroundStyle(data.color)
        }
        .chartYAxisLabel("Number of Requests")
    }
    
    private var requestsByCategoryChart: some View {
        let categoryData = MaintenanceCategory.allCases.map { category in
            (category: category.rawValue, count: filteredRequests.filter { $0.category == category }.count, color: category.color)
        }
        
        return Charts.Chart(categoryData, id: \.category) { data in
            Charts.BarMark(
                x: .value("Category", data.category),
                y: .value("Count", data.count)
            )
            .foregroundStyle(data.color)
        }
        .chartYAxisLabel("Number of Requests")
    }
    
    private var requestsOverTimeChart: some View {
        return Charts.Chart(dailyRequestCounts, id: \.date) { data in
            Charts.LineMark(
                x: .value("Date", data.date),
                y: .value("Count", data.count)
            )
            .foregroundStyle(.blue)
            .interpolationMethod(.catmullRom)
        }
        .chartYAxisLabel("Requests per Day")
    }
    
    private var averageResolutionTimeView: some View {
        VStack(spacing: 20) {
            Text("Average Resolution Time")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(averageResolutionTime)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.accentColor)
            
            Text("Based on completed requests")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var costAnalysisView: some View {
        VStack(spacing: 20) {
            Text("Cost Analysis")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 30) {
                VStack {
                    Text("Estimated")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(estimatedCost)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                VStack {
                    Text("Actual")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(actualCost)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var completedRequests: [MaintenanceRequest] {
        filteredRequests.filter { $0.status == .completed }
    }
    
    private var inProgressRequests: [MaintenanceRequest] {
        filteredRequests.filter { $0.status == .inProgress }
    }
    
    private var urgentRequests: [MaintenanceRequest] {
        filteredRequests.filter { $0.priority == .urgent || $0.priority == .emergency }
    }
    
    private var averageResolutionTime: String {
        let completed = completedRequests.filter { $0.completedAt != nil }
        guard !completed.isEmpty else { return "N/A" }
        
        let totalTime = completed.reduce(0) { total, request in
            let resolutionTime = request.completedAt!.timeIntervalSince(request.createdAt)
            // Ensure the time interval is valid and positive
            return total + (resolutionTime.isFinite && resolutionTime >= 0 ? resolutionTime : 0)
        }
        
        // Ensure we don't divide by zero and the result is finite
        guard totalTime.isFinite && totalTime >= 0 else { return "N/A" }
        let averageTime = totalTime / Double(completed.count)
        guard averageTime.isFinite && averageTime >= 0 else { return "N/A" }
        
        let days = Int(averageTime / 86400)
        let hours = Int((averageTime.truncatingRemainder(dividingBy: 86400)) / 3600)
        
        if days > 0 {
            return "\(days)d \(hours)h"
        } else {
            return "\(hours)h"
        }
    }
    
    private var mostCommonCategory: String {
        let categoryCounts = Dictionary(grouping: filteredRequests, by: { $0.category })
        let mostCommon = categoryCounts.max { $0.value.count < $1.value.count }
        return mostCommon?.key.rawValue ?? "N/A"
    }
    
    private var totalCost: String {
        let total = filteredRequests.compactMap { $0.actualCost ?? $0.estimatedCost }
            .filter { $0.isFinite && $0 >= 0 }
            .reduce(0, +)
        return "£\(String(format: "%.2f", total.isFinite ? total : 0))"
    }
    
    private var estimatedCost: String {
        let total = filteredRequests.compactMap { $0.estimatedCost }
            .filter { $0.isFinite && $0 >= 0 }
            .reduce(0, +)
        return "£\(String(format: "%.2f", total.isFinite ? total : 0))"
    }
    
    private var actualCost: String {
        let total = filteredRequests.compactMap { $0.actualCost }
            .filter { $0.isFinite && $0 >= 0 }
            .reduce(0, +)
        return "£\(String(format: "%.2f", total.isFinite ? total : 0))"
    }
    
    private var dailyRequestCounts: [(date: Date, count: Int)] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredRequests) { request in
            calendar.startOfDay(for: request.createdAt)
        }
        
        return grouped.map { (date: $0.key, count: $0.value.count) }
            .sorted { $0.date < $1.date }
    }
}

// MARK: - Supporting Views

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

struct AnalyticsRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
    }
}

#Preview {
    MaintenanceAnalyticsView()
        .modelContainer(for: [MaintenanceRequest.self, Equipment.self], inMemory: true)
}
