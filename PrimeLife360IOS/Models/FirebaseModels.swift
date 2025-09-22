//
//  FirebaseModels.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import FirebaseFirestore

// MARK: - Firebase-Compatible Data Models

// MARK: - Maintenance Request Data
struct MaintenanceRequestData: Codable {
    let id: String
    let title: String
    let requestDescription: String
    let location: String
    let roomNumber: String?
    let category: String
    let priority: String
    let status: String
    let reportedBy: String
    let assignedTo: String?
    let createdAt: Date
    let updatedAt: Date
    let completedAt: Date?
    let estimatedCost: Double?
    let actualCost: Double?
    let isDeleted: Bool
    let deletedAt: Date?
    let deletedBy: String?
    
    init(from request: MaintenanceRequest) throws {
        self.id = request.id.uuidString
        self.title = request.title
        self.requestDescription = request.requestDescription
        self.location = request.location
        self.roomNumber = request.roomNumber
        self.category = request.category.rawValue
        self.priority = request.priority.rawValue
        self.status = request.status.rawValue
        self.reportedBy = request.reportedBy
        self.assignedTo = request.assignedTo
        self.createdAt = request.createdAt
        self.updatedAt = request.updatedAt
        self.completedAt = request.completedAt
        self.estimatedCost = request.estimatedCost
        self.actualCost = request.actualCost
        self.isDeleted = request.isDeleted
        self.deletedAt = request.deletedAt
        self.deletedBy = request.deletedBy
    }
}

extension MaintenanceRequest {
    convenience init(from data: MaintenanceRequestData) throws {
        guard let category = MaintenanceCategory(rawValue: data.category),
              let priority = MaintenancePriority(rawValue: data.priority),
              let status = MaintenanceStatus(rawValue: data.status) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            title: data.title,
            description: data.requestDescription,
            location: data.location,
            roomNumber: data.roomNumber,
            category: category,
            priority: priority,
            reportedBy: data.reportedBy,
            assignedTo: data.assignedTo
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.status = status
        self.createdAt = data.createdAt
        self.updatedAt = data.updatedAt
        self.completedAt = data.completedAt
        self.estimatedCost = data.estimatedCost
        self.actualCost = data.actualCost
        self.isDeleted = data.isDeleted
        self.deletedAt = data.deletedAt
        self.deletedBy = data.deletedBy
        self.photos = []
        self.comments = []
        self.auditLog = []
    }
}

// MARK: - Maintenance Photo Data
struct MaintenancePhotoData: Codable {
    let id: String
    let caption: String?
    let takenAt: Date
    let takenBy: String
    let maintenanceRequestId: String
    
    init(from photo: MaintenancePhoto, requestId: String) throws {
        self.id = photo.id.uuidString
        self.caption = photo.caption
        self.takenAt = photo.takenAt
        self.takenBy = photo.takenBy
        self.maintenanceRequestId = requestId
    }
}

extension MaintenancePhoto {
    convenience init(from data: MaintenancePhotoData) throws {
        self.init(
            imageData: Data(), // Will be loaded separately from Storage
            caption: data.caption,
            takenBy: data.takenBy
        )
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.takenAt = data.takenAt
    }
}

// MARK: - Maintenance Comment Data
struct MaintenanceCommentData: Codable {
    let id: String
    let content: String
    let author: String
    let createdAt: Date
    let maintenanceRequestId: String
    
    init(from comment: MaintenanceComment, requestId: String) throws {
        self.id = comment.id.uuidString
        self.content = comment.content
        self.author = comment.author
        self.createdAt = comment.createdAt
        self.maintenanceRequestId = requestId
    }
    
    func toMaintenanceComment() throws -> MaintenanceComment {
        let comment = MaintenanceComment(content: self.content, author: self.author)
        comment.id = UUID(uuidString: self.id) ?? UUID()
        comment.createdAt = self.createdAt
        return comment
    }
}

