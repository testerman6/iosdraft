//
//  FamilyPortalView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct FamilyPortalView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Query private var careActivities: [CareActivity]
    @Query private var familyMessages: [FamilyMessage]
    @Query private var familyNotifications: [FamilyNotification]
    @Query private var virtualVisits: [VirtualVisit]
    @Query private var familyEvents: [FamilyEvent]
    
    @State private var selectedTab = 0
    @State private var showingNewMessage = false
    @State private var showingFeedback = false
    
    private var recentActivities: [CareActivity] {
        careActivities
            .filter { $0.isSharedWithFamily }
            .sorted { $0.performedAt > $1.performedAt }
    }
    
    private var unreadMessages: [FamilyMessage] {
        familyMessages.filter { $0.readAt == nil && !$0.isFromFamily }
    }
    
    private var upcomingVisits: [VirtualVisit] {
        virtualVisits
            .filter { $0.status == .scheduled && $0.scheduledDate > Date() }
            .sorted { $0.scheduledDate < $1.scheduledDate }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerSection
                
                // Tab Selection
                tabSelectionSection
                
                // Content
                TabView(selection: $selectedTab) {
                    // Dashboard Tab
                    dashboardTab
                        .tag(0)
                    
                    // Activities Tab
                    activitiesTab
                        .tag(1)
                    
                    // Messages Tab
                    messagesTab
                        .tag(2)
                    
                    // Visits Tab
                    visitsTab
                        .tag(3)
                    
                    // Events Tab
                    eventsTab
                        .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Send Message") {
                            showingNewMessage = true
                        }
                        
                        Button("Schedule Visit") {
                            // Navigate to visit scheduling
                        }
                        
                        Button("Leave Feedback") {
                            showingFeedback = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewMessage) {
            NewFamilyMessageView()
        }
        .sheet(isPresented: $showingFeedback) {
            FamilyFeedbackView()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Family Portal")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Stay connected with your loved one")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Notification Badge
                if !unreadMessages.isEmpty {
                    ZStack {
                        Circle()
                            .fill(.red)
                            .frame(width: 20, height: 20)
                        
                        Text("\(unreadMessages.count)")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                }
            }
            
            // Quick Stats
            HStack(spacing: 20) {
                QuickStatItem(
                    icon: "heart.fill",
                    title: "Activities",
                    value: "\(recentActivities.count)",
                    color: .red
                )
                
                QuickStatItem(
                    icon: "message.fill",
                    title: "Messages",
                    value: "\(unreadMessages.count)",
                    color: .blue
                )
                
                QuickStatItem(
                    icon: "video.fill",
                    title: "Visits",
                    value: "\(upcomingVisits.count)",
                    color: .green
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }
    
    // MARK: - Tab Selection Section
    private var tabSelectionSection: some View {
        HStack(spacing: 0) {
            TabButton(title: "Dashboard", isSelected: selectedTab == 0) {
                selectedTab = 0
            }
            
            TabButton(title: "Activities", isSelected: selectedTab == 1) {
                selectedTab = 1
            }
            
            TabButton(title: "Messages", isSelected: selectedTab == 2) {
                selectedTab = 2
            }
            
            TabButton(title: "Visits", isSelected: selectedTab == 3) {
                selectedTab = 3
            }
            
            TabButton(title: "Events", isSelected: selectedTab == 4) {
                selectedTab = 4
            }
        }
        .padding(.horizontal)
        .background(Color(.systemBackground))
    }
    
    // MARK: - Dashboard Tab
    private var dashboardTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Recent Activity Summary
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Activity")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if recentActivities.isEmpty {
                        EmptyStateView(selectedTab: .active)
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(recentActivities.prefix(3)) { activity in
                                PortalActivityCard(activity: activity)
                            }
                        }
                    }
                }
                
                // Upcoming Visits
                VStack(alignment: .leading, spacing: 12) {
                    Text("Upcoming Visits")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if upcomingVisits.isEmpty {
                        EmptyStateView(selectedTab: .active)
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(upcomingVisits.prefix(2)) { visit in
                                PortalVisitCard(visit: visit)
                            }
                        }
                    }
                }
                
                // Quick Actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Actions")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        FamilyQuickActionCard(
                            icon: "message.fill",
                            title: "Send Message",
                            color: .blue
                        ) {
                            showingNewMessage = true
                        }
                        
                        FamilyQuickActionCard(
                            icon: "video.fill",
                            title: "Schedule Visit",
                            color: .green
                        ) {
                            // Navigate to visit scheduling
                        }
                        
                        FamilyQuickActionCard(
                            icon: "star.fill",
                            title: "Leave Feedback",
                            color: .orange
                        ) {
                            showingFeedback = true
                        }
                        
                        FamilyQuickActionCard(
                            icon: "phone.fill",
                            title: "Call Home",
                            color: .purple
                        ) {
                            // Make phone call
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Activities Tab
    private var activitiesTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                if recentActivities.isEmpty {
                    EmptyStateView(selectedTab: .active)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(recentActivities) { activity in
                            PortalActivityCard(activity: activity)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Messages Tab
    private var messagesTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                if familyMessages.isEmpty {
                    EmptyStateView(selectedTab: .active)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(familyMessages.sorted { $0.sentAt > $1.sentAt }) { message in
                            PortalMessageCard(message: message)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Visits Tab
    private var visitsTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                if virtualVisits.isEmpty {
                    EmptyStateView(selectedTab: .active)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(virtualVisits.sorted { $0.scheduledDate > $1.scheduledDate }) { visit in
                            PortalVisitCard(visit: visit)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Events Tab
    private var eventsTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                if familyEvents.isEmpty {
                    EmptyStateView(selectedTab: .active)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(familyEvents.sorted { $0.eventDate > $1.eventDate }) { event in
                            PortalEventCard(event: event)
                        }
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Supporting Views

struct QuickStatItem: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? .accentColor : .secondary)
                
                Rectangle()
                    .fill(isSelected ? Color.accentColor : Color.clear)
                    .frame(height: 2)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct FamilyQuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PortalActivityCard: View {
    let activity: CareActivity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: activityTypeIcon(activity.activityType))
                    .font(.title2)
                    .foregroundColor(activityTypeColor(activity.activityType))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(activity.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(activity.activityType.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text(activity.performedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if !activity.activityDescription.isEmpty {
                Text(activity.activityDescription)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if !activity.notes.isEmpty {
                Text(activity.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
            
            HStack {
                Text("Performed by \(activity.performedBy)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if activity.duration > 0 {
                    Text("\(activity.duration) min")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if !activity.photos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(activity.photos) { photo in
                            Image(uiImage: UIImage(data: photo.imageData) ?? UIImage(systemName: "photo")!)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func activityTypeIcon(_ type: CareActivityType) -> String {
        switch type {
        case .meal: return "fork.knife"
        case .medication: return "pills.fill"
        case .personalCare: return "person.fill"
        case .socialActivity: return "person.2.fill"
        case .exercise: return "figure.walk"
        case .medicalCheck: return "stethoscope"
        case .therapy: return "heart.fill"
        case .other: return "circle.fill"
        }
    }
    
    private func activityTypeColor(_ type: CareActivityType) -> Color {
        switch type {
        case .meal: return .orange
        case .medication: return .red
        case .personalCare: return .blue
        case .socialActivity: return .green
        case .exercise: return .purple
        case .medicalCheck: return .red
        case .therapy: return .pink
        case .other: return .gray
        }
    }
}

struct PortalMessageCard: View {
    let message: FamilyMessage
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: message.isFromFamily ? "person.fill" : "person.2.fill")
                    .font(.title2)
                    .foregroundColor(message.isFromFamily ? .blue : .green)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(message.senderName)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(message.messageType.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(message.sentAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if message.isUrgent {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            Text(message.messageContent)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if !message.attachments.isEmpty {
                HStack {
                    Image(systemName: "paperclip")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(message.attachments.count) attachment(s)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct PortalVisitCard: View {
    let visit: VirtualVisit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "video.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Virtual Visit")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(visit.platform.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(visit.scheduledDate.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(visit.duration) min")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if !visit.notes.isEmpty {
                Text(visit.notes)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                VirtualVisitStatusBadge(status: visit.status)
                
                Spacer()
                
                if visit.status == .scheduled {
                    Button("Join Visit") {
                        // Join video call
                    }
                    .font(.caption)
                    .foregroundColor(.accentColor)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct PortalEventCard: View {
    let event: FamilyEvent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar.fill")
                    .font(.title2)
                    .foregroundColor(.purple)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(event.eventType.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(event.eventDate.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(event.location)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if !event.activityDescription.isEmpty {
                Text(event.activityDescription)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text("\(event.currentAttendees) attending")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("RSVP") {
                    // RSVP to event
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct VirtualVisitStatusBadge: View {
    let status: VirtualVisitStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor)
            .cornerRadius(8)
    }
    
    private var statusColor: Color {
        switch status {
        case .scheduled: return .blue
        case .inProgress: return .orange
        case .completed: return .green
        case .cancelled: return .red
        case .rescheduled: return .purple
        }
    }
}

#Preview {
    FamilyPortalView()
        .modelContainer(for: [FamilyMember.self, FamilyMessage.self, FamilyNotification.self, CareActivity.self, VirtualVisit.self, FamilyEvent.self], inMemory: true)
}
