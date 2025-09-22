import SwiftUI
import SwiftData

// MARK: - Testing History View
struct TestingHistoryView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddTest = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if equipment.testingHistory.isEmpty {
                    EmptyTestingView()
                } else {
                    List {
                        ForEach(equipment.testingHistory.sorted(by: { $0.testDate > $1.testDate }), id: \.id) { test in
                            TestingHistoryRow(test: test)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Testing History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTest = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTest) {
                AddTestingRecordView(equipment: equipment)
            }
        }
    }
}

// MARK: - Add Testing Record View
struct AddTestingRecordView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTestType: ServiceType = .fireTesting
    @State private var testDate = Date()
    @State private var performedBy = ""
    @State private var selectedResult: TestResult = .passed
    @State private var testDetails = ""
    @State private var nextTestDate: Date?
    @State private var notes = ""
    @State private var selectedCompliance: ComplianceStatus = .compliant
    @State private var showingNextTestDate = false
    
    var body: some View {
        NavigationView {
            Form {
                // Test Information Section
                Section("Test Information") {
                    Picker("Test Type", selection: $selectedTestType) {
                        ForEach(getTestTypesForCategory(equipment.category), id: \.self) { testType in
                            HStack {
                                Image(systemName: testType.icon)
                                    .foregroundColor(testType.color)
                                Text(testType.rawValue)
                            }
                            .tag(testType)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    DatePicker("Test Date", selection: $testDate, displayedComponents: .date)
                    
                    TextField("Performed By", text: $performedBy)
                }
                
                // Test Results Section
                Section("Test Results") {
                    Picker("Test Result", selection: $selectedResult) {
                        ForEach(TestResult.allCases, id: \.self) { result in
                            HStack {
                                Image(systemName: result.icon)
                                    .foregroundColor(result.color)
                                Text(result.rawValue)
                            }
                            .tag(result)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    TextField("Test Details", text: $testDetails, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Compliance Section
                Section("Compliance") {
                    Picker("Compliance Status", selection: $selectedCompliance) {
                        ForEach(ComplianceStatus.allCases, id: \.self) { status in
                            HStack {
                                Image(systemName: status.icon)
                                    .foregroundColor(status.color)
                                Text(status.rawValue)
                            }
                            .tag(status)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                // Next Test Section
                Section("Next Test") {
                    Toggle("Schedule Next Test", isOn: $showingNextTestDate)
                    
                    if showingNextTestDate {
                        DatePicker("Next Test Date", selection: Binding(
                            get: { nextTestDate ?? Date() },
                            set: { nextTestDate = $0 }
                        ), displayedComponents: .date)
                    }
                }
                
                // Notes Section
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Quick Test Templates Section
                Section("Quick Test Templates") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Common Test Procedures")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 8) {
                            QuickTestButton(
                                title: "Fire Test",
                                testType: .fireTesting,
                                details: "Visual inspection, functionality test, battery check"
                            ) {
                                setupQuickTest(.fireTesting, "Visual inspection, functionality test, battery check")
                            }
                            
                            QuickTestButton(
                                title: "Emergency Light",
                                testType: .emergencyLightTesting,
                                details: "Duration test, brightness check, battery test"
                            ) {
                                setupQuickTest(.emergencyLightTesting, "Duration test, brightness check, battery test")
                            }
                            
                            QuickTestButton(
                                title: "Water Test",
                                testType: .waterTesting,
                                details: "Pressure test, flow rate check, temperature test"
                            ) {
                                setupQuickTest(.waterTesting, "Pressure test, flow rate check, temperature test")
                            }
                            
                            QuickTestButton(
                                title: "Legionella",
                                testType: .legionellaTesting,
                                details: "Water sample collection, temperature monitoring"
                            ) {
                                setupQuickTest(.legionellaTesting, "Water sample collection, temperature monitoring")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Test Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTestRecord()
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
        }
    }
    
    private var isFormValid: Bool {
        !performedBy.isEmpty && !testDetails.isEmpty
    }
    
    private func getTestTypesForCategory(_ category: PreventiveEquipmentCategory) -> [ServiceType] {
        switch category {
        case .fireSafety, .emergencyLighting:
            return [.fireTesting, .emergencyLightTesting, .inspection]
        case .waterSystem, .plumbing:
            return [.waterTesting, .legionellaTesting, .inspection]
        case .smokeAlarm, .fireAlarm:
            return [.smokeAlarmTesting, .fireAlarmTesting, .inspection]
        case .boiler, .radiator:
            return [.boilerService, .radiatorService, .inspection]
        default:
            return [.inspection, .preventive, .calibration]
        }
    }
    
    private func setupQuickTest(_ testType: ServiceType, _ details: String) {
        selectedTestType = testType
        testDetails = details
        performedBy = "Maintenance Technician" // Default value
    }
    
    private func saveTestRecord() {
        let newTest = TestingRecord(
            equipmentId: equipment.equipmentId,
            testType: selectedTestType,
            testDate: testDate,
            performedBy: performedBy,
            testResult: selectedResult,
            testDetails: testDetails,
            nextTestDate: showingNextTestDate ? nextTestDate : nil,
            notes: notes,
            complianceStatus: selectedCompliance
        )
        
        // Update equipment's testing history
        equipment.testingHistory.append(newTest)
        
        // Save to local storage
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save testing record: \(error)")
        }
    }
}

// MARK: - Testing History Row
struct TestingHistoryRow: View {
    let test: TestingRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: test.testType.icon)
                    .foregroundColor(test.testType.color)
                
                Text(test.testType.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: test.testResult.icon)
                        .foregroundColor(test.testResult.color)
                    
                    Text(test.testResult.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(test.testResult.color)
                }
            }
            
            Text(test.testDetails)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Text("Performed by: \(test.performedBy)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(test.testDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let nextTest = test.nextTestDate {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                    
                    Text("Next test: \(nextTest.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            if !test.notes.isEmpty {
                Text(test.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Quick Test Button
struct QuickTestButton: View {
    let title: String
    let testType: ServiceType
    let details: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: testType.icon)
                    .font(.title3)
                    .foregroundColor(testType.color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(testType.color.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Empty Testing View
struct EmptyTestingView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.shield")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Testing Records")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Testing records will appear here once tests are performed on this equipment.")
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

// MARK: - Maintenance History View
struct MaintenanceHistoryView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddMaintenance = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if equipment.maintenanceHistory.isEmpty {
                    EmptyMaintenanceView()
                } else {
                    List {
                        ForEach(equipment.maintenanceHistory.sorted(by: { $0.serviceDate > $1.serviceDate }), id: \.id) { record in
                            MaintenanceHistoryRow(record: record)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Maintenance History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddMaintenance = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddMaintenance) {
                AddMaintenanceRecordView(equipment: equipment)
            }
        }
    }
}

// MARK: - Maintenance History Row
struct MaintenanceHistoryRow: View {
    let record: MaintenanceRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: record.serviceType.icon)
                    .foregroundColor(record.serviceType.color)
                
                Text(record.serviceType.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if record.cost > 0 {
                    Text("£\(record.cost, specifier: "%.2f")")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                }
            }
            
            Text(record.serviceDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Text("Performed by: \(record.performedBy)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(record.serviceDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if !record.partsReplaced.isEmpty {
                HStack {
                    Image(systemName: "wrench")
                        .foregroundColor(.orange)
                    
                    Text("Parts: \(record.partsReplaced.joined(separator: ", "))")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            if let nextService = record.nextServiceDate {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                    
                    Text("Next service: \(nextService.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            if !record.notes.isEmpty {
                Text(record.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Maintenance Record View
struct AddMaintenanceRecordView: View {
    let equipment: PreventiveEquipment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedServiceType: ServiceType = .preventive
    @State private var serviceDate = Date()
    @State private var performedBy = ""
    @State private var serviceDescription = ""
    @State private var partsReplaced: [String] = []
    @State private var newPart = ""
    @State private var cost = 0.0
    @State private var nextServiceDate: Date?
    @State private var notes = ""
    @State private var showingNextServiceDate = false
    
    var body: some View {
        NavigationView {
            Form {
                // Service Information Section
                Section("Service Information") {
                    Picker("Service Type", selection: $selectedServiceType) {
                        ForEach(ServiceType.allCases, id: \.self) { serviceType in
                            HStack {
                                Image(systemName: serviceType.icon)
                                    .foregroundColor(serviceType.color)
                                Text(serviceType.rawValue)
                            }
                            .tag(serviceType)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    DatePicker("Service Date", selection: $serviceDate, displayedComponents: .date)
                    
                    TextField("Performed By", text: $performedBy)
                }
                
                // Service Details Section
                Section("Service Details") {
                    TextField("Service Description", text: $serviceDescription, axis: .vertical)
                        .lineLimit(3...6)
                    
                    HStack {
                        Text("Cost")
                        Spacer()
                        TextField("0.00", value: $cost, format: .currency(code: "GBP"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                // Parts Section
                Section("Parts Replaced") {
                    ForEach(partsReplaced, id: \.self) { part in
                        HStack {
                            Text(part)
                            Spacer()
                            Button("Remove") {
                                partsReplaced.removeAll { $0 == part }
                            }
                            .foregroundColor(.red)
                        }
                    }
                    
                    HStack {
                        TextField("Add part", text: $newPart)
                        Button("Add") {
                            if !newPart.isEmpty {
                                partsReplaced.append(newPart)
                                newPart = ""
                            }
                        }
                        .disabled(newPart.isEmpty)
                    }
                }
                
                // Next Service Section
                Section("Next Service") {
                    Toggle("Schedule Next Service", isOn: $showingNextServiceDate)
                    
                    if showingNextServiceDate {
                        DatePicker("Next Service Date", selection: Binding(
                            get: { nextServiceDate ?? Date() },
                            set: { nextServiceDate = $0 }
                        ), displayedComponents: .date)
                    }
                }
                
                // Notes Section
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Maintenance Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveMaintenanceRecord()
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
        }
    }
    
    private var isFormValid: Bool {
        !performedBy.isEmpty && !serviceDescription.isEmpty
    }
    
    private func saveMaintenanceRecord() {
        let newRecord = MaintenanceRecord(
            equipmentId: equipment.equipmentId,
            serviceDate: serviceDate,
            serviceType: selectedServiceType,
            performedBy: performedBy,
            serviceDescription: serviceDescription,
            partsReplaced: partsReplaced,
            cost: cost,
            nextServiceDate: showingNextServiceDate ? nextServiceDate : nil,
            notes: notes
        )
        
        // Update equipment's maintenance history
        equipment.maintenanceHistory.append(newRecord)
        
        // Save to local storage
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save maintenance record: \(error)")
        }
    }
}

// MARK: - Empty Maintenance View
struct EmptyMaintenanceView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "wrench.and.screwdriver")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Maintenance Records")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Maintenance records will appear here once services are performed on this equipment.")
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

#Preview {
    TestingHistoryView(equipment: PreventiveEquipment(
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
    .modelContainer(for: [TestingRecord.self])
}
