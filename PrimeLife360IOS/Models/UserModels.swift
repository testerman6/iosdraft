//
//  UserModels.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import SwiftData

// MARK: - User Profile Model
@Model
class UserProfile {
    var id: UUID
    var firebaseUID: String? // Store Firebase Auth UID for document operations
    var firstName: String
    var lastName: String
    var email: String
    var phoneNumber: String
    var profileImageData: Data?
    var role: UserRole
    var department: String
    var employeeId: String
    var hireDate: Date
    var isActive: Bool
    var preferences: UserPreferences
    var createdAt: Date
    var updatedAt: Date
    var careHomeId: String
    var verificationStatus: UserVerificationStatus
    var familyApprovalStatus: FamilyApprovalStatus?
    var approvedBy: String?
    var approvedAt: Date?
    
    init(firstName: String, lastName: String, email: String, phoneNumber: String, role: UserRole, department: String, employeeId: String, hireDate: Date, careHomeId: String) {
        self.id = UUID()
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phoneNumber = phoneNumber
        self.role = role
        self.department = department
        self.employeeId = employeeId
        self.hireDate = hireDate
        self.isActive = true
        self.preferences = UserPreferences()
        self.createdAt = Date()
        self.updatedAt = Date()
        self.careHomeId = careHomeId
        self.verificationStatus = .pending
        self.familyApprovalStatus = nil
        self.approvedBy = nil
        self.approvedAt = nil
    }
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
    
    var initials: String {
        let firstInitial = firstName.isEmpty ? "" : String(firstName.prefix(1))
        let lastInitial = lastName.isEmpty ? "" : String(lastName.prefix(1))
        return "\(firstInitial)\(lastInitial)".uppercased()
    }
}

// MARK: - User Role Enum
enum UserRole: String, CaseIterable, Codable {
    case resident = "Resident"
    case family = "Family"
    case carer = "Carer"
    case manager = "Manager"
    case maintenance = "Maintenance"
    case headOffice = "Head Office"
    case admin = "Admin"
    
    var icon: String {
        switch self {
        case .resident:
            return "person.circle"
        case .family:
            return "person.2.circle"
        case .carer:
            return "heart.circle"
        case .manager:
            return "person.badge.plus"
        case .maintenance:
            return "wrench.and.screwdriver"
        case .headOffice:
            return "building.2"
        case .admin:
            return "person.badge.shield.checkmark"
        }
    }
    
    var color: String {
        switch self {
        case .resident:
            return "blue"
        case .family:
            return "green"
        case .carer:
            return "teal"
        case .manager:
            return "orange"
        case .maintenance:
            return "purple"
        case .headOffice:
            return "indigo"
        case .admin:
            return "red"
        }
    }
    
    var displayName: String {
        switch self {
        case .headOffice:
            return "Head Office"
        default:
            return self.rawValue
        }
    }
    
    // MARK: - Permission System
    var permissions: UserPermissions {
        switch self {
        case .resident:
            return UserPermissions(
                familyEngagement: true,
                maintenance: false,
                incidentReports: false,
                wellbeingPlans: false,
                riskAssessments: false,
                audits: false,
                staffing: false,
                preventiveMaintenance: false,
                careQuality: false,
                analytics: false
            )
        case .family:
            return UserPermissions(
                familyEngagement: true, // Requires manager approval
                maintenance: false,
                incidentReports: false,
                wellbeingPlans: false,
                riskAssessments: false,
                audits: false,
                staffing: false,
                preventiveMaintenance: false,
                careQuality: false,
                analytics: false
            )
        case .carer:
            return UserPermissions(
                familyEngagement: false,
                maintenance: true, // Add/delete own entries only
                incidentReports: true, // View only
                wellbeingPlans: true, // View only
                riskAssessments: true, // View only
                audits: false,
                staffing: true, // View only
                preventiveMaintenance: false,
                careQuality: false,
                analytics: false
            )
        case .manager:
            return UserPermissions(
                familyEngagement: true,
                maintenance: true, // Full access
                incidentReports: true, // Full access
                wellbeingPlans: true, // Full access
                riskAssessments: true, // Full access
                audits: true, // Request audits
                staffing: true, // Full access
                preventiveMaintenance: true, // Full access
                careQuality: true, // Full access
                analytics: true // Full access
            )
        case .maintenance:
            return UserPermissions(
                familyEngagement: false,
                maintenance: true, // Full access
                incidentReports: false,
                wellbeingPlans: false,
                riskAssessments: false,
                audits: true, // Full access
                staffing: false,
                preventiveMaintenance: true, // Full access
                careQuality: true, // Full access
                analytics: false
            )
        case .headOffice, .admin:
            return UserPermissions(
                familyEngagement: true,
                maintenance: true,
                incidentReports: true,
                wellbeingPlans: true,
                riskAssessments: true,
                audits: true,
                staffing: true,
                preventiveMaintenance: true,
                careQuality: true,
                analytics: true
            )
        }
    }
}

