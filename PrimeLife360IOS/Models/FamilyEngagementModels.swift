//
//  FamilyEngagementModels.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import Foundation
import SwiftData

// MARK: - Family Member Model
@Model
class FamilyMember {
    var id: UUID
    var firstName: String
    var lastName: String
    var email: String
    var phoneNumber: String
    var relationship: String // "Son", "Daughter", "Spouse", etc.
    var isPrimaryContact: Bool
    var notificationPreferences: NotificationPreferences
    var residentId: UUID
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    init(firstName: String, lastName: String, email: String, phoneNumber: String, relationship: String, isPrimaryContact: Bool = false, notificationPreferences: NotificationPreferences = NotificationPreferences(), residentId: UUID) {
        self.id = UUID()
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phoneNumber = phoneNumber
        self.relationship = relationship
        self.isPrimaryContact = isPrimaryContact
        self.notificationPreferences = notificationPreferences
        self.residentId = residentId
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
    }
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
}

// MARK: - Family Message Model
@Model
class FamilyMessage {
    var id: UUID
    var familyMemberId: UUID
    var residentId: UUID
    var messageContent: String
    var messageType: MessageType
    var isFromFamily: Bool // true if from family, false if from staff
    var senderName: String
    var sentAt: Date
    var readAt: Date?
    var isUrgent: Bool
    var attachments: [MessageAttachment]
    
    init(familyMemberId: UUID, residentId: UUID, messageContent: String, messageType: MessageType, isFromFamily: Bool, senderName: String, isUrgent: Bool = false, attachments: [MessageAttachment] = []) {
        self.id = UUID()
        self.familyMemberId = familyMemberId
        self.residentId = residentId
        self.messageContent = messageContent
        self.messageType = messageType
        self.isFromFamily = isFromFamily
        self.senderName = senderName
        self.sentAt = Date()
        self.readAt = nil
        self.isUrgent = isUrgent
        self.attachments = attachments
    }
}

// MARK: - Message Attachment Model
@Model
class MessageAttachment {
    var id: UUID
    var messageId: UUID
    var fileName: String
    var fileType: AttachmentType
    var fileData: Data
    var fileSize: Int
    var uploadedAt: Date
    
    init(messageId: UUID, fileName: String, fileType: AttachmentType, fileData: Data) {
        self.id = UUID()
        self.messageId = messageId
        self.fileName = fileName
        self.fileType = fileType
        self.fileData = fileData
        self.fileSize = fileData.count
        self.uploadedAt = Date()
    }
}

// MARK: - Family Notification Model
@Model
class FamilyNotification {
    var id: UUID
    var familyMemberId: UUID
    var residentId: UUID
    var notificationType: NotificationType
    var title: String
    var message: String
    var isRead: Bool
    var sentAt: Date
    var readAt: Date?
    var priority: NotificationPriority
    var actionRequired: Bool
    var actionTaken: Bool
    var actionTakenAt: Date?
    
    init(familyMemberId: UUID, residentId: UUID, notificationType: NotificationType, title: String, message: String, priority: NotificationPriority = .normal, actionRequired: Bool = false) {
        self.id = UUID()
        self.familyMemberId = familyMemberId
        self.residentId = residentId
        self.notificationType = notificationType
        self.title = title
        self.message = message
        self.isRead = false
        self.sentAt = Date()
        self.readAt = nil
        self.priority = priority
        self.actionRequired = actionRequired
        self.actionTaken = false
        self.actionTakenAt = nil
    }
}

// MARK: - Care Activity Model
@Model
class CareActivity {
    var id: UUID
    var residentId: UUID
    var activityType: CareActivityType
    var title: String
    var activityDescription: String
    var performedBy: String
    var performedAt: Date
    var duration: Int // in minutes
    var photos: [CareActivityPhoto]
    var notes: String
    var isSharedWithFamily: Bool
    var sharedAt: Date?
    
    init(residentId: UUID, activityType: CareActivityType, title: String, description: String, performedBy: String, duration: Int = 0, notes: String = "", isSharedWithFamily: Bool = false) {
        self.id = UUID()
        self.residentId = residentId
        self.activityType = activityType
        self.title = title
        self.activityDescription = description
        self.performedBy = performedBy
        self.performedAt = Date()
        self.duration = duration
        self.photos = []
        self.notes = notes
        self.isSharedWithFamily = isSharedWithFamily
        self.sharedAt = nil
    }
}

// MARK: - Care Activity Photo Model
@Model
class CareActivityPhoto {
    var id: UUID
    var careActivityId: UUID
    var imageData: Data
    var caption: String
    var takenAt: Date
    var takenBy: String
    
    init(careActivityId: UUID, imageData: Data, caption: String = "", takenBy: String) {
        self.id = UUID()
        self.careActivityId = careActivityId
        self.imageData = imageData
        self.caption = caption
        self.takenAt = Date()
        self.takenBy = takenBy
    }
}

// MARK: - Virtual Visit Model
@Model
class VirtualVisit {
    var id: UUID
    var familyMemberId: UUID
    var residentId: UUID
    var scheduledDate: Date
    var duration: Int // in minutes
    var status: VirtualVisitStatus
    var platform: VideoPlatform
    var meetingLink: String?
    var notes: String
    var completedAt: Date?
    var feedback: String?
    var rating: Int? // 1-5 stars
    
    init(familyMemberId: UUID, residentId: UUID, scheduledDate: Date, duration: Int = 30, platform: VideoPlatform, notes: String = "") {
        self.id = UUID()
        self.familyMemberId = familyMemberId
        self.residentId = residentId
        self.scheduledDate = scheduledDate
        self.duration = duration
        self.status = .scheduled
        self.platform = platform
        self.meetingLink = nil
        self.notes = notes
        self.completedAt = nil
        self.feedback = nil
        self.rating = nil
    }
}

