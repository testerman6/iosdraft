import SwiftUI
import SwiftData

struct SeniorFriendlyEquipmentDetailView: View {
    let equipment: PreventiveEquipment
    @State private var qrCodeImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header Section - Large and Clear
                VStack(spacing: 24) {
                    // Equipment Icon - Large and Prominent
                    ZStack {
                        Circle()
                            .fill(equipment.category.color.opacity(0.15))
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: equipment.category.icon)
                            .font(.system(size: 50, weight: .medium))
                            .foregroundColor(equipment.category.color)
                    }
                    
                    // Equipment Name - Very Large Text
                    Text(equipment.name)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                    
                    // Equipment ID - Clear and Readable
                    Text("Equipment ID: \(equipment.equipmentId)")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                        )
                }
                .padding(.top, 20)
                
                // Location Information - Clear and Simple
                VStack(spacing: 20) {
                    Text("LOCATION")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    VStack(spacing: 16) {
                        LocationInfoRow(
                            icon: "building.2",
                            title: "Building",
                            value: equipment.location,
                            iconColor: .blue
                        )
                        
                        if !equipment.room.isEmpty {
                            LocationInfoRow(
                                icon: "door.left.hand.open",
                                title: "Room",
                                value: equipment.room,
                                iconColor: .green
                            )
                        }
                        
                        if !equipment.floor.isEmpty {
                            LocationInfoRow(
                                icon: "stairs",
                                title: "Floor",
                                value: equipment.floor,
                                iconColor: .orange
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                // Equipment Details - Simple and Clear
                VStack(spacing: 20) {
                    Text("EQUIPMENT DETAILS")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    VStack(spacing: 16) {
                        DetailInfoRow(
                            title: "Manufacturer",
                            value: equipment.manufacturer,
                            icon: "building"
                        )
                        
                        DetailInfoRow(
                            title: "Model",
                            value: equipment.model,
                            icon: "tag"
                        )
                        
                        DetailInfoRow(
                            title: "Serial Number",
                            value: equipment.serialNumber,
                            icon: "number"
                        )
                        
                        DetailInfoRow(
                            title: "Category",
                            value: equipment.category.rawValue,
                            icon: "folder"
                        )
                        
                        DetailInfoRow(
                            title: "Purchase Date",
                            value: equipment.purchaseDate.formatted(date: .abbreviated, time: .omitted),
                            icon: "calendar"
                        )
                    }
                }
                .padding(.horizontal, 20)
                
                // Service Information - Important for Maintenance
                VStack(spacing: 20) {
                    Text("SERVICE INFORMATION")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    VStack(spacing: 16) {
                        ServiceInfoRow(
                            title: "Last Service",
                            value: equipment.lastServiceDate?.formatted(date: .abbreviated, time: .omitted) ?? "Never Serviced",
                            icon: "clock.arrow.circlepath",
                            statusColor: equipment.lastServiceDate != nil ? .green : .orange
                        )
                        
                        ServiceInfoRow(
                            title: "Next Service Due",
                            value: equipment.nextServiceDate?.formatted(date: .abbreviated, time: .omitted) ?? "Not Scheduled",
                            icon: "calendar.badge.clock",
                            statusColor: getNextServiceColor()
                        )
                        
                        ServiceInfoRow(
                            title: "Service Interval",
                            value: "Every \(equipment.serviceInterval) days",
                            icon: "repeat",
                            statusColor: .blue
                        )
                        
                        if let warrantyExpiry = equipment.warrantyExpiry {
                            ServiceInfoRow(
                                title: "Warranty Expires",
                                value: warrantyExpiry.formatted(date: .abbreviated, time: .omitted),
                                icon: "shield",
                                statusColor: warrantyExpiry.timeIntervalSinceNow < 0 ? .red : .green
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                // QR Code Section - Prominent at Bottom
                VStack(spacing: 24) {
                    Text("EQUIPMENT QR CODE")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Scan this code to quickly access equipment information")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                    
                    // QR Code Display - Large and Clear
                    if let qrImage = qrCodeImage {
                        VStack(spacing: 16) {
                            Image(uiImage: qrImage)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 250, height: 250)
                                .background(Color.white)
                                .cornerRadius(16)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                            
                            Text("QR Code ID: \(equipment.qrCode)")
                                .font(.system(size: 16, weight: .medium, design: .monospaced))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                        }
                    } else {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                            
                            Text("Generating QR Code...")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .frame(width: 250, height: 250)
                        .background(Color(.systemGray6))
                        .cornerRadius(16)
                    }
                    
                    // Instructions for QR Code
                    VStack(spacing: 12) {
                        Text("How to use this QR Code:")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            InstructionStep(number: "1", text: "Print this QR code and attach it to the equipment")
                            InstructionStep(number: "2", text: "Use your phone's camera to scan the code")
                            InstructionStep(number: "3", text: "Instantly access all equipment information")
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 18, weight: .medium))
                    }
                    .foregroundColor(.accentColor)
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
    
    private func getNextServiceColor() -> Color {
        guard let nextService = equipment.nextServiceDate else { return .orange }
        let daysUntilService = nextService.timeIntervalSinceNow / 86400 // Convert to days
        
        if daysUntilService < 0 {
            return .red // Overdue
        } else if daysUntilService < 7 {
            return .orange // Due soon
        } else {
            return .green // Not due soon
        }
    }
}

// MARK: - Supporting Views

struct LocationInfoRow: View {
    let icon: String
    let title: String
    let value: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(iconColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

struct DetailInfoRow: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.accentColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

struct ServiceInfoRow: View {
    let title: String
    let value: String
    let icon: String
    let statusColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(statusColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            // Status indicator
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

struct InstructionStep: View {
    let number: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(Color.accentColor)
                )
            
            Text(text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
    }
}

#Preview {
    NavigationView {
        SeniorFriendlyEquipmentDetailView(equipment: PreventiveEquipment(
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