// MARK: - User Permissions
struct UserPermissions: Codable {
    let familyEngagement: Bool
    let maintenance: Bool
    let incidentReports: Bool
    let wellbeingPlans: Bool
    let riskAssessments: Bool
    let audits: Bool
    let staffing: Bool
    let preventiveMaintenance: Bool
    let careQuality: Bool
    let analytics: Bool
}

// MARK: - User Preferences
struct UserPreferences: Codable {
    var theme: AppTheme
    var notifications: NotificationSettings
    var privacy: PrivacySettings
    var accessibility: AccessibilitySettings
    
    init() {
        self.theme = .system
        self.notifications = NotificationSettings()
        self.privacy = PrivacySettings()
        self.accessibility = AccessibilitySettings()
    }
}

// MARK: - App Theme
enum AppTheme: String, CaseIterable, Codable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}

// MARK: - Notification Settings
struct NotificationSettings: Codable {
    var pushNotifications: Bool
    var emailNotifications: Bool
    var smsNotifications: Bool
    var maintenanceAlerts: Bool
    var incidentAlerts: Bool
    var carePlanUpdates: Bool
    var familyMessages: Bool
    var systemUpdates: Bool
    var quietHours: Bool
    var quietStartTime: String
    var quietEndTime: String
    
    init() {
        self.pushNotifications = true
        self.emailNotifications = true
        self.smsNotifications = false
        self.maintenanceAlerts = true
        self.incidentAlerts = true
        self.carePlanUpdates = true
        self.familyMessages = true
        self.systemUpdates = true
        self.quietHours = false
        self.quietStartTime = "22:00"
        self.quietEndTime = "07:00"
    }
}

// MARK: - Privacy Settings
struct PrivacySettings: Codable {
    var shareLocation: Bool
    var shareActivity: Bool
    var allowAnalytics: Bool
    var allowCrashReports: Bool
    
    init() {
        self.shareLocation = false
        self.shareActivity = true
        self.allowAnalytics = true
        self.allowCrashReports = true
    }
}

// MARK: - Accessibility Settings
struct AccessibilitySettings: Codable {
    var largerText: Bool
    var highContrast: Bool
    var reduceMotion: Bool
    var voiceOver: Bool
    
    init() {
        self.largerText = false
        self.highContrast = false
        self.reduceMotion = false
        self.voiceOver = false
    }
}

// MARK: - Notification Priority
enum NotificationPriority: String, CaseIterable, Codable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    case urgent = "Urgent"
    
    var icon: String {
        switch self {
        case .low:
            return "arrow.down.circle"
        case .normal:
            return "circle"
        case .high:
            return "arrow.up.circle"
        case .urgent:
            return "exclamationmark.triangle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .low:
            return "gray"
        case .normal:
            return "blue"
        case .high:
            return "orange"
        case .urgent:
            return "red"
        }
    }
}

// MARK: - App Notification Type
enum AppNotificationType: String, CaseIterable, Codable {
    case maintenance = "Maintenance"
    case incident = "Incident"
    case carePlan = "Care Plan"
    case familyMessage = "Family Message"
    case system = "System"
    case reminder = "Reminder"
    case alert = "Alert"
    case update = "Update"
    case account = "Account"
    
