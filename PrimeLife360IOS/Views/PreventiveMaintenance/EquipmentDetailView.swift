import SwiftUI
import SwiftData

struct EquipmentDetailView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditView = false
    @State private var showingMaintenanceHistory = false
    @State private var showingTestingHistory = false
    @State private var showingServiceSchedule = false
    @State private var showingBarcodeView = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header Card
                EquipmentHeaderCard(equipment: equipment)
                
                // Quick Actions
                QuickActionsSection(equipment: equipment)
                
                // Service Status
                ServiceStatusSection(equipment: equipment)
                
                // Recent Activity
                RecentActivitySection(equipment: equipment)
                
                // Equipment Details
                EquipmentDetailsSection(equipment: equipment)
                
                // Maintenance History Preview
                MaintenanceHistoryPreview(equipment: equipment)
                
                // Testing History Preview
                TestingHistoryPreview(equipment: equipment)
            }
            .padding()
        }
        .navigationTitle(equipment.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingEditView = true }) {
                        Label("Edit Equipment", systemImage: "pencil")
                    }
                    
                    Button(action: { showingBarcodeView = true }) {
                        Label("View Barcode", systemImage: "qrcode")
                    }
                    
                    Button(action: { showingMaintenanceHistory = true }) {
                        Label("Maintenance History", systemImage: "clock.arrow.circlepath")
                    }
                    
                    Button(action: { showingTestingHistory = true }) {
                        Label("Testing History", systemImage: "checkmark.shield")
                    }
                    
                    Button(action: { showingServiceSchedule = true }) {
                        Label("Service Schedule", systemImage: "calendar")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
            }
        }
        .sheet(isPresented: $showingEditView) {
            EditEquipmentView(equipment: equipment)
        }
        .sheet(isPresented: $showingBarcodeView) {
            BarcodeDisplayView(equipment: equipment)
        }
        .sheet(isPresented: $showingMaintenanceHistory) {
            MaintenanceHistoryView(equipment: equipment)
        }
        .sheet(isPresented: $showingTestingHistory) {
            TestingHistoryView(equipment: equipment)
        }
        .sheet(isPresented: $showingServiceSchedule) {
            ServiceScheduleView(equipment: equipment)
        }
    }
}

// MARK: - Equipment Header Card
struct EquipmentHeaderCard: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                // Equipment Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(equipment.category.color.opacity(0.1))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: equipment.category.icon)
                        .font(.system(size: 32))
                        .foregroundColor(equipment.category.color)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(equipment.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text(equipment.equipmentId)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(equipment.category.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(equipment.category.color.opacity(0.1))
                        )
                        .foregroundColor(equipment.category.color)
                }
                
                Spacer()
            }
            
            // Location Info
            HStack {
                Image(systemName: "location")
                    .foregroundColor(.secondary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(equipment.location)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if !equipment.room.isEmpty {
                        Text("Room: \(equipment.room)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if !equipment.floor.isEmpty {
                        Text("Floor: \(equipment.floor)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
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

// MARK: - Quick Actions Section
struct QuickActionsSection: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                QuickActionButton(
                    title: "Record Service",
                    icon: "wrench.and.screwdriver.fill",
                    color: .blue
                ) {
                    // Action for recording service
                }
                
                QuickActionButton(
                    title: "Schedule Test",
                    icon: "checkmark.shield.fill",
                    color: .green
                ) {
                    // Action for scheduling test
                }
                
                QuickActionButton(
                    title: "Add Photo",
                    icon: "camera.fill",
                    color: .purple
                ) {
                    // Action for adding photo
                }
                
                QuickActionButton(
                    title: "View Barcode",
                    icon: "qrcode",
                    color: .orange
                ) {
                    // Action for viewing barcode
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Service Status Section
struct ServiceStatusSection: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Service Status")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            VStack(spacing: 8) {
                ServiceStatusRow(
                    title: "Last Service",
                    value: equipment.lastServiceDate?.formatted(date: .abbreviated, time: .omitted) ?? "Never",
                    icon: "clock.arrow.circlepath",
                    color: .blue
                )
                
                ServiceStatusRow(
                    title: "Next Service",
                    value: equipment.nextServiceDate?.formatted(date: .abbreviated, time: .omitted) ?? "Not Scheduled",
                    icon: "calendar",
                    color: equipment.nextServiceDate?.timeIntervalSinceNow ?? 0 < 0 ? .red : .green
                )
                
                ServiceStatusRow(
                    title: "Service Interval",
                    value: "\(equipment.serviceInterval) days",
                    icon: "repeat",
                    color: .orange
                )
                
                if let warrantyExpiry = equipment.warrantyExpiry {
                    ServiceStatusRow(
                        title: "Warranty Expires",
                        value: warrantyExpiry.formatted(date: .abbreviated, time: .omitted),
                        icon: "shield",
                        color: warrantyExpiry.timeIntervalSinceNow < 0 ? .red : .green
                    )
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
            .padding(.horizontal)
        }
    }
}

// MARK: - Recent Activity Section
struct RecentActivitySection: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            if equipment.maintenanceHistory.isEmpty && equipment.testingHistory.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "clock")
                        .font(.title)
                        .foregroundColor(.secondary)
                    
                    Text("No recent activity")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemGray6))
                )
                .padding(.horizontal)
            } else {
                VStack(spacing: 8) {
                    ForEach(equipment.maintenanceHistory.prefix(3), id: \.id) { record in
                        ActivityRow(
                            title: record.serviceType.rawValue,
                            subtitle: record.serviceDescription,
                            date: record.serviceDate,
                            icon: record.serviceType.icon,
                            color: record.serviceType.color
                        )
                    }
                    
                    ForEach(equipment.testingHistory.prefix(3), id: \.id) { test in
                        ActivityRow(
                            title: test.testType.rawValue,
                            subtitle: test.testDetails,
                            date: test.testDate,
                            icon: test.testType.icon,
                            color: test.testResult.color
                        )
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                )
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Equipment Details Section
struct EquipmentDetailsSection: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Equipment Details")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                DetailRow(title: "Manufacturer", value: equipment.manufacturer)
                DetailRow(title: "Model", value: equipment.model)
                DetailRow(title: "Serial Number", value: equipment.serialNumber)
                DetailRow(title: "Purchase Date", value: equipment.purchaseDate.formatted(date: .abbreviated, time: .omitted))
                DetailRow(title: "Barcode", value: equipment.barcode)
                DetailRow(title: "QR Code", value: equipment.qrCode)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
            .padding(.horizontal)
        }
    }
}