// MARK: - Incident Report Data
struct IncidentReportData: Codable {
    let id: String
    let incidentType: String
    let severity: String
    let title: String
    let incidentDescription: String
    let residentId: String?
    let staffId: String?
    let location: String
    let incidentDate: Date
    let reportedDate: Date
    let reportedBy: String
    let witnesses: [String]
    let immediateActions: [String]
    let followUpActions: [String]
    let status: String
    let assignedTo: String?
    let resolutionDate: Date?
    let resolutionNotes: String?
    
    init(from incident: IncidentReport) throws {
        self.id = incident.id.uuidString
        self.incidentType = incident.incidentType.rawValue
        self.severity = incident.severity.rawValue
        self.title = incident.title
        self.incidentDescription = incident.incidentDescription
        self.residentId = incident.residentId?.uuidString
        self.staffId = incident.staffId?.uuidString
        self.location = incident.location
        self.incidentDate = incident.incidentDate
        self.reportedDate = incident.reportedDate
        self.reportedBy = incident.reportedBy
        self.witnesses = incident.witnesses
        self.immediateActions = incident.immediateActions
        self.followUpActions = incident.followUpActions
        self.status = incident.status.rawValue
        self.assignedTo = incident.assignedTo
        self.resolutionDate = incident.resolutionDate
        self.resolutionNotes = incident.resolutionNotes
    }
}

extension IncidentReport {
    convenience init(from data: IncidentReportData) throws {
        guard let incidentType = IncidentType(rawValue: data.incidentType),
              let severity = IncidentSeverity(rawValue: data.severity),
              let status = IncidentStatus(rawValue: data.status) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            incidentType: incidentType,
            severity: severity,
            title: data.title,
            description: data.incidentDescription,
            residentId: data.residentId != nil ? UUID(uuidString: data.residentId!) : nil,
            staffId: data.staffId != nil ? UUID(uuidString: data.staffId!) : nil,
            location: data.location,
            incidentDate: data.incidentDate,
            reportedBy: data.reportedBy,
            witnesses: data.witnesses,
            immediateActions: data.immediateActions,
            followUpActions: data.followUpActions
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.status = status
        self.reportedDate = data.reportedDate
        self.assignedTo = data.assignedTo
        self.resolutionDate = data.resolutionDate
        self.resolutionNotes = data.resolutionNotes
        self.photos = []
        self.comments = []
    }
}

// MARK: - Incident Photo Data
struct IncidentPhotoData: Codable {
    let id: String
    let incidentId: String
    let caption: String?
    let takenDate: Date
    let takenBy: String
    
    init(from photo: IncidentPhoto, incidentId: String) throws {
        self.id = photo.id.uuidString
        self.incidentId = incidentId
        self.caption = photo.caption
        self.takenDate = photo.takenDate
        self.takenBy = photo.takenBy
    }
}

extension IncidentPhoto {
    convenience init(from data: IncidentPhotoData) throws {
        self.init(
            incidentId: UUID(uuidString: data.incidentId) ?? UUID(),
            imageData: Data(), // Will be loaded separately from Storage
            caption: data.caption,
            takenBy: data.takenBy
        )
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.takenDate = data.takenDate
    }
}

// MARK: - Incident Comment Data
struct IncidentCommentData: Codable {
    let id: String
    let incidentId: String
    let comment: String
    let addedDate: Date
    let addedBy: String
    let isInternal: Bool
    
    init(from comment: IncidentComment, incidentId: String) throws {
        self.id = comment.id.uuidString
        self.incidentId = incidentId
        self.comment = comment.comment
        self.addedDate = comment.addedDate
        self.addedBy = comment.addedBy
        self.isInternal = comment.isInternal
    }
    
    func toIncidentComment() throws -> IncidentComment {
        let comment = IncidentComment(
            incidentId: UUID(uuidString: self.incidentId) ?? UUID(),
            comment: self.comment,
            addedBy: self.addedBy,
            isInternal: self.isInternal
        )
        comment.id = UUID(uuidString: self.id) ?? UUID()
        comment.addedDate = self.addedDate
        return comment
    }
}

