//
//  NotificationService.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import SwiftData
import UserNotifications
import FirebaseFirestore
import FirebaseMessaging
import FirebaseAuth

class NotificationService {
    static let shared = NotificationService()
    
    private let db = Firestore.firestore()
    private let adminEmail = "b@b.com"
    
    private init() {}
    
    func createSampleNotifications(context: ModelContext) {
        // Check if notifications already exist
        let descriptor = FetchDescriptor<AppNotification>()
        let existingNotifications = try? context.fetch(descriptor)
        
        if existingNotifications?.isEmpty == true {
            let sampleNotifications = [
                AppNotification(
                    title: "Maintenance Request Completed",
                    message: "HVAC repair in Room 205 has been completed successfully.",
                    type: AppNotificationType.maintenance,
                    priority: NotificationPriority.normal,
                    actionRequired: false,
                    relatedEntityId: "REQ001",
                    relatedEntityType: "MaintenanceRequest"
                ),
                AppNotification(
                    title: "New Incident Report",
                    message: "Minor fall incident reported in the dining hall. Immediate attention required.",
                    type: AppNotificationType.incident,
                    priority: NotificationPriority.high,
                    actionRequired: true,
                    relatedEntityId: "INC001",
                    relatedEntityType: "IncidentReport"
                ),
                AppNotification(
                    title: "Care Plan Review Due",
                    message: "Mrs. Johnson's care plan review is scheduled for tomorrow at 2:00 PM.",
                    type: AppNotificationType.carePlan,
                    priority: NotificationPriority.normal,
                    actionRequired: true,
                    relatedEntityId: "CP001",
                    relatedEntityType: "CarePlan"
                ),
                AppNotification(
                    title: "Family Message Received",
                    message: "New message from Sarah Williams regarding her mother's medication.",
                    type: AppNotificationType.familyMessage,
                    priority: NotificationPriority.normal,
                    actionRequired: false,
                    relatedEntityId: "MSG001",
                    relatedEntityType: "FamilyMessage"
                ),
                AppNotification(
                    title: "System Update Available",
                    message: "A new version of PrimeLife 360 is available for download.",
                    type: AppNotificationType.system,
                    priority: NotificationPriority.low,
                    actionRequired: false
                ),
                AppNotification(
                    title: "Preventive Maintenance Due",
                    message: "Quarterly fire safety inspection is due next week.",
                    type: AppNotificationType.maintenance,
                    priority: NotificationPriority.normal,
                    actionRequired: true,
                    relatedEntityId: "PM001",
                    relatedEntityType: "PreventiveMaintenance"
                ),
                AppNotification(
                    title: "Staff Training Reminder",
                    message: "CPR certification renewal is due for 3 staff members.",
                    type: AppNotificationType.reminder,
                    priority: NotificationPriority.normal,
                    actionRequired: true,
                    relatedEntityId: "TRAIN001",
                    relatedEntityType: "Training"
                ),
                AppNotification(
                    title: "Emergency Alert",
                    message: "Fire alarm test scheduled for today at 10:00 AM.",
                    type: AppNotificationType.alert,
                    priority: NotificationPriority.high,
                    actionRequired: false
                )
            ]
            
            // Add some notifications with different timestamps
            for (index, notification) in sampleNotifications.enumerated() {
                let timeInterval = TimeInterval(-index * 3600) // 1 hour apart
                notification.createdAt = Date().addingTimeInterval(timeInterval)
                context.insert(notification)
            }
            
            try? context.save()
        }
    }
    
    func markNotificationAsRead(_ notification: AppNotification, context: ModelContext) {
        notification.isRead = true
        notification.readAt = Date()
        try? context.save()
    }
    
    func markAllNotificationsAsRead(context: ModelContext) {
        let descriptor = FetchDescriptor<AppNotification>(
            predicate: #Predicate { !$0.isRead }
        )
        
        if let unreadNotifications = try? context.fetch(descriptor) {
            for notification in unreadNotifications {
                notification.isRead = true
                notification.readAt = Date()
            }
            try? context.save()
        }
    }
    
