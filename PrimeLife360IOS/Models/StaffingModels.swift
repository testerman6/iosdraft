//
//  StaffingModels.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import Foundation
import SwiftData

// MARK: - Staff Model
@Model
class Staff {
    var id: UUID
    var employeeId: String
    var firstName: String
    var lastName: String
    var email: String
    var phoneNumber: String
    var address: String
    var profilePhoto: Data?
    var emergencyContacts: [EmergencyContact]
    var nextOfKin: NextOfKin?
    var bankingDetails: BankingDetails?
    var role: StaffRole
    var department: Department
    var employmentType: EmploymentType
    var hireDate: Date
    var probationEndDate: Date?
    var hourlyRate: Double
    var salary: Double?
    var niNumber: String
    var taxCode: String
    var isActive: Bool
    var qualifications: [StaffQualification]
    var skills: [StaffSkill]
    var availability: StaffAvailability?
    var performanceMetrics: StaffPerformance?
    var dbsCheck: DBSCheck?
    var rightToWork: RightToWorkDocument?
    var createdAt: Date
    var updatedAt: Date
    
    init(employeeId: String, firstName: String, lastName: String, email: String, phoneNumber: String, role: StaffRole, department: Department, employmentType: EmploymentType, hourlyRate: Double, hireDate: Date = Date()) {
        self.id = UUID()
        self.employeeId = employeeId
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phoneNumber = phoneNumber
        self.address = ""
        self.profilePhoto = nil
        self.emergencyContacts = []
        self.nextOfKin = nil
        self.bankingDetails = nil
        self.role = role
        self.department = department
        self.employmentType = employmentType
        self.hireDate = hireDate
        self.probationEndDate = nil
        self.hourlyRate = hourlyRate
        self.salary = nil
        self.niNumber = ""
        self.taxCode = ""
        self.isActive = true
        self.qualifications = []
        self.skills = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
    
    var displayName: String {
        "\(firstName) \(lastName.last?.uppercased() ?? "")"
    }
}

// MARK: - Shift Model
@Model
class Shift {
    var id: UUID
    var staffId: UUID?
    var shiftDate: Date
    var startTime: Date
    var endTime: Date
    var shiftType: ShiftType
    var status: ShiftStatus
    var location: String
    var department: Department
    var notes: String
    var breakDuration: Int // in minutes
    var overtimeHours: Double
    var isAgencyStaff: Bool
    var agencyName: String?
    var hourlyRate: Double
    var totalCost: Double
    var requiredQualifications: [String]
    var requiredSkills: [String]
    var genderPreference: GenderPreference?
    var languageRequirements: [String]
    var experienceLevel: ExperienceLevel?
    var specialRequirements: [String]
    var isRecurring: Bool
    var recurringPattern: RecurringPattern?
    var templateId: UUID?
    var createdAt: Date
    var updatedAt: Date
    
    init(shiftDate: Date, startTime: Date, endTime: Date, shiftType: ShiftType, location: String, department: Department, notes: String = "", isAgencyStaff: Bool = false, agencyName: String? = nil, hourlyRate: Double = 0.0) {
        self.id = UUID()
        self.staffId = nil
        self.shiftDate = shiftDate
        self.startTime = startTime
        self.endTime = endTime
        self.shiftType = shiftType
        self.status = .scheduled
        self.location = location
        self.department = department
        self.notes = notes
        self.breakDuration = 0
        self.overtimeHours = 0.0
        self.isAgencyStaff = isAgencyStaff
        self.agencyName = agencyName
        self.hourlyRate = hourlyRate
        self.totalCost = 0.0
        self.requiredQualifications = []
        self.requiredSkills = []
        self.genderPreference = nil
        self.languageRequirements = []
        self.experienceLevel = nil
        self.specialRequirements = []
        self.isRecurring = false
        self.recurringPattern = nil
        self.templateId = nil
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime) - TimeInterval(breakDuration * 60)
    }
    
    var durationHours: Double {
        duration / 3600
    }
    