// MARK: - Care Plan Data
struct CarePlanData: Codable {
    let id: String
    let residentId: String
    let residentName: String
    let title: String
    let careDescription: String
    let careGoals: [String]
    let dietaryRequirements: String?
    let mobilityRequirements: String?
    let socialNeeds: String?
    let pronouns: String?
    let likesAndPreferences: String?
    let encouragementStrategies: String?
    let createdDate: Date
    let lastReviewDate: Date?
    let nextReviewDate: Date
    let status: String
    let createdBy: String
    let reviewedBy: String?
    let version: Int
    
    init(from carePlan: CarePlan) throws {
        self.id = carePlan.id.uuidString
        self.residentId = carePlan.residentId.uuidString
        self.residentName = carePlan.residentName
        self.title = carePlan.title
        self.careDescription = carePlan.careDescription
        self.careGoals = carePlan.careGoals
        self.dietaryRequirements = carePlan.dietaryRequirements
        self.mobilityRequirements = carePlan.mobilityRequirements
        self.socialNeeds = carePlan.socialNeeds
        self.pronouns = carePlan.pronouns
        self.likesAndPreferences = carePlan.likesAndPreferences
        self.encouragementStrategies = carePlan.encouragementStrategies
        self.createdDate = carePlan.createdDate
        self.lastReviewDate = carePlan.lastReviewDate
        self.nextReviewDate = carePlan.nextReviewDate
        self.status = carePlan.status.rawValue
        self.createdBy = carePlan.createdBy
        self.reviewedBy = carePlan.reviewedBy
        self.version = carePlan.version
    }
}

extension CarePlan {
    convenience init(from data: CarePlanData) throws {
        guard let status = CarePlanStatus(rawValue: data.status) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            residentId: UUID(uuidString: data.residentId) ?? UUID(),
            residentName: data.residentName,
            title: data.title,
            careDescription: data.careDescription,
            careGoals: data.careGoals,
            dietaryRequirements: data.dietaryRequirements,
            mobilityRequirements: data.mobilityRequirements,
            socialNeeds: data.socialNeeds,
            pronouns: data.pronouns,
            likesAndPreferences: data.likesAndPreferences,
            encouragementStrategies: data.encouragementStrategies,
            nextReviewDate: data.nextReviewDate,
            createdBy: data.createdBy
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.status = status
        self.createdDate = data.createdDate
        self.lastReviewDate = data.lastReviewDate
        self.reviewedBy = data.reviewedBy
        self.version = data.version
        self.riskAssessments = []
        self.medicationRequirements = []
        self.moodEntries = []
        self.diaryEntries = []
    }
}

// MARK: - Family Message Data
struct FamilyMessageData: Codable {
    let id: String
    let familyMemberId: String
    let residentId: String
    let messageContent: String
    let messageType: String
    let isFromFamily: Bool
    let senderName: String
    let sentAt: Date
    let readAt: Date?
    let isUrgent: Bool
    
    init(from message: FamilyMessage) throws {
        self.id = message.id.uuidString
        self.familyMemberId = message.familyMemberId.uuidString
        self.residentId = message.residentId.uuidString
        self.messageContent = message.messageContent
        self.messageType = message.messageType.rawValue
        self.isFromFamily = message.isFromFamily
        self.senderName = message.senderName
        self.sentAt = message.sentAt
        self.readAt = message.readAt
        self.isUrgent = message.isUrgent
    }
}

extension FamilyMessage {
    convenience init(from data: FamilyMessageData) throws {
        guard let messageType = MessageType(rawValue: data.messageType) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            familyMemberId: UUID(uuidString: data.familyMemberId) ?? UUID(),
            residentId: UUID(uuidString: data.residentId) ?? UUID(),
            messageContent: data.messageContent,
            messageType: messageType,
            isFromFamily: data.isFromFamily,
            senderName: data.senderName,
            isUrgent: data.isUrgent
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.sentAt = data.sentAt
        self.readAt = data.readAt
        self.attachments = []
    }
}

