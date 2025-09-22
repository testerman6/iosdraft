import SwiftUI
import SwiftData

struct AddEquipmentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var equipmentId = ""
    @State private var name = ""
    @State private var selectedCategory: PreventiveEquipmentCategory = .other
    @State private var manufacturer = ""
    @State private var model = ""
    @State private var serialNumber = ""
    @State private var location = ""
    @State private var room = ""
    @State private var floor = ""
    @State private var purchaseDate = Date()
    @State private var warrantyExpiry: Date?
    @State private var serviceInterval = 365
    @State private var showingWarrantyDate = false
    @State private var showingBarcodeScanner = false
    @State private var scannedBarcode = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var showingQRCodeSuccess = false
    @State private var createdEquipment: PreventiveEquipment?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Text("ADD NEW EQUIPMENT")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Register equipment for maintenance tracking")
                            .font(.title3)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                    .frame(maxWidth: .infinity)
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    
                    // Quick Setup Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("QUICK SETUP")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        Text("Choose a common equipment type to get started quickly:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 20)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            QuickSetupButton(
                                title: "Emergency Light",
                                category: .emergencyLighting,
                                interval: 90
                            ) {
                                setupQuickEquipment(
                                    name: "Emergency Light Unit",
                                    category: .emergencyLighting,
                                    interval: 90
                                )
                            }
                            
                            QuickSetupButton(
                                title: "Boiler",
                                category: .boiler,
                                interval: 365
                            ) {
                                setupQuickEquipment(
                                    name: "Boiler System",
                                    category: .boiler,
                                    interval: 365
                                )
                            }
                            
                            QuickSetupButton(
                                title: "Smoke Alarm",
                                category: .smokeAlarm,
                                interval: 365
                            ) {
                                setupQuickEquipment(
                                    name: "Smoke Alarm",
                                    category: .smokeAlarm,
                                    interval: 365
                                )
                            }
                            
                            QuickSetupButton(
                                title: "Fire Alarm",
                                category: .fireAlarm,
                                interval: 365
                            ) {
                                setupQuickEquipment(
                                    name: "Fire Alarm System",
                                    category: .fireAlarm,
                                    interval: 365
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Equipment Details Form
                    VStack(alignment: .leading, spacing: 20) {
                        Text("EQUIPMENT DETAILS")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 20) {
                            // Equipment Name
                            SimpleFormField(
                                title: "Equipment Name",
                                placeholder: "e.g., Emergency Light Unit",
                                text: $name
                            )
                            
                            // Equipment ID
                            SimpleFormField(
                                title: "Equipment ID",
                                placeholder: "e.g., EL001",
                                text: $equipmentId
                            )
                            
                            // Category
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Equipment Type")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                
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
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                            }
                            
                            // Location
                            SimpleFormField(
                                title: "Location",
                                placeholder: "e.g., Ground Floor Corridor",
                                text: $location
                            )
                            
                            // Manufacturer
                            SimpleFormField(
                                title: "Manufacturer",
                                placeholder: "e.g., ABC Lighting",
                                text: $manufacturer
                            )
                            
                            // Model
                            SimpleFormField(
                                title: "Model",
                                placeholder: "e.g., EL-2000",
                                text: $model
                            )
                            
                            // Serial Number
                            SimpleFormField(
                                title: "Serial Number",
                                placeholder: "e.g., SN123456789",
                                text: $serialNumber
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Service Information
                    VStack(alignment: .leading, spacing: 16) {
                        Text("SERVICE SCHEDULE")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 16) {
                            // Service Interval
                            VStack(alignment: .leading, spacing: 8) {
                                Text("How often should this be serviced?")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                
                                HStack {
                                    Text("Every")
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                    
                                    Stepper("\(serviceInterval) days", value: $serviceInterval, in: 1...3650, step: 1)
                                        .labelsHidden()
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                                
                                Text("Common intervals: Daily (1), Weekly (7), Monthly (30), Quarterly (90), Annually (365)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            // Purchase Date
                            VStack(alignment: .leading, spacing: 8) {
                                Text("When was this purchased?")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                
                                DatePicker("Purchase Date", selection: $purchaseDate, displayedComponents: .date)
                                    .datePickerStyle(CompactDatePickerStyle())
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(.systemGray6))
                                    )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Save Button
                    VStack(spacing: 16) {
                        Button(action: {
                            saveEquipment()
                        }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                Text("SAVE EQUIPMENT")
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(isFormValid ? Color.green : Color.gray)
                            )
                        }
                        .disabled(!isFormValid)
                        .padding(.horizontal, 20)
                        
                        Button(action: {
                            dismiss()
                        }) {
                            Text("CANCEL")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(.blue, lineWidth: 2)
                                )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer(minLength: 20)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingBarcodeScanner) {
                BarcodeScannerView(scannedCode: $scannedBarcode, isPresented: $showingBarcodeScanner)
            }
            .sheet(isPresented: $showingQRCodeSuccess) {
                if let equipment = createdEquipment {
                    QRCodeSuccessView(equipment: equipment) {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $showingAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private var isFormValid: Bool {
        !equipmentId.isEmpty && !name.isEmpty && !manufacturer.isEmpty && !model.isEmpty && !serialNumber.isEmpty && !location.isEmpty
    }
    
    private func setupQuickEquipment(name: String, category: PreventiveEquipmentCategory, interval: Int) {
        self.name = name
        self.selectedCategory = category
        self.serviceInterval = interval
        
        // Generate equipment ID if empty
        if equipmentId.isEmpty {
            equipmentId = generateEquipmentId(for: category)
        }
    }
    
    private func generateEquipmentId(for category: PreventiveEquipmentCategory) -> String {
        let prefix = category.rawValue.prefix(3).uppercased()
        let timestamp = Int(Date().timeIntervalSince1970)
        return "\(prefix)\(timestamp)"
    }
    
    private func saveEquipment() {
        // Check if equipment ID already exists
        let existingEquipment = try? modelContext.fetch(
            FetchDescriptor<PreventiveEquipment>(
                predicate: #Predicate { $0.equipmentId == equipmentId }
            )
        )
        
        if let existing = existingEquipment, !existing.isEmpty {
            alertMessage = "Equipment ID '\(equipmentId)' already exists. Please use a different ID."
            showingAlert = true
            return
        }
        
        // Generate barcode if not provided
        let finalBarcode = scannedBarcode.isEmpty ? UUID().uuidString : scannedBarcode
        
        let newEquipment = PreventiveEquipment(
            equipmentId: equipmentId,
            name: name,
            category: selectedCategory,
            manufacturer: manufacturer,
            model: model,
            serialNumber: serialNumber,
            location: location,
            room: room,
            floor: floor,
            purchaseDate: purchaseDate,
            warrantyExpiry: showingWarrantyDate ? warrantyExpiry : nil,
            serviceInterval: serviceInterval
        )
        
        // Set the barcode
        newEquipment.barcode = finalBarcode
        
        // Save to local SwiftData
        modelContext.insert(newEquipment)
        try? modelContext.save()
        
        createdEquipment = newEquipment
        showingQRCodeSuccess = true
    }
}

// MARK: - Simple Form Field
struct SimpleFormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
        }
    }
}

// MARK: - Quick Setup Button
struct QuickSetupButton: View {
    let title: String
    let category: PreventiveEquipmentCategory
    let interval: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundColor(category.color)
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text("Every \(interval) days")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(category.color.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(category.color.opacity(0.3), lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - QR Code Success View
struct QRCodeSuccessView: View {
    let equipment: PreventiveEquipment
    let onDismiss: () -> Void
    
    @State private var qrCodeImage: UIImage?
    @State private var showingShareSheet = false
    @State private var showingPrintSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Success Header
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        
                        Text("Equipment Created Successfully!")
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text(equipment.name)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                    .padding(.top)
                    
                    // Equipment Info Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: equipment.category.icon)
                                .font(.title2)
                                .foregroundColor(equipment.category.color)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(equipment.equipmentId)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text(equipment.category.rawValue)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 8) {
                            InfoRow(icon: "location.fill", title: "Location", value: equipment.location, iconColor: .blue)
                            if !equipment.room.isEmpty {
                                InfoRow(icon: "door.garage.open", title: "Room", value: equipment.room, iconColor: .orange)
                            }
                            if !equipment.floor.isEmpty {
                                InfoRow(icon: "building.2", title: "Floor", value: equipment.floor, iconColor: .purple)
                            }
                            InfoRow(icon: "number", title: "Serial Number", value: equipment.serialNumber, iconColor: .green)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                    
                    // QR Code Display
                    VStack(spacing: 16) {
                        Text("Generated QR Code")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        if let qrImage = qrCodeImage {
                            Image(uiImage: qrImage)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 200, height: 200)
                                .background(Color.white)
                                .cornerRadius(12)
                                .shadow(radius: 4)
                        } else {
                            ProgressView("Generating QR Code...")
                                .frame(width: 200, height: 200)
                        }
                        
                        Text("QR Code ID: \(equipment.qrCode)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .textSelection(.enabled)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            if let qrImage = qrCodeImage {
                                print("Attempting to share QR code for: \(equipment.name)")
                                let activityVC = QRCodeService.shared.shareQRCode(qrImage, equipmentName: equipment.name)
                                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                                   let window = windowScene.windows.first,
                                   let rootVC = window.rootViewController {
                                    rootVC.present(activityVC, animated: true) {
                                        print("Share activity presented successfully")
                                    }
                                } else {
                                    print("Error: Could not find window or root view controller")
                                }
                            } else {
                                print("Error: QR code image is nil")
                            }
                        }) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share QR Code")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(qrCodeImage == nil)
                        
                        Button(action: {
                            if let qrImage = qrCodeImage {
                                print("Attempting to print QR code for: \(equipment.name)")
                                let printController = QRCodeService.shared.printQRCode(qrImage, equipmentName: equipment.name)
                                printController.present(animated: true) { (controller, completed, error) in
                                    if let error = error {
                                        print("Print failed: \(error.localizedDescription)")
                                    } else if completed {
                                        print("Print completed successfully")
                                    } else {
                                        print("Print was cancelled")
                                    }
                                }
                            } else {
                                print("Error: QR code image is nil for printing")
                            }
                        }) {
                            HStack {
                                Image(systemName: "printer")
                                Text("Print QR Code")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(qrCodeImage == nil)
                    }
                    
                    // Instructions
                    VStack(spacing: 8) {
                        Text("Next Steps")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("1. Print or save the QR code\n2. Attach it to the equipment\n3. Scan the QR code to view equipment details during maintenance")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("QR Code Generated")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        onDismiss()
                    }
                }
            }
        }
        .onAppear {
            generateQRCode()
        }
    }
    
    private func generateQRCode() {
        qrCodeImage = QRCodeService.shared.generateEquipmentQRCode(for: equipment)
    }
}

// MARK: - Info Row Helper
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.system(.body, weight: .medium))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    AddEquipmentView()
        .modelContainer(for: [PreventiveEquipment.self])
}
