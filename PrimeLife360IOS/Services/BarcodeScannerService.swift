import Foundation
import AVFoundation
import SwiftUI
import Combine

// MARK: - Barcode Scanner Service
class BarcodeScannerService: NSObject, ObservableObject {
    @Published var scannedCode: String = ""
    @Published var isScanning: Bool = false
    @Published var errorMessage: String = ""
    
    private var captureSession: AVCaptureSession?
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    
    override init() {
        super.init()
        setupCaptureSession()
    }
    
    private func setupCaptureSession() {
        guard let captureDevice = AVCaptureDevice.default(for: .video) else {
            errorMessage = "Camera not available"
            return
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: captureDevice)
            captureSession = AVCaptureSession()
            captureSession?.addInput(input)
            
            let captureMetadataOutput = AVCaptureMetadataOutput()
            captureSession?.addOutput(captureMetadataOutput)
            
            captureMetadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            captureMetadataOutput.metadataObjectTypes = [
                .qr,
                .ean13,
                .ean8,
                .code128,
                .code39,
                .code93,
                .pdf417,
                .aztec,
                .dataMatrix
            ]
            
        } catch {
            errorMessage = "Failed to setup camera: \(error.localizedDescription)"
        }
    }
    
    func startScanning() {
        guard let captureSession = captureSession else { return }
        
        DispatchQueue.global(qos: .background).async {
            captureSession.startRunning()
        }
        
        DispatchQueue.main.async {
            self.isScanning = true
            self.errorMessage = ""
        }
    }
    
    func stopScanning() {
        captureSession?.stopRunning()
        isScanning = false
    }
    
    func resetScan() {
        scannedCode = ""
        errorMessage = ""
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate
extension BarcodeScannerService: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            
            DispatchQueue.main.async {
                self.scannedCode = stringValue
                self.stopScanning()
            }
        }
    }
}

// MARK: - Barcode Scanner View
struct BarcodeScannerView: UIViewControllerRepresentable {
    @Binding var scannedCode: String
    @Binding var isPresented: Bool
    
    func makeUIViewController(context: Context) -> BarcodeScannerViewController {
        let controller = BarcodeScannerViewController()
        controller.delegate = context.coordinator
        return controller
    }
    
    func updateUIViewController(_ uiViewController: BarcodeScannerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, BarcodeScannerDelegate {
        let parent: BarcodeScannerView
        
        init(_ parent: BarcodeScannerView) {
            self.parent = parent
        }
        
        func didScanCode(_ code: String) {
            parent.scannedCode = code
            parent.isPresented = false
        }
        
        func didFailWithError(_ error: Error) {
            print("Barcode scanning failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - Barcode Scanner Delegate Protocol
protocol BarcodeScannerDelegate: AnyObject {
    func didScanCode(_ code: String)
    func didFailWithError(_ error: Error)
}

// MARK: - Barcode Scanner View Controller
class BarcodeScannerViewController: UIViewController {
    weak var delegate: BarcodeScannerDelegate?
    
    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var overlayView: BarcodeOverlayView!
    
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
            delegate?.didFailWithError(NSError(domain: "BarcodeScanner", code: -1, userInfo: [NSLocalizedDescriptionKey: "Cannot add video input"]))
            return
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)
            
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [
                .qr,
                .ean13,
                .ean8,
                .code128,
                .code39,
                .code93,
                .pdf417,
                .aztec,
                .dataMatrix
            ]
        } else {
            delegate?.didFailWithError(NSError(domain: "BarcodeScanner", code: -2, userInfo: [NSLocalizedDescriptionKey: "Cannot add metadata output"]))
            return
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
    }
    
    private func setupOverlay() {
        overlayView = BarcodeOverlayView(frame: view.bounds)
        overlayView.backgroundColor = UIColor.clear
        view.addSubview(overlayView)
        
        // Add close button
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("✕", for: .normal)
        closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        closeButton.setTitleColor(.white, for: .normal)
        closeButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        closeButton.layer.cornerRadius = 20
        closeButton.frame = CGRect(x: view.bounds.width - 50, y: 50, width: 40, height: 40)
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        view.addSubview(closeButton)
    }
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.layer.bounds
        overlayView?.frame = view.bounds
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate
extension BarcodeScannerViewController: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            delegate?.didScanCode(stringValue)
        }
    }
}

// MARK: - Barcode Overlay View
class BarcodeOverlayView: UIView {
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
        
        // Add instruction text
        let instructionText = "Position barcode within the frame"
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 16, weight: .medium)
        ]
        
        let textSize = instructionText.size(withAttributes: attributes)
        let textRect = CGRect(
            x: (rect.width - textSize.width) / 2,
            y: scanningArea.maxY + 20,
            width: textSize.width,
            height: textSize.height
        )
        
        instructionText.draw(in: textRect, withAttributes: attributes)
    }
}