// MARK: - Message Attachment Data
struct MessageAttachmentData: Codable {
    let id: String
    let messageId: String
    let fileName: String
    let fileType: String
    let fileSize: Int
    let uploadedAt: Date
    
    init(from attachment: MessageAttachment, messageId: String) throws {
        self.id = attachment.id.uuidString
        self.messageId = messageId
        self.fileName = attachment.fileName
        self.fileType = attachment.fileType.rawValue
        self.fileSize = attachment.fileSize
        self.uploadedAt = attachment.uploadedAt
    }
}

extension MessageAttachment {
    convenience init(from data: MessageAttachmentData) throws {
        guard let fileType = AttachmentType(rawValue: data.fileType) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            messageId: UUID(uuidString: data.messageId) ?? UUID(),
            fileName: data.fileName,
            fileType: fileType,
            fileData: Data() // Will be loaded separately from Storage
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.fileSize = data.fileSize
        self.uploadedAt = data.uploadedAt
    }
}

// MARK: - Staff Data
struct StaffData: Codable {
    let id: String
    let employeeId: String
    let firstName: String
    let lastName: String
    let email: String
    let phoneNumber: String
    let role: String
    let department: String
    let hireDate: Date
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date
    
    init(from staff: Staff) throws {
        self.id = staff.id.uuidString
        self.employeeId = staff.employeeId
        self.firstName = staff.firstName
        self.lastName = staff.lastName
        self.email = staff.email
        self.phoneNumber = staff.phoneNumber
        self.role = staff.role.rawValue
        self.department = staff.department.rawValue
        self.hireDate = staff.hireDate
        self.isActive = staff.isActive
        self.createdAt = staff.createdAt
        self.updatedAt = staff.updatedAt
    }
}

extension Staff {
    convenience init(from data: StaffData) throws {
        guard let role = StaffRole(rawValue: data.role),
              let department = Department(rawValue: data.department) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            employeeId: data.employeeId,
            firstName: data.firstName,
            lastName: data.lastName,
            email: data.email,
            phoneNumber: data.phoneNumber,
            role: role,
            department: department,
            employmentType: .fullTime, // Default value
            hourlyRate: 0.0, // Default value
            hireDate: data.hireDate
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.isActive = data.isActive
        self.createdAt = data.createdAt
        self.updatedAt = data.updatedAt
        self.qualifications = []
        self.skills = []
    }
}

// MARK: - Equipment Data
struct EquipmentData: Codable {
    let id: String
    let name: String
    let model: String?
    let serialNumber: String?
    let location: String
    let roomNumber: String?
    let category: String
    let status: String
    let lastMaintenanceDate: Date?
    let nextMaintenanceDate: Date?
    let warrantyExpiry: Date?
    let purchaseDate: Date?
    let purchasePrice: Double?
    let supplier: String?
    
    init(from equipment: Equipment) throws {
        self.id = equipment.id.uuidString
        self.name = equipment.name
        self.model = equipment.model
        self.serialNumber = equipment.serialNumber
        self.location = equipment.location
        self.roomNumber = equipment.roomNumber
        self.category = equipment.category.rawValue
        self.status = equipment.status.rawValue
        self.lastMaintenanceDate = equipment.lastMaintenanceDate
        self.nextMaintenanceDate = equipment.nextMaintenanceDate
        self.warrantyExpiry = equipment.warrantyExpiry
        self.purchaseDate = equipment.purchaseDate
        self.purchasePrice = equipment.purchasePrice
        self.supplier = equipment.supplier
    }
}