// MARK: - Family Event Model
@Model
class FamilyEvent {
    var id: UUID
    var title: String
    var activityDescription: String
    var eventDate: Date
    var eventType: EventType
    var location: String
    var maxAttendees: Int?
    var currentAttendees: Int
    var isFamilyEvent: Bool
    var createdBy: String
    var createdAt: Date
    var photos: [EventPhoto]
    var notes: String
    
    init(title: String, description: String, eventDate: Date, eventType: EventType, location: String, maxAttendees: Int? = nil, isFamilyEvent: Bool = false, createdBy: String, notes: String = "") {
        self.id = UUID()
        self.title = title
        self.activityDescription = description
        self.eventDate = eventDate
        self.eventType = eventType
        self.location = location
        self.maxAttendees = maxAttendees
        self.currentAttendees = 0
        self.isFamilyEvent = isFamilyEvent
        self.createdBy = createdBy
        self.createdAt = Date()
        self.photos = []
        self.notes = notes
    }
}

// MARK: - Event Photo Model
@Model
class EventPhoto {
    var id: UUID
    var eventId: UUID
    var imageData: Data
    var caption: String
    var takenAt: Date
    var takenBy: String
    
    init(eventId: UUID, imageData: Data, caption: String = "", takenBy: String) {
        self.id = UUID()
        self.eventId = eventId
        self.imageData = imageData
        self.caption = caption
        self.takenAt = Date()
        self.takenBy = takenBy
    }
}

// MARK: - Family Feedback Model
@Model
class FamilyFeedback {
    var id: UUID
    var familyMemberId: UUID
    var residentId: UUID
    var feedbackType: FeedbackType
    var rating: Int // 1-5 stars
    var comments: String
    var submittedAt: Date
    var isAnonymous: Bool
    var response: String?
    var respondedBy: String?
    var respondedAt: Date?
    
    init(familyMemberId: UUID, residentId: UUID, feedbackType: FeedbackType, rating: Int, comments: String, isAnonymous: Bool = false) {
        self.id = UUID()
        self.familyMemberId = familyMemberId
        self.residentId = residentId
        self.feedbackType = feedbackType
        self.rating = rating
        self.comments = comments
        self.submittedAt = Date()
        self.isAnonymous = isAnonymous
        self.response = nil
        self.respondedBy = nil
        self.respondedAt = nil
    }
}

// MARK: - Enums

enum MessageType: String, CaseIterable, Codable {
    case general = "General"
    case healthUpdate = "Health Update"
    case activityUpdate = "Activity Update"
    case incident = "Incident"
    case medication = "Medication"
    case appointment = "Appointment"
    case emergency = "Emergency"
}

// AttachmentType enum is defined in StaffingModels.swift

enum NotificationType: String, CaseIterable, Codable {
    case healthUpdate = "Health Update"
    case incident = "Incident"
    case medication = "Medication"
    case appointment = "Appointment"
    case activity = "Activity"
    case emergency = "Emergency"
    case general = "General"
}

enum NotificationPriority: String, CaseIterable, Codable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    case urgent = "Urgent"
}

enum CareActivityType: String, CaseIterable, Codable {
    case meal = "Meal"
    case medication = "Medication"
    case personalCare = "Personal Care"
    case socialActivity = "Social Activity"
    case exercise = "Exercise"
    case medicalCheck = "Medical Check"
    case therapy = "Therapy"
    case other = "Other"
}

enum VirtualVisitStatus: String, CaseIterable, Codable {
    case scheduled = "Scheduled"
    case inProgress = "In Progress"
    case completed = "Completed"
    case cancelled = "Cancelled"
    case rescheduled = "Rescheduled"
}

enum VideoPlatform: String, CaseIterable, Codable {
    case zoom = "Zoom"
    case teams = "Microsoft Teams"
    case facetime = "FaceTime"
    case whatsapp = "WhatsApp"
    case skype = "Skype"
    case other = "Other"
}

enum EventType: String, CaseIterable, Codable {
    case birthday = "Birthday"
    case holiday = "Holiday"
    case familyVisit = "Family Visit"
    case activity = "Activity"
    case meeting = "Meeting"
    case celebration = "Celebration"
    case other = "Other"
}

enum FeedbackType: String, CaseIterable, Codable {
    case general = "General"
    case care = "Care Quality"
    case communication = "Communication"
    case activities = "Activities"
    case facilities = "Facilities"
    case staff = "Staff"
    case food = "Food"
    case other = "Other"
}

// MARK: - Notification Preferences
struct NotificationPreferences: Codable {
    var emailEnabled: Bool
    var smsEnabled: Bool
    var pushEnabled: Bool
    var healthUpdates: Bool
    var incidentAlerts: Bool
    var medicationReminders: Bool
    var appointmentNotifications: Bool
    var activityUpdates: Bool
    var emergencyAlerts: Bool
    
    init(emailEnabled: Bool = true, smsEnabled: Bool = false, pushEnabled: Bool = true, healthUpdates: Bool = true, incidentAlerts: Bool = true, medicationReminders: Bool = true, appointmentNotifications: Bool = true, activityUpdates: Bool = true, emergencyAlerts: Bool = true) {
        self.emailEnabled = emailEnabled
        self.smsEnabled = smsEnabled
        self.pushEnabled = pushEnabled
        self.healthUpdates = healthUpdates
        self.incidentAlerts = incidentAlerts
        self.medicationReminders = medicationReminders
        self.appointmentNotifications = appointmentNotifications
        self.activityUpdates = activityUpdates
        self.emergencyAlerts = emergencyAlerts
    }
}
