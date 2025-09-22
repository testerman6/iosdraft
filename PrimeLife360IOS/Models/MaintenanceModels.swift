//
//  MaintenanceModels.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import Foundation

// MARK: - Maintenance Request Model
@Model
class MaintenanceRequest {
    var id: UUID
    var title: String
    var requestDescription: String
    var location: String
    var roomNumber: String?
    var careHome: String
    var category: MaintenanceCategory
    var priority: MaintenancePriority
    var status: MaintenanceStatus
    var reportedBy: String
    var assignedTo: String?
    var createdAt: Date
    var updatedAt: Date
    var completedAt: Date?
    var estimatedCost: Double?
    var actualCost: Double?
    var photos: [MaintenancePhoto]
    var comments: [MaintenanceComment]
    var equipment: Equipment?
    var auditLog: [MaintenanceAuditLog]
    var isDeleted: Bool
    var deletedAt: Date?
    var deletedBy: String?
    
    init(
        title: String,
        description: String,
        location: String,
        roomNumber: String? = nil,
        careHome: String,
        category: MaintenanceCategory,
        priority: MaintenancePriority,
        reportedBy: String,
        assignedTo: String? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.requestDescription = description
        self.location = location
        self.roomNumber = roomNumber
        self.careHome = careHome
        self.category = category
        self.priority = priority
        self.status = .open
        self.reportedBy = reportedBy
        self.assignedTo = assignedTo
        self.createdAt = Date()
        self.updatedAt = Date()
        self.completedAt = nil
        self.estimatedCost = nil
        self.actualCost = nil
        self.photos = []
        self.comments = []
        self.equipment = nil
        self.auditLog = []
        self.isDeleted = false
        self.deletedAt = nil
        self.deletedBy = nil
    }
}

// MARK: - Maintenance Photo Model
@Model
class MaintenancePhoto {
    var id: UUID
    var imageData: Data
    var caption: String?
    var takenAt: Date
    var takenBy: String
    var maintenanceRequest: MaintenanceRequest?
    
    init(imageData: Data, caption: String? = nil, takenBy: String) {
        self.id = UUID()
        self.imageData = imageData
        self.caption = caption
        self.takenAt = Date()
        self.takenBy = takenBy
        self.maintenanceRequest = nil
    }
}

// MARK: - Maintenance Comment Model
@Model
class MaintenanceComment {
    var id: UUID
    var content: String
    var author: String
    var createdAt: Date
    var maintenanceRequest: MaintenanceRequest?
    
    init(content: String, author: String) {
        self.id = UUID()
        self.content = content
        self.author = author
        self.createdAt = Date()
        self.maintenanceRequest = nil
    }
}

// MARK: - Maintenance Audit Log Model
@Model
class MaintenanceAuditLog {
    var id: UUID
    var action: AuditAction
    var fieldName: String?
    var oldValue: String?
    var newValue: String?
    var performedBy: String
    var performedAt: Date
    var notes: String?
    var maintenanceRequest: MaintenanceRequest?
    
    init(
        action: AuditAction,
        fieldName: String? = nil,
        oldValue: String? = nil,
        newValue: String? = nil,
        performedBy: String,
        notes: String? = nil
    ) {
        self.id = UUID()
        self.action = action
        self.fieldName = fieldName
        self.oldValue = oldValue
        self.newValue = newValue
        self.performedBy = performedBy
        self.performedAt = Date()
        self.notes = notes
        self.maintenanceRequest = nil
    }
}

// MARK: - Equipment Model
@Model
class Equipment {
    var id: UUID
    var name: String
    var model: String?
    var serialNumber: String?
    var location: String
    var roomNumber: String?
    var category: EquipmentCategory
    var status: EquipmentStatus
    var lastMaintenanceDate: Date?
    var nextMaintenanceDate: Date?
    var warrantyExpiry: Date?
    var purchaseDate: Date?
    var purchasePrice: Double?
    var supplier: String?
    var maintenanceRequests: [MaintenanceRequest]
    var maintenanceHistory: [MaintenanceHistory]
    
