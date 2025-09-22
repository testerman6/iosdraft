import SwiftUI
import SwiftData

struct EquipmentListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var equipment: [PreventiveEquipment]
    @State private var searchText = ""
    @State private var selectedCategory: PreventiveEquipmentCategory?
    @State private var showingBarcodeScanner = false
    @State private var showingAddEquipment = false
    @State private var scannedCode = ""
    
    var filteredEquipment: [PreventiveEquipment] {
        var filtered = equipment
        
        if !searchText.isEmpty {
            filtered = filtered.filter { equipment in
                equipment.name.localizedCaseInsensitiveContains(searchText) ||
                equipment.equipmentId.localizedCaseInsensitiveContains(searchText) ||
                equipment.location.localizedCaseInsensitiveContains(searchText) ||
                equipment.manufacturer.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        return filtered.sorted { $0.name < $1.name }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Text("YOUR EQUIPMENT")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Tap equipment to see details")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.top, 20)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.green, Color.green.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                // Search Bar
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                            .font(.title2)
                        
                        TextField("Search equipment...", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                            .font(.title3)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemGray6))
                    )
                    .padding(.horizontal, 20)
                    
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryFilterButton(
                                title: "All Equipment",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(PreventiveEquipmentCategory.allCases, id: \.self) { category in
                                CategoryFilterButton(
                                    title: category.rawValue,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.top, 20)
                .background(Color(.systemBackground))
                
                // Equipment List
                if filteredEquipment.isEmpty {
                    EmptyEquipmentView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredEquipment, id: \.id) { equipment in
                                NavigationLink(destination: SeniorFriendlyEquipmentDetailView(equipment: equipment)) {
                                    SimpleEquipmentCard(equipment: equipment)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
            .overlay(
                // Action Buttons
                VStack {
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            Button(action: { showingBarcodeScanner = true }) {
                                Image(systemName: "qrcode.viewfinder")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(width: 56, height: 56)
                                    .background(
                                        Circle()
                                            .fill(Color.orange)
                                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                                    )
                            }
                            
                            Button(action: { showingAddEquipment = true }) {
                                Image(systemName: "plus")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(width: 56, height: 56)
                                    .background(
                                        Circle()
                                            .fill(Color.blue)
                                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                                    )
                            }
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 20)
                    }
                    Spacer()
                }
            )
            .sheet(isPresented: $showingBarcodeScanner) {
                BarcodeScannerView(scannedCode: $scannedCode, isPresented: $showingBarcodeScanner)
                    .onDisappear {
                        if !scannedCode.isEmpty {
                            // Handle scanned barcode
                            handleScannedBarcode(scannedCode)
                        }
                    }
            }
            .sheet(isPresented: $showingAddEquipment) {
                AddEquipmentView()
            }
        }
    }
    
    private func handleScannedBarcode(_ code: String) {
        // Find equipment by barcode or QR code
        if let foundEquipment = equipment.first(where: { $0.barcode == code || $0.qrCode == code }) {
            // Navigate to equipment detail
            // This would require navigation state management
        } else {
            // Show alert for unknown barcode
            // This would require alert state management
        }
    }
}

// MARK: - Equipment Row View
struct EquipmentRowView: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        HStack(spacing: 16) {
            // Equipment Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(equipment.category.color.opacity(0.1))
                    .frame(width: 50, height: 50)
                
                Image(systemName: equipment.category.icon)
                    .font(.title2)
                    .foregroundColor(equipment.category.color)
            }
            
            // Equipment Info
            VStack(alignment: .leading, spacing: 4) {
                Text(equipment.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(equipment.equipmentId)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text(equipment.location)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if !equipment.room.isEmpty {
                        Text("• \(equipment.room)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Status Indicators
            VStack(alignment: .trailing, spacing: 4) {
                if let nextService = equipment.nextServiceDate {
                    let daysUntilService = Calendar.current.dateComponents([.day], from: Date(), to: nextService).day ?? 0
                    
                    if daysUntilService < 0 {
                        EquipmentStatusBadge(
                            text: "Overdue",
                            color: .red,
                            icon: "exclamationmark.triangle.fill"
                        )
                    } else if daysUntilService <= 7 {
                        EquipmentStatusBadge(
                            text: "Due Soon",
                            color: .orange,
                            icon: "clock.fill"
                        )
                    } else {
                        EquipmentStatusBadge(
                            text: "\(daysUntilService)d",
                            color: .green,
                            icon: "checkmark.circle.fill"
                        )
                    }
                }
                
                if !equipment.isActive {
                    Text("Inactive")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.gray, in: RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
}

// MARK: - Simple Equipment Card
struct SimpleEquipmentCard: View {
    let equipment: PreventiveEquipment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                // Equipment Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(equipment.category.color.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: equipment.category.icon)
                        .font(.title2)
                        .foregroundColor(equipment.category.color)
                }
                
                // Equipment Info
                VStack(alignment: .leading, spacing: 8) {
                    Text(equipment.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    Text(equipment.equipmentId)
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text(equipment.location)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        if !equipment.room.isEmpty {
                            Text("• \(equipment.room)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Status Indicator
                VStack(spacing: 8) {
                    if let nextService = equipment.nextServiceDate {
                        let daysUntilService = Calendar.current.dateComponents([.day], from: Date(), to: nextService).day ?? 0
                        
                        if daysUntilService < 0 {
                            SimpleStatusBadge(
                                text: "OVERDUE",
                                color: .red,
                                icon: "exclamationmark.triangle.fill"
                            )
                        } else if daysUntilService <= 7 {
                            SimpleStatusBadge(
                                text: "DUE SOON",
                                color: .orange,
                                icon: "clock.fill"
                            )
                        } else {
                            SimpleStatusBadge(
                                text: "\(daysUntilService) DAYS",
                                color: .green,
                                icon: "checkmark.circle.fill"
                            )
                        }
                    }
                    
                    if !equipment.isActive {
                        Text("INACTIVE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.gray, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Simple Status Badge
struct SimpleStatusBadge: View {
    let text: String
    let color: Color
    let icon: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            
            Text(text)
                .font(.caption)
                .fontWeight(.bold)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
        .foregroundColor(color)
    }
}

// MARK: - Category Filter Button
struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.green : Color(.systemGray5))
                )
                .foregroundColor(isSelected ? .white : .primary)
        }
    }
}

// MARK: - Equipment Status Badge
struct EquipmentStatusBadge: View {
    let text: String
    let color: Color
    let icon: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            
            Text(text)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.1))
        )
        .foregroundColor(color)
    }
}

// MARK: - Empty Equipment View
struct EmptyEquipmentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "wrench.and.screwdriver")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Equipment Found")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Add your first piece of equipment to get started with preventive maintenance tracking.")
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
extension PreventiveEquipmentCategory {
    var color: Color {
        switch self {
        case .hvac: return .blue
        case .electrical: return .yellow
        case .plumbing: return .cyan
        case .medical: return .red
        case .kitchen: return .orange
        case .laundry: return .purple
        case .security: return .gray
        case .fireSafety: return .red
        case .emergencyLighting: return .yellow
        case .boiler: return .orange
        case .radiator: return .blue
        case .smokeAlarm: return .red
        case .fireAlarm: return .red
        case .waterSystem: return .blue
        case .other: return .gray
        }
    }
}

#Preview {
    EquipmentListView()
        .modelContainer(for: [PreventiveEquipment.self])
}