    func deleteNotification(_ notification: AppNotification, context: ModelContext) {
        context.delete(notification)
        try? context.save()
    }
    
    func getUnreadCount(context: ModelContext) -> Int {
        let descriptor = FetchDescriptor<AppNotification>(
            predicate: #Predicate { !$0.isRead }
        )
        
        return (try? context.fetch(descriptor).count) ?? 0
    }
    
    func setupNotificationCategories() {
        let maintenanceCategory = UNNotificationCategory(
            identifier: "MAINTENANCE",
            actions: [
                UNNotificationAction(identifier: "VIEW", title: "View", options: [.foreground]),
                UNNotificationAction(identifier: "DISMISS", title: "Dismiss", options: [])
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let incidentCategory = UNNotificationCategory(
            identifier: "INCIDENT",
            actions: [
                UNNotificationAction(identifier: "VIEW", title: "View", options: [.foreground]),
                UNNotificationAction(identifier: "DISMISS", title: "Dismiss", options: [])
            ],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        let carePlanCategory = UNNotificationCategory(
            identifier: "CARE_PLAN",
            actions: [
                UNNotificationAction(identifier: "VIEW", title: "View", options: [.foreground]),
                UNNotificationAction(identifier: "DISMISS", title: "Dismiss", options: [])
            ],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([
            maintenanceCategory,
            incidentCategory,
            carePlanCategory
        ])
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            } else {
                print("Notification permission granted: \(granted)")
            }
        }
    }
    
    func sendMaintenanceCompleted(_ request: MaintenanceRequest) {
        let notification = AppNotification(
            title: "Maintenance Completed",
            message: "Maintenance request for \(request.title) has been completed.",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "MaintenanceRequest"
        )
        
        // In a real app, you would save this to the database
        print("Maintenance completed notification: \(notification.title)")
    }
    
    func sendMaintenanceRequestUpdated(_ request: MaintenanceRequest) {
        let notification = AppNotification(
            title: "Maintenance Request Updated",
            message: "Maintenance request for \(request.title) has been updated.",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "MaintenanceRequest"
        )
        
        // In a real app, you would save this to the database
        print("Maintenance request updated notification: \(notification.title)")
    }
    
    func sendMaintenanceCommentAdded(_ request: MaintenanceRequest, comment: MaintenanceComment) {
        let notification = AppNotification(
            title: "New Comment Added",
            message: "A new comment has been added to maintenance request: \(request.title)",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "MaintenanceRequest"
        )
        
        // In a real app, you would save this to the database
        print("Maintenance comment added notification: \(notification.title)")
    }
    
    func sendUrgentMaintenanceAlert(_ request: MaintenanceRequest) {
        let notification = AppNotification(
            title: "Urgent Maintenance Alert",
            message: "Urgent maintenance request created: \(request.title)",
            type: AppNotificationType.alert,
            priority: NotificationPriority.high,
            actionRequired: true,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "MaintenanceRequest"
        )
        
        // In a real app, you would save this to the database
        print("Urgent maintenance alert notification: \(notification.title)")
    }
    
    func sendMaintenanceRequestCreated(_ request: MaintenanceRequest) {
        let notification = AppNotification(
            title: "New Maintenance Request",
            message: "A new maintenance request has been created: \(request.title)",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "MaintenanceRequest"
        )
        
        // In a real app, you would save this to the database
        print("Maintenance request created notification: \(notification.title)")
    }
    
    // MARK: - Call-Out Notifications
    
    func sendCallOutRequestCreated(_ request: CallOutRequest) {
        let notification = AppNotification(
            title: "Emergency Call Out Request",
            message: "New call out request: \(request.title) at \(request.careHome)",
            type: AppNotificationType.alert,
            priority: request.priority == .emergency ? NotificationPriority.high : NotificationPriority.normal,
            actionRequired: true,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "CallOutRequest"
        )
        
        // In a real app, you would save this to the database
        print("Call out request created notification: \(notification.title)")
    }
    
    func sendCallOutRequestAssigned(_ request: CallOutRequest) {
        let notification = AppNotification(
            title: "Call Out Assigned",
            message: "Call out request has been assigned to maintenance technician",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "CallOutRequest"
        )
        
        // In a real app, you would save this to the database
        print("Call out request assigned notification: \(notification.title)")
    }
    
    func sendCallOutStatusUpdated(_ request: CallOutRequest) {
        let notification = AppNotification(
            title: "Call Out Status Updated",
            message: "Call out request status changed to: \(request.status.rawValue)",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "CallOutRequest"
        )
        
        // In a real app, you would save this to the database
        print("Call out status updated notification: \(notification.title)")
    }
    
    func sendCallOutCompleted(_ request: CallOutRequest) {
        let notification = AppNotification(
            title: "Call Out Completed",
            message: "Call out request has been completed: \(request.title)",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "CallOutRequest"
        )
        
        // In a real app, you would save this to the database
        print("Call out completed notification: \(notification.title)")
    }
    
    func sendCallOutNoteAdded(_ request: CallOutRequest, note: CallOutNote) {
        let notification = AppNotification(
            title: "Call Out Note Added",
            message: "New note added to call out request: \(request.title)",
            type: AppNotificationType.maintenance,
            priority: NotificationPriority.normal,
            actionRequired: false,
            relatedEntityId: request.id.uuidString,
            relatedEntityType: "CallOutRequest"
        )
        
        // In a real app, you would save this to the database
        print("Call out note added notification: \(notification.title)")
    }
    
    // MARK: - Firebase Push Notifications
    
    /// Send push notification to admin users when a new account is created
    func sendNewAccountNotification(userProfile: UserProfile) async {
        let title = "New Account Request"
        let body = "\(userProfile.fullName) (\(userProfile.email)) has requested to create a \(userProfile.role.rawValue) account for \(getCareHomeName(careHomeId: userProfile.careHomeId))."
        
        await sendPushNotificationToAdmins(
            title: title,
            body: body,
            data: [
                "type": "new_account",
                "userId": userProfile.id.uuidString,
                "userEmail": userProfile.email,
                "userName": userProfile.fullName,
                "userRole": userProfile.role.rawValue,
                "careHomeId": userProfile.careHomeId
            ]
        )
    }
    
    /// Send push notification when an account is approved
    func sendAccountApprovedNotification(userProfile: UserProfile, approvedBy: String) async {
        let title = "Account Approved"
        let body = "Your account has been approved by \(approvedBy). You can now access the PrimeLife360 app."
        
        await sendPushNotificationToUser(
            userEmail: userProfile.email,
            title: title,
            body: body,
            data: [
                "type": "account_approved",
                "userId": userProfile.id.uuidString,
                "approvedBy": approvedBy
            ]
        )
    }
    
    /// Send push notification when an account is rejected
    func sendAccountRejectedNotification(userProfile: UserProfile, rejectedBy: String) async {
        let title = "Account Request Declined"
        let body = "Your account request has been declined by \(rejectedBy). Please contact support for more information."
        
        await sendPushNotificationToUser(
            userEmail: userProfile.email,
            title: title,
            body: body,
            data: [
                "type": "account_rejected",
                "userId": userProfile.id.uuidString,
                "rejectedBy": rejectedBy
            ]
        )
    }
    
    /// Send push notification to all admin users
    private func sendPushNotificationToAdmins(title: String, body: String, data: [String: String]) async {
        do {
            // Get all admin users
            let adminUsers = try await getAdminUsers()
            
            for admin in adminUsers {
                // Special handling for b@b.com to ensure it always gets notified
                if admin.email.lowercased() == adminEmail.lowercased() {
                    await sendPushNotificationToSpecialAdmin(
                        title: title,
                        body: body,
                        data: data
                    )
                } else {
                    await sendPushNotificationToUser(
                        userEmail: admin.email,
                        title: title,
                        body: body,
                        data: data
                    )
                }
            }
        } catch {
            print("❌ Failed to send push notification to admins: \(error.localizedDescription)")
        }
    }
    
    /// Send push notification specifically to b@b.com with enhanced error handling
    private func sendPushNotificationToSpecialAdmin(title: String, body: String, data: [String: String]) async {
        do {
            // Try to find b@b.com in Firestore
            let userQuery = db.collection("users")
                .whereField("email", isEqualTo: adminEmail)
                .limit(to: 1)
            
            let snapshot = try await userQuery.getDocuments()
            
            if let document = snapshot.documents.first {
                // b@b.com exists in Firestore, send normal notification
                let userData = document.data()
                let fcmToken = userData["fcmToken"] as? String
                
                if let token = fcmToken, !token.isEmpty {
                    try await sendFCMNotification(
                        to: token,
                        title: title,
                        body: body,
                        data: data
                    )
                    print("✅ Push notification sent to b@b.com")
                } else {
                    print("⚠️ FCM token not found for b@b.com, storing notification only")
                    await storeNotificationForUser(userEmail: adminEmail, title: title, body: body, data: data)
                }
            } else {
                // b@b.com doesn't exist in Firestore yet, create a special notification entry
                print("⚠️ b@b.com not found in Firestore, creating special notification entry")
                await createSpecialAdminNotification(title: title, body: body, data: data)
            }
        } catch {
            print("❌ Failed to send push notification to b@b.com: \(error.localizedDescription)")
            // Fallback: create special notification entry
            await createSpecialAdminNotification(title: title, body: body, data: data)
        }
    }
    
    /// Create a special notification entry for b@b.com when it doesn't exist in Firestore yet
    private func createSpecialAdminNotification(title: String, body: String, data: [String: String]) async {
        do {
            // Create a special collection for pending notifications to b@b.com
            let notificationData: [String: Any] = [
                "title": title,
                "body": body,
                "data": data,
                "timestamp": Timestamp(date: Date()),
                "isRead": false,
                "type": data["type"] ?? "general",
                "notificationType": "account",
                "targetEmail": adminEmail,
                "status": "pending"
            ]
            
            try await db.collection("pending_notifications")
                .addDocument(data: notificationData)
            
            print("✅ Special notification entry created for b@b.com")
        } catch {
            print("❌ Failed to create special notification for b@b.com: \(error.localizedDescription)")
        }
    }
    
    /// Send push notification to a specific user by email
    private func sendPushNotificationToUser(userEmail: String, title: String, body: String, data: [String: String]) async {
        do {
            // Find user by email to get their FCM token
            let userQuery = db.collection("users")
                .whereField("email", isEqualTo: userEmail)
                .limit(to: 1)
            
            let snapshot = try await userQuery.getDocuments()
            
            guard let document = snapshot.documents.first else {
                print("⚠️ User not found for email: \(userEmail)")
                // Still store the notification in case the user signs up later
                await storeNotificationForUser(userEmail: userEmail, title: title, body: body, data: data)
                return
            }
            
            let userData = document.data()
            let fcmToken = userData["fcmToken"] as? String
            
            if let token = fcmToken, !token.isEmpty {
                // Send push notification using Firebase Cloud Messaging
                try await sendFCMNotification(
                    to: token,
                    title: title,
                    body: body,
                    data: data
                )
                print("✅ Push notification sent to \(userEmail)")
            } else {
                print("⚠️ FCM token not found for user: \(userEmail), storing notification only")
                // Store notification in Firestore for the user to see in-app
                await storeNotificationForUser(userEmail: userEmail, title: title, body: body, data: data)
            }
            
        } catch {
            print("❌ Failed to send push notification to \(userEmail): \(error.localizedDescription)")
            // Still try to store the notification
            await storeNotificationForUser(userEmail: userEmail, title: title, body: body, data: data)
        }
    }
    
    /// Store notification in Firestore for a user (fallback when FCM fails)
    private func storeNotificationForUser(userEmail: String, title: String, body: String, data: [String: String]) async {
        do {
            // Find user by email
            let userQuery = db.collection("users")
                .whereField("email", isEqualTo: userEmail)
                .limit(to: 1)
            
            let snapshot = try await userQuery.getDocuments()
            
            if let document = snapshot.documents.first {
                // Store notification in user's notifications collection
                let notificationData: [String: Any] = [
                    "title": title,
                    "body": body,
                    "data": data,
                    "timestamp": Timestamp(date: Date()),
                    "isRead": false,
                    "type": data["type"] ?? "general",
                    "notificationType": "account"
                ]
                
                try await db.collection("users")
                    .document(document.documentID)
                    .collection("notifications")
                    .addDocument(data: notificationData)
                
                print("✅ Notification stored in Firestore for \(userEmail)")
            } else {
                print("⚠️ Cannot store notification - user not found: \(userEmail)")
            }
        } catch {
            print("❌ Failed to store notification for \(userEmail): \(error.localizedDescription)")
        }
    }
    
    /// Send FCM notification
    private func sendFCMNotification(to token: String, title: String, body: String, data: [String: String]) async throws {
        // In a real implementation, you would use Firebase Cloud Functions or your backend
        // to send FCM notifications. For now, we'll simulate the notification.
        
        // Store notification in Firestore for the user to see
        let notificationData: [String: Any] = [
            "title": title,
            "body": body,
            "data": data,
            "timestamp": Timestamp(date: Date()),
            "isRead": false,
            "type": data["type"] ?? "general",
            "notificationType": "account"
        ]
        
        // Add to user's notifications collection
        let userQuery = db.collection("users")
            .whereField("fcmToken", isEqualTo: token)
            .limit(to: 1)
        
        let snapshot = try await userQuery.getDocuments()
        
        if let userDoc = snapshot.documents.first {
            try await db.collection("users")
                .document(userDoc.documentID)
                .collection("notifications")
                .addDocument(data: notificationData)
        }
        
        print("📱 FCM notification queued for token: \(token)")
    }
    
    /// Get all admin users
    private func getAdminUsers() async throws -> [UserProfile] {
        var adminUsers: [UserProfile] = []
        
        // First, get all users with admin role from Firestore
        let snapshot = try await db.collection("users")
            .whereField("role", isEqualTo: "admin")
            .getDocuments()
        
        for document in snapshot.documents {
            let data = document.data()
            let userProfile = UserProfile(
                firstName: data["firstName"] as? String ?? "",
                lastName: data["lastName"] as? String ?? "",
                email: data["email"] as? String ?? "",
                phoneNumber: data["phoneNumber"] as? String ?? "",
                role: UserRole(rawValue: data["role"] as? String ?? "admin") ?? .admin,
                department: data["department"] as? String ?? "",
                employeeId: data["employeeId"] as? String ?? "",
                hireDate: (data["hireDate"] as? Timestamp)?.dateValue() ?? Date(),
                careHomeId: data["careHomeId"] as? String ?? ""
            )
            
            userProfile.id = UUID(uuidString: data["id"] as? String ?? "") ?? UUID()
            userProfile.firebaseUID = data["firebaseUID"] as? String
            
            adminUsers.append(userProfile)
        }
        
        // Check if b@b.com is already in the list
        let hasSpecialAdmin = adminUsers.contains(where: { $0.email.lowercased() == adminEmail.lowercased() })
        
        if !hasSpecialAdmin {
            // Try to find b@b.com directly in Firestore by email
            let specialAdminQuery = try await db.collection("users")
                .whereField("email", isEqualTo: adminEmail)
                .limit(to: 1)
                .getDocuments()
            
            if let specialAdminDoc = specialAdminQuery.documents.first {
                // b@b.com exists in Firestore, add it to the list
                let data = specialAdminDoc.data()
                let userProfile = UserProfile(
                    firstName: data["firstName"] as? String ?? "Admin",
                    lastName: data["lastName"] as? String ?? "User",
                    email: data["email"] as? String ?? adminEmail,
                    phoneNumber: data["phoneNumber"] as? String ?? "",
                    role: UserRole(rawValue: data["role"] as? String ?? "admin") ?? .admin,
                    department: data["department"] as? String ?? "Administration",
                    employeeId: data["employeeId"] as? String ?? "ADMIN-0001",
                    hireDate: (data["hireDate"] as? Timestamp)?.dateValue() ?? Date(),
                    careHomeId: data["careHomeId"] as? String ?? "PL001"
                )
                
                userProfile.id = UUID(uuidString: data["id"] as? String ?? "") ?? UUID()
                userProfile.firebaseUID = data["firebaseUID"] as? String
                
                adminUsers.append(userProfile)
                print("✅ Found b@b.com in Firestore, added to admin list")
            } else {
                // b@b.com doesn't exist in Firestore yet, create a placeholder
                // This will be updated when b@b.com actually signs up
                let specialAdmin = UserProfile(
                    firstName: "Admin",
                    lastName: "User",
                    email: adminEmail,
                    phoneNumber: "",
                    role: .admin,
                    department: "Administration",
                    employeeId: "ADMIN-0001",
                    hireDate: Date(),
                    careHomeId: "PL001"
                )
                adminUsers.append(specialAdmin)
                print("⚠️ b@b.com not found in Firestore, using placeholder")
            }
        }
        
        return adminUsers
    }
    
    /// Get care home name by ID
    private func getCareHomeName(careHomeId: String) -> String {
        if let careHome = PrimeLifeCareHomes.allCareHomes.first(where: { $0.id == careHomeId }) {
            return careHome.name
        }
        return "Unknown Care Home"
    }
    
    /// Store FCM token for a user
    func storeFCMToken(for userId: String, token: String) async {
        do {
            try await db.collection("users").document(userId).updateData([
                "fcmToken": token,
                "updatedAt": Timestamp(date: Date())
            ])
            print("✅ FCM token stored for user: \(userId)")
            
            // Check if this is b@b.com and process any pending notifications
            let userDoc = try await db.collection("users").document(userId).getDocument()
            if let userData = userDoc.data(),
               let email = userData["email"] as? String,
               email.lowercased() == adminEmail.lowercased() {
                await processPendingNotificationsForSpecialAdmin(userId: userId)
            }
        } catch {
            print("❌ Failed to store FCM token: \(error.localizedDescription)")
        }
    }
    
    /// Process any pending notifications for b@b.com when it signs up
    func processPendingNotificationsForSpecialAdmin(userId: String) async {
        do {
            // Get all pending notifications for b@b.com
            let pendingQuery = db.collection("pending_notifications")
                .whereField("targetEmail", isEqualTo: adminEmail)
                .whereField("status", isEqualTo: "pending")
            
            let snapshot = try await pendingQuery.getDocuments()
            
            for document in snapshot.documents {
                let data = document.data()
                
                // Move the notification to the user's notifications collection
                let notificationData: [String: Any] = [
                    "title": data["title"] ?? "",
                    "body": data["body"] ?? "",
                    "data": data["data"] ?? [:],
                    "timestamp": data["timestamp"] ?? Timestamp(date: Date()),
                    "isRead": false,
                    "type": data["type"] ?? "general",
                    "notificationType": "account"
                ]
                
                try await db.collection("users")
                    .document(userId)
                    .collection("notifications")
                    .addDocument(data: notificationData)
                
                // Mark the pending notification as processed
                try await document.reference.updateData([
                    "status": "processed",
                    "processedAt": Timestamp(date: Date())
                ])
            }
            
            if !snapshot.documents.isEmpty {
                print("✅ Processed \(snapshot.documents.count) pending notifications for b@b.com")
            }
        } catch {
            print("❌ Failed to process pending notifications for b@b.com: \(error.localizedDescription)")
        }
    }
    
    /// Manually check for pending notifications for the current user
    func checkForPendingNotifications() async {
        guard let currentUser = Auth.auth().currentUser else { return }
        
        // Check if this is b@b.com
        let userDoc = try? await db.collection("users").document(currentUser.uid).getDocument()
        if let userData = userDoc?.data(),
           let email = userData["email"] as? String,
           email.lowercased() == adminEmail.lowercased() {
            await processPendingNotificationsForSpecialAdmin(userId: currentUser.uid)
        }
    }
}

// MARK: - Notification Delegate
class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        completionHandler([.alert, .badge, .sound])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // Handle notification tap
        let userInfo = response.notification.request.content.userInfo
        
        if let entityId = userInfo["entityId"] as? String,
           let entityType = userInfo["entityType"] as? String {
            // Handle navigation to specific entity
            print("Navigate to \(entityType) with ID: \(entityId)")
        }
        
        completionHandler()
    }
}