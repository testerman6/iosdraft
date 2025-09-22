//
//  MaintenanceRequestsListView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import Combine

struct MaintenanceRequestsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<MaintenanceRequest> { !$0.isDeleted }) private var maintenanceRequests: [MaintenanceRequest]
    @State private var searchText = ""
    @State private var selectedFilter: MaintenanceStatus? = nil
    @State private var selectedPriority: MaintenancePriority? = nil
    @State private var selectedCategory: MaintenanceCategory? = nil
    @State private var sortOrder: SortOrder = .newest
    @State private var selectedTab: RequestTab = .active
    @State private var refreshID = UUID()
    
    enum SortOrder: String, CaseIterable {
        case newest = "Newest First"
        case oldest = "Oldest First"
        case priority = "Priority"
        case status = "Status"
    }
    
    enum RequestTab: String, CaseIterable {
        case active = "Active"
        case completed = "Completed"
    }
    
    private var filteredAndSortedRequests: [MaintenanceRequest] {
        var filtered = maintenanceRequests
        
        // Force refresh when refreshID changes
        _ = refreshID
        
        print("🔍 MaintenanceRequestsListView: Total requests: \(maintenanceRequests.count)")
        print("🔍 MaintenanceRequestsListView: Completed requests: \(maintenanceRequests.filter { $0.status == .completed }.count)")
        
        // Tab filter - separate active and completed requests
        switch selectedTab {
        case .active:
            filtered = filtered.filter { $0.status != .completed }
        case .completed:
            filtered = filtered.filter { $0.status == .completed }
        }
        
        print("🔍 MaintenanceRequestsListView: Filtered for \(selectedTab.rawValue): \(filtered.count) requests")
        
        // Search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { request in
                request.title.localizedCaseInsensitiveContains(searchText) ||
                request.requestDescription.localizedCaseInsensitiveContains(searchText) ||
                request.location.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Status filter (only apply if not filtering by tab)
        if let status = selectedFilter {
            filtered = filtered.filter { $0.status == status }
        }
        
        // Priority filter
        if let priority = selectedPriority {
            filtered = filtered.filter { $0.priority == priority }
        }
        
        // Category filter
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Sort
        switch sortOrder {
        case .newest:
            filtered.sort { $0.createdAt > $1.createdAt }
        case .oldest:
            filtered.sort { $0.createdAt < $1.createdAt }
        case .priority:
            filtered.sort { $0.priority.rawValue > $1.priority.rawValue }
        case .status:
            filtered.sort { $0.status.rawValue < $1.status.rawValue }
        }
        
        return filtered
    }
    
    private func formatDuration(from startDate: Date, to endDate: Date) -> String {
        let duration = endDate.timeIntervalSince(startDate)
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Selector
                HStack(spacing: 0) {
                    ForEach(RequestTab.allCases, id: \.self) { tab in
                        Button(action: { selectedTab = tab }) {
                            VStack(spacing: 8) {
                                Text(tab.rawValue)
                                    .font(.system(.headline, design: .rounded, weight: .semibold))
                                    .foregroundColor(selectedTab == tab ? .white : .primary)
                                
                                // Tab indicator
                                Rectangle()
                                    .fill(selectedTab == tab ? .white : .clear)
                                    .frame(height: 3)
                                    .cornerRadius(1.5)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.blue)
                        .padding(.horizontal, 16)
                )
                .padding(.top, 8)
                
                // Search and Filters
                VStack(spacing: 12) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search requests...", text: $searchText)
                            .textFieldStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(.ultraThinMaterial)
                    )
                    
                    // Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(
                                title: "All",
                                isSelected: selectedFilter == nil,
                                action: { selectedFilter = nil }
                            )
                            
                            ForEach(MaintenanceStatus.allCases, id: \.self) { status in
                                FilterChip(
                                    title: status.rawValue,
                                    isSelected: selectedFilter == status,
                                    action: { selectedFilter = status }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Sort and Additional Filters
                    HStack {
                        Menu {
                            ForEach(SortOrder.allCases, id: \.self) { order in
                                Button(order.rawValue) {
                                    sortOrder = order
                                }
                            }
                        } label: {
                            HStack {
                                Text("Sort: \(sortOrder.rawValue)")
                                    .font(.subheadline)
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(.accentColor)
                        }
                        
                        Spacer()
                        
                        Menu {
                            Button("All Priorities") {
                                selectedPriority = nil
                            }
                            ForEach(MaintenancePriority.allCases, id: \.self) { priority in
                                Button(priority.rawValue) {
                                    selectedPriority = priority
                                }
                            }
                        } label: {
                            HStack {
                                Text("Priority")
                                    .font(.subheadline)
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(.accentColor)
                        }
                        
                        Menu {
                            Button("All Categories") {
                                selectedCategory = nil
                            }
                            ForEach(MaintenanceCategory.allCases, id: \.self) { category in
                                Button(category.rawValue) {
                                    selectedCategory = category
                                }
                            }
                        } label: {
                            HStack {
                                Text("Category")
                                    .font(.subheadline)
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(.accentColor)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding()
                .background(.ultraThinMaterial)
                
                // Results Count
                HStack {
                    Text("\(filteredAndSortedRequests.count) \(selectedTab.rawValue.lowercased()) requests")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
                
                // Requests List
                if filteredAndSortedRequests.isEmpty {
                    EmptyStateView(selectedTab: selectedTab)
                } else {
                    List {
                        ForEach(filteredAndSortedRequests) { request in
                            NavigationLink(destination: MaintenanceRequestDetailView(request: request)) {
                                MaintenanceRequestRowView(request: request, selectedTab: selectedTab, formatDuration: formatDuration)
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Maintenance Requests")
            .navigationBarTitleDisplayMode(.large)
            .onReceive(NotificationCenter.default.publisher(for: .maintenanceRequestUpdated)) { notification in
                // Refresh the view when maintenance requests are updated
                print("📢 MaintenanceRequestsListView received maintenanceRequestUpdated notification")
                print("📊 Current completed requests count: \(maintenanceRequests.filter { $0.status == .completed }.count)")
                
                // Force a refresh by updating the refreshID
                DispatchQueue.main.async {
                    refreshID = UUID()
                }
            }
        }
    }
}

// MARK: - Supporting Views


struct MaintenanceRequestRowView: View {
    let request: MaintenanceRequest
    let selectedTab: MaintenanceRequestsListView.RequestTab
    let formatDuration: (Date, Date) -> String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    
                    Text(request.location + (request.roomNumber?.isEmpty == false ? " - Room \(request.roomNumber!)" : ""))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: request.priority.icon)
                            .foregroundColor(request.priority.color)
                        Text(request.priority.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(request.priority.color)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: request.status.icon)
                            .foregroundColor(request.status.color)
                        Text(request.status.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(request.status.color)
                    }
                }
            }
            
            Text(request.requestDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: request.category.icon)
                        .foregroundColor(request.category.color)
                    Text(request.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "person.fill")
                        .foregroundColor(.secondary)
                    Text(request.reportedBy)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if selectedTab == .completed, let completedAt = request.completedAt {
                    Text("Completed \(completedAt, style: .relative)")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    Text(request.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if selectedTab == .completed, let completedAt = request.completedAt {
                HStack {
                    Image(systemName: "clock.fill")
                        .foregroundColor(.green)
                    Text("Duration: \(formatDuration(request.createdAt, completedAt))")
                        .font(.caption)
                        .foregroundColor(.green)
                    Spacer()
                }
            }
            
            if !request.photos.isEmpty {
                HStack {
                    Image(systemName: "photo.fill")
                        .foregroundColor(.accentColor)
                    Text("\(request.photos.count) photo\(request.photos.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundColor(.accentColor)
                    Spacer()
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator, lineWidth: 0.5)
        )
    }
}

struct EmptyStateView: View {
    let selectedTab: MaintenanceRequestsListView.RequestTab
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: selectedTab == .active ? "wrench.and.screwdriver" : "checkmark.circle")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text(selectedTab == .active ? "No Active Requests" : "No Completed Requests")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(selectedTab == .active ? 
                 "All maintenance requests are currently completed" : 
                 "No maintenance requests have been completed yet")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 40)
    }
}

#Preview {
    MaintenanceRequestsListView()
        .modelContainer(for: [MaintenanceRequest.self], inMemory: true)
}
