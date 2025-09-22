import SwiftUI
import SwiftData

struct EditEquipmentView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var name: String
    @State private var selectedCategory: PreventiveEquipmentCategory
    @State private var manufacturer: String
    @State private var model: String
    @State private var serialNumber: String
    @State private var location: String
    @State private var room: String
    @State private var floor: String
    @State private var purchaseDate: Date
    @State private var warrantyExpiry: Date?
    @State private var serviceInterval: Int
    @State private var isActive: Bool
    @State private var showingWarrantyDate = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    init(equipment: PreventiveEquipment) {
        self.equipment = equipment
        self._name = State(initialValue: equipment.name)
        self._selectedCategory = State(initialValue: equipment.category)
        self._manufacturer = State(initialValue: equipment.manufacturer)
        self._model = State(initialValue: equipment.model)
        self._serialNumber = State(initialValue: equipment.serialNumber)
        self._location = State(initialValue: equipment.location)
        self._room = State(initialValue: equipment.room)
        self._floor = State(initialValue: equipment.floor)
        self._purchaseDate = State(initialValue: equipment.purchaseDate)
        self._warrantyExpiry = State(initialValue: equipment.warrantyExpiry)
        self._serviceInterval = State(initialValue: equipment.serviceInterval)
        self._isActive = State(initialValue: equipment.isActive)
        self._showingWarrantyDate = State(initialValue: equipment.warrantyExpiry != nil)
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Basic Information Section
                Section("Basic Information") {
                    TextField("Equipment Name", text: $name)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(PreventiveEquipmentCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                    .foregroundColor(category.color)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    Toggle("Active", isOn: $isActive)
                }
                
                // Manufacturer Information Section
                Section("Manufacturer Information") {
                    TextField("Manufacturer", text: $manufacturer)
                    TextField("Model", text: $model)
                    TextField("Serial Number", text: $serialNumber)
                }
                
                // Location Information Section
                Section("Location Information") {
                    TextField("Location", text: $location)
                    TextField("Room (Optional)", text: $room)
                    TextField("Floor (Optional)", text: $floor)
                }
                
                // Purchase Information Section
                Section("Purchase Information") {
                    DatePicker("Purchase Date", selection: $purchaseDate, displayedComponents: .date)
                    
                    Toggle("Has Warranty", isOn: $showingWarrantyDate)
                    
                    if showingWarrantyDate {
                        DatePicker("Warranty Expiry", selection: Binding(
                            get: { warrantyExpiry ?? Date() },
                            set: { warrantyExpiry = $0 }
                        ), displayedComponents: .date)
                    }
                }
                
                // Service Information Section
                Section("Service Information") {
                    HStack {
                        Text("Service Interval")
                        Spacer()
                        Stepper("\(serviceInterval) days", value: $serviceInterval, in: 1...3650, step: 1)
                    }
                    
                    Text("Recommended intervals: Daily (1), Weekly (7), Monthly (30), Quarterly (90), Annually (365)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Equipment Statistics Section
                Section("Equipment Statistics") {
                    VStack(alignment: .leading, spacing: 8) {
                        StatisticRow(
                            title: "Maintenance Records",
                            value: "\(equipment.maintenanceHistory.count)",
                            icon: "wrench.and.screwdriver"
                        )
                        
                        StatisticRow(
                            title: "Testing Records",
                            value: "\(equipment.testingHistory.count)",
                            icon: "checkmark.shield"
                        )
                        
                        StatisticRow(
                            title: "Scheduled Services",
                            value: "\(equipment.serviceSchedule.count)",
                            icon: "calendar"
                        )
                        
                        StatisticRow(
                            title: "Created",
                            value: equipment.createdAt.formatted(date: .abbreviated, time: .omitted),
                            icon: "plus.circle"
                        )
                        
                        StatisticRow(
                            title: "Last Updated",
                            value: equipment.updatedAt.formatted(date: .abbreviated, time: .omitted),
                            icon: "pencil"
                        )
                    }
                }
                
                // Barcode Information Section
                Section("Barcode Information") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Barcode")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(equipment.barcode)
                                .font(.system(.body, design: .monospaced))
                                .textSelection(.enabled)
                        }
                        
                        HStack {
                            Text("QR Code")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(equipment.qrCode)
                                .font(.system(.body, design: .monospaced))
                                .textSelection(.enabled)
                        }
                    }
                }
                
                // Danger Zone Section
                Section("Danger Zone") {
                    Button(action: {
                        // Action for deleting equipment
                        alertMessage = "Are you sure you want to delete this equipment? This action cannot be undone."
                        showingAlert = true
                    }) {
                        HStack {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                            Text("Delete Equipment")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Edit Equipment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEquipment()
                    }
                    .disabled(!isFormValid)
                }
                
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        hideKeyboard()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(Color("PrimaryGreen"))
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
            .alert("Delete Equipment", isPresented: $showingAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteEquipment()
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private var isFormValid: Bool {
        !name.isEmpty && !manufacturer.isEmpty && !model.isEmpty && !serialNumber.isEmpty && !location.isEmpty
    }
    
    private func saveEquipment() {
        equipment.name = name
        equipment.category = selectedCategory
        equipment.manufacturer = manufacturer
        equipment.model = model
        equipment.serialNumber = serialNumber
        equipment.location = location
        equipment.room = room
        equipment.floor = floor
        equipment.purchaseDate = purchaseDate
        equipment.warrantyExpiry = showingWarrantyDate ? warrantyExpiry : nil
        equipment.serviceInterval = serviceInterval
        equipment.isActive = isActive
        equipment.updatedAt = Date()
        
        // Save to local SwiftData
        try? modelContext.save()
        dismiss()
    }
    
    private func deleteEquipment() {
        modelContext.delete(equipment)
        
        // Delete from Firebase and local storage
        Task {
            // Note: Delete functionality needs to be added to DataManager
            // For now, delete locally
            await MainActor.run {
                dismiss()
            }
        }
    }
}

// MARK: - Statistic Row
struct StatisticRow: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.secondary)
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

#Preview {
    EditEquipmentView(equipment: PreventiveEquipment(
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
    .modelContainer(for: [PreventiveEquipment.self])
}
