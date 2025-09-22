import SwiftUI
import SwiftData

// MARK: - Service Schedule View
struct ServiceScheduleView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    @State private var showingAddSchedule = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if equipment.serviceSchedule.isEmpty {
                    EmptyScheduleView()
                } else {
                    List {
                        ForEach(equipment.serviceSchedule.sorted(by: { $0.scheduledDate < $1.scheduledDate }), id: \.id) { schedule in
                            ServiceScheduleRow(schedule: schedule)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Service Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSchedule = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSchedule) {
                AddServiceScheduleView(equipment: equipment)
            }
        }
    }
}

// MARK: - Add Service Schedule View
struct AddServiceScheduleView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var selectedServiceType: ServiceType = .preventive
    @State private var scheduledDate = Date()
    @State private var selectedFrequency: ServiceFrequency = .monthly
    @State private var assignedTo = ""
    @State private var selectedPriority: ServicePriority = .medium
    @State private var estimatedDuration = 60
    @State private var notes = ""
    
    var body: some View {
        NavigationView {
            Form {
                // Service Information Section
                Section("Service Information") {
                    Picker("Service Type", selection: $selectedServiceType) {
                        ForEach(getServiceTypesForCategory(equipment.category), id: \.self) { serviceType in
                            HStack {
                                Image(systemName: serviceType.icon)
                                    .foregroundColor(serviceType.color)
                                Text(serviceType.rawValue)
                            }
                            .tag(serviceType)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    DatePicker("Scheduled Date", selection: $scheduledDate, displayedComponents: .date)
                    
                    Picker("Frequency", selection: $selectedFrequency) {
                        ForEach(ServiceFrequency.allCases, id: \.self) { frequency in
                            Text(frequency.rawValue).tag(frequency)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                // Assignment Section
                Section("Assignment") {
                    TextField("Assigned To", text: $assignedTo)
                    
                    Picker("Priority", selection: $selectedPriority) {
                        ForEach(ServicePriority.allCases, id: \.self) { priority in
                            HStack {
                                Image(systemName: "circle.fill")
                                    .foregroundColor(priority.color)
                                Text(priority.rawValue)
                            }
                            .tag(priority)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                // Duration Section
                Section("Duration") {
                    HStack {
                        Text("Estimated Duration")
                        Spacer()
                        Stepper("\(estimatedDuration) minutes", value: $estimatedDuration, in: 15...480, step: 15)
                    }
                }
                
                // Notes Section
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Quick Schedule Templates Section
                Section("Quick Schedule Templates") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Common Service Schedules")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 8) {
                            QuickScheduleButton(
                                title: "Monthly Check",
                                serviceType: .inspection,
                                frequency: .monthly,
                                duration: 30
                            ) {
                                setupQuickSchedule(.inspection, .monthly, 30)
                            }
                            
                            QuickScheduleButton(
                                title: "Quarterly Service",
                                serviceType: .preventive,
                                frequency: .quarterly,
                                duration: 120
                            ) {
                                setupQuickSchedule(.preventive, .quarterly, 120)
                            }
                            
                            QuickScheduleButton(
                                title: "Annual Test",
                                serviceType: .fireTesting,
                                frequency: .annually,
                                duration: 60
                            ) {
                                setupQuickSchedule(.fireTesting, .annually, 60)
                            }
                            
                            QuickScheduleButton(
                                title: "Weekly Check",
                                serviceType: .inspection,
                                frequency: .weekly,
                                duration: 15
                            ) {
                                setupQuickSchedule(.inspection, .weekly, 15)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Service Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            await saveServiceSchedule()
                        }
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !assignedTo.isEmpty
    }
    
    private func getServiceTypesForCategory(_ category: PreventiveEquipmentCategory) -> [ServiceType] {
        switch category {
        case .fireSafety, .emergencyLighting:
            return [.fireTesting, .emergencyLightTesting, .inspection, .preventive]
        case .waterSystem, .plumbing:
            return [.waterTesting, .legionellaTesting, .inspection, .preventive]
        case .smokeAlarm, .fireAlarm:
            return [.smokeAlarmTesting, .fireAlarmTesting, .inspection, .preventive]
        case .boiler, .radiator:
            return [.boilerService, .radiatorService, .inspection, .preventive]
        default:
            return [.inspection, .preventive, .calibration, .corrective]
        }
    }
    
    private func setupQuickSchedule(_ serviceType: ServiceType, _ frequency: ServiceFrequency, _ duration: Int) {
        selectedServiceType = serviceType
        selectedFrequency = frequency
        estimatedDuration = duration
        assignedTo = "Maintenance Team" // Default value
    }
    
    private func saveServiceSchedule() async {
        let newSchedule = ServiceSchedule(
            equipmentId: equipment.equipmentId,
            serviceType: selectedServiceType,
            scheduledDate: scheduledDate,
            frequency: selectedFrequency,
            assignedTo: assignedTo,
            priority: selectedPriority,
            estimatedDuration: estimatedDuration,
            notes: notes
        )
        
        // Update equipment's service schedule
        equipment.serviceSchedule.append(newSchedule)
        
        // Save to local SwiftData
        try? modelContext.save()
        
        await MainActor.run {
            dismiss()
        }
    }
}

// MARK: - Service Schedule Row
struct ServiceScheduleRow: View {
    let schedule: ServiceSchedule
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: schedule.serviceType.icon)
                    .foregroundColor(schedule.serviceType.color)
                
                Text(schedule.serviceType.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text(schedule.status.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(schedule.status.color, in: RoundedRectangle(cornerRadius: 8))
            }
            
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.blue)
                
                Text(schedule.scheduledDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "clock")
                    .foregroundColor(.orange)
                
                Text("\(schedule.estimatedDuration) min")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Image(systemName: "person")
                    .foregroundColor(.green)
                
                Text(schedule.assignedTo ?? "Unassigned")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "circle.fill")
                        .foregroundColor(schedule.priority.color)
                        .font(.caption)
                    
                    Text(schedule.priority.rawValue)
                        .font(.caption)
                        .foregroundColor(schedule.priority.color)
                }
            }
            
            if !schedule.notes.isEmpty {
                Text(schedule.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Quick Schedule Button
struct QuickScheduleButton: View {
    let title: String
    let serviceType: ServiceType
    let frequency: ServiceFrequency
    let duration: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: serviceType.icon)
                    .font(.title3)
                    .foregroundColor(serviceType.color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                
                Text(frequency.rawValue)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(serviceType.color.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Empty Schedule View
struct EmptyScheduleView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Service Schedules")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Service schedules will appear here once they are created for this equipment.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

// MARK: - Extensions
extension ScheduleStatus {
    var icon: String {
        switch self {
        case .scheduled: return "clock"
        case .inProgress: return "play.circle"
        case .completed: return "checkmark.circle"
        case .overdue: return "exclamationmark.triangle"
        case .cancelled: return "xmark.circle"
        }
    }
}

#Preview {
    ServiceScheduleView(equipment: PreventiveEquipment(
        equipmentId: "EQ001",
        name: "Emergency Light Unit",
        category: .emergencyLighting,
        manufacturer: "Fire Safety Co",
        model: "EL-2000",
        serialNumber: "SN123456",
        location: "Main Building",
        purchaseDate: Date(),
        serviceInterval: 90
    ))
    .modelContainer(for: [ServiceSchedule.self])
}
