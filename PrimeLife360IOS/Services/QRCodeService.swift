import Foundation
import CoreImage
import SwiftUI
import UIKit
import Combine

// MARK: - QR Code Service
class QRCodeService: ObservableObject {
    static let shared = QRCodeService()
    
    private init() {}
    
    // MARK: - QR Code Generation
    func generateQRCode(from string: String, size: CGSize = CGSize(width: 200, height: 200)) -> UIImage? {
        let data = string.data(using: String.Encoding.ascii)
        
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else {
            print("Error: Could not create QR code filter")
            return nil
        }
        
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel") // Medium error correction
        
        guard let output = filter.outputImage else {
            print("Error: Could not generate QR code output")
            return nil
        }
        
        // Scale the image to the desired size
        let scaleX = size.width / output.extent.size.width
        let scaleY = size.height / output.extent.size.height
        let transform = CGAffineTransform(scaleX: scaleX, y: scaleY)
        let scaledOutput = output.transformed(by: transform)
        
        let context = CIContext()
        guard let cgImage = context.createCGImage(scaledOutput, from: scaledOutput.extent) else {
            print("Error: Could not create CGImage from QR code")
            return nil
        }
        
        let image = UIImage(cgImage: cgImage)
        print("Successfully generated QR code with size: \(image.size)")
        return image
    }
    
    // MARK: - Equipment QR Code Generation
    func generateEquipmentQRCode(for equipment: PreventiveEquipment) -> UIImage? {
        let qrData = EquipmentQRData(
            equipmentId: equipment.equipmentId,
            name: equipment.name,
            category: equipment.category.rawValue,
            location: equipment.location,
            room: equipment.room,
            floor: equipment.floor,
            serialNumber: equipment.serialNumber,
            manufacturer: equipment.manufacturer,
            model: equipment.model
        )
        
        let jsonString = qrData.toJSONString()
        return generateQRCode(from: jsonString)
    }
    
    // MARK: - Generate Unique QR Code ID
    func generateUniqueQRCodeId() -> String {
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        return "QR_\(timestamp)_\(random)"
    }
    
    // MARK: - Export QR Code
    func exportQRCode(_ image: UIImage, equipmentName: String) -> URL? {
        guard let data = image.pngData() else { return nil }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "QR_\(equipmentName.replacingOccurrences(of: " ", with: "_"))_\(Date().timeIntervalSince1970).png"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Failed to save QR code: \(error)")
            return nil
        }
    }
    
    // MARK: - Share QR Code
    func shareQRCode(_ image: UIImage, equipmentName: String) -> UIActivityViewController {
        // Ensure the image is valid
        guard image.cgImage != nil else {
            print("Error: Invalid QR code image for sharing")
            // Return a fallback activity controller
            return UIActivityViewController(activityItems: ["QR Code for \(equipmentName) - Image unavailable"], applicationActivities: nil)
        }
        
        let activityViewController = UIActivityViewController(
            activityItems: [image, "QR Code for \(equipmentName)"],
            applicationActivities: nil
        )
        
        // Configure for iPad
        if let popover = activityViewController.popoverPresentationController {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                popover.sourceView = window
                popover.sourceRect = CGRect(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
        }
        
        return activityViewController
    }
    
    // MARK: - Print QR Code
    func printQRCode(_ image: UIImage, equipmentName: String) -> UIPrintInteractionController {
        let printController = UIPrintInteractionController.shared
        
        let printInfo = UIPrintInfo(dictionary: nil)
        printInfo.outputType = .photo
        printInfo.jobName = "QR Code - \(equipmentName)"
        printInfo.orientation = .portrait
        printController.printInfo = printInfo
        
        // Create a print formatter for the QR code
        let printFormatter = UISimpleTextPrintFormatter(text: "")
        printFormatter.perPageContentInsets = UIEdgeInsets(top: 50, left: 50, bottom: 50, right: 50)
        
        // Create a view with the QR code and equipment info
        _ = createPrintView(for: image, equipmentName: equipmentName)
        
        // Use a custom print renderer
        let renderer = QRCodePrintRenderer(image: image, equipmentName: equipmentName)
        printController.printPageRenderer = renderer
        
        return printController
    }
    
    // MARK: - Create Print View
    private func createPrintView(for image: UIImage, equipmentName: String) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .white
        
        let titleLabel = UILabel()
        titleLabel.text = "Equipment QR Code"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let equipmentLabel = UILabel()
        equipmentLabel.text = equipmentName
        equipmentLabel.font = UIFont.systemFont(ofSize: 18)
        equipmentLabel.textAlignment = .center
        equipmentLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let qrImageView = UIImageView(image: image)
        qrImageView.contentMode = .scaleAspectFit
        qrImageView.translatesAutoresizingMaskIntoConstraints = false
        
        let dateLabel = UILabel()
        dateLabel.text = "Generated: \(DateFormatter.localizedString(from: Date(), dateStyle: .medium, timeStyle: .short))"
        dateLabel.font = UIFont.systemFont(ofSize: 14)
        dateLabel.textAlignment = .center
        dateLabel.textColor = .gray
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(titleLabel)
        containerView.addSubview(equipmentLabel)
        containerView.addSubview(qrImageView)
        containerView.addSubview(dateLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 50),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 50),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -50),
            
            equipmentLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            equipmentLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 50),
            equipmentLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -50),
            
            qrImageView.topAnchor.constraint(equalTo: equipmentLabel.bottomAnchor, constant: 30),
            qrImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            qrImageView.widthAnchor.constraint(equalToConstant: 300),
            qrImageView.heightAnchor.constraint(equalToConstant: 300),
            
            dateLabel.topAnchor.constraint(equalTo: qrImageView.bottomAnchor, constant: 30),
            dateLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 50),
            dateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -50),
            dateLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -50)
        ])
        
        return containerView
    }
}