    var icon: String {
        switch self {
        case .maintenance:
            return "wrench.and.screwdriver"
        case .incident:
            return "exclamationmark.triangle"
        case .carePlan:
            return "heart.text.square"
        case .familyMessage:
            return "message"
        case .system:
            return "gear"
        case .reminder:
            return "bell"
        case .alert:
            return "exclamationmark.circle"
        case .update:
            return "arrow.clockwise"
        case .account:
            return "person.badge.plus"
        }
    }
    
    var color: String {
        switch self {
        case .maintenance:
            return "orange"
        case .incident:
            return "red"
        case .carePlan:
            return "green"
        case .familyMessage:
            return "blue"
        case .system:
            return "gray"
        case .reminder:
            return "purple"
        case .alert:
            return "red"
        case .update:
            return "teal"
        case .account:
            return "blue"
        }
    }
}

// MARK: - App Notification Model
@Model
class AppNotification {
    var id: UUID
    var title: String
    var message: String
    var type: AppNotificationType
    var priority: NotificationPriority
    var isRead: Bool
    var actionRequired: Bool
    var relatedEntityId: String?
    var relatedEntityType: String?
    var createdAt: Date
    var readAt: Date?
    var expiresAt: Date?
    
    init(title: String, message: String, type: AppNotificationType, priority: NotificationPriority = .normal, actionRequired: Bool = false, relatedEntityId: String? = nil, relatedEntityType: String? = nil, expiresAt: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.message = message
        self.type = type
        self.priority = priority
        self.isRead = false
        self.actionRequired = actionRequired
        self.relatedEntityId = relatedEntityId
        self.relatedEntityType = relatedEntityType
        self.createdAt = Date()
        self.expiresAt = expiresAt
    }
}