extension Equipment {
    convenience init(from data: EquipmentData) throws {
        guard let category = EquipmentCategory(rawValue: data.category),
              let status = EquipmentStatus(rawValue: data.status) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            name: data.name,
            model: data.model,
            serialNumber: data.serialNumber,
            location: data.location,
            roomNumber: data.roomNumber,
            category: category,
            status: status,
            lastMaintenanceDate: data.lastMaintenanceDate,
            nextMaintenanceDate: data.nextMaintenanceDate,
            warrantyExpiry: data.warrantyExpiry,
            purchaseDate: data.purchaseDate,
            purchasePrice: data.purchasePrice,
            supplier: data.supplier
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.maintenanceRequests = []
        self.maintenanceHistory = []
    }
}

// MARK: - KPI Data
struct KPIData: Codable {
    let id: String
    let name: String
    let category: String
    let value: Double
    let target: Double?
    let unit: String
    let period: String
    let date: Date
    let trend: String
    let reportDescription: String
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date
    
    init(from kpi: KPI) throws {
        self.id = kpi.id.uuidString
        self.name = kpi.name
        self.category = kpi.category.rawValue
        self.value = kpi.value
        self.target = kpi.target
        self.unit = kpi.unit
        self.period = kpi.period.rawValue
        self.date = kpi.date
        self.trend = kpi.trend.rawValue
        self.reportDescription = kpi.reportDescription
        self.isActive = kpi.isActive
        self.createdAt = kpi.createdAt
        self.updatedAt = kpi.updatedAt
    }
}

extension KPI {
    convenience init(from data: KPIData) throws {
        guard let category = KPICategory(rawValue: data.category),
              let period = KPIPeriod(rawValue: data.period),
              let trend = KPITrend(rawValue: data.trend) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            name: data.name,
            category: category,
            value: data.value,
            target: data.target,
            unit: data.unit,
            period: period,
            date: data.date,
            trend: trend,
            description: data.reportDescription
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.isActive = data.isActive
        self.createdAt = data.createdAt
        self.updatedAt = data.updatedAt
    }
}

// MARK: - Report Data
struct ReportData: Codable {
    let id: String
    let reportId: String
    let title: String
    let reportType: String
    let category: String
    let generatedBy: String
    let generatedAt: Date
    let periodStart: Date
    let periodEnd: Date
    let status: String
    let summary: String
    let recommendations: [String]
    let recipients: [String]
    let isScheduled: Bool
    let scheduleFrequency: String?
    let nextScheduledDate: Date?
    let createdAt: Date
    let updatedAt: Date
    
    init(from report: Report) throws {
        self.id = report.id.uuidString
        self.reportId = report.reportId
        self.title = report.title
        self.reportType = report.reportType.rawValue
        self.category = report.category.rawValue
        self.generatedBy = report.generatedBy
        self.generatedAt = report.generatedAt
        self.periodStart = report.periodStart
        self.periodEnd = report.periodEnd
        self.status = report.status.rawValue
        self.summary = report.summary
        self.recommendations = report.recommendations
        self.recipients = report.recipients
        self.isScheduled = report.isScheduled
        self.scheduleFrequency = report.scheduleFrequency?.rawValue
        self.nextScheduledDate = report.nextScheduledDate
        self.createdAt = report.createdAt
        self.updatedAt = report.updatedAt
    }
}

