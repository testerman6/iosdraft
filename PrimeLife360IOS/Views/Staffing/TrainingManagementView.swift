//
//  TrainingManagementView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct TrainingManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var trainingRecords: [TrainingRecord]
    @Query private var staff: [Staff]
    
    @State private var selectedView: TrainingViewType = .overview
    @State private var searchText = ""
    @State private var selectedStatus: TrainingStatus?
    @State private var selectedType: TrainingType?
    @State private var showingNewTraining = false
    @State private var showingTrainingDetails = false
    @State private var selectedTraining: TrainingRecord?
    @State private var showingTrainingSession = false
    
    enum TrainingViewType: String, CaseIterable {
        case overview = "Overview"
        case catalog = "Catalog"
        case sessions = "Sessions"
        case compliance = "Compliance"
    }
    
    var filteredTrainingRecords: [TrainingRecord] {
        var filtered = trainingRecords
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { record in
                record.trainingName.localizedCaseInsensitiveContains(searchText) ||
                record.provider.localizedCaseInsensitiveContains(searchText) ||
                record.notes.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by status
        if let status = selectedStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        // Filter by type
        if let type = selectedType {
            filtered = filtered.filter { $0.trainingType == type }
        }
        
        return filtered.sorted { $0.startDate > $1.startDate }
    }
    
    var overdueTraining: [TrainingRecord] {
        trainingRecords.filter { record in
            record.status == .overdue || (record.expiryDate != nil && record.expiryDate! < Date())
        }
    }
    
    var upcomingTraining: [TrainingRecord] {
        trainingRecords.filter { record in
            record.status == .scheduled && record.startDate > Date()
        }
    }
    
    var completedTraining: [TrainingRecord] {
        trainingRecords.filter { $0.status == .completed }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with filters
                headerSection
                
                // View type selector
                viewTypeSelector
                
                // Content based on selected view
                Group {
                    switch selectedView {
                    case .overview:
                        overviewView
                    case .catalog:
                        catalogView
                    case .sessions:
                        sessionsView
                    case .compliance:
                        complianceView
                    }
                }
            }
            .navigationTitle("Training Management")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Add Training Record") {
                            showingNewTraining = true
                        }
                        
                        Button("Schedule Training Session") {
                            showingTrainingSession = true
                        }
                        
                        Button("Export Training Report") {
                            exportTrainingReport()
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewTraining) {
            AddTrainingRecordView()
        }
        .sheet(isPresented: $showingTrainingSession) {
            ScheduleTrainingSessionView()
        }
        .sheet(isPresented: $showingTrainingDetails) {
            if let training = selectedTraining {
                TrainingDetailView(training: training)
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Search bar
            ModernSearchBar(searchText: $searchText)
            
            // Filters
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Status filter
                    Menu {
                        Button("All Statuses") {
                            selectedStatus = nil
                        }
                        
                        ForEach(TrainingStatus.allCases, id: \.self) { status in
                            Button(status.rawValue) {
                                selectedStatus = status
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedStatus?.rawValue ?? "All Statuses")
                                .font(.system(size: 14, weight: .medium))
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(20)
                    }
                    
                    // Type filter
                    Menu {
                        Button("All Types") {
                            selectedType = nil
                        }
                        
                        ForEach(TrainingType.allCases, id: \.self) { type in
                            Button(type.rawValue) {
                                selectedType = type
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedType?.rawValue ?? "All Types")
                                .font(.system(size: 14, weight: .medium))
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(20)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    // MARK: - View Type Selector
    private var viewTypeSelector: some View {
        ModernTabBar(
            selectedTab: Binding(
                get: { TrainingViewType.allCases.firstIndex(of: selectedView) ?? 0 },
                set: { selectedView = TrainingViewType.allCases[$0] }
            ),
            tabs: TrainingViewType.allCases.map { type in
                ModernTabBar.TabItem(
                    title: type.rawValue,
                    icon: iconForViewType(type),
                    badge: type == .overview && !overdueTraining.isEmpty ? "\(overdueTraining.count)" : nil
                )
            }
        )
    }
    
    // MARK: - Overview View
    private var overviewView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Key metrics
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    StatCard(
                        title: "Total Training",
                        value: "\(trainingRecords.count)",
                        icon: "book.fill",
                        color: .blue
                    )
                    
                    StatCard(
                        title: "Completed",
                        value: "\(completedTraining.count)",
                        icon: "checkmark.circle.fill",
                        color: .green
                    )
                    
                    StatCard(
                        title: "Overdue",
                        value: "\(overdueTraining.count)",
                        icon: "exclamationmark.triangle.fill",
                        color: .red
                    )
                    
                    StatCard(
                        title: "Upcoming",
                        value: "\(upcomingTraining.count)",
                        icon: "clock.fill",
                        color: .orange
                    )
                }
                
                // Overdue training alerts
                if !overdueTraining.isEmpty {
                    ModernCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ModernSectionHeader(
                                title: "Overdue Training",
                                actionTitle: "View All"
                            ) {
                                selectedStatus = .overdue
                            }
                            
                            LazyVStack(spacing: 12) {
                                ForEach(overdueTraining.prefix(3)) { training in
                                    TrainingAlertCard(training: training) {
                                        selectedTraining = training
                                        showingTrainingDetails = true
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
                
                // Upcoming training
                if !upcomingTraining.isEmpty {
                    ModernCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ModernSectionHeader(
                                title: "Upcoming Training",
                                actionTitle: "View All"
                            ) {
                                selectedStatus = .scheduled
                            }
                            
                            LazyVStack(spacing: 12) {
                                ForEach(upcomingTraining.prefix(3)) { training in
                                    UpcomingTrainingCard(training: training) {
                                        selectedTraining = training
                                        showingTrainingDetails = true
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
                
                // Training by type
                ModernCard {
                    VStack(alignment: .leading, spacing: 16) {
                        ModernSectionHeader(title: "Training by Type")
                        
                        ForEach(TrainingType.allCases, id: \.self) { type in
                            let typeTraining = trainingRecords.filter { $0.trainingType == type }
                            if !typeTraining.isEmpty {
                                HStack {
                                    Text(type.rawValue)
                                        .font(.system(size: 14, weight: .medium))
                                    
                                    Spacer()
                                    
                                    Text("\(typeTraining.count)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.blue)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Catalog View
    private var catalogView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredTrainingRecords) { training in
                    TrainingCatalogCard(training: training) {
                        selectedTraining = training
                        showingTrainingDetails = true
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Sessions View
    private var sessionsView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(groupedTrainingByDate, id: \.key) { date, trainings in
                    ModernCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Text("\(trainings.count) sessions")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                            
                            LazyVStack(spacing: 8) {
                                ForEach(trainings) { training in
                                    TrainingSessionCard(training: training) {
                                        selectedTraining = training
                                        showingTrainingDetails = true
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Compliance View
    private var complianceView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Compliance overview
                ModernCard {
                    VStack(alignment: .leading, spacing: 16) {
                        ModernSectionHeader(title: "Compliance Overview")
                        
                        VStack(spacing: 12) {
                            complianceRow("Mandatory Training", completedTraining.filter { $0.isMandatory }.count, trainingRecords.filter { $0.isMandatory }.count)
                            complianceRow("DBS Checks", staff.filter { $0.dbsCheck?.status == .cleared }.count, staff.count)
                            complianceRow("Right to Work", staff.filter { $0.rightToWork != nil }.count, staff.count)
                            complianceRow("Qualifications", staff.filter { !$0.qualifications.isEmpty }.count, staff.count)
                        }
                    }
                    .padding()
                }
                
                // Staff compliance
                ModernCard {
                    VStack(alignment: .leading, spacing: 16) {
                        ModernSectionHeader(title: "Staff Compliance")
                        
                        LazyVStack(spacing: 12) {
                            ForEach(staff.prefix(10)) { staffMember in
                                StaffComplianceCard(staff: staffMember)
                            }
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Helper Methods
    private var groupedTrainingByDate: [(key: Date, value: [TrainingRecord])] {
        let grouped = Dictionary(grouping: filteredTrainingRecords) { training in
            Calendar.current.startOfDay(for: training.startDate)
        }
        return grouped.sorted { $0.key < $1.key }
    }
    
    private func iconForViewType(_ type: TrainingViewType) -> String {
        switch type {
        case .overview: return "chart.bar"
        case .catalog: return "book"
        case .sessions: return "calendar"
        case .compliance: return "checkmark.shield"
        }
    }
    
    private func complianceRow(_ title: String, _ completed: Int, _ total: Int) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
            
            Spacer()
            
            Text("\(completed)/\(total)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(completed == total ? .green : .orange)
            
            ProgressView(value: Double(completed), total: Double(total))
                .frame(width: 60)
                .tint(completed == total ? .green : .orange)
        }
    }
    
    private func exportTrainingReport() {
        // Implementation for exporting training report
        print("Exporting training report...")
    }
}

// MARK: - Training Alert Card
struct TrainingAlertCard: View {
    let training: TrainingRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.red)
                    .frame(width: 32, height: 32)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(training.trainingName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(training.provider)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if let expiryDate = training.expiryDate {
                        Text("Expired: \(expiryDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.red)
                    } else {
                        Text("Overdue")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.red)
                    }
                    
                    Text(training.status.rawValue)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color.red.opacity(0.05))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Upcoming Training Card
struct UpcomingTrainingCard: View {
    let training: TrainingRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.orange)
                    .frame(width: 32, height: 32)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(training.trainingName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(training.provider)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Starts: \(training.startDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.orange)
                    
                    Text(training.trainingType.rawValue)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color.orange.opacity(0.05))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Training Catalog Card
struct TrainingCatalogCard: View {
    let training: TrainingRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: "book.fill")
                    .font(.system(size: 20))
                    .foregroundColor(trainingStatusColor(training.status))
                    .frame(width: 32, height: 32)
                    .background(trainingStatusColor(training.status).opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(training.trainingName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(training.provider)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(training.status.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(trainingStatusColor(training.status))
                    
                    Text(training.trainingType.rawValue)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func trainingStatusColor(_ status: TrainingStatus) -> Color {
        switch status {
        case .scheduled: return .blue
        case .inProgress: return .orange
        case .completed: return .green
        case .failed: return .red
        case .cancelled: return .gray
        case .overdue: return .red
        }
    }
}

// MARK: - Training Session Card
struct TrainingSessionCard: View {
    let training: TrainingRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(training.trainingName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text("\(training.startDate.formatted(date: .omitted, time: .shortened)) - \(training.endDate.formatted(date: .omitted, time: .shortened))")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(training.status.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(trainingStatusColor(training.status))
                    
                    if training.isMandatory {
                        Text("Mandatory")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.red)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func trainingStatusColor(_ status: TrainingStatus) -> Color {
        switch status {
        case .scheduled: return .blue
        case .inProgress: return .orange
        case .completed: return .green
        case .failed: return .red
        case .cancelled: return .gray
        case .overdue: return .red
        }
    }
}

// MARK: - Staff Compliance Card
struct StaffComplianceCard: View {
    let staff: Staff
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(.blue)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(staff.fullName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(staff.role.rawValue)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 8) {
                    complianceIndicator("DBS", staff.dbsCheck?.status == .cleared)
                    complianceIndicator("RTW", staff.rightToWork != nil)
                    complianceIndicator("Qual", !staff.qualifications.isEmpty)
                }
                
                Text("\(staff.qualifications.count) qualifications")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func complianceIndicator(_ title: String, _ isCompliant: Bool) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(.white)
            .frame(width: 24, height: 24)
            .background(isCompliant ? Color.green : Color.red)
            .cornerRadius(12)
    }
}

#Preview {
    TrainingManagementView()
        .modelContainer(for: [TrainingRecord.self, Staff.self], inMemory: true)
}
