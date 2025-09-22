import SwiftUI
import SwiftData

struct BarcodeScannerInterfaceView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var equipment: [PreventiveEquipment]
    @State private var showingScanner = false
    @State private var scannedCode = ""
    @State private var foundEquipment: PreventiveEquipment?
    @State private var showingEquipmentDetail = false
    @State private var showingNotFoundAlert = false
    @State private var showingAddEquipment = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 80))
                        .foregroundColor(.accentColor)
                    
                    VStack(spacing: 8) {
                        Text("Barcode Scanner")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Scan equipment barcodes for quick access to maintenance records and testing history")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                }
                
                // Scan Button
                Button(action: { showingScanner = true }) {
                    HStack(spacing: 12) {
                        Image(systemName: "camera.viewfinder")
                            .font(.title2)
                        
                        Text("Start Scanning")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.accentColor)
                    )
                }
                .padding(.horizontal, 32)
                
                // Recent Scans
                if !equipment.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Equipment")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(equipment.prefix(5), id: \.id) { equipment in
                                    RecentEquipmentCard(equipment: equipment) {
                                        foundEquipment = equipment
                                        showingEquipmentDetail = true
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                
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
                        ScannerQuickActionButton(
                            title: "Add Equipment",
                            subtitle: "Register new asset",
                            icon: "plus.circle.fill",
                            color: .blue
                        ) {
                            showingAddEquipment = true
                        }
                        
                        ScannerQuickActionButton(
                            title: "View All Equipment",
                            subtitle: "Browse inventory",
                            icon: "list.bullet",
                            color: .green
                        ) {
                            // Navigate to equipment list
                        }
                        
                        ScannerQuickActionButton(
                            title: "Generate Barcode",
                            subtitle: "Create new codes",
                            icon: "qrcode",
                            color: .orange
                        ) {
                            // Show barcode generation
                        }
                        
                        ScannerQuickActionButton(
                            title: "Scan History",
                            subtitle: "Recent scans",
                            icon: "clock.arrow.circlepath",
                            color: .purple
                        ) {
                            // Show scan history
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
            }
            .padding()
            .navigationBarHidden(true)
            .sheet(isPresented: $showingScanner) {
                BarcodeScannerView(scannedCode: $scannedCode, isPresented: $showingScanner)
                    .onDisappear {
                        if !scannedCode.isEmpty {
                            handleScannedBarcode(scannedCode)
                        }
                    }
            }
            .sheet(isPresented: $showingEquipmentDetail) {
                if let equipment = foundEquipment {
                    EquipmentDetailView(equipment: equipment)
                }
            }
            .sheet(isPresented: $showingAddEquipment) {
                AddEquipmentView()
            }
            .alert("Equipment Not Found", isPresented: $showingNotFoundAlert) {
                Button("OK") { }
                Button("Add New Equipment") {
                    showingAddEquipment = true
                }
            } message: {
                Text("No equipment found with barcode '\(scannedCode)'. Would you like to add it as new equipment?")
            }
        }
    }
    
    private func handleScannedBarcode(_ code: String) {
        print("Scanned barcode: \(code)") // Debug logging
        
        // Try to parse as equipment QR data first (JSON format)
        if let qrData = EquipmentQRData.fromJSONString(code) {
            print("Parsed QR data: \(qrData)") // Debug logging
            
            // Find equipment by equipmentId
            foundEquipment = equipment.first { equipment in
                equipment.equipmentId == qrData.equipmentId
            }
            
            if foundEquipment != nil {
                print("Found equipment: \(foundEquipment?.name ?? "Unknown")") // Debug logging
                showingEquipmentDetail = true
            } else {
                print("Equipment not found for ID: \(qrData.equipmentId)") // Debug logging
                showingNotFoundAlert = true
            }
        } else {
            // Search for equipment by barcode or QR code (simple string format)
            foundEquipment = equipment.first { equipment in
                equipment.barcode == code || equipment.qrCode == code
            }
            
            if foundEquipment != nil {
                print("Found equipment by barcode/QR: \(foundEquipment?.name ?? "Unknown")") // Debug logging
                showingEquipmentDetail = true
            } else {
                print("No equipment found for code: \(code)") // Debug logging
                showingNotFoundAlert = true
            }
        }
    }
}

