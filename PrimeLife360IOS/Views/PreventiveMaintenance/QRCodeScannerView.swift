import SwiftUI
import AVFoundation
import SwiftData

// MARK: - QR Code Scanner View
struct QRCodeScannerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var scannedCode = ""
    @State private var showingEquipmentDetail = false
    @State private var foundEquipment: PreventiveEquipment?
    @State private var errorMessage = ""
    @State private var showingError = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Camera View
                QRCodeCameraView(scannedCode: $scannedCode)
                
                // Overlay
                VStack {
                    Spacer()
                    
                    VStack(spacing: 16) {
                        Text("Scan Equipment QR Code")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text("Position the QR code within the frame")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.6))
                    )
                    .padding(.horizontal)
                    
                    Spacer()
                }
            }
            .navigationTitle("Scan QR Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .onChange(of: scannedCode) { _, newValue in
            if !newValue.isEmpty {
                processScannedCode(newValue)
            }
        }
        .sheet(isPresented: $showingEquipmentDetail) {
            if let equipment = foundEquipment {
                ScannedEquipmentDetailView(equipment: equipment) {
                    dismiss()
                }
            }
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK") { }
            Button("Debug Info") {
                showDebugInfo()
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func processScannedCode(_ code: String) {
        print("Scanned code: \(code)") // Debug logging
        
        // Try to parse as equipment QR data first (JSON format)
        if let qrData = EquipmentQRData.fromJSONString(code) {
            print("Parsed QR data: \(qrData)") // Debug logging
            
            // Find equipment by equipmentId
            let equipment = try? modelContext.fetch(
                FetchDescriptor<PreventiveEquipment>(
                    predicate: #Predicate { $0.equipmentId == qrData.equipmentId }
                )
            )
            
            if let found = equipment?.first {
                print("Found equipment: \(found.name)") // Debug logging
                foundEquipment = found
                showingEquipmentDetail = true
            } else {
                print("Equipment not found for ID: \(qrData.equipmentId)") // Debug logging
                errorMessage = "Equipment '\(qrData.name)' not found in database. Equipment ID: \(qrData.equipmentId)"
                showingError = true
            }
        } else {
            // Try to find by QR code ID directly (simple string format)
            print("Trying to find by QR code ID: \(code)") // Debug logging
            
            let equipment = try? modelContext.fetch(
                FetchDescriptor<PreventiveEquipment>(
                    predicate: #Predicate { $0.qrCode == code }
                )
            )
            
            if let found = equipment?.first {
                print("Found equipment by QR code ID: \(found.name)") // Debug logging
                foundEquipment = found
                showingEquipmentDetail = true
            } else {
                // Try to find by barcode as well
                let barcodeEquipment = try? modelContext.fetch(
                    FetchDescriptor<PreventiveEquipment>(
                        predicate: #Predicate { $0.barcode == code }
                    )
                )
                
                if let found = barcodeEquipment?.first {
                    print("Found equipment by barcode: \(found.name)") // Debug logging
                    foundEquipment = found
                    showingEquipmentDetail = true
                } else {
                    print("No equipment found for code: \(code)") // Debug logging
                    errorMessage = "Invalid QR code or equipment not found in database"
                    showingError = true
                }
            }
        }
    }
    
    private func showDebugInfo() {
        // Fetch all equipment to show debug info
        let allEquipment = try? modelContext.fetch(FetchDescriptor<PreventiveEquipment>())
        print("=== DEBUG INFO ===")
        print("Total equipment in database: \(allEquipment?.count ?? 0)")
        
        if let equipment = allEquipment {
            for (index, eq) in equipment.enumerated() {
                print("Equipment \(index + 1):")
                print("  - ID: \(eq.equipmentId)")
                print("  - Name: \(eq.name)")
                print("  - QR Code: \(eq.qrCode)")
                print("  - Barcode: \(eq.barcode)")
                print("  - Location: \(eq.location)")
            }
        }
        print("==================")
    }
}

// MARK: - QR Code Camera View
struct QRCodeCameraView: UIViewControllerRepresentable {
    @Binding var scannedCode: String
    
    func makeUIViewController(context: Context) -> QRCodeCameraViewController {
        let controller = QRCodeCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }
    
    func updateUIViewController(_ uiViewController: QRCodeCameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, QRCodeCameraDelegate {
        let parent: QRCodeCameraView
        
        init(_ parent: QRCodeCameraView) {
            self.parent = parent
        }
        
        func didScanCode(_ code: String) {
            parent.scannedCode = code
        }
        
        func didFailWithError(_ error: Error) {
            print("QR code scanning failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - QR Code Camera Delegate Protocol
protocol QRCodeCameraDelegate: AnyObject {
    func didScanCode(_ code: String)
    func didFailWithError(_ error: Error)
}

// MARK: - QR Code Camera View Controller
class QRCodeCameraViewController: UIViewController {
    weak var delegate: QRCodeCameraDelegate?
    
    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var overlayView: QRCodeOverlayView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
        setupOverlay()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if captureSession?.isRunning == false {
            DispatchQueue.global(qos: .background).async {
                self.captureSession.startRunning()
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if captureSession?.isRunning == true {
            captureSession.stopRunning()
        }
    }
    
    private func setupCamera() {
        captureSession = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            delegate?.didFailWithError(error)
            return
        }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        } else {
            delegate?.didFailWithError(NSError(domain: "QRCodeScanner", code: -1, userInfo: [NSLocalizedDescriptionKey: "Cannot add video input"]))
            return
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)
            
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr] // Only QR codes for equipment
        } else {
            delegate?.didFailWithError(NSError(domain: "QRCodeScanner", code: -2, userInfo: [NSLocalizedDescriptionKey: "Cannot add metadata output"]))
            return
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
    }
    
    private func setupOverlay() {
        overlayView = QRCodeOverlayView(frame: view.bounds)
        overlayView.backgroundColor = UIColor.clear
        view.addSubview(overlayView)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.layer.bounds
        overlayView?.frame = view.bounds
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate
extension QRCodeCameraViewController: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            delegate?.didScanCode(stringValue)
        }
    }
}

// MARK: - QR Code Overlay View
class QRCodeOverlayView: UIView {
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(UIColor.black.withAlphaComponent(0.5).cgColor)
        context?.fill(rect)
        
        // Create scanning area
        let scanningArea = CGRect(
            x: rect.width * 0.2,
            y: rect.height * 0.3,
            width: rect.width * 0.6,
            height: rect.width * 0.6
        )
        
        // Clear the scanning area
        context?.setBlendMode(.clear)
        context?.fill(scanningArea)
        
        // Draw corner brackets
        context?.setBlendMode(.normal)
        context?.setStrokeColor(UIColor.white.cgColor)
        context?.setLineWidth(3)
        
        let cornerLength: CGFloat = 20
        
        // Top-left corner
        context?.move(to: CGPoint(x: scanningArea.minX, y: scanningArea.minY + cornerLength))
        context?.addLine(to: CGPoint(x: scanningArea.minX, y: scanningArea.minY))
        context?.addLine(to: CGPoint(x: scanningArea.minX + cornerLength, y: scanningArea.minY))
        
        // Top-right corner
        context?.move(to: CGPoint(x: scanningArea.maxX - cornerLength, y: scanningArea.minY))
        context?.addLine(to: CGPoint(x: scanningArea.maxX, y: scanningArea.minY))
        context?.addLine(to: CGPoint(x: scanningArea.maxX, y: scanningArea.minY + cornerLength))
        
        // Bottom-left corner
        context?.move(to: CGPoint(x: scanningArea.minX, y: scanningArea.maxY - cornerLength))
        context?.addLine(to: CGPoint(x: scanningArea.minX, y: scanningArea.maxY))
        context?.addLine(to: CGPoint(x: scanningArea.minX + cornerLength, y: scanningArea.maxY))
        
        // Bottom-right corner
        context?.move(to: CGPoint(x: scanningArea.maxX - cornerLength, y: scanningArea.maxY))
        context?.addLine(to: CGPoint(x: scanningArea.maxX, y: scanningArea.maxY))
        context?.addLine(to: CGPoint(x: scanningArea.maxX, y: scanningArea.maxY - cornerLength))
        
        context?.strokePath()
    }
}

// MARK: - Scanned Equipment Detail View
struct ScannedEquipmentDetailView: View {
    let equipment: PreventiveEquipment
    let onDismiss: () -> Void
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Equipment Header
                    VStack(spacing: 16) {
                        Image(systemName: equipment.category.icon)
                            .font(.system(size: 60))
                            .foregroundColor(equipment.category.color)
                        
                        Text(equipment.name)
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text(equipment.equipmentId)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    
                    // Equipment Details
                    VStack(alignment: .leading, spacing: 16) {
                        DetailSection(title: "Basic Information") {
                            QRDetailRow(label: "Category", value: equipment.category.rawValue)
                            QRDetailRow(label: "Manufacturer", value: equipment.manufacturer)
                            QRDetailRow(label: "Model", value: equipment.model)
                            QRDetailRow(label: "Serial Number", value: equipment.serialNumber)
                        }
                        
                        DetailSection(title: "Location") {
                            QRDetailRow(label: "Location", value: equipment.location)
                            if !equipment.room.isEmpty {
                                QRDetailRow(label: "Room", value: equipment.room)
                            }
                            if !equipment.floor.isEmpty {
                                QRDetailRow(label: "Floor", value: equipment.floor)
                            }
                        }
                        
                        DetailSection(title: "Service Information") {
                            QRDetailRow(label: "Service Interval", value: "\(equipment.serviceInterval) days")
                            if let lastService = equipment.lastServiceDate {
                                QRDetailRow(label: "Last Service", value: DateFormatter.shortDate.string(from: lastService))
                            }
                            if let nextService = equipment.nextServiceDate {
                                QRDetailRow(label: "Next Service", value: DateFormatter.shortDate.string(from: nextService))
                            }
                        }
                        
                        DetailSection(title: "QR Code Information") {
                            QRDetailRow(label: "QR Code ID", value: equipment.qrCode)
                            QRDetailRow(label: "Created", value: DateFormatter.shortDate.string(from: equipment.createdAt))
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
            }
            .navigationTitle("Equipment Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        onDismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Detail Section
struct DetailSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                content
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}

// MARK: - QR Detail Row
struct QRDetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Date Formatter Extension
extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }()
}

#Preview {
    QRCodeScannerView()
        .modelContainer(for: [PreventiveEquipment.self])
}