extension Report {
    convenience init(from data: ReportData) throws {
        guard let reportType = ReportType(rawValue: data.reportType),
              let category = ReportCategory(rawValue: data.category),
              let status = ReportStatus(rawValue: data.status) else {
            throw FirebaseError.invalidData
        }
        
        self.init(
            reportId: data.reportId,
            title: data.title,
            reportType: reportType,
            category: category,
            generatedBy: data.generatedBy,
            periodStart: data.periodStart,
            periodEnd: data.periodEnd,
            summary: data.summary,
            recommendations: data.recommendations,
            recipients: data.recipients
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.generatedAt = data.generatedAt
        self.status = status
        self.isScheduled = data.isScheduled
        self.scheduleFrequency = data.scheduleFrequency != nil ? ReportFrequency(rawValue: data.scheduleFrequency!) : nil
        self.nextScheduledDate = data.nextScheduledDate
        self.createdAt = data.createdAt
        self.updatedAt = data.updatedAt
        self.data = Data()
    }
}

// MARK: - Call-Out Request Data
struct CallOutRequestData: Codable {
    let id: String
    let title: String
    let requestDescription: String
    let careHome: String
    let room: String
    let issue: String
    let priority: String
    let status: String
    let requestedBy: String
    let assignedTo: String?
    let headOfficeUsers: [String]
    let location: CallOutLocationData
    let createdAt: Date
    let updatedAt: Date
    let assignedAt: Date?
    let startedAt: Date?
    let completedAt: Date?
    let estimatedArrival: Date?
    let actualArrival: Date?
    let estimatedDuration: TimeInterval?
    let actualDuration: TimeInterval?
    let isDeleted: Bool
    let deletedAt: Date?
    let deletedBy: String?
    
    init(from request: CallOutRequest) throws {
        self.id = request.id.uuidString
        self.title = request.title
        self.requestDescription = request.requestDescription
        self.careHome = request.careHome
        self.room = request.room
        self.issue = request.issue
        self.priority = request.priority.rawValue
        self.status = request.status.rawValue
        self.requestedBy = request.requestedBy
        self.assignedTo = request.assignedTo
        self.headOfficeUsers = request.headOfficeUsers
        self.location = try CallOutLocationData(from: request.location)
        self.createdAt = request.createdAt
        self.updatedAt = request.updatedAt
        self.assignedAt = request.assignedAt
        self.startedAt = request.startedAt
        self.completedAt = request.completedAt
        self.estimatedArrival = request.estimatedArrival
        self.actualArrival = request.actualArrival
        self.estimatedDuration = request.estimatedDuration
        self.actualDuration = request.actualDuration
        self.isDeleted = request.isDeleted
        self.deletedAt = request.deletedAt
        self.deletedBy = request.deletedBy
    }
}

// MARK: - Call-Out Location Data
struct CallOutLocationData: Codable {
    let id: String
    let name: String
    let address: String
    let latitude: Double
    let longitude: Double
    let careHomeId: String
    
    init(from location: CallOutLocation) {
        self.id = location.id.uuidString
        self.name = location.name
        self.address = location.address
        self.latitude = location.latitude
        self.longitude = location.longitude
        self.careHomeId = location.careHomeId
    }
}

extension CallOutRequest {
    convenience init(from data: CallOutRequestData) throws {
        guard let priority = CallOutPriority(rawValue: data.priority),
              let status = CallOutStatus(rawValue: data.status) else {
            throw FirebaseError.invalidData
        }
        
        let location = CallOutLocation(
            name: data.location.name,
            address: data.location.address,
            latitude: data.location.latitude,
            longitude: data.location.longitude,
            careHomeId: data.location.careHomeId
        )
        
        self.init(
            title: data.title,
            description: data.requestDescription,
            careHome: data.careHome,
            room: data.room,
            issue: data.issue,
            priority: priority,
            requestedBy: data.requestedBy,
            headOfficeUsers: data.headOfficeUsers,
            location: location
        )
        
        self.id = UUID(uuidString: data.id) ?? UUID()
        self.status = status
        self.assignedTo = data.assignedTo
        self.createdAt = data.createdAt
        self.updatedAt = data.updatedAt
        self.assignedAt = data.assignedAt
        self.startedAt = data.startedAt
        self.completedAt = data.completedAt
        self.estimatedArrival = data.estimatedArrival
        self.actualArrival = data.actualArrival
        self.estimatedDuration = data.estimatedDuration
        self.actualDuration = data.actualDuration
        self.isDeleted = data.isDeleted
        self.deletedAt = data.deletedAt
        self.deletedBy = data.deletedBy
        self.notes = []
        self.trackingUpdates = []
    }
}
