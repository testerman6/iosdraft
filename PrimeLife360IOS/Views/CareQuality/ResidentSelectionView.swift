import SwiftUI
import SwiftData

struct ResidentSelectionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var residents: [Resident]
    
    @State private var searchText = ""
    @State private var selectedCareLevel: CareLevel?
    
    let onResidentSelected: (Resident) -> Void
    
    var filteredResidents: [Resident] {
        var filtered = residents.filter { $0.isActive }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { resident in
                resident.fullName.localizedCaseInsensitiveContains(searchText) ||
                resident.roomNumber.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if let careLevel = selectedCareLevel {
            filtered = filtered.filter { $0.careLevel == careLevel }
        }
        
        return filtered.sorted { $0.lastName < $1.lastName }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Section
                searchAndFilterSection
                
                // Residents List
                residentsListSection
            }
            .navigationTitle("Select Resident")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Search and Filter Section
    private var searchAndFilterSection: some View {
        VStack(spacing: 16) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search residents or room number", text: $searchText)
                    .textFieldStyle(.plain)
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.regularMaterial)
            )
            
            // Care Level Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterChip(
                        title: "All",
                        isSelected: selectedCareLevel == nil,
                        action: { selectedCareLevel = nil }
                    )
                    
                    ForEach(CareLevel.allCases, id: \.self) { level in
                        FilterChip(
                            title: level.rawValue,
                            isSelected: selectedCareLevel == level,
                            action: { selectedCareLevel = level }
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
    }
    
    // MARK: - Residents List Section
    private var residentsListSection: some View {
        Group {
            if filteredResidents.isEmpty {
                emptyStateView
            } else {
                List {
                    ForEach(filteredResidents, id: \.id) { resident in
                        ResidentCard(resident: resident) {
                            onResidentSelected(resident)
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
            }
        }
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.2.slash")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Residents Found")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Try adjusting your search or filter criteria")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 40)
    }
}

// MARK: - Supporting Views


struct ResidentCard: View {
    let resident: Resident
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Profile Image or Initials
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    if let imageData = resident.profileImageData,
                       let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    } else {
                        Text(resident.initials)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.accentColor)
                    }
                }
                
                // Resident Information
                VStack(alignment: .leading, spacing: 4) {
                    Text(resident.fullName)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 8) {
                        Label(resident.roomNumber, systemImage: "door.left.hand.open")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("\(resident.age) years")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack(spacing: 8) {
                        CareLevelBadge(level: resident.careLevel)
                        
                        MobilityBadge(status: resident.mobilityStatus)
                    }
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.regularMaterial)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(.plain)
    }
}

struct CareLevelBadge: View {
    let level: CareLevel
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: level.icon)
                .font(.caption2)
            
            Text(level.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(level.color).opacity(0.8))
        )
    }
}

struct MobilityBadge: View {
    let status: MobilityStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.caption2)
            
            Text(status.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(status.color).opacity(0.8))
        )
    }
}

#Preview {
    ResidentSelectionView { resident in
        print("Selected: \(resident.fullName)")
    }
    .modelContainer(for: [Resident.self])
}
