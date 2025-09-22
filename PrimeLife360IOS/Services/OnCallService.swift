//
//  OnCallService.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import SwiftData
import UserNotifications

class OnCallService {
    static let shared = OnCallService()
    
    private init() {}
    
    // MARK: - On-Call Schedule Management
    
    func initializeOnCallSchedule(context: ModelContext) {
        // Check if schedule already exists
        let descriptor = FetchDescriptor<OnCallSchedule>()
        let existingSchedules = try? context.fetch(descriptor)
        
        if existingSchedules?.isEmpty == true {
            // Create the default on-call schedule based on the provided names and days
            let defaultSchedule = [
                ("Alfie", DayOfWeek.monday),
                ("Ben", DayOfWeek.tuesday),
                ("Charlie", DayOfWeek.wednesday),
                ("Dev", DayOfWeek.thursday),
                ("Ernie", DayOfWeek.friday),
                ("Fred", DayOfWeek.saturday),
                ("George", DayOfWeek.sunday)
            ]
            
            for (name, day) in defaultSchedule {
                let schedule = OnCallSchedule(maintenancePerson: name, dayOfWeek: day)
                context.insert(schedule)
            }
            
            try? context.save()
            print("✅ On-call schedule initialized with default assignments")
        }
    }
    
    func getPersonOnCallToday(context: ModelContext) -> String? {
        let today = Calendar.current.component(.weekday, from: Date())
        let todayDayOfWeek = DayOfWeek.allCases.first { $0.weekdayNumber == today }
        
        guard let dayOfWeek = todayDayOfWeek else { return nil }
        
        let descriptor = FetchDescriptor<OnCallSchedule>(
            predicate: #Predicate { $0.dayOfWeek == dayOfWeek && $0.isActive }
        )
        
        let schedules = try? context.fetch(descriptor)
        return schedules?.first?.maintenancePerson
    }
    
    func getPersonOnCallForDay(_ dayOfWeek: DayOfWeek, context: ModelContext) -> String? {
        let descriptor = FetchDescriptor<OnCallSchedule>(
            predicate: #Predicate { $0.dayOfWeek == dayOfWeek && $0.isActive }
        )
        
        let schedules = try? context.fetch(descriptor)
        return schedules?.first?.maintenancePerson
    }
    
    func getAllOnCallSchedules(context: ModelContext) -> [OnCallSchedule] {
        let descriptor = FetchDescriptor<OnCallSchedule>()
        let schedules = (try? context.fetch(descriptor)) ?? []
        
        // Sort by day of week manually since DayOfWeek is an enum
        return schedules.sorted { $0.dayOfWeek.weekdayNumber < $1.dayOfWeek.weekdayNumber }
    }
    
    // MARK: - Call-Out Assignment
    
    func assignCallOutRequest(_ request: CallOutRequest, context: ModelContext) -> String? {
        guard let personOnCall = getPersonOnCallToday(context: context) else {
            print("⚠️ No one is on call today")
            return nil
        }
        
        // Assign the request to the person on call
        request.assignedTo = personOnCall
        request.status = .assigned
        request.assignedAt = Date()
        request.updatedAt = Date()
        
        // Save the changes
        try? context.save()
        
        print("✅ Call-out request assigned to \(personOnCall)")
        return personOnCall
    }
    
    // MARK: - Push Notifications
    
    func sendCallOutNotification(to personOnCall: String, request: CallOutRequest) {
        let content = UNMutableNotificationContent()
        content.title = "🚨 Emergency Call Out Request"
        content.body = "\(request.title) at \(request.careHome) - Room \(request.room)\nPriority: \(request.priority.rawValue)"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "CALL_OUT"
        
        // Add custom data
        content.userInfo = [
            "callOutId": request.id.uuidString,
            "assignedTo": personOnCall,
            "priority": request.priority.rawValue,
            "careHome": request.careHome,
            "room": request.room
        ]
        
        // Send immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let notificationRequest = UNNotificationRequest(
            identifier: "call_out_\(request.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(notificationRequest) { error in
            if let error = error {
                print("❌ Failed to send call-out notification: \(error)")
            } else {
                print("✅ Call-out notification sent to \(personOnCall)")
            }
        }
    }
    
    func sendHeadOfficeNotification(request: CallOutRequest) {
        let content = UNMutableNotificationContent()
        content.title = "📞 New Call Out Request"
        content.body = "Call out request created: \(request.title) at \(request.careHome)\nAssigned to: \(request.assignedTo ?? "Unassigned")"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "HEAD_OFFICE"
        
        // Add custom data
        content.userInfo = [
            "callOutId": request.id.uuidString,
            "priority": request.priority.rawValue,
            "careHome": request.careHome,
            "assignedTo": request.assignedTo ?? "Unassigned"
        ]
        
        // Send immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let notificationRequest = UNNotificationRequest(
            identifier: "head_office_\(request.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(notificationRequest) { error in
            if let error = error {
                print("❌ Failed to send head office notification: \(error)")
            } else {
                print("✅ Head office notification sent")
            }
        }
    }
    
    // MARK: - Complete Call-Out Flow
    
    func processCallOutRequest(_ request: CallOutRequest, context: ModelContext) {
        // Step 1: Assign to person on call
        guard let personOnCall = assignCallOutRequest(request, context: context) else {
            print("❌ Failed to assign call-out request")
            return
        }
        
        // Step 2: Send immediate notification to maintenance person
        sendCallOutNotification(to: personOnCall, request: request)
        
        // Step 3: Send notification to head office and manager
        sendHeadOfficeNotification(request: request)
        
        print("✅ Call-out request processed successfully")
        print("   - Assigned to: \(personOnCall)")
        print("   - Notifications sent to maintenance person and head office")
    }
    
    // MARK: - Notification Categories Setup
    
    func setupCallOutNotificationCategories() {
        let callOutCategory = UNNotificationCategory(
            identifier: "CALL_OUT",
            actions: [
                UNNotificationAction(identifier: "ACCEPT", title: "Accept", options: [.foreground]),
                UNNotificationAction(identifier: "VIEW_DETAILS", title: "View Details", options: [.foreground]),
                UNNotificationAction(identifier: "DISMISS", title: "Dismiss", options: [])
            ],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        let headOfficeCategory = UNNotificationCategory(
            identifier: "HEAD_OFFICE",
            actions: [
                UNNotificationAction(identifier: "VIEW", title: "View", options: [.foreground]),
                UNNotificationAction(identifier: "DISMISS", title: "Dismiss", options: [])
            ],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([
            callOutCategory,
            headOfficeCategory
        ])
    }
    
    // MARK: - Request Permission
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("❌ Notification permission error: \(error)")
            } else {
                print("✅ Notification permission granted: \(granted)")
            }
        }
    }
}