    init(
        name: String,
        model: String? = nil,
        serialNumber: String? = nil,
        location: String,
        roomNumber: String? = nil,
        category: EquipmentCategory,
        status: EquipmentStatus = .operational,
        lastMaintenanceDate: Date? = nil,
        nextMaintenanceDate: Date? = nil,
        warrantyExpiry: Date? = nil,
        purchaseDate: Date? = nil,
        purchasePrice: Double? = nil,
        supplier: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.model = model
        self.serialNumber = serialNumber
        self.location = location
        self.roomNumber = roomNumber
        self.category = category
        self.status = status
        self.lastMaintenanceDate = lastMaintenanceDate
        self.nextMaintenanceDate = nextMaintenanceDate
        self.warrantyExpiry = warrantyExpiry
        self.purchaseDate = purchaseDate
        self.purchasePrice = purchasePrice
        self.supplier = supplier
        self.maintenanceRequests = []
        self.maintenanceHistory = []
    }
}

// MARK: - Maintenance History Model
@Model
class MaintenanceHistory {
    var id: UUID
    var maintenanceType: MaintenanceType
    var requestDescription: String
    var performedBy: String
    var performedAt: Date
    var cost: Double?
    var notes: String?
    var equipment: Equipment?
    
    init(
        maintenanceType: MaintenanceType,
        description: String,
        performedBy: String,
        performedAt: Date,
        cost: Double? = nil,
        notes: String? = nil
    ) {
        self.id = UUID()
        self.maintenanceType = maintenanceType
        self.requestDescription = description
        self.performedBy = performedBy
        self.performedAt = performedAt
        self.cost = cost
        self.notes = notes
        self.equipment = nil
    }
}

// MARK: - Enums

enum MaintenanceCategory: String, CaseIterable, Codable, Hashable {
    case plumbing = "Plumbing"
    case electrical = "Electrical"
    case hvac = "HVAC"
    case structural = "Structural"
    case equipment = "Equipment"
    case safety = "Safety"
    case cleaning = "Cleaning"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .plumbing: return "drop.fill"
        case .electrical: return "bolt.fill"
        case .hvac: return "thermometer"
        case .structural: return "building.2.fill"
        case .equipment: return "wrench.and.screwdriver.fill"
        case .safety: return "shield.fill"
        case .cleaning: return "sparkles"
        case .other: return "questionmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .plumbing: return .blue
        case .electrical: return .yellow
        case .hvac: return .orange
        case .structural: return .brown
        case .equipment: return .purple
        case .safety: return .red
        case .cleaning: return .green
        case .other: return .gray
        }
    }
}

enum MaintenancePriority: String, CaseIterable, Codable, Hashable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    case emergency = "Emergency"
    
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        case .emergency: return .purple
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "arrow.down.circle.fill"
        case .medium: return "minus.circle.fill"
        case .high: return "arrow.up.circle.fill"
        case .urgent: return "exclamationmark.triangle.fill"
        case .emergency: return "exclamationmark.octagon.fill"
        }
    }
}

enum MaintenanceStatus: String, CaseIterable, Codable, Hashable {
    case open = "Open"
    case inProgress = "In Progress"
    case pendingApproval = "Pending Approval"
    case completed = "Completed"
    case cancelled = "Cancelled"
    case onHold = "On Hold"
    
    var color: Color {
        switch self {
        case .open: return .blue
        case .inProgress: return .orange
        case .pendingApproval: return .yellow
        case .completed: return .green
        case .cancelled: return .red
        case .onHold: return .gray
        }
    }
    
    var icon: String {
        switch self {
        case .open: return "circle.fill"
        case .inProgress: return "clock.fill"
        case .pendingApproval: return "checkmark.circle.fill"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        case .onHold: return "pause.circle.fill"
        }
    }
}

enum EquipmentCategory: String, CaseIterable, Codable, Hashable {
    case medical = "Medical"
    case kitchen = "Kitchen"
    case laundry = "Laundry"
    case cleaning = "Cleaning"
    case safety = "Safety"
    case hvac = "HVAC"
    case electrical = "Electrical"
    case plumbing = "Plumbing"
    case furniture = "Furniture"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .medical: return "cross.fill"
        case .kitchen: return "fork.knife"
        case .laundry: return "washer.fill"
        case .cleaning: return "sparkles"
        case .safety: return "shield.fill"
        case .hvac: return "thermometer"
        case .electrical: return "bolt.fill"
        case .plumbing: return "drop.fill"
        case .furniture: return "chair.fill"
        case .other: return "questionmark.circle.fill"
        }
    }
}

