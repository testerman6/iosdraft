//
//  StaffingDashboardView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct StaffingDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var staff: [Staff]
    @Query private var shifts: [Shift]
    @Query private var schedules: [Schedule]
    @Query private var trainingRecords: [TrainingRecord]
    
    @State private var selectedTimeframe: TimeframeFilter = .thisWeek
    @State private var showingNewStaff = false
    @State private var showingNewShift = false
    @State private var showingNewSchedule = false
    @State private var showingNewTraining = false
    
    private var activeStaff: [Staff] {
        staff.filter { $0.isActive }
    }
    
    private var currentWeekShifts: [Shift] {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        return shifts.filter { shift in
            calendar.isDate(shift.shiftDate, equalTo: weekStart, toGranularity: .weekOfYear)
        }
    }
    
    private var upcomingShifts: [Shift] {
        shifts
            .filter { $0.shiftDate >= Date() && $0.status == .scheduled }
            .sorted { $0.shiftDate < $1.shiftDate }
    }
    
    private var overdueTraining: [TrainingRecord] {
        trainingRecords.filter { record in
            record.status == .overdue || (record.expiryDate != nil && record.expiryDate! < Date())
        }
    }
    
    private var agencyShifts: [Shift] {
        shifts.filter { $0.isAgencyStaff }
    }
    
    private var agencyHoursTotal: Int {
        Int(agencyShifts.reduce(0.0) { total, shift in
            let timeInterval = shift.endTime.timeIntervalSince(shift.startTime)
            let hours = timeInterval.isFinite && timeInterval >= 0 ? timeInterval / 3600 : 0
            return total + (hours.isFinite ? hours : 0)
        })
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Quick Stats
                    quickStatsSection
                    
                    // Staff Overview
                    staffOverviewSection
                    
                    // Current Week Schedule
                    currentWeekSection
                    
                    // Upcoming Shifts
                    upcomingShiftsSection
                    
                    // Training Alerts
                    trainingAlertsSection
                    
                    // Agency Usage
                    agencyUsageSection
                }
                .padding()
            }
            .navigationTitle("Staffing")
            .navigationBarTitleDisplayMode(.large)
            .safeAreaInset(edge: .bottom) {
                // Floating action button
                HStack {
                    Spacer()
                    Menu {
                        Button("Add Staff Member") {
                            showingNewStaff = true
                        }
                        
                        Button("Create Shift") {
                            showingNewShift = true
                        }
                        
                        Button("Create Schedule") {
                            showingNewSchedule = true
                        }
                        
                        Button("Add Training") {
                            showingNewTraining = true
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
        }
        .sheet(isPresented: $showingNewStaff) {
            AddStaffMemberView()
        }
        .sheet(isPresented: $showingNewShift) {
            CreateShiftView()
        }
        .sheet(isPresented: $showingNewSchedule) {
            CreateScheduleView()
        }
        .sheet(isPresented: $showingNewTraining) {
            AddTrainingRecordView()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Staffing & Workforce")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Manage staff schedules and workforce optimization")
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
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "Active Staff",
                value: "\(activeStaff.count)",
                icon: "person.3.fill",
                color: .blue
            )
            
            StatCard(
                title: "This Week Shifts",
                value: "\(currentWeekShifts.count)",
                icon: "calendar.fill",
                color: .green
            )
            
            StatCard(
                title: "Agency Hours",
                value: "\(agencyHoursTotal)h",
                icon: "clock.fill",
                color: .orange
            )
            
            StatCard(
                title: "Overdue Training",
                value: "\(overdueTraining.count)",
                icon: "exclamationmark.triangle.fill",
                color: .red
            )
        }
    }
    
    // MARK: - Staff Overview Section
    private var staffOverviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Staff Overview")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    StaffListView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if activeStaff.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(activeStaff.prefix(3)) { staffMember in
                        StaffCard(staff: staffMember)
                    }
                }
            }
        }
    }
    
    // MARK: - Current Week Section
    private var currentWeekSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("This Week's Schedule")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View Schedule") {
                    ScheduleManagementView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if currentWeekShifts.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(currentWeekShifts.prefix(3)) { shift in
                        ShiftCard(shift: shift)
                    }
                }
            }
        }
    }
    
    // MARK: - Upcoming Shifts Section
    private var upcomingShiftsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Upcoming Shifts")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    ScheduleManagementView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if upcomingShifts.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(upcomingShifts.prefix(3)) { shift in
                        ShiftCard(shift: shift)
                    }
                }
            }
        }
    }
    
    // MARK: - Training Alerts Section
    private var trainingAlertsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Training Alerts")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    TrainingManagementView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if overdueTraining.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(overdueTraining.prefix(3)) { training in
                        TrainingAlertCard(training: training) {
                            // Handle training tap
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Agency Usage Section
    private var agencyUsageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Agency Usage")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View Details") {
                    ScheduleManagementView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if agencyShifts.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                VStack(spacing: 8) {
                    ForEach(agencyShifts.prefix(3)) { shift in
                        AgencyShiftCard(shift: shift)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct StaffCard: View {
    let staff: Staff
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("\(staff.firstName) \(staff.lastName)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(staff.role.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(staff.department.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if !staff.qualifications.isEmpty {
                    Text("\(staff.qualifications.count) qualifications")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct ShiftCard: View {
    let shift: Shift
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: shiftTypeIcon(shift.shiftType))
                .font(.title2)
                .foregroundColor(shiftTypeColor(shift.shiftType))
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(shift.shiftType.rawValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(shift.location)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(shift.shiftDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(shift.startTime.formatted(date: .omitted, time: .shortened)) - \(shift.endTime.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func shiftTypeIcon(_ type: ShiftType) -> String {
        switch type {
        case .early: return "sunrise.fill"
        case .late: return "sunset.fill"
        case .night: return "moon.fill"
        case .longDay: return "clock.fill"
        case .split: return "arrow.left.arrow.right"
        case .onCall: return "phone.fill"
        case .other: return "circle.fill"
        }
    }
    
    private func shiftTypeColor(_ type: ShiftType) -> Color {
        switch type {
        case .early: return .orange
        case .late: return .blue
        case .night: return .purple
        case .longDay: return .green
        case .split: return .yellow
        case .onCall: return .red
        case .other: return .gray
        }
    }
}

// TrainingAlertCard is now defined in TrainingManagementView.swift

struct AgencyShiftCard: View {
    let shift: Shift
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.fill")
                .font(.title2)
                .foregroundColor(.orange)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(shift.agencyName ?? "Agency Staff")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(shift.shiftType.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(shift.shiftDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("£\(String(format: "%.2f", shift.totalCost))")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

#Preview {
    StaffingDashboardView()
        .modelContainer(for: [Staff.self, Shift.self, Schedule.self, TrainingRecord.self], inMemory: true)
}
