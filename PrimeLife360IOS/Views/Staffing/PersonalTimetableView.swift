//
//  PersonalTimetableView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct PersonalTimetableView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var shifts: [Shift]
    @Query private var staff: [Staff]
    
    @State private var selectedStaff: Staff?
    @State private var selectedView: TimetableViewType = .week
    @State private var selectedDate = Date()
    @State private var showingShiftRequest = false
    @State private var showingAvailabilityUpdate = false
    @State private var showingShiftSwap = false
    @State private var selectedShift: Shift?
    
    enum TimetableViewType: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case list = "List"
    }
    
    var currentStaff: Staff? {
        selectedStaff ?? staff.first
    }
    
    var staffShifts: [Shift] {
        guard let currentStaff = currentStaff else { return [] }
        return shifts.filter { $0.staffId == currentStaff.id }
            .sorted { $0.shiftDate < $1.shiftDate }
    }
    
    var upcomingShifts: [Shift] {
        staffShifts.filter { $0.shiftDate >= Date() }
    }
    
    var thisWeekShifts: [Shift] {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: selectedDate)?.start ?? selectedDate
        
        return staffShifts.filter { shift in
            calendar.isDate(shift.shiftDate, equalTo: weekStart, toGranularity: .weekOfYear)
        }
    }
    
    var thisMonthShifts: [Shift] {
        let calendar = Calendar.current
        return staffShifts.filter { shift in
            calendar.isDate(shift.shiftDate, equalTo: selectedDate, toGranularity: .month)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Staff selector
                if staff.count > 1 {
                    staffSelector
                }
                
                // Header with date navigation
                headerSection
                
                // View type selector
                viewTypeSelector
                
                // Content based on selected view
                Group {
                    switch selectedView {
                    case .week:
                        weekView
                    case .month:
                        monthView
                    case .list:
                        listView
                    }
                }
            }
            .navigationTitle("My Schedule")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Request Time Off") {
                            showingShiftRequest = true
                        }
                        
                        Button("Update Availability") {
                            showingAvailabilityUpdate = true
                        }
                        
                        Button("Swap Shifts") {
                            showingShiftSwap = true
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
        .sheet(isPresented: $showingShiftRequest) {
            ShiftRequestView()
        }
        .sheet(isPresented: $showingAvailabilityUpdate) {
            UpdateAvailabilityView()
        }
        .sheet(isPresented: $showingShiftSwap) {
            ShiftSwapView()
        }
    }
    
    // MARK: - Staff Selector
    private var staffSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(staff) { staffMember in
                    Button(action: {
                        selectedStaff = staffMember
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(selectedStaff?.id == staffMember.id ? .blue : .secondary)
                            
                            Text(staffMember.firstName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedStaff?.id == staffMember.id ? .blue : .secondary)
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Date navigation
            HStack {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedDate = Calendar.current.date(byAdding: .day, value: -7, to: selectedDate) ?? selectedDate
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text(selectedDate.formatted(.dateTime.month(.wide).year()))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Week of \(weekStartDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedDate = Calendar.current.date(byAdding: .day, value: 7, to: selectedDate) ?? selectedDate
                    }
                }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
            
            // Quick stats
            quickStatsSection
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    // MARK: - View Type Selector
    private var viewTypeSelector: some View {
        ModernTabBar(
            selectedTab: Binding(
                get: { TimetableViewType.allCases.firstIndex(of: selectedView) ?? 0 },
                set: { selectedView = TimetableViewType.allCases[$0] }
            ),
            tabs: TimetableViewType.allCases.map { type in
                ModernTabBar.TabItem(
                    title: type.rawValue,
                    icon: iconForViewType(type),
                    badge: nil
                )
            }
        )
    }
    
    // MARK: - Week View
    private var weekView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Weekly calendar
                weeklyCalendarView
                
                // This week's shifts
                if !thisWeekShifts.isEmpty {
                    ModernCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ModernSectionHeader(title: "This Week's Shifts")
                            
                            LazyVStack(spacing: 12) {
                                ForEach(thisWeekShifts) { shift in
                                    PersonalShiftCard(shift: shift) {
                                        selectedShift = shift
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
                
                // Upcoming shifts
                if !upcomingShifts.isEmpty {
                    ModernCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ModernSectionHeader(title: "Upcoming Shifts")
                            
                            LazyVStack(spacing: 12) {
                                ForEach(upcomingShifts.prefix(5)) { shift in
                                    PersonalShiftCard(shift: shift) {
                                        selectedShift = shift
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
    
    // MARK: - Month View
    private var monthView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Monthly calendar
                monthlyCalendarView
                
                // This month's shifts
                if !thisMonthShifts.isEmpty {
                    ModernCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ModernSectionHeader(title: "This Month's Shifts")
                            
                            LazyVStack(spacing: 12) {
                                ForEach(thisMonthShifts) { shift in
                                    PersonalShiftCard(shift: shift) {
                                        selectedShift = shift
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
            ForEach(staffShifts) { shift in
                PersonalShiftCard(shift: shift) {
                    selectedShift = shift
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(PlainListStyle())
    }
    
    // MARK: - Weekly Calendar View
    private var weeklyCalendarView: some View {
        ModernCard {
            VStack(spacing: 16) {
                ModernSectionHeader(title: "Weekly View")
                
                HStack(spacing: 0) {
                    ForEach(0..<7) { dayOffset in
                        let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: weekStartDate) ?? weekStartDate
                        let dayShifts = thisWeekShifts.filter { Calendar.current.isDate($0.shiftDate, inSameDayAs: date) }
                        
                        VStack(spacing: 8) {
                            Text(date.formatted(.dateTime.weekday(.abbreviated)))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(date.formatted(.dateTime.day()))
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Calendar.current.isDate(date, inSameDayAs: Date()) ? .blue : .primary)
                            
                            if !dayShifts.isEmpty {
                                VStack(spacing: 2) {
                                    ForEach(dayShifts) { shift in
                                        Text(shift.shiftType.rawValue)
                                            .font(.system(size: 10, weight: .medium))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(shiftTypeColor(shift.shiftType))
                                            .cornerRadius(4)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Calendar.current.isDate(date, inSameDayAs: Date()) ? Color.blue.opacity(0.1) : Color.clear)
                        .cornerRadius(8)
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Monthly Calendar View
    private var monthlyCalendarView: some View {
        ModernCard {
            VStack(spacing: 16) {
                ModernSectionHeader(title: "Monthly View")
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                    // Day headers
                    ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                    
                    // Calendar days
                    ForEach(calendarDays, id: \.self) { date in
                        let dayShifts = thisMonthShifts.filter { Calendar.current.isDate($0.shiftDate, inSameDayAs: date) }
                        
                        VStack(spacing: 4) {
                            Text(date.formatted(.dateTime.day()))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Calendar.current.isDate(date, inSameDayAs: Date()) ? .blue : .primary)
                            
                            if !dayShifts.isEmpty {
                                Circle()
                                    .fill(shiftTypeColor(dayShifts.first!.shiftType))
                                    .frame(width: 6, height: 6)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(Calendar.current.isDate(date, inSameDayAs: Date()) ? Color.blue.opacity(0.1) : Color.clear)
                        .cornerRadius(8)
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "This Week",
                value: "\(thisWeekShifts.count)",
                icon: "calendar.fill",
                color: .blue
            )
            
            StatCard(
                title: "Total Hours",
                value: "\(Int(thisWeekShifts.reduce(0) { $0 + $1.durationHours }))h",
                icon: "clock.fill",
                color: .green
            )
            
            StatCard(
                title: "Upcoming",
                value: "\(upcomingShifts.count)",
                icon: "arrow.right.circle.fill",
                color: .orange
            )
        }
    }
    
    // MARK: - Helper Methods
    private var weekStartDate: Date {
        Calendar.current.dateInterval(of: .weekOfYear, for: selectedDate)?.start ?? selectedDate
    }
    
    private var calendarDays: [Date] {
        let calendar = Calendar.current
        let monthStart = calendar.dateInterval(of: .month, for: selectedDate)?.start ?? selectedDate
        let monthEnd = calendar.dateInterval(of: .month, for: selectedDate)?.end ?? selectedDate
        
        var days: [Date] = []
        var currentDate = monthStart
        
        while currentDate < monthEnd {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    private func iconForViewType(_ type: TimetableViewType) -> String {
        switch type {
        case .week: return "calendar"
        case .month: return "calendar.badge.clock"
        case .list: return "list.bullet"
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
    
    private func exportSchedule() {
        // Implementation for exporting personal schedule
        print("Exporting personal schedule...")
    }
}

// MARK: - Personal Shift Card
struct PersonalShiftCard: View {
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
                        
                        Text(shift.shiftDate.formatted(date: .abbreviated, time: .omitted))
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text(shift.location)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("\(shift.startTime.formatted(date: .omitted, time: .shortened)) - \(shift.endTime.formatted(date: .omitted, time: .shortened))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.blue)
                    }
                    
                    HStack {
                        Text("\(Int(shift.durationHours))h \(Int((shift.durationHours.truncatingRemainder(dividingBy: 1)) * 60))m")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        if shift.isOvertime {
                            Text("Overtime")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.red)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(4)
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

#Preview {
    PersonalTimetableView()
        .modelContainer(for: [Shift.self, Staff.self], inMemory: true)
}