// MARK: - Resident Model
@Model
class Resident: Codable {
    var id: UUID
    var firstName: String
    var lastName: String
    var dateOfBirth: Date
    var roomNumber: String
    var admissionDate: Date
    var profileImageData: Data?
    var medicalConditionsString: String
    var allergiesString: String
    var emergencyContact: String
    var emergencyPhone: String
    var careLevel: CareLevel
    var mobilityStatus: MobilityStatus
    var dietaryRequirements: String?
    var medicationRequirementsString: String
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(firstName: String, lastName: String, dateOfBirth: Date, roomNumber: String, admissionDate: Date = Date(), medicalConditions: [String] = [], allergies: [String] = [], emergencyContact: String = "", emergencyPhone: String = "", careLevel: CareLevel = .standard, mobilityStatus: MobilityStatus = .independent, dietaryRequirements: String? = nil, medicationRequirements: [String] = []) {
        self.id = UUID()
        self.firstName = firstName
        self.lastName = lastName
        self.dateOfBirth = dateOfBirth
        self.roomNumber = roomNumber
        self.admissionDate = admissionDate
        self.profileImageData = nil
        self.medicalConditionsString = medicalConditions.joined(separator: ",")
        self.allergiesString = allergies.joined(separator: ",")
        self.emergencyContact = emergencyContact
        self.emergencyPhone = emergencyPhone
        self.careLevel = careLevel
        self.mobilityStatus = mobilityStatus
        self.dietaryRequirements = dietaryRequirements
        self.medicationRequirementsString = medicationRequirements.joined(separator: ",")
        self.isActive = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
    
    var initials: String {
        let firstInitial = firstName.isEmpty ? "" : String(firstName.prefix(1))
        let lastInitial = lastName.isEmpty ? "" : String(lastName.prefix(1))
        return "\(firstInitial)\(lastInitial)".uppercased()
    }
    
    var age: Int {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return ageComponents.year ?? 0
    }
    
    // Computed properties for array access
    var medicalConditions: [String] {
        get { medicalConditionsString.isEmpty ? [] : medicalConditionsString.components(separatedBy: ",") }
        set { medicalConditionsString = newValue.joined(separator: ",") }
    }
    
    var allergies: [String] {
        get { allergiesString.isEmpty ? [] : allergiesString.components(separatedBy: ",") }
        set { allergiesString = newValue.joined(separator: ",") }
    }
    
    var medicationRequirements: [String] {
        get { medicationRequirementsString.isEmpty ? [] : medicationRequirementsString.components(separatedBy: ",") }
        set { medicationRequirementsString = newValue.joined(separator: ",") }
    }
    
    // MARK: - Codable Implementation
    enum CodingKeys: String, CodingKey {
        case id, firstName, lastName, dateOfBirth, roomNumber, admissionDate
        case profileImageData, medicalConditionsString, allergiesString, emergencyContact
        case emergencyPhone, careLevel, mobilityStatus, dietaryRequirements
        case medicationRequirementsString, isActive, createdAt, updatedAt
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        firstName = try container.decode(String.self, forKey: .firstName)
        lastName = try container.decode(String.self, forKey: .lastName)
        dateOfBirth = try container.decode(Date.self, forKey: .dateOfBirth)
        roomNumber = try container.decode(String.self, forKey: .roomNumber)
        admissionDate = try container.decode(Date.self, forKey: .admissionDate)
        profileImageData = try container.decodeIfPresent(Data.self, forKey: .profileImageData)
        // Handle both old array format and new string format for backward compatibility
        if let medicalConditionsArray = try? container.decode([String].self, forKey: .medicalConditionsString) {
            medicalConditionsString = medicalConditionsArray.joined(separator: ",")
        } else {
            medicalConditionsString = try container.decodeIfPresent(String.self, forKey: .medicalConditionsString) ?? ""
        }
        
        if let allergiesArray = try? container.decode([String].self, forKey: .allergiesString) {
            allergiesString = allergiesArray.joined(separator: ",")
        } else {
            allergiesString = try container.decodeIfPresent(String.self, forKey: .allergiesString) ?? ""
        }
        
        emergencyContact = try container.decode(String.self, forKey: .emergencyContact)
        emergencyPhone = try container.decode(String.self, forKey: .emergencyPhone)
        careLevel = try container.decode(CareLevel.self, forKey: .careLevel)
        mobilityStatus = try container.decode(MobilityStatus.self, forKey: .mobilityStatus)
        dietaryRequirements = try container.decodeIfPresent(String.self, forKey: .dietaryRequirements)
        
        if let medicationArray = try? container.decode([String].self, forKey: .medicationRequirementsString) {
            medicationRequirementsString = medicationArray.joined(separator: ",")
        } else {
            medicationRequirementsString = try container.decodeIfPresent(String.self, forKey: .medicationRequirementsString) ?? ""
        }
        isActive = try container.decode(Bool.self, forKey: .isActive)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(firstName, forKey: .firstName)
        try container.encode(lastName, forKey: .lastName)
        try container.encode(dateOfBirth, forKey: .dateOfBirth)
        try container.encode(roomNumber, forKey: .roomNumber)
        try container.encode(admissionDate, forKey: .admissionDate)
        try container.encodeIfPresent(profileImageData, forKey: .profileImageData)
        try container.encode(medicalConditionsString, forKey: .medicalConditionsString)
        try container.encode(allergiesString, forKey: .allergiesString)
        try container.encode(emergencyContact, forKey: .emergencyContact)
        try container.encode(emergencyPhone, forKey: .emergencyPhone)
        try container.encode(careLevel, forKey: .careLevel)
        try container.encode(mobilityStatus, forKey: .mobilityStatus)
        try container.encodeIfPresent(dietaryRequirements, forKey: .dietaryRequirements)
        try container.encode(medicationRequirementsString, forKey: .medicationRequirementsString)
        try container.encode(isActive, forKey: .isActive)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
    }
}

// MARK: - Care Level Enum
enum CareLevel: String, CaseIterable, Codable {
    case independent = "Independent"
    case assisted = "Assisted Living"
    case standard = "Standard Care"
    case high = "High Care"
    case dementia = "Dementia Care"
    case palliative = "Palliative Care"
    
    var icon: String {
        switch self {
        case .independent:
            return "person"
        case .assisted:
            return "person.badge.plus"
        case .standard:
            return "heart"
        case .high:
            return "cross.case"
        case .dementia:
            return "brain.head.profile"
        case .palliative:
            return "heart.circle"
        }
    }
    