    var isOvertime: Bool {
        durationHours > 8.0
    }
}

// MARK: - Schedule Model
@Model
class Schedule {
    var id: UUID
    var weekStarting: Date
    var location: String
    var shifts: [Shift]
    var totalHours: Double
    var totalCost: Double
    var isPublished: Bool
    var publishedAt: Date?
    var createdBy: String
    var createdAt: Date
    var updatedAt: Date
    
    init(weekStarting: Date, location: String, createdBy: String) {
        self.id = UUID()
        self.weekStarting = weekStarting
        self.location = location
        self.shifts = []
        self.totalHours = 0.0
        self.totalCost = 0.0
        self.isPublished = false
        self.publishedAt = nil
        self.createdBy = createdBy
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Staff Qualification Model
@Model
class StaffQualification {
    var id: UUID
    var staffId: UUID
    var qualificationName: String
    var issuingBody: String
    var issueDate: Date
    var expiryDate: Date?
    var certificateNumber: String
    var isMandatory: Bool
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(staffId: UUID, qualificationName: String, issuingBody: String, issueDate: Date, expiryDate: Date? = nil, certificateNumber: String, isMandatory: Bool = false) {
        self.id = UUID()
        self.staffId = staffId
        self.qualificationName = qualificationName
        self.issuingBody = issuingBody
        self.issueDate = issueDate
        self.expiryDate = expiryDate
        self.certificateNumber = certificateNumber
        self.isMandatory = isMandatory
        self.isActive = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Staff Skill Model
@Model
class StaffSkill {
    var id: UUID
    var staffId: UUID
    var skillName: String
    var skillLevel: SkillLevel
    var acquiredDate: Date
    var lastUsed: Date?
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(staffId: UUID, skillName: String, skillLevel: SkillLevel, acquiredDate: Date = Date()) {
        self.id = UUID()
        self.staffId = staffId
        self.skillName = skillName
        self.skillLevel = skillLevel
        self.acquiredDate = acquiredDate
        self.lastUsed = nil
        self.isActive = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Training Record Model
@Model
class TrainingRecord {
    var id: UUID
    var staffId: UUID
    var trainingName: String
    var trainingType: TrainingType
    var provider: String
    var startDate: Date
    var endDate: Date
    var status: TrainingStatus
    var score: Double?
    var certificateIssued: Bool
    var certificateNumber: String?
    var expiryDate: Date?
    var isMandatory: Bool
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    
    init(staffId: UUID, trainingName: String, trainingType: TrainingType, provider: String, startDate: Date, endDate: Date, isMandatory: Bool = false, notes: String = "") {
        self.id = UUID()
        self.staffId = staffId
        self.trainingName = trainingName
        self.trainingType = trainingType
        self.provider = provider
        self.startDate = startDate
        self.endDate = endDate
        self.status = .scheduled
        self.score = nil
        self.certificateIssued = false
        self.certificateNumber = nil
        self.expiryDate = nil
        self.isMandatory = isMandatory
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Staff Performance Model
@Model
class StaffPerformance {
    var id: UUID
    var staffId: UUID
    var reviewPeriod: String
    var overallRating: Double
    var punctuality: Double
    var careQuality: Double
    var communication: Double
    var teamwork: Double
    var attendance: Double
    var feedback: String
    var goals: [PerformanceGoal]
    var reviewedBy: String
    var reviewDate: Date
    var nextReviewDate: Date
    var createdAt: Date
    var updatedAt: Date
    
    init(staffId: UUID, reviewPeriod: String, reviewedBy: String, reviewDate: Date = Date(), nextReviewDate: Date = Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date()) {
        self.id = UUID()
        self.staffId = staffId
        self.reviewPeriod = reviewPeriod
        self.overallRating = 0.0
        self.punctuality = 0.0
        self.careQuality = 0.0
        self.communication = 0.0
        self.teamwork = 0.0
        self.attendance = 0.0
        self.feedback = ""
        self.goals = []
        self.reviewedBy = reviewedBy
        self.reviewDate = reviewDate
        self.nextReviewDate = nextReviewDate
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Performance Goal Model
@Model
class PerformanceGoal {
    var id: UUID
    var performanceId: UUID
    var goalTitle: String
    var goalDescription: String
    var targetDate: Date
    var status: GoalStatus
    var progress: Double
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    
    init(performanceId: UUID, goalTitle: String, goalDescription: String, targetDate: Date, notes: String = "") {
        self.id = UUID()
        self.performanceId = performanceId
        self.goalTitle = goalTitle
        self.goalDescription = goalDescription
        self.targetDate = targetDate
        self.status = .notStarted
        self.progress = 0.0
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Staff Communication Model
@Model
class StaffCommunication {
    var id: UUID
    var senderId: UUID
    var recipientId: UUID?
    var groupId: UUID?
    var messageContent: String
    var messageType: CommunicationType
    var priority: CommunicationPriority
    var isRead: Bool
    var sentAt: Date
    var readAt: Date?
    var attachments: [CommunicationAttachment]
    var createdAt: Date
    var updatedAt: Date
    
    init(senderId: UUID, recipientId: UUID? = nil, groupId: UUID? = nil, messageContent: String, messageType: CommunicationType, priority: CommunicationPriority = .normal) {
        self.id = UUID()
        self.senderId = senderId
        self.recipientId = recipientId
        self.groupId = groupId
        self.messageContent = messageContent
        self.messageType = messageType
        self.priority = priority
        self.isRead = false
        self.sentAt = Date()
        self.readAt = nil
        self.attachments = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Communication Attachment Model
@Model
class CommunicationAttachment {
    var id: UUID
    var communicationId: UUID
    var fileName: String
    var fileType: AttachmentType
    var fileData: Data
    var fileSize: Int
    var uploadedAt: Date
    
    init(communicationId: UUID, fileName: String, fileType: AttachmentType, fileData: Data) {
        self.id = UUID()
        self.communicationId = communicationId
        self.fileName = fileName
        self.fileType = fileType
        self.fileData = fileData
        self.fileSize = fileData.count
        self.uploadedAt = Date()
    }
}

// MARK: - Staff Availability Model
@Model
class StaffAvailability {
    var id: UUID
    var staffId: UUID
    var mondayStart: String
    var mondayEnd: String
    var tuesdayStart: String
    var tuesdayEnd: String
    var wednesdayStart: String
    var wednesdayEnd: String
    var thursdayStart: String
    var thursdayEnd: String
    var fridayStart: String
    var fridayEnd: String
    var saturdayStart: String
    var saturdayEnd: String
    var sundayStart: String
    var sundayEnd: String
    var maxHoursPerWeek: Double
    var preferredShifts: [ShiftType]
    var unavailableDates: [Date]
    var createdAt: Date
    var updatedAt: Date
    
    init(staffId: UUID, maxHoursPerWeek: Double = 40.0) {
        self.id = UUID()
        self.staffId = staffId
        self.mondayStart = "09:00"
        self.mondayEnd = "17:00"
        self.tuesdayStart = "09:00"
        self.tuesdayEnd = "17:00"
        self.wednesdayStart = "09:00"
        self.wednesdayEnd = "17:00"
        self.thursdayStart = "09:00"
        self.thursdayEnd = "17:00"
        self.fridayStart = "09:00"
        self.fridayEnd = "17:00"
        self.saturdayStart = "09:00"
        self.saturdayEnd = "17:00"
        self.sundayStart = "09:00"
        self.sundayEnd = "17:00"
        self.maxHoursPerWeek = maxHoursPerWeek
        self.preferredShifts = []
        self.unavailableDates = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Enums

enum StaffRole: String, CaseIterable, Codable {
    case careAssistant = "Care Assistant"
    case seniorCareAssistant = "Senior Care Assistant"
    case nurse = "Nurse"
    case seniorNurse = "Senior Nurse"
    case manager = "Manager"
    case deputyManager = "Deputy Manager"
    case administrator = "Administrator"
    case maintenance = "Maintenance"
    case kitchen = "Kitchen"
    case housekeeping = "Housekeeping"
    case activities = "Activities Coordinator"
    case other = "Other"
}

enum Department: String, CaseIterable, Codable {
    case care = "Care"
    case nursing = "Nursing"
    case management = "Management"
    case administration = "Administration"
    case maintenance = "Maintenance"
    case kitchen = "Kitchen"
    case housekeeping = "Housekeeping"
    case activities = "Activities"
    case other = "Other"
}

enum ShiftType: String, CaseIterable, Codable {
    case early = "Early"
    case late = "Late"
    case night = "Night"
    case longDay = "Long Day"
    case split = "Split"
    case onCall = "On Call"
    case other = "Other"
}

enum ShiftStatus: String, CaseIterable, Codable {
    case scheduled = "Scheduled"
    case confirmed = "Confirmed"
    case inProgress = "In Progress"
    case completed = "Completed"
    case cancelled = "Cancelled"
    case noShow = "No Show"
    case sick = "Sick"
    case holiday = "Holiday"
}

enum SkillLevel: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    case expert = "Expert"
}

enum TrainingType: String, CaseIterable, Codable {
    case mandatory = "Mandatory"
    case refresher = "Refresher"
    case development = "Development"
    case specialist = "Specialist"
    case induction = "Induction"
    case other = "Other"
}

enum TrainingStatus: String, CaseIterable, Codable {
    case scheduled = "Scheduled"
    case inProgress = "In Progress"
    case completed = "Completed"
    case failed = "Failed"
    case cancelled = "Cancelled"
    case overdue = "Overdue"
}

enum GoalStatus: String, CaseIterable, Codable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case completed = "Completed"
    case overdue = "Overdue"
    case cancelled = "Cancelled"
}

enum CommunicationType: String, CaseIterable, Codable {
    case general = "General"
    case shiftUpdate = "Shift Update"
    case emergency = "Emergency"
    case training = "Training"
    case policy = "Policy"
    case meeting = "Meeting"
    case other = "Other"
}

enum CommunicationPriority: String, CaseIterable, Codable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    case urgent = "Urgent"
}

enum AttachmentType: String, CaseIterable, Codable {
    case image = "Image"
    case document = "Document"
    case video = "Video"
    case audio = "Audio"
    case other = "Other"
}

enum EmploymentType: String, CaseIterable, Codable {
    case fullTime = "Full-time"
    case partTime = "Part-time"
    case bank = "Bank/Agency"
    case zeroHours = "Zero-hours"
    case contract = "Contract"
    case temporary = "Temporary"
}

enum GenderPreference: String, CaseIterable, Codable {
    case male = "Male"
    case female = "Female"
    case any = "Any"
}

enum ExperienceLevel: String, CaseIterable, Codable {
    case entry = "Entry Level"
    case junior = "Junior (1-2 years)"
    case intermediate = "Intermediate (3-5 years)"
    case senior = "Senior (5+ years)"
    case expert = "Expert (10+ years)"
}

enum RecurringPattern: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case biWeekly = "Bi-weekly"
    case monthly = "Monthly"
    case custom = "Custom"
}

enum TimeframeFilter: String, CaseIterable, Codable {
    case today = "Today"
    case thisWeek = "This Week"
    case nextWeek = "Next Week"
    case thisMonth = "This Month"
    case nextMonth = "Next Month"
    case custom = "Custom"
}

// MARK: - Supporting Models

@Model
class EmergencyContact {
    var id: UUID
    var name: String
    var relationship: String
    var phoneNumber: String
    var email: String?
    var isPrimary: Bool
    var createdAt: Date
    
    init(name: String, relationship: String, phoneNumber: String, email: String? = nil, isPrimary: Bool = false) {
        self.id = UUID()
        self.name = name
        self.relationship = relationship
        self.phoneNumber = phoneNumber
        self.email = email
        self.isPrimary = isPrimary
        self.createdAt = Date()
    }
}

@Model
class NextOfKin {
    var id: UUID
    var name: String
    var relationship: String
    var phoneNumber: String
    var email: String?
    var address: String
    var createdAt: Date
    
    init(name: String, relationship: String, phoneNumber: String, email: String? = nil, address: String = "") {
        self.id = UUID()
        self.name = name
        self.relationship = relationship
        self.phoneNumber = phoneNumber
        self.email = email
        self.address = address
        self.createdAt = Date()
    }
}

@Model
class BankingDetails {
    var id: UUID
    var bankName: String
    var accountNumber: String
    var sortCode: String
    var accountHolderName: String
    var isActive: Bool
    var createdAt: Date
    
    init(bankName: String, accountNumber: String, sortCode: String, accountHolderName: String) {
        self.id = UUID()
        self.bankName = bankName
        self.accountNumber = accountNumber
        self.sortCode = sortCode
        self.accountHolderName = accountHolderName
        self.isActive = true
        self.createdAt = Date()
    }
}

@Model
class DBSCheck {
    var id: UUID
    var checkNumber: String
    var issueDate: Date
    var expiryDate: Date
    var status: DBSCheckStatus
    var level: DBSCheckLevel
    var isActive: Bool
    var createdAt: Date
    
    init(checkNumber: String, issueDate: Date, expiryDate: Date, status: DBSCheckStatus, level: DBSCheckLevel) {
        self.id = UUID()
        self.checkNumber = checkNumber
        self.issueDate = issueDate
        self.expiryDate = expiryDate
        self.status = status
        self.level = level
        self.isActive = true
        self.createdAt = Date()
    }
}

@Model
class RightToWorkDocument {
    var id: UUID
    var documentType: RightToWorkType
    var documentNumber: String
    var issueDate: Date
    var expiryDate: Date?
    var issuingCountry: String
    var isActive: Bool
    var createdAt: Date
    
    init(documentType: RightToWorkType, documentNumber: String, issueDate: Date, expiryDate: Date? = nil, issuingCountry: String) {
        self.id = UUID()
        self.documentType = documentType
        self.documentNumber = documentNumber
        self.issueDate = issueDate
        self.expiryDate = expiryDate
        self.issuingCountry = issuingCountry
        self.isActive = true
        self.createdAt = Date()
    }
}

enum DBSCheckStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case cleared = "Cleared"
    case rejected = "Rejected"
    case expired = "Expired"
}

enum DBSCheckLevel: String, CaseIterable, Codable {
    case basic = "Basic"
    case standard = "Standard"
    case enhanced = "Enhanced"
}

enum RightToWorkType: String, CaseIterable, Codable {
    case passport = "Passport"
    case birthCertificate = "Birth Certificate"
    case drivingLicense = "Driving License"
    case visa = "Visa"
    case workPermit = "Work Permit"
    case other = "Other"
}

// MARK: - Shift Template Model
@Model
class ShiftTemplate {
    var id: UUID
    var name: String
    var shiftType: ShiftType
    var startTime: Date
    var endTime: Date
    var department: Department
    var location: String
    var breakDuration: Int
    var requiredQualifications: [String]
    var requiredSkills: [String]
    var genderPreference: GenderPreference?
    var languageRequirements: [String]
    var experienceLevel: ExperienceLevel?
    var specialRequirements: [String]
    var notes: String
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(name: String, shiftType: ShiftType, startTime: Date, endTime: Date, department: Department, location: String, breakDuration: Int = 0, notes: String = "") {
        self.id = UUID()
        self.name = name
        self.shiftType = shiftType
        self.startTime = startTime
        self.endTime = endTime
        self.department = department
        self.location = location
        self.breakDuration = breakDuration
        self.requiredQualifications = []
        self.requiredSkills = []
        self.genderPreference = nil
        self.languageRequirements = []
        self.experienceLevel = nil
        self.specialRequirements = []
        self.notes = notes
        self.isActive = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