enum EquipmentStatus: String, CaseIterable, Codable, Hashable {
    case operational = "Operational"
    case maintenance = "Under Maintenance"
    case outOfOrder = "Out of Order"
    case retired = "Retired"
    
    var color: Color {
        switch self {
        case .operational: return .green
        case .maintenance: return .orange
        case .outOfOrder: return .red
        case .retired: return .gray
        }
    }
}

enum MaintenanceType: String, CaseIterable, Codable, Hashable {
    case preventive = "Preventive"
    case corrective = "Corrective"
    case emergency = "Emergency"
    case inspection = "Inspection"
    case repair = "Repair"
    case replacement = "Replacement"
    
    var icon: String {
        switch self {
        case .preventive: return "calendar"
        case .corrective: return "wrench.fill"
        case .emergency: return "exclamationmark.triangle.fill"
        case .inspection: return "magnifyingglass"
        case .repair: return "hammer.fill"
        case .replacement: return "arrow.clockwise"
        }
    }
}

enum AuditAction: String, CaseIterable, Codable, Hashable {
    case created = "Created"
    case updated = "Updated"
    case statusChanged = "Status Changed"
    case assigned = "Assigned"
    case completed = "Completed"
    case deleted = "Deleted"
    case restored = "Restored"
    
    var icon: String {
        switch self {
        case .created: return "plus.circle.fill"
        case .updated: return "pencil.circle.fill"
        case .statusChanged: return "arrow.clockwise.circle.fill"
        case .assigned: return "person.badge.plus"
        case .completed: return "checkmark.circle.fill"
        case .deleted: return "trash.circle.fill"
        case .restored: return "arrow.uturn.backward.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .created: return .blue
        case .updated: return .orange
        case .statusChanged: return .purple
        case .assigned: return .green
        case .completed: return .green
        case .deleted: return .red
        case .restored: return .blue
        }
    }
}

// MARK: - Call-Out Models

@Model
class CallOutRequest {
    var id: UUID
    var title: String
    var requestDescription: String
    var careHome: String
    var room: String
    var issue: String
    var priority: CallOutPriority
    var status: CallOutStatus
    var requestedBy: String
    var assignedTo: String?
    var headOfficeUsers: [String]
    var location: CallOutLocation
    var createdAt: Date
    var updatedAt: Date
    var assignedAt: Date?
    var startedAt: Date?
    var completedAt: Date?
    var estimatedArrival: Date?
    var actualArrival: Date?
    var estimatedDuration: TimeInterval?
    var actualDuration: TimeInterval?
    var notes: [CallOutNote]
    var trackingUpdates: [CallOutTrackingUpdate]
    var isDeleted: Bool
    var deletedAt: Date?
    var deletedBy: String?
    
    init(
        title: String,
        description: String,
        careHome: String,
        room: String,
        issue: String,
        priority: CallOutPriority,
        requestedBy: String,
        headOfficeUsers: [String] = [],
        location: CallOutLocation
    ) {
        self.id = UUID()
        self.title = title
        self.requestDescription = description
        self.careHome = careHome
        self.room = room
        self.issue = issue
        self.priority = priority
        self.status = .requested
        self.requestedBy = requestedBy
        self.assignedTo = nil
        self.headOfficeUsers = headOfficeUsers
        self.location = location
        self.createdAt = Date()
        self.updatedAt = Date()
        self.assignedAt = nil
        self.startedAt = nil
        self.completedAt = nil
        self.estimatedArrival = nil
        self.actualArrival = nil
        self.estimatedDuration = nil
        self.actualDuration = nil
        self.notes = []
        self.trackingUpdates = []
        self.isDeleted = false
        self.deletedAt = nil
        self.deletedBy = nil
    }
}

@Model
class CallOutNote {
    var id: UUID
    var content: String
    var author: String
    var createdAt: Date
    var callOutRequest: CallOutRequest?
    
    init(content: String, author: String) {
        self.id = UUID()
        self.content = content
        self.author = author
        self.createdAt = Date()
        self.callOutRequest = nil
    }
}

@Model
class CallOutTrackingUpdate {
    var id: UUID
    var latitude: Double
    var longitude: Double
    var timestamp: Date
    var estimatedArrival: Date?
    var distanceFromDestination: Double?
    var callOutRequest: CallOutRequest?
    
