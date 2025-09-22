//
//  NotificationsView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI
import SwiftData

struct NotificationsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AppNotification.createdAt, order: .reverse) private var notifications: [AppNotification]
    @State private var selectedFilter: NotificationFilter = .all
    @State private var showingSettings = false
    
    var filteredNotifications: [AppNotification] {
        switch selectedFilter {
        case .all:
            return notifications
        case .unread:
            return notifications.filter { !$0.isRead }
        case .maintenance:
            return notifications.filter { $0.type == .maintenance }
        case .incidents:
            return notifications.filter { $0.type == .incident }
        case .carePlans:
            return notifications.filter { $0.type == .carePlan }
        case .familyMessages:
            return notifications.filter { $0.type == .familyMessage }
        }
    }
    
    var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with filter tabs
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Notifications")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            if unreadCount > 0 {
                                Text("\(unreadCount) unread")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Button(action: { showingSettings = true }) {
                            Image(systemName: "gearshape")
                                .font(.title2)
                                .foregroundColor(.primary)
                                .frame(width: 44, height: 44)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    
                    // Filter tabs
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(NotificationFilter.allCases, id: \.self) { filter in
                                FilterTab(
                                    filter: filter,
                                    isSelected: selectedFilter == filter,
                                    count: getCount(for: filter)
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedFilter = filter
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 0))
                
                // Notifications list
                if filteredNotifications.isEmpty {
                    EmptyNotificationsView(filter: selectedFilter)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredNotifications) { notification in
                                NotificationCard(notification: notification) {
                                    markAsRead(notification)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                    }
                }
            }
            .navigationBarHidden(true)
            .background(Color(.systemGroupedBackground))
        }
        .sheet(isPresented: $showingSettings) {
            NotificationSettingsView()
        }
        .onAppear {
            // Create sample notifications if none exist
            NotificationService.shared.createSampleNotifications(context: modelContext)
            // Mark all notifications as read when view appears
            markAllAsRead()
        }
    }
    
    private func markAsRead(_ notification: AppNotification) {
        if !notification.isRead {
            notification.isRead = true
            notification.readAt = Date()
            // Note: Notifications are typically local-only for performance
            // Firebase sync for notifications would be handled separately
        }
    }
    
    private func markAllAsRead() {
        let unreadNotifications = notifications.filter { !$0.isRead }
        for notification in unreadNotifications {
            notification.isRead = true
            notification.readAt = Date()
        }
        try? modelContext.save()
    }
    
    private func getCount(for filter: NotificationFilter) -> Int {
        switch filter {
        case .all:
            return notifications.count
        case .unread:
            return notifications.filter { !$0.isRead }.count
        case .maintenance:
            return notifications.filter { $0.type == .maintenance }.count
        case .incidents:
            return notifications.filter { $0.type == .incident }.count
        case .carePlans:
            return notifications.filter { $0.type == .carePlan }.count
        case .familyMessages:
            return notifications.filter { $0.type == .familyMessage }.count
        }
    }
}

// MARK: - Filter Tab
struct FilterTab: View {
    let filter: NotificationFilter
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(filter.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if count > 0 {
                    Text("\(count)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(minWidth: 20, minHeight: 20)
                        .background(.blue, in: Circle())
                }
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                isSelected ? .blue : .gray.opacity(0.1),
                in: RoundedRectangle(cornerRadius: 20)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Notification Card
struct NotificationCard: View {
    let notification: AppNotification
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(notification.type.color).opacity(0.1))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: notification.type.icon)
                        .font(.title3)
                        .foregroundColor(Color(notification.type.color))
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(notification.title)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        if !notification.isRead {
                            Circle()
                                .fill(.blue)
                                .frame(width: 8, height: 8)
                        }
                    }
                    
                    Text(notification.message)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack {
                        Text(notification.createdAt, style: .relative)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        if notification.actionRequired {
                            HStack(spacing: 4) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .font(.caption)
                                Text("Action Required")
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.orange)
                        }
                    }
                }
            }
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(notification.isRead ? Color.clear : Color.blue.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Empty State
struct EmptyNotificationsView: View {
    let filter: NotificationFilter
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "bell.slash")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No \(filter.title.lowercased()) notifications")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("You're all caught up! New notifications will appear here.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding(.horizontal, 40)
    }
}

// MARK: - Notification Filter
enum NotificationFilter: String, CaseIterable {
    case all = "All"
    case unread = "Unread"
    case maintenance = "Maintenance"
    case incidents = "Incidents"
    case carePlans = "Care Plans"
    case familyMessages = "Family"
    
    var title: String {
        return self.rawValue
    }
}

// MARK: - Notification Settings View
struct NotificationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var settings = NotificationSettings()
    
    var body: some View {
        NavigationView {
            Form {
                Section("General") {
                    Toggle("Push Notifications", isOn: $settings.pushNotifications)
                    Toggle("Email Notifications", isOn: $settings.emailNotifications)
                    Toggle("SMS Notifications", isOn: $settings.smsNotifications)
                }
                
                Section("Alert Types") {
                    Toggle("Maintenance Alerts", isOn: $settings.maintenanceAlerts)
                    Toggle("Incident Alerts", isOn: $settings.incidentAlerts)
                    Toggle("Care Plan Updates", isOn: $settings.carePlanUpdates)
                    Toggle("Family Messages", isOn: $settings.familyMessages)
                    Toggle("System Updates", isOn: $settings.systemUpdates)
                }
                
                Section("Quiet Hours") {
                    Toggle("Enable Quiet Hours", isOn: $settings.quietHours)
                    
                    if settings.quietHours {
                        HStack {
                            Text("From")
                            Spacer()
                            Text(settings.quietStartTime)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("To")
                            Spacer()
                            Text(settings.quietEndTime)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Notification Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NotificationsView()
        .modelContainer(for: [AppNotification.self], inMemory: true)
}
