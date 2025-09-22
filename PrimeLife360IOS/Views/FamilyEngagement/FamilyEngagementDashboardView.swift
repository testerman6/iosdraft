//
//  FamilyEngagementDashboardView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct FamilyEngagementDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var familyMembers: [FamilyMember]
    @Query private var careActivities: [CareActivity]
    @Query private var familyMessages: [FamilyMessage]
    @Query private var virtualVisits: [VirtualVisit]
    @Query private var familyEvents: [FamilyEvent]
    @Query private var familyNotifications: [FamilyNotification]
    
    @State private var selectedTimeframe: TimeframeFilter = .thisWeek
    @State private var showingNewMessage = false
    @State private var showingNewVisit = false
    @State private var showingNewEvent = false
    @State private var showingFamilyPortal = false
    
    private var recentActivities: [CareActivity] {
        careActivities
            .filter { $0.isSharedWithFamily }
            .sorted { $0.performedAt > $1.performedAt }
            .prefix(5)
            .map { $0 }
    }
    
    private var unreadMessages: [FamilyMessage] {
        familyMessages.filter { $0.readAt == nil && !$0.isFromFamily }
    }
    
    private var unreadNotifications: [FamilyNotification] {
        familyNotifications.filter { !$0.isRead }
    }
    
    private var upcomingVisits: [VirtualVisit] {
        virtualVisits
            .filter { $0.status == .scheduled && $0.scheduledDate > Date() }
            .sorted { $0.scheduledDate < $1.scheduledDate }
    }
    
    private var upcomingEvents: [FamilyEvent] {
        familyEvents
            .filter { $0.eventDate > Date() }
            .sorted { $0.eventDate < $1.eventDate }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Quick Stats
                    quickStatsSection
                    
                    // Family Portal Access
                    familyPortalSection
                    
                    // Recent Activities
                    recentActivitiesSection
                    
                    // Messages & Notifications
                    messagesSection
                    
                    // Upcoming Visits
                    upcomingVisitsSection
                    
                    // Upcoming Events
                    upcomingEventsSection
                }
                .padding()
            }
            .navigationTitle("Family Engagement")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("New Message") {
                            showingNewMessage = true
                        }
                        
                        Button("Schedule Visit") {
                            showingNewVisit = true
                        }
                        
                        Button("Create Event") {
                            showingNewEvent = true
                        }
                        
                        Button("Family Portal") {
                            showingFamilyPortal = true
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color.accentColor)
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewMessage) {
            NewFamilyMessageView()
        }
        .sheet(isPresented: $showingNewVisit) {
            NewVirtualVisitView()
        }
        .sheet(isPresented: $showingNewEvent) {
            NewFamilyEventView()
        }
        .sheet(isPresented: $showingFamilyPortal) {
            FamilyPortalView()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Family Engagement")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Connect families with their loved ones")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Picker("Timeframe", selection: $selectedTimeframe) {
                    ForEach(TimeframeFilter.allCases, id: \.self) { timeframe in
                        Text(timeframe.rawValue).tag(timeframe)
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "Active Families",
                value: "\(familyMembers.filter { $0.isActive }.count)",
                icon: "person.2.fill",
                color: .blue
            )
            
            StatCard(
                title: "Unread Messages",
                value: "\(unreadMessages.count)",
                icon: "message.fill",
                color: .orange
            )
            
            StatCard(
                title: "Upcoming Visits",
                value: "\(upcomingVisits.count)",
                icon: "video.fill",
                color: .green
            )
            
            StatCard(
                title: "Recent Activities",
                value: "\(recentActivities.count)",
                icon: "heart.fill",
                color: .red
            )
        }
    }
    
    // MARK: - Family Portal Section
    private var familyPortalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Family Portal")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Access Portal") {
                    showingFamilyPortal = true
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            Text("Provide families with secure access to real-time updates, photos, and communication tools.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 16) {
                PortalFeatureCard(
                    icon: "heart.fill",
                    title: "Care Updates",
                    description: "Real-time care activities"
                )
                
                PortalFeatureCard(
                    icon: "camera.fill",
                    title: "Photo Sharing",
                    description: "Daily photos and moments"
                )
                
                PortalFeatureCard(
                    icon: "message.fill",
                    title: "Messaging",
                    description: "Direct communication"
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Recent Activities Section
    private var recentActivitiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Care Activities")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    CareActivitiesListView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if recentActivities.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(recentActivities.prefix(3)) { activity in
                        CareActivityCard(activity: activity)
                    }
                }
            }
        }
    }
    
    // MARK: - Messages Section
    private var messagesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Messages & Notifications")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    FamilyMessagesListView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if unreadMessages.isEmpty && unreadNotifications.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(unreadMessages.prefix(3)) { message in
                        FamilyMessageCard(message: message)
                    }
                    
                    ForEach(unreadNotifications.prefix(3)) { notification in
                        FamilyNotificationCard(notification: notification)
                    }
                }
            }
        }
    }
    
    // MARK: - Upcoming Visits Section
    private var upcomingVisitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Upcoming Virtual Visits")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    VirtualVisitsListView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if upcomingVisits.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(upcomingVisits.prefix(3)) { visit in
                        VirtualVisitCard(visit: visit)
                    }
                }
            }
        }
    }
    
    // MARK: - Upcoming Events Section
    private var upcomingEventsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Upcoming Events")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    FamilyEventsListView()
                }
                .font(.caption)
                .foregroundColor(.accentColor)
            }
            
            if upcomingEvents.isEmpty {
                EmptyStateView(selectedTab: .active)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(upcomingEvents.prefix(3)) { event in
                        FamilyEventCard(event: event)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct PortalFeatureCard: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
            
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
            
            Text(description)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

struct CareActivityCard: View {
    let activity: CareActivity
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activityTypeIcon(activity.activityType))
                .font(.title2)
                .foregroundColor(activityTypeColor(activity.activityType))
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(activity.activityDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(activity.performedAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(activity.performedBy)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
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

struct FamilyMessageCard: View {
    let message: FamilyMessage
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "message.fill")
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(message.senderName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(message.messageContent)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(message.sentAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if message.isUrgent {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct FamilyNotificationCard: View {
    let notification: FamilyNotification
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bell.fill")
                .font(.title2)
                .foregroundColor(notificationPriorityColor(notification.priority))
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(notification.message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(notification.sentAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if notification.actionRequired {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func notificationPriorityColor(_ priority: NotificationPriority) -> Color {
        switch priority {
        case .low: return .gray
        case .normal: return .blue
        case .high: return .orange
        case .urgent: return .red
        }
    }
}

struct VirtualVisitCard: View {
    let visit: VirtualVisit
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "video.fill")
                .font(.title2)
                .foregroundColor(.green)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Virtual Visit")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(visit.platform.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(visit.scheduledDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(visit.duration) min")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct FamilyEventCard: View {
    let event: FamilyEvent
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar.fill")
                .font(.title2)
                .foregroundColor(.purple)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(event.location)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(event.eventDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(event.currentAttendees) attending")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

#Preview {
    FamilyEngagementDashboardView()
        .modelContainer(for: [FamilyMember.self, FamilyMessage.self, FamilyNotification.self, CareActivity.self, VirtualVisit.self, FamilyEvent.self], inMemory: true)
}
