//
//  ScheduleManagementView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct ScheduleManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var shifts: [Shift]
    @Query private var staff: [Staff]
    @Query private var schedules: [Schedule]
    
    @State private var selectedView: ScheduleViewType = .calendar
    @State private var selectedDate = Date()
    @State private var selectedTimeframe: TimeframeFilter = .thisWeek
    @State private var searchText = ""
    @State private var selectedDepartment: Department?
    @State private var showingAutoSchedule = false
    @State private var showingShiftDetails = false
    @State private var selectedShift: Shift?
    @State private var showingNewSchedule = false
    
    enum ScheduleViewType: String, CaseIterable {
        case calendar = "Calendar"
        case list = "List"
        case gantt = "Gantt"
        case analytics = "Analytics"
    }
    
    var filteredShifts: [Shift] {
        var filtered = shifts
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { shift in
                shift.location.localizedCaseInsensitiveContains(searchText) ||
                shift.shiftType.rawValue.localizedCaseInsensitiveContains(searchText) ||
                shift.notes.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by department
        if let department = selectedDepartment {
            filtered = filtered.filter { $0.department == department }
        }
        
        // Filter by timeframe
        filtered = filtered.filter { shift in
            switch selectedTimeframe {
            case .today:
                return Calendar.current.isDate(shift.shiftDate, inSameDayAs: Date())
            case .thisWeek:
                return Calendar.current.isDate(shift.shiftDate, equalTo: Date(), toGranularity: .weekOfYear)
            case .nextWeek:
                let nextWeek = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date()) ?? Date()
                return Calendar.current.isDate(shift.shiftDate, equalTo: nextWeek, toGranularity: .weekOfYear)
            case .thisMonth:
                return Calendar.current.isDate(shift.shiftDate, equalTo: Date(), toGranularity: .month)
            case .nextMonth:
                let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
                return Calendar.current.isDate(shift.shiftDate, equalTo: nextMonth, toGranularity: .month)
            case .custom:
                return true
            }
        }
        
        return filtered.sorted { $0.shiftDate < $1.shiftDate }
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
                    case .calendar:
                        calendarView
                    case .list:
                        listView
                    case .gantt:
                        ganttView
                    case .analytics:
                        analyticsView
                    }
                }
            }
            .navigationTitle("Schedule Management")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Auto Schedule") {
                            showingAutoSchedule = true
                        }
                        
                        Button("Create Schedule") {
                            showingNewSchedule = true
                        }
                        
                        Button("Export Schedule") {
                            exportSchedule()
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAutoSchedule) {
            AutoScheduleView()
        }
        .sheet(isPresented: $showingNewSchedule) {
            CreateScheduleView()
        }
        .sheet(isPresented: $showingShiftDetails) {
            if let shift = selectedShift {
                ShiftDetailView(shift: shift)
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Search and filters
            HStack(spacing: 12) {
                ModernSearchBar(searchText: $searchText)
                
                Menu {
                    Button("All Departments") {
                        selectedDepartment = nil
                    }
                    
                    ForEach(Department.allCases, id: \.self) { department in
                        Button(department.rawValue) {
                            selectedDepartment = department
                        }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 20))
                        .foregroundColor(.blue)
                }
            }
            
            // Timeframe selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(TimeframeFilter.allCases, id: \.self) { timeframe in
                        Button(timeframe.rawValue) {
                            selectedTimeframe = timeframe
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(selectedTimeframe == timeframe ? .white : .blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(selectedTimeframe == timeframe ? Color.blue : Color.blue.opacity(0.1))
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
                get: { ScheduleViewType.allCases.firstIndex(of: selectedView) ?? 0 },
                set: { selectedView = ScheduleViewType.allCases[$0] }
            ),
            tabs: ScheduleViewType.allCases.map { type in
                ModernTabBar.TabItem(
                    title: type.rawValue,
                    icon: iconForViewType(type),
                    badge: nil
                )
            }
        )
    }
    
    // MARK: - Calendar View
    private var calendarView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(groupedShiftsByDate, id: \.key) { date, shifts in
                    ModernCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Text("\(shifts.count) shifts")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                            
                            LazyVStack(spacing: 8) {
                                ForEach(shifts) { shift in
                                    ShiftRowView(shift: shift) {
                                        selectedShift = shift
                                        showingShiftDetails = true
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
    
    // MARK: - List View
    private var listView: some View {
        List {
            ForEach(filteredShifts) { shift in
                ShiftRowView(shift: shift) {
                    selectedShift = shift
                    showingShiftDetails = true
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(PlainListStyle())
    }
    
    // MARK: - Gantt View
    private var ganttView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Gantt chart header
                ganttHeader
                
                // Gantt chart content
                LazyVStack(spacing: 8) {
                    ForEach(activeStaff) { staffMember in
                        GanttRowView(staff: staffMember, shifts: shiftsForStaff(staffMember))
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Analytics View
    private var analyticsView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Key metrics
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    StatCard(
                        title: "Total Shifts",
                        value: "\(filteredShifts.count)",
                        icon: "calendar.fill",
                        color: .blue
                    )
                    
                    StatCard(
                        title: "Total Hours",
                        value: "\(Int(totalHours))h",
                        icon: "clock.fill",
                        color: .green
                    )
                    
                    StatCard(
                        title: "Agency Shifts",
                        value: "\(agencyShifts.count)",
                        icon: "person.fill",
                        color: .orange
                    )
                    
                    StatCard(
                        title: "Unfilled Shifts",
                        value: "\(unfilledShifts.count)",
                        icon: "exclamationmark.triangle.fill",
                        color: .red
                    )
                }
                
                // Department breakdown
                ModernCard {
                    VStack(alignment: .leading, spacing: 16) {
                        ModernSectionHeader(title: "Department Breakdown")
                        
                        ForEach(Department.allCases, id: \.self) { department in
                            let departmentShifts = filteredShifts.filter { $0.department == department }
                            if !departmentShifts.isEmpty {
                                HStack {
                                    Text(department.rawValue)
                                        .font(.system(size: 14, weight: .medium))
                                    
                                    Spacer()
                                    
                                    Text("\(departmentShifts.count) shifts")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.blue)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .padding()
                }
                
                // Staff utilization
                ModernCard {
                    VStack(alignment: .leading, spacing: 16) {
                        ModernSectionHeader(title: "Staff Utilization")
                        
                        ForEach(activeStaff.prefix(5)) { staffMember in
                            let staffShifts = shiftsForStaff(staffMember)
                            let totalHours = staffShifts.reduce(0) { $0 + $1.durationHours }
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(staffMember.fullName)
                                        .font(.system(size: 14, weight: .medium))
                                    
                                    Text(staffMember.role.rawValue)
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(Int(totalHours))h")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.blue)
                                    
                                    Text("\(staffShifts.count) shifts")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Gantt Header
    private var ganttHeader: some View {
        HStack(spacing: 0) {
            Text("Staff")
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 120, alignment: .leading)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(0..<7) { dayOffset in
                        let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: selectedDate) ?? selectedDate
                        
                        VStack(spacing: 4) {
                            Text(date.formatted(.dateTime.weekday(.abbreviated)))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(date.formatted(.dateTime.day()))
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        .frame(width: 60)
                    }
                }
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Helper Methods
    private var groupedShiftsByDate: [(key: Date, value: [Shift])] {
        let grouped = Dictionary(grouping: filteredShifts) { shift in
            Calendar.current.startOfDay(for: shift.shiftDate)
        }
        return grouped.sorted { $0.key < $1.key }
    }
    
    private var activeStaff: [Staff] {
        staff.filter { $0.isActive }
    }
    
    private var totalHours: Double {
        filteredShifts.reduce(0) { $0 + $1.durationHours }
    }
    
    private var agencyShifts: [Shift] {
        filteredShifts.filter { $0.isAgencyStaff }
    }
    
    private var unfilledShifts: [Shift] {
        filteredShifts.filter { $0.staffId == nil }
    }
    
    private func shiftsForStaff(_ staff: Staff) -> [Shift] {
        filteredShifts.filter { $0.staffId == staff.id }
    }
    
    private func iconForViewType(_ type: ScheduleViewType) -> String {
        switch type {
        case .calendar: return "calendar"
        case .list: return "list.bullet"
        case .gantt: return "chart.bar"
        case .analytics: return "chart.line.uptrend.xyaxis"
        }
    }
    
    private func exportSchedule() {
        // Implementation for exporting schedule
        print("Exporting schedule...")
    }
}

// MARK: - Shift Row View
struct ShiftRowView: View {
    let shift: Shift
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Shift type indicator
                Circle()
                    .fill(shiftTypeColor(shift.shiftType))
                    .frame(width: 12, height: 12)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(shift.shiftType.rawValue)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text(shift.shiftDate.formatted(date: .omitted, time: .shortened))
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text(shift.location)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("\(Int(shift.durationHours))h")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.blue)
                    }
                    
                    if shift.isAgencyStaff {
                        HStack {
                            Image(systemName: "person.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.orange)
                            
                            Text(shift.agencyName ?? "Agency Staff")
                                .font(.system(size: 12))
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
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

// MARK: - Gantt Row View
struct GanttRowView: View {
    let staff: Staff
    let shifts: [Shift]
    
    var body: some View {
        HStack(spacing: 0) {
            // Staff name
            VStack(alignment: .leading, spacing: 2) {
                Text(staff.fullName)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
                
                Text(staff.role.rawValue)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .frame(width: 120, alignment: .leading)
            
            // Gantt bars
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(0..<7) { dayOffset in
                        let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: Date()) ?? Date()
                        let dayShifts = shifts.filter { Calendar.current.isDate($0.shiftDate, inSameDayAs: date) }
                        
                        ZStack {
                            Rectangle()
                                .fill(Color(.systemGray6))
                                .frame(width: 60, height: 40)
                            
                            if !dayShifts.isEmpty {
                                Rectangle()
                                    .fill(shiftTypeColor(dayShifts.first!.shiftType))
                                    .frame(width: 60, height: 40)
                                    .opacity(0.7)
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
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

#Preview {
    ScheduleManagementView()
        .modelContainer(for: [Shift.self, Staff.self, Schedule.self], inMemory: true)
}
