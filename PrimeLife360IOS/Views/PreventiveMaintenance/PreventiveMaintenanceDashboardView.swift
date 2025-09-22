import SwiftUI
import SwiftData

struct PreventiveMaintenanceDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var equipment: [PreventiveEquipment]
    @Query private var serviceSchedules: [ServiceSchedule]
    @Query private var maintenanceRecords: [MaintenanceRecord]
    @Query private var safetyIncidents: [SafetyIncident]
    @State private var showingAddEquipment = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Preventive Maintenance")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Equipment lifecycle management")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Key Metrics
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        MetricCard(
                            title: "Total Equipment",
                            value: "\(equipment.count)",
                            icon: "wrench.and.screwdriver",
                            color: .blue
                        )
                        
                        MetricCard(
                            title: "Due for Service",
                            value: "\(serviceSchedules.filter { $0.status == .scheduled }.count)",
                            icon: "clock",
                            color: .orange
                        )
                        
                        MetricCard(
                            title: "Overdue",
                            value: "\(serviceSchedules.filter { $0.status == .overdue }.count)",
                            icon: "exclamationmark.triangle",
                            color: .red
                        )
                        
                        MetricCard(
                            title: "Completed Today",
                            value: "\(serviceSchedules.filter { $0.status == .completed }.count)",
                            icon: "checkmark.circle",
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                    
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
                            NavigationLink(destination: EquipmentListPlaceholderView()) {
                                QuickActionCard(
                                    title: "Equipment",
                                    subtitle: "Manage assets",
                                    icon: "wrench.and.screwdriver.fill",
                                    color: .blue
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: QRCodeScannerView()) {
                                QuickActionCard(
                                    title: "Scan QR Code",
                                    subtitle: "Equipment lookup",
                                    icon: "qrcode.viewfinder",
                                    color: .green
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: TestingDashboardView()) {
                                QuickActionCard(
                                    title: "Testing",
                                    subtitle: "Fire & Safety",
                                    icon: "checkmark.shield.fill",
                                    color: .orange
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: PreventiveMaintenanceAnalyticsView()) {
                                QuickActionCard(
                                    title: "Reports",
                                    subtitle: "Analytics",
                                    icon: "chart.bar.fill",
                                    color: .purple
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal)
                    }
                    
                    // Upcoming Services
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Upcoming Services")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                            
                            NavigationLink(destination: EquipmentListPlaceholderView()) {
                                Text("View All")
                                    .font(.caption)
                                    .foregroundColor(Color.accentColor)
                            }
                        }
                        .padding(.horizontal)
                        
                        if serviceSchedules.isEmpty {
                            EmptyStateView(selectedTab: .active)
                                .padding(.horizontal)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(serviceSchedules.prefix(5), id: \.id) { schedule in
                                        ServiceScheduleCard(schedule: schedule)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    Spacer(minLength: 100)
                }
            }
            .navigationBarHidden(true)
            .overlay(
                // Floating Action Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showingAddEquipment = true
                        }) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(
                                    Circle()
                                        .fill(Color.accentColor)
                                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                                )
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            )
        }
        .sheet(isPresented: $showingAddEquipment) {
            AddEquipmentView()
        }
    }
}

// MARK: - Supporting Views

struct ScheduleStatusBadge: View {
    let status: ScheduleStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(status.color.opacity(0.2))
            )
            .foregroundColor(status.color)
    }
}

struct QuickActionCard: View {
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

struct ServiceScheduleCard: View {
    let schedule: ServiceSchedule
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(schedule.serviceType.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                ScheduleStatusBadge(status: schedule.status)
            }
            
            Text("Equipment ID: \(schedule.equipmentId)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text(schedule.scheduledDate, style: .date)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
        .frame(width: 200)
    }
}

struct EquipmentListPlaceholderView: View {
    var body: some View {
        Text("Equipment List View")
            .navigationTitle("Equipment")
    }
}

struct ServiceScheduleListView: View {
    var body: some View {
        Text("Service Schedule List View")
            .navigationTitle("Service Schedules")
    }
}

// MaintenanceHistoryView is defined in TestingViews.swift

struct SafetyIncidentsView: View {
    var body: some View {
        Text("Safety Incidents View")
            .navigationTitle("Safety Incidents")
    }
}

struct ActivityHistoryView: View {
    var body: some View {
        Text("Activity History View")
            .navigationTitle("Activity History")
    }
}

// MARK: - Extensions

extension ScheduleStatus {
    var color: Color {
        switch self {
        case .scheduled:
            return .blue
        case .inProgress:
            return .orange
        case .completed:
            return .green
        case .overdue:
            return .red
        case .cancelled:
            return .gray
        }
    }
}


#Preview {
    PreventiveMaintenanceDashboardView()
        .modelContainer(for: [PreventiveEquipment.self, ServiceSchedule.self, MaintenanceRecord.self, SafetyIncident.self])
}