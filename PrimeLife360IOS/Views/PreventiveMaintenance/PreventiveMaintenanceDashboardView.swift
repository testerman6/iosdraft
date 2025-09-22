import SwiftUI
import SwiftData

struct PreventiveMaintenanceDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var equipment: [PreventiveEquipment]
    @Query private var serviceSchedules: [ServiceSchedule]
    @Query private var maintenanceRecords: [MaintenanceRecord]
    @Query private var safetyIncidents: [SafetyIncident]
    @State private var showingAddEquipment = false
    @State private var showingEquipmentList = false
    @State private var showingQRScanner = false
    @State private var showingTesting = false
    @State private var showingReports = false
    
    private var urgentServices: [ServiceSchedule] {
        serviceSchedules.filter { $0.status == .overdue }
    }
    
    private var dueSoonServices: [ServiceSchedule] {
        serviceSchedules.filter { schedule in
            schedule.status == .scheduled && 
            Calendar.current.dateComponents([.day], from: Date(), to: schedule.scheduledDate).day ?? 0 <= 7
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Text("EQUIPMENT CARE")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Keep everything working safely")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.top, 40)
                .padding(.bottom, 30)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.blue.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                // Main Content
                ScrollView {
                    VStack(spacing: 30) {
                        Spacer(minLength: 20)
                        
                        // Urgent Alerts
                        if !urgentServices.isEmpty {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.title2)
                                        .foregroundColor(.red)
                                    Text("\(urgentServices.count) OVERDUE SERVICES")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.red)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.red.opacity(0.1))
                                        .stroke(.red.opacity(0.3), lineWidth: 2)
                                )
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Due Soon Alerts
                        if !dueSoonServices.isEmpty {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "clock.fill")
                                        .font(.title2)
                                        .foregroundColor(.orange)
                                    Text("\(dueSoonServices.count) DUE THIS WEEK")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.orange)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.orange.opacity(0.1))
                                        .stroke(.orange.opacity(0.3), lineWidth: 2)
                                )
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Four Main Action Buttons
                        VStack(spacing: 25) {
                            // ADD EQUIPMENT Button
                            BigActionButton(
                                title: "ADD EQUIPMENT",
                                subtitle: "Register new equipment",
                                icon: "plus.circle.fill",
                                color: .blue,
                                action: {
                                    showingAddEquipment = true
                                }
                            )
                            
                            // VIEW EQUIPMENT Button
                            BigActionButton(
                                title: "VIEW EQUIPMENT",
                                subtitle: "See all your equipment",
                                icon: "list.bullet.rectangle.fill",
                                color: .green,
                                action: {
                                    showingEquipmentList = true
                                }
                            )
                            
                            // SCAN QR CODE Button
                            BigActionButton(
                                title: "SCAN QR CODE",
                                subtitle: "Find equipment quickly",
                                icon: "qrcode.viewfinder",
                                color: .orange,
                                action: {
                                    showingQRScanner = true
                                }
                            )
                            
                            // SAFETY TESTING Button
                            BigActionButton(
                                title: "SAFETY TESTING",
                                subtitle: "Fire alarms & emergency lights",
                                icon: "checkmark.shield.fill",
                                color: .red,
                                action: {
                                    showingTesting = true
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        // Quick Stats
                        VStack(spacing: 16) {
                            Text("QUICK STATS")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 20)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 16) {
                                SimpleStatCard(
                                    title: "Total Equipment",
                                    value: "\(equipment.count)",
                                    icon: "wrench.and.screwdriver.fill",
                                    color: .blue
                                )
                                
                                SimpleStatCard(
                                    title: "Completed Today",
                                    value: "\(serviceSchedules.filter { $0.status == .completed }.count)",
                                    icon: "checkmark.circle.fill",
                                    color: .green
                                )
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        Spacer(minLength: 20)
                        
                        // Footer Info
                        VStack(spacing: 8) {
                            Text("Need Help?")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            Text("Call: 555-EQUIP (555-37847)")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                        .padding(.bottom, 30)
                    }
                    .frame(maxWidth: .infinity)
                }
                .background(Color(.systemBackground))
            }
        }
        .ignoresSafeArea(.all)
        .sheet(isPresented: $showingAddEquipment) {
            AddEquipmentView()
        }
        .sheet(isPresented: $showingEquipmentList) {
            EquipmentListView()
        }
        .sheet(isPresented: $showingQRScanner) {
            QRCodeScannerView()
        }
        .sheet(isPresented: $showingTesting) {
            TestingDashboardView()
        }
        .sheet(isPresented: $showingReports) {
            PreventiveMaintenanceAnalyticsView()
        }
    }
}

// MARK: - Supporting Views

// BigActionButton is now defined in Extensions/ButtonStyles.swift

struct SimpleStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// ScaleButtonStyle is now defined in Extensions/ButtonStyles.swift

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