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
                // Search and Filter Bar
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search equipment...", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                    
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryFilterButton(
                                title: "All",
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
                        .padding(.horizontal)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .background(Color(.systemBackground))
                
                // Equipment List
                if filteredEquipment.isEmpty {
                    EmptyEquipmentView()
                } else {
                    List {
                        ForEach(filteredEquipment, id: \.id) { equipment in
                            NavigationLink(destination: EquipmentDetailView(equipment: equipment)) {
                                EquipmentRowView(equipment: equipment)
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Equipment")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showingBarcodeScanner = true }) {
                            Label("Scan Barcode", systemImage: "qrcode.viewfinder")
                        }
                        
                        Button(action: { showingAddEquipment = true }) {
                            Label("Add Equipment", systemImage: "plus")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                }
            }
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

// MARK: - Category Filter Button
struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color.accentColor : Color(.systemGray5))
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