// MARK: - QR Code Print Renderer
class QRCodePrintRenderer: UIPrintPageRenderer {
    private let image: UIImage
    private let equipmentName: String
    
    init(image: UIImage, equipmentName: String) {
        self.image = image
        self.equipmentName = equipmentName
        super.init()
        
        // Set up page margins
        let pageFrame = CGRect(x: 0, y: 0, width: 612, height: 792) // Standard letter size
        let printableRect = CGRect(x: 50, y: 50, width: 512, height: 692)
        
        self.setValue(pageFrame, forKey: "paperRect")
        self.setValue(printableRect, forKey: "printableRect")
    }
    
    override func drawPage(at pageIndex: Int, in printableRect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            print("Failed to get graphics context")
            return
        }
        
        // Save the graphics state
        context.saveGState()
        
        // Draw white background
        context.setFillColor(UIColor.white.cgColor)
        context.fill(printableRect)
        
        // Draw title
        let titleText = "Equipment QR Code"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 24),
            .foregroundColor: UIColor.black
        ]
        let titleSize = titleText.size(withAttributes: titleAttributes)
        let titleRect = CGRect(
            x: printableRect.midX - titleSize.width / 2,
            y: printableRect.minY + 50,
            width: titleSize.width,
            height: titleSize.height
        )
        titleText.draw(in: titleRect, withAttributes: titleAttributes)
        
        // Draw equipment name
        let equipmentText = equipmentName
        let equipmentAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18),
            .foregroundColor: UIColor.black
        ]
        let equipmentSize = equipmentText.size(withAttributes: equipmentAttributes)
        let equipmentRect = CGRect(
            x: printableRect.midX - equipmentSize.width / 2,
            y: titleRect.maxY + 20,
            width: equipmentSize.width,
            height: equipmentSize.height
        )
        equipmentText.draw(in: equipmentRect, withAttributes: equipmentAttributes)
        
        // Draw QR code
        let qrSize: CGFloat = 300
        let qrRect = CGRect(
            x: printableRect.midX - qrSize / 2,
            y: equipmentRect.maxY + 30,
            width: qrSize,
            height: qrSize
        )
        image.draw(in: qrRect)
        
        // Draw date
        let dateText = "Generated: \(DateFormatter.localizedString(from: Date(), dateStyle: .medium, timeStyle: .short))"
        let dateAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.gray
        ]
        let dateSize = dateText.size(withAttributes: dateAttributes)
        let dateRect = CGRect(
            x: printableRect.midX - dateSize.width / 2,
            y: qrRect.maxY + 30,
            width: dateSize.width,
            height: dateSize.height
        )
        dateText.draw(in: dateRect, withAttributes: dateAttributes)
        
        // Restore the graphics state
        context.restoreGState()
    }
}

// MARK: - Equipment QR Data Structure
struct EquipmentQRData: Codable {
    let equipmentId: String
    let name: String
    let category: String
    let location: String
    let room: String
    let floor: String
    let serialNumber: String
    let manufacturer: String
    let model: String
    let timestamp: Date
    
    init(equipmentId: String, name: String, category: String, location: String, room: String, floor: String, serialNumber: String, manufacturer: String, model: String) {
        self.equipmentId = equipmentId
        self.name = name
        self.category = category
        self.location = location
        self.room = room
        self.floor = floor
        self.serialNumber = serialNumber
        self.manufacturer = manufacturer
        self.model = model
        self.timestamp = Date()
    }
    
    func toJSONString() -> String {
        guard let data = try? JSONEncoder().encode(self),
              let jsonString = String(data: data, encoding: .utf8) else {
            print("Failed to encode EquipmentQRData to JSON")
            return "{}"
        }
        print("Generated QR JSON: \(jsonString)") // Debug logging
        return jsonString
    }
    
    static func fromJSONString(_ jsonString: String) -> EquipmentQRData? {
        print("Attempting to parse JSON: \(jsonString)") // Debug logging
        guard let data = jsonString.data(using: .utf8),
              let qrData = try? JSONDecoder().decode(EquipmentQRData.self, from: data) else {
            print("Failed to parse JSON string: \(jsonString)")
            return nil
        }
        print("Successfully parsed QR data: \(qrData.equipmentId) - \(qrData.name)") // Debug logging
        return qrData
    }
}

// MARK: - QR Code Scanner Service
class QRCodeScannerService: ObservableObject {
    @Published var scannedData: EquipmentQRData?
    @Published var isScanning: Bool = false
    @Published var errorMessage: String = ""
    
    func processScannedQRCode(_ qrString: String) {
        if let qrData = EquipmentQRData.fromJSONString(qrString) {
            scannedData = qrData
        } else {
            errorMessage = "Invalid QR code format"
        }
    }
    
    func reset() {
        scannedData = nil
        errorMessage = ""
    }
}