// MARK: - Maintenance History Preview
struct MaintenanceHistoryPreview: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Maintenance History")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(equipment.maintenanceHistory.count) records")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            if equipment.maintenanceHistory.isEmpty {
                EquipmentEmptyStateView(
                    icon: "wrench.and.screwdriver",
                    title: "No Maintenance Records",
                    subtitle: "Maintenance records will appear here once services are performed."
                )
                .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(equipment.maintenanceHistory.prefix(5), id: \.id) { record in
                            MaintenanceRecordCard(record: record)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

// MARK: - Testing History Preview
struct TestingHistoryPreview: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Testing History")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(equipment.testingHistory.count) tests")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            if equipment.testingHistory.isEmpty {
                EquipmentEmptyStateView(
                    icon: "checkmark.shield",
                    title: "No Testing Records",
                    subtitle: "Testing records will appear here once tests are performed."
                )
                .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(equipment.testingHistory.prefix(5), id: \.id) { test in
                            TestingRecordCard(test: test)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

// MARK: - Supporting Views
struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.1))
            )
        }
    }
}

struct ServiceStatusRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 20)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
    }
}

struct ActivityRow: View {
    let title: String
    let subtitle: String
    let date: Date
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Text(date.formatted(date: .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}


struct MaintenanceRecordCard: View {
    let record: MaintenanceRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: record.serviceType.icon)
                    .foregroundColor(record.serviceType.color)
                
                Text(record.serviceType.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Spacer()
            }
            
            Text(record.serviceDescription)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            Text(record.serviceDate.formatted(date: .abbreviated, time: .omitted))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
        .frame(width: 150)
    }
}

struct TestingRecordCard: View {
    let test: TestingRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: test.testResult.icon)
                    .foregroundColor(test.testResult.color)
                
                Text(test.testType.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Spacer()
            }
            
            Text(test.testResult.rawValue)
                .font(.caption)
                .foregroundColor(test.testResult.color)
                .fontWeight(.medium)
            
            Text(test.testDate.formatted(date: .abbreviated, time: .omitted))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
        .frame(width: 150)
    }
}

struct EquipmentEmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text(subtitle)
                .font(.caption)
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
    NavigationView {
        EquipmentDetailView(equipment: PreventiveEquipment(
            equipmentId: "EQ001",
            name: "Emergency Light Unit",
            category: .emergencyLighting,
            manufacturer: "Fire Safety Co",
            model: "EL-2000",
            serialNumber: "SN123456",
            location: "Main Building",
            room: "Corridor A",
            floor: "Ground Floor",
            purchaseDate: Date(),
            serviceInterval: 90
        ))
    }
    .modelContainer(for: [PreventiveEquipment.self])
}

// MARK: - Barcode Display View
struct BarcodeDisplayView: View {
    let equipment: PreventiveEquipment
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 80))
                        .foregroundColor(.accentColor)
                    
                    Text(equipment.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    Text("Equipment ID: \(equipment.equipmentId)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 16) {
                    Text("Barcode")
                        .font(.headline)
                    
                    Text(equipment.barcode)
                        .font(.system(.body, design: .monospaced))
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    
                    Text("QR Code")
                        .font(.headline)
                    
                    Text(equipment.qrCode)
                        .font(.system(.body, design: .monospaced))
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Barcode Display")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
