//
//  MaintenanceDashboardView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct MaintenanceDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<MaintenanceRequest> { !$0.isDeleted }) private var maintenanceRequests: [MaintenanceRequest]
    @Query(filter: #Predicate<CallOutRequest> { !$0.isDeleted }) private var callOutRequests: [CallOutRequest]
    @Query private var equipment: [Equipment]
    @State private var showingNewRequest = false
    @State private var showingCallOutRequest = false
    @State private var selectedFilter: MaintenanceStatus? = nil
    
    private var filteredRequests: [MaintenanceRequest] {
        if let filter = selectedFilter {
            return maintenanceRequests.filter { $0.status == filter }
        }
        return maintenanceRequests
    }
    
    private var urgentRequests: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.priority == .urgent || $0.priority == .emergency }
    }
    
    private var openRequests: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .open }
    }
    
    private var inProgressRequests: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .inProgress }
    }
    
    private var activeCallOuts: [CallOutRequest] {
        callOutRequests.filter { $0.status != .completed && $0.status != .cancelled }
    }
    
    private var urgentCallOuts: [CallOutRequest] {
        callOutRequests.filter { $0.priority == .urgent || $0.priority == .emergency }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Quick Stats Cards
                    quickStatsSection
                    
                    // Urgent Requests Alert
                    if !urgentRequests.isEmpty {
                        urgentRequestsSection
                    }
                    
                    // Active Call Outs Alert
                    if !activeCallOuts.isEmpty {
                        activeCallOutsSection
                    }
                    
                    // Filter Buttons
                    filterSection
                    
                    // Recent Requests
                    recentRequestsSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 20)
            }
            .safeAreaInset(edge: .bottom) {
                // Floating action buttons
                HStack(spacing: 16) {
                    Spacer()
                    
                    // Call Out Button
                    Button(action: {
                        showingCallOutRequest = true
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: "phone.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                            Text("Call Out")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        .frame(width: 60, height: 60)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.red, .red.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .red.opacity(0.3), radius: 4, x: 0, y: 2)
                        )
                    }
                    
                    // New Request Button
                    Button(action: {
                        showingNewRequest = true
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                            Text("New")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        .frame(width: 60, height: 60)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.accentColor, Color.accentColor.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: Color.accentColor.opacity(0.3), radius: 4, x: 0, y: 2)
                        )
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .sheet(isPresented: $showingNewRequest) {
                NewMaintenanceRequestView()
            }
            .sheet(isPresented: $showingCallOutRequest) {
                NewCallOutRequestView()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "Open Requests",
                value: "\(openRequests.count)",
                icon: "circle.fill",
                color: .blue
            )
            
            StatCard(
                title: "In Progress",
                value: "\(inProgressRequests.count)",
                icon: "clock.fill",
                color: .orange
            )
            
            StatCard(
                title: "Urgent",
                value: "\(urgentRequests.count)",
                icon: "exclamationmark.triangle.fill",
                color: .red
            )
            
            StatCard(
                title: "Equipment",
                value: "\(equipment.count)",
                icon: "wrench.and.screwdriver.fill",
                color: .purple
            )
        }
    }
    
    // MARK: - Urgent Requests Section
    private var urgentRequestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
                Text("Urgent Requests")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            ForEach(urgentRequests.prefix(3)) { request in
                UrgentRequestCard(request: request)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.red.opacity(0.1))
                .stroke(.red.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Active Call Outs Section
    private var activeCallOutsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "phone.fill")
                    .foregroundColor(.red)
                Text("Active Call Outs")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            ForEach(activeCallOuts.prefix(3)) { callOut in
                ActiveCallOutCard(callOut: callOut)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.red.opacity(0.1))
                .stroke(.red.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Filter Section
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                FilterButton(
                    title: "All",
                    isSelected: selectedFilter == nil,
                    action: { selectedFilter = nil }
                )
                
                ForEach(MaintenanceStatus.allCases, id: \.self) { status in
                    FilterButton(
                        title: status.rawValue,
                        isSelected: selectedFilter == status,
                        action: { selectedFilter = status }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Recent Requests Section
    private var recentRequestsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Requests")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                HStack(spacing: 16) {
                    NavigationLink("View All") {
                        MaintenanceRequestsListView()
                    }
                    
                    NavigationLink("Call Outs") {
                        CallOutRequestsListView()
                    }
                }
                .font(.subheadline)
                .foregroundColor(.accentColor)
            }
            
            if filteredRequests.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                ForEach(filteredRequests.prefix(5)) { request in
                    NavigationLink(destination: MaintenanceRequestDetailView(request: request)) {
                        MaintenanceRequestCard(request: request)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

struct UrgentRequestCard: View {
    let request: MaintenanceRequest
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(request.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                
                Text(request.location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(request.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack {
                Image(systemName: request.priority.icon)
                    .foregroundColor(request.priority.color)
                    .font(.title2)
                
                Text(request.priority.rawValue)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(request.priority.color)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.background)
                .stroke(.red.opacity(0.3), lineWidth: 1)
        )
    }
}

struct ActiveCallOutCard: View {
    let callOut: CallOutRequest
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(callOut.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                
                Text("\(callOut.careHome) - Room \(callOut.room)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(callOut.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack {
                Image(systemName: callOut.status.icon)
                    .foregroundColor(callOut.status.color)
                    .font(.title2)
                
                Text(callOut.status.rawValue)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(callOut.status.color)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.background)
                .stroke(.red.opacity(0.3), lineWidth: 1)
        )
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.accentColor : .clear)
                        .stroke(Color.accentColor, lineWidth: 1)
                )
                .foregroundColor(isSelected ? .white : Color.accentColor)
        }
    }
}

struct MaintenanceRequestCard: View {
    let request: MaintenanceRequest
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    
                    Text(request.location)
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
            
            HStack {
                Image(systemName: request.category.icon)
                    .foregroundColor(request.category.color)
                Text(request.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(request.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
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


#Preview {
    MaintenanceDashboardView()
        .modelContainer(for: [MaintenanceRequest.self, Equipment.self], inMemory: true)
}