// MARK: - Recent Equipment Card
struct RecentEquipmentCard: View {
    let equipment: PreventiveEquipment
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: equipment.category.icon)
                        .foregroundColor(equipment.category.color)
                        .font(.title2)
                    
                    Spacer()
                    
                    if let nextService = equipment.nextServiceDate {
                        let daysUntilService = Calendar.current.dateComponents([.day], from: Date(), to: nextService).day ?? 0
                        
                        if daysUntilService < 0 {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                                .font(.caption)
                        } else if daysUntilService <= 7 {
                            Image(systemName: "clock.fill")
                                .foregroundColor(.orange)
                                .font(.caption)
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(equipment.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(equipment.equipmentId)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(equipment.location)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .frame(width: 160)
    }
}

// MARK: - Quick Action Button
struct ScannerQuickActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                VStack(spacing: 2) {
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
                    .fill(color.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Barcode Generation View
struct BarcodeGenerationView: View {
    @State private var barcodeText = ""
    @State private var generatedBarcode = ""
    @State private var showingBarcode = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 60))
                        .foregroundColor(.accentColor)
                    
                    Text("Generate Barcode")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                VStack(spacing: 16) {
                    TextField("Enter text or equipment ID", text: $barcodeText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textInputAutocapitalization(.characters)
                    
                    Button("Generate Barcode") {
                        generateBarcode()
                    }
                    .disabled(barcodeText.isEmpty)
                    .buttonStyle(.borderedProminent)
                }
                
                if showingBarcode {
                    VStack(spacing: 16) {
                        Text("Generated Barcode")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(generatedBarcode)
                            .font(.system(.body, design: .monospaced))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemGray6))
                            )
                            .textSelection(.enabled)
                        
                        Button("Copy to Clipboard") {
                            UIPasteboard.general.string = generatedBarcode
                        }
                        .buttonStyle(.bordered)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Barcode Generator")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func generateBarcode() {
        if barcodeText.isEmpty {
            generatedBarcode = UUID().uuidString
        } else {
            generatedBarcode = barcodeText.uppercased()
        }
        showingBarcode = true
    }
}

// MARK: - Scan History View
struct ScanHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var equipment: [PreventiveEquipment]
    @State private var scanHistory: [ScanRecord] = []
    
    var body: some View {
        NavigationView {
            List {
                ForEach(scanHistory, id: \.id) { record in
                    ScanHistoryRow(record: record)
                }
            }
            .navigationTitle("Scan History")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadScanHistory()
            }
        }
    }
    
    private func loadScanHistory() {
        // In a real app, this would load from persistent storage
        // For now, we'll create some sample data
        scanHistory = equipment.map { equipment in
            ScanRecord(
                id: UUID(),
                barcode: equipment.barcode,
                equipmentName: equipment.name,
                scanDate: Date().addingTimeInterval(-Double.random(in: 0...86400 * 7)),
                location: equipment.location
            )
        }.sorted { $0.scanDate > $1.scanDate }
    }
}

// MARK: - Scan History Row
struct ScanHistoryRow: View {
    let record: ScanRecord
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "qrcode")
                .foregroundColor(.accentColor)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(record.equipmentName)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(record.barcode)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .font(.system(.caption, design: .monospaced))
                
                Text(record.location)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(record.scanDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(record.scanDate.timeAgoDisplay())
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Supporting Data Structures
struct ScanRecord {
    let id: UUID
    let barcode: String
    let equipmentName: String
    let scanDate: Date
    let location: String
}

// MARK: - Extensions
extension Date {
    func timeAgoDisplay() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

#Preview {
    BarcodeScannerInterfaceView()
        .modelContainer(for: [PreventiveEquipment.self])
}