    var color: String {
        switch self {
        case .independent:
            return "green"
        case .assisted:
            return "blue"
        case .standard:
            return "teal"
        case .high:
            return "orange"
        case .dementia:
            return "purple"
        case .palliative:
            return "red"
        }
    }
}

// MARK: - Mobility Status Enum
enum MobilityStatus: String, CaseIterable, Codable {
    case independent = "Independent"
    case walkingAid = "Walking Aid"
    case wheelchair = "Wheelchair"
    case bedbound = "Bedbound"
    case restricted = "Restricted"
    
    var icon: String {
        switch self {
        case .independent:
            return "figure.walk"
        case .walkingAid:
            return "figure.walk.cane"
        case .wheelchair:
            return "figure.wheelchair"
        case .bedbound:
            return "bed.double"
        case .restricted:
            return "figure.stand"
        }
    }
    
    var color: String {
        switch self {
        case .independent:
            return "green"
        case .walkingAid:
            return "blue"
        case .wheelchair:
            return "orange"
        case .bedbound:
            return "red"
        case .restricted:
            return "yellow"
        }
    }
}

// MARK: - User Verification Status
enum UserVerificationStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case approved = "Approved"
    case rejected = "Rejected"
    
    var icon: String {
        switch self {
        case .pending:
            return "clock"
        case .approved:
            return "checkmark.circle"
        case .rejected:
            return "xmark.circle"
        }
    }
    
    var color: String {
        switch self {
        case .pending:
            return "orange"
        case .approved:
            return "green"
        case .rejected:
            return "red"
        }
    }
}

// MARK: - Family Approval Status
enum FamilyApprovalStatus: String, CaseIterable, Codable {
    case notRequired = "Not Required"
    case pending = "Pending"
    case approved = "Approved"
    case rejected = "Rejected"
    
    var icon: String {
        switch self {
        case .notRequired:
            return "minus.circle"
        case .pending:
            return "clock"
        case .approved:
            return "checkmark.circle"
        case .rejected:
            return "xmark.circle"
        }
    }
    
    var color: String {
        switch self {
        case .notRequired:
            return "gray"
        case .pending:
            return "orange"
        case .approved:
            return "green"
        case .rejected:
            return "red"
        }
    }
}

// MARK: - Care Home Model
struct CareHome: Identifiable, Codable {
    let id: String
    let name: String
    let address: String
    let city: String
    let postcode: String
    let phoneNumber: String
    let email: String
    let managerName: String
    let capacity: Int
    let isActive: Bool
    
    var fullAddress: String {
        return "\(address), \(city), \(postcode)"
    }
}