    init(latitude: Double, longitude: Double, estimatedArrival: Date? = nil, distanceFromDestination: Double? = nil) {
        self.id = UUID()
        self.latitude = latitude
        self.longitude = longitude
        self.timestamp = Date()
        self.estimatedArrival = estimatedArrival
        self.distanceFromDestination = distanceFromDestination
        self.callOutRequest = nil
    }
}

@Model
class CallOutLocation {
    var id: UUID
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double
    var careHomeId: String
    
    init(name: String, address: String, latitude: Double, longitude: Double, careHomeId: String) {
        self.id = UUID()
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.careHomeId = careHomeId
    }
}

@Model
class MaintenancePerson {
    var id: UUID
    var name: String
    var email: String
    var phoneNumber: String
    var isOnCall: Bool
    var currentLocation: CallOutLocation?
    var skills: [MaintenanceCategory]
    var availability: MaintenancePersonAvailability
    var lastActiveAt: Date
    var isDeleted: Bool
    var deletedAt: Date?
    
    init(
        name: String,
        email: String,
        phoneNumber: String,
        skills: [MaintenanceCategory] = [],
        availability: MaintenancePersonAvailability = .available
    ) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.phoneNumber = phoneNumber
        self.isOnCall = false
        self.currentLocation = nil
        self.skills = skills
        self.availability = availability
        self.lastActiveAt = Date()
        self.isDeleted = false
        self.deletedAt = nil
    }
}

// MARK: - On-Call Schedule Models

@Model
class OnCallSchedule {
    var id: UUID
    var maintenancePerson: String
    var dayOfWeek: DayOfWeek
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(maintenancePerson: String, dayOfWeek: DayOfWeek, isActive: Bool = true) {
        self.id = UUID()
        self.maintenancePerson = maintenancePerson
        self.dayOfWeek = dayOfWeek
        self.isActive = isActive
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

enum DayOfWeek: String, CaseIterable, Codable, Hashable {
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"
    
    var weekdayNumber: Int {
        switch self {
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        case .sunday: return 1
        }
    }
    
    var icon: String {
        switch self {
        case .monday: return "1.circle.fill"
        case .tuesday: return "2.circle.fill"
        case .wednesday: return "3.circle.fill"
        case .thursday: return "4.circle.fill"
        case .friday: return "5.circle.fill"
        case .saturday: return "6.circle.fill"
        case .sunday: return "7.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .monday: return .blue
        case .tuesday: return .green
        case .wednesday: return .orange
        case .thursday: return .purple
        case .friday: return .red
        case .saturday: return .pink
        case .sunday: return .indigo
        }
    }
}

// MARK: - Call-Out Enums

enum CallOutPriority: String, CaseIterable, Codable, Hashable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    case emergency = "Emergency"
    
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        case .emergency: return .purple
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "arrow.down.circle.fill"
        case .medium: return "minus.circle.fill"
        case .high: return "arrow.up.circle.fill"
        case .urgent: return "exclamationmark.triangle.fill"
        case .emergency: return "exclamationmark.octagon.fill"
        }
    }
}

enum CallOutStatus: String, CaseIterable, Codable, Hashable {
    case requested = "Requested"
    case assigned = "Assigned"
    case enRoute = "En Route"
    case arrived = "Arrived"
    case inProgress = "In Progress"
    case completed = "Completed"
    case cancelled = "Cancelled"
    
    var color: Color {
        switch self {
        case .requested: return .blue
        case .assigned: return .orange
        case .enRoute: return .purple
        case .arrived: return .green
        case .inProgress: return .yellow
        case .completed: return .green
        case .cancelled: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .requested: return "bell.fill"
        case .assigned: return "person.badge.plus"
        case .enRoute: return "car.fill"
        case .arrived: return "location.fill"
        case .inProgress: return "wrench.and.screwdriver.fill"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}

enum MaintenancePersonAvailability: String, CaseIterable, Codable, Hashable {
    case available = "Available"
    case busy = "Busy"
    case onCall = "On Call"
    case offline = "Offline"
    
    var color: Color {
        switch self {
        case .available: return .green
        case .busy: return .orange
        case .onCall: return .blue
        case .offline: return .gray
        }
    }
    
    var icon: String {
        switch self {
        case .available: return "checkmark.circle.fill"
        case .busy: return "clock.fill"
        case .onCall: return "phone.fill"
        case .offline: return "xmark.circle.fill"
        }
    }
}
