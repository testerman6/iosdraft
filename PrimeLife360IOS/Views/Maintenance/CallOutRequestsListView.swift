//
//  CallOutRequestsListView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import Combine

struct CallOutRequestsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<CallOutRequest> { !$0.isDeleted }) private var callOutRequests: [CallOutRequest]
    @State private var selectedFilter: CallOutStatus? = nil
    @State private var showingNewCallOut = false
    @State private var showingOnCallSchedule = false
    @State private var refreshID = UUID()
    
    private var filteredRequests: [CallOutRequest] {
        if let filter = selectedFilter {
            return callOutRequests.filter { $0.status == filter }
        }
        return callOutRequests
    }
    
    private var urgentRequests: [CallOutRequest] {
        callOutRequests.filter { $0.priority == .urgent || $0.priority == .emergency }
    }
    
    private var activeRequests: [CallOutRequest] {
        callOutRequests.filter { $0.status != .completed && $0.status != .cancelled }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background with subtle gradient
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemGray6).opacity(0.2),
                        Color(.systemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 24) {
                        // Quick Stats Cards
                        quickStatsSection
                        
                        // On-Call Info Section
                        onCallInfoSection
                        
                        // Urgent Requests Alert
                        if !urgentRequests.isEmpty {
                            urgentRequestsSection
                        }
                        
                        // Filter Buttons
                        filterSection
                        
                        // Call Out Requests List
                        callOutRequestsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                }
            }
            .safeAreaInset(edge: .bottom) {
                // Floating action button
                HStack {
                    Spacer()
                    Button(action: {
                        showingNewCallOut = true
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
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
            .sheet(isPresented: $showingNewCallOut) {
                NewCallOutRequestView()
            }
        }
            .navigationViewStyle(StackNavigationViewStyle())
            .onAppear {
                refreshData()
            }
            .refreshable {
                refreshData()
            }
            .onReceive(NotificationCenter.default.publisher(for: .callOutRequestCreated)) { _ in
                // Refresh when a new call out request is created
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    refreshData()
                }
            }
            .id(refreshID)
            .sheet(isPresented: $showingOnCallSchedule) {
                OnCallScheduleView()
            }
    }
    
    // MARK: - Data Refresh
    
    private func refreshData() {
        // Force refresh by updating the refreshID
        refreshID = UUID()
        
        // Also try to refresh the model context
        do {
            try modelContext.save()
        } catch {
            print("⚠️ Failed to save model context during refresh: \(error)")
        }
    }
    
    // MARK: - View Sections
    
    private var onCallInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("On-Call Today")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("View Schedule") {
                    showingOnCallSchedule = true
                }
                .font(.system(.caption, design: .rounded, weight: .medium))
                .foregroundColor(.blue)
            }
            
            if let personOnCall = OnCallService.shared.getPersonOnCallToday(context: modelContext) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(.blue.opacity(0.1))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "person.fill")
                            .font(.system(.title3, weight: .semibold))
                            .foregroundColor(.blue)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(personOnCall)
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text("Maintenance person on call")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "phone.fill")
                        .font(.system(.title3, weight: .medium))
                        .foregroundColor(.green)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.blue.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.blue.opacity(0.2), lineWidth: 1)
                        )
                )
            } else {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(.red.opacity(0.1))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(.title3, weight: .semibold))
                            .foregroundColor(.red)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("No One On Call")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundColor(.red)
                        
                        Text("No maintenance person assigned for today")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.red.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.red.opacity(0.2), lineWidth: 1)
                        )
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var quickStatsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            CallOutStatCard(
                title: "Active Requests",
                value: "\(activeRequests.count)",
                icon: "phone.fill",
                color: .blue
            )
            
            CallOutStatCard(
                title: "Urgent",
                value: "\(urgentRequests.count)",
                icon: "exclamationmark.triangle.fill",
                color: .red
            )
            
            CallOutStatCard(
                title: "Completed",
                value: "\(callOutRequests.filter { $0.status == .completed }.count)",
                icon: "checkmark.circle.fill",
                color: .green
            )
            
            CallOutStatCard(
                title: "Total",
                value: "\(callOutRequests.count)",
                icon: "list.bullet.fill",
                color: .purple
            )
        }
    }
    
    private var urgentRequestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
                Text("Urgent Call Outs")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            ForEach(urgentRequests.prefix(3)) { request in
                UrgentCallOutCard(request: request)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.red.opacity(0.1))
                .stroke(.red.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                FilterButton(
                    title: "All",
                    isSelected: selectedFilter == nil,
                    action: { selectedFilter = nil }
                )
                
                ForEach(CallOutStatus.allCases, id: \.self) { status in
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
    
    private var callOutRequestsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Call Out Requests")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if filteredRequests.isEmpty {
                EmptyCallOutStateView()
            } else {
                ForEach(filteredRequests) { request in
                    NavigationLink(destination: CallOutTrackingView(callOutRequest: request)) {
                        CallOutRequestCard(request: request)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct CallOutStatCard: View {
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

struct UrgentCallOutCard: View {
    let request: CallOutRequest
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(request.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                
                Text("\(request.careHome) - Room \(request.room)")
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

struct CallOutRequestCard: View {
    let request: CallOutRequest
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    
                    Text("\(request.careHome) - Room \(request.room)")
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
                Image(systemName: "phone.fill")
                    .foregroundColor(.red)
                Text("Call Out")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let assignedTo = request.assignedTo {
                    HStack(spacing: 4) {
                        Image(systemName: "person.fill")
                            .font(.system(.caption2, weight: .medium))
                            .foregroundColor(.blue)
                        Text(assignedTo)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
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

struct EmptyCallOutStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "phone.fill")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No Call Out Requests")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("Create your first call out request for emergency maintenance issues")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 40)
    }
}

#Preview {
    CallOutRequestsListView()
        .modelContainer(for: [CallOutRequest.self], inMemory: true)
}