// MARK: - PrimeLife Care Homes Data
struct PrimeLifeCareHomes {
    static let allCareHomes: [CareHome] = [
        CareHome(
            id: "PL001",
            name: "Acorn Close",
            address: "Acorn Close",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4567",
            email: "acorn.close@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL002",
            name: "Ashlands",
            address: "Ashlands",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4568",
            email: "ashlands@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL003",
            name: "Barons Park",
            address: "Barons Park",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4569",
            email: "barons.park@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL004",
            name: "Beechlands",
            address: "Beechlands",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4570",
            email: "beechlands@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL005",
            name: "Birch Green",
            address: "Birch Green",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4571",
            email: "birch.green@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL006",
            name: "Brackendale House",
            address: "Brackendale House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4572",
            email: "brackendale.house@primelife.care",
            managerName: "Care Manager",
            capacity: 50,
            isActive: true
        ),
        CareHome(
            id: "PL007",
            name: "Brockshill Cottages",
            address: "Brockshill Cottages",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4573",
            email: "brockshill.cottages@primelife.care",
            managerName: "Care Manager",
            capacity: 30,
            isActive: true
        ),
        CareHome(
            id: "PL008",
            name: "Brockshill Woodlands",
            address: "Brockshill Woodlands",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4574",
            email: "brockshill.woodlands@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL009",
            name: "Byron House",
            address: "Byron House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4575",
            email: "byron.house@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL010",
            name: "Chamberlaine Court",
            address: "Chamberlaine Court",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4576",
            email: "chamberlaine.court@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL011",
            name: "Charnwood Oaks",
            address: "Charnwood Oaks",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4577",
            email: "charnwood.oaks@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL012",
            name: "Cherry Tree Lodge",
            address: "Cherry Tree Lodge",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4578",
            email: "cherry.tree.lodge@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL013",
            name: "Chestnut House",
            address: "Chestnut House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4579",
            email: "chestnut.house@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL014",
            name: "Chestnut View",
            address: "Chestnut View",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4580",
            email: "chestnut.view@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL015",
            name: "Clarence House",
            address: "Clarence House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4581",
            email: "clarence.house@primelife.care",
            managerName: "Care Manager",
            capacity: 50,
            isActive: true
        ),
        CareHome(
            id: "PL016",
            name: "Fir Close",
            address: "Fir Close",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4582",
            email: "fir.close@primelife.care",
            managerName: "Care Manager",
            capacity: 30,
            isActive: true
        ),
        CareHome(
            id: "PL017",
            name: "Gilby House",
            address: "Gilby House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4583",
            email: "gilby.house@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL018",
            name: "Glengarriff House",
            address: "Glengarriff House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4584",
            email: "glengarriff.house@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL019",
            name: "Hawkhurst",
            address: "Hawkhurst",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4585",
            email: "hawkhurst@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL020",
            name: "Holmes Court",
            address: "Holmes Court",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4586",
            email: "holmes.court@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL021",
            name: "Holmes House",
            address: "Holmes House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4587",
            email: "holmes.house@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL022",
            name: "Island Place",
            address: "Island Place",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4588",
            email: "island.place@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL023",
            name: "Kirklees",
            address: "Kirklees",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4589",
            email: "kirklees@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL024",
            name: "Little Acres",
            address: "Little Acres",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4590",
            email: "little.acres@primelife.care",
            managerName: "Care Manager",
            capacity: 30,
            isActive: true
        ),
        CareHome(
            id: "PL025",
            name: "Loran House",
            address: "Loran House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4591",
            email: "loran.house@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL026",
            name: "Lowfield House",
            address: "Lowfield House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4592",
            email: "lowfield.house@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL027",
            name: "Lutterworth Country House",
            address: "Lutterworth Country House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4593",
            email: "lutterworth.country.house@primelife.care",
            managerName: "Care Manager",
            capacity: 50,
            isActive: true
        ),
        CareHome(
            id: "PL028",
            name: "Lyndon Croft",
            address: "Lyndon Croft",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4594",
            email: "lyndon.croft@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL029",
            name: "Manor House",
            address: "Manor House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4595",
            email: "manor.house@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL030",
            name: "Meadow View (Alcester)",
            address: "Meadow View",
            city: "Alcester",
            postcode: "Various",
            phoneNumber: "020 7123 4596",
            email: "meadow.view.alcester@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL031",
            name: "Meadow View Cottages",
            address: "Meadow View Cottages",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4597",
            email: "meadow.view.cottages@primelife.care",
            managerName: "Care Manager",
            capacity: 30,
            isActive: true
        ),
        CareHome(
            id: "PL032",
            name: "Middlefield House",
            address: "Middlefield House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4598",
            email: "middlefield.house@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL033",
            name: "Mill House",
            address: "Mill House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4599",
            email: "mill.house@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL034",
            name: "Mill House Cottages",
            address: "Mill House Cottages",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4600",
            email: "mill.house.cottages@primelife.care",
            managerName: "Care Manager",
            capacity: 30,
            isActive: true
        ),
        CareHome(
            id: "PL035",
            name: "Oakdene",
            address: "Oakdene",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4601",
            email: "oakdene@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL036",
            name: "Old Station Close",
            address: "Old Station Close",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4602",
            email: "old.station.close@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL037",
            name: "Oval House",
            address: "Oval House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4603",
            email: "oval.house@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL038",
            name: "Peaker Park Care Village",
            address: "Peaker Park Care Village",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4604",
            email: "peaker.park.care.village@primelife.care",
            managerName: "Care Manager",
            capacity: 60,
            isActive: true
        ),
        CareHome(
            id: "PL039",
            name: "Phoenix Park Care Village",
            address: "Phoenix Park Care Village",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4605",
            email: "phoenix.park.care.village@primelife.care",
            managerName: "Care Manager",
            capacity: 60,
            isActive: true
        ),
        CareHome(
            id: "PL040",
            name: "River Meadows",
            address: "River Meadows",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4606",
            email: "river.meadows@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL041",
            name: "Riversway",
            address: "Riversway",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4607",
            email: "riversway@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL042",
            name: "Rutland Care Village",
            address: "Rutland Care Village",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4608",
            email: "rutland.care.village@primelife.care",
            managerName: "Care Manager",
            capacity: 55,
            isActive: true
        ),
        CareHome(
            id: "PL043",
            name: "Seacroft Court",
            address: "Seacroft Court",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4609",
            email: "seacroft.court@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL044",
            name: "South Street",
            address: "South Street",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4610",
            email: "south.street@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL045",
            name: "Southfield House",
            address: "Southfield House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4611",
            email: "southfield.house@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL046",
            name: "Springhill",
            address: "Springhill",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4612",
            email: "springhill@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL047",
            name: "St Georges",
            address: "St Georges",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4613",
            email: "st.georges@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL048",
            name: "St Michaels",
            address: "St Michaels",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4614",
            email: "st.michaels@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL049",
            name: "St Oggs",
            address: "St Oggs",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4615",
            email: "st.oggs@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL050",
            name: "Stoneygate Oaklands",
            address: "Stoneygate Oaklands",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4616",
            email: "stoneygate.oaklands@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL051",
            name: "Stoneygate Road",
            address: "Stoneygate Road",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4617",
            email: "stoneygate.road@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL052",
            name: "Tamar House",
            address: "Tamar House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4618",
            email: "tamar.house@primelife.care",
            managerName: "Care Manager",
            capacity: 42,
            isActive: true
        ),
        CareHome(
            id: "PL053",
            name: "Tanworth Court",
            address: "Tanworth Court",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4619",
            email: "tanworth.court@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL054",
            name: "The Fieldings",
            address: "The Fieldings",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4620",
            email: "the.fieldings@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL055",
            name: "The Hollies",
            address: "The Hollies",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4621",
            email: "the.hollies@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL056",
            name: "The Mews",
            address: "The Mews",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4622",
            email: "the.mews@primelife.care",
            managerName: "Care Manager",
            capacity: 30,
            isActive: true
        ),
        CareHome(
            id: "PL057",
            name: "The Mount",
            address: "The Mount",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4623",
            email: "the.mount@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        ),
        CareHome(
            id: "PL058",
            name: "The Old Rectory",
            address: "The Old Rectory",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4624",
            email: "the.old.rectory@primelife.care",
            managerName: "Care Manager",
            capacity: 50,
            isActive: true
        ),
        CareHome(
            id: "PL059",
            name: "Vinegar House",
            address: "Vinegar House",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4625",
            email: "vinegar.house@primelife.care",
            managerName: "Care Manager",
            capacity: 38,
            isActive: true
        ),
        CareHome(
            id: "PL060",
            name: "Welholme Road",
            address: "Welholme Road",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4626",
            email: "welholme.road@primelife.care",
            managerName: "Care Manager",
            capacity: 40,
            isActive: true
        ),
        CareHome(
            id: "PL061",
            name: "Westerlands Care Village",
            address: "Westerlands Care Village",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4627",
            email: "westerlands.care.village@primelife.care",
            managerName: "Care Manager",
            capacity: 60,
            isActive: true
        ),
        CareHome(
            id: "PL062",
            name: "White Acres",
            address: "White Acres",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4628",
            email: "white.acres@primelife.care",
            managerName: "Care Manager",
            capacity: 35,
            isActive: true
        ),
        CareHome(
            id: "PL063",
            name: "Woodville Residential Care Home",
            address: "Woodville Residential Care Home",
            city: "Various",
            postcode: "Various",
            phoneNumber: "020 7123 4629",
            email: "woodville.residential.care.home@primelife.care",
            managerName: "Care Manager",
            capacity: 45,
            isActive: true
        )
    ]
}
