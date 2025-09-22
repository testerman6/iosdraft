import Foundation
import SwiftData

// MARK: - Care Quality Models

enum TimeframeFilter: String, CaseIterable {
    case today = "Today"
    case thisWeek = "This Week"
    case thisMonth = "This Month"
    case allTime = "All Time"
}

@Model
class CarePlan {
    var id: UUID
    var residentId: UUID
    var residentName: String
    var title: String
    var careDescription: String
    var careGoalsString: String
    var riskAssessments: [RiskAssessment]
    var medicationRequirements: [MedicationRequirement]
    var dietaryRequirements: String?
    var mobilityRequirements: String?
    var socialNeeds: String?
    var pronouns: String?
    var likesAndPreferences: String?
    var encouragementStrategies: String?
    var moodEntries: [MoodEntry]
    var diaryEntries: [DiaryEntry]
    var createdDate: Date
    var lastReviewDate: Date?
    var nextReviewDate: Date
    var status: CarePlanStatus
    var createdBy: String
    var reviewedBy: String?
    var version: Int
    
    init(
        residentId: UUID,
        residentName: String,
        title: String,
        careDescription: String,
        careGoals: [String] = [],
        riskAssessments: [RiskAssessment] = [],
        medicationRequirements: [MedicationRequirement] = [],
        dietaryRequirements: String? = nil,
        mobilityRequirements: String? = nil,
        socialNeeds: String? = nil,
        pronouns: String? = nil,
        likesAndPreferences: String? = nil,
        encouragementStrategies: String? = nil,
        nextReviewDate: Date,
        createdBy: String
    ) {
        self.id = UUID()
        self.residentId = residentId
        self.residentName = residentName
        self.title = title
        self.careDescription = careDescription
        self.careGoalsString = careGoals.joined(separator: ",")
        self.riskAssessments = riskAssessments
        self.medicationRequirements = medicationRequirements
        self.dietaryRequirements = dietaryRequirements
        self.mobilityRequirements = mobilityRequirements
        self.socialNeeds = socialNeeds
        self.pronouns = pronouns
        self.likesAndPreferences = likesAndPreferences
        self.encouragementStrategies = encouragementStrategies
        self.moodEntries = []
        self.diaryEntries = []
        self.createdDate = Date()
        self.lastReviewDate = nil
        self.nextReviewDate = nextReviewDate
        self.status = .active
        self.createdBy = createdBy
        self.reviewedBy = nil
        self.version = 1
    }
    
    // Computed property for array access
    var careGoals: [String] {
        get { careGoalsString.isEmpty ? [] : careGoalsString.components(separatedBy: ",") }
        set { careGoalsString = newValue.joined(separator: ",") }
    }
}

@Model
class RiskAssessment {
    var id: UUID
    var riskType: RiskType
    var riskLevel: RiskLevel
    var riskDescription: String
    var mitigationMeasuresString: String
    var assessmentDate: Date
    var assessedBy: String
    var nextReviewDate: Date
    var isActive: Bool
    
    init(
        riskType: RiskType,
        riskLevel: RiskLevel,
        description: String,
        mitigationMeasures: [String] = [],
        assessedBy: String,
        nextReviewDate: Date
    ) {
        self.id = UUID()
        self.riskType = riskType
        self.riskLevel = riskLevel
        self.riskDescription = description
        self.mitigationMeasuresString = mitigationMeasures.joined(separator: ",")
        self.assessmentDate = Date()
        self.assessedBy = assessedBy
        self.nextReviewDate = nextReviewDate
        self.isActive = true
    }
    
    // Computed property for array access
    var mitigationMeasures: [String] {
        get { mitigationMeasuresString.isEmpty ? [] : mitigationMeasuresString.components(separatedBy: ",") }
        set { mitigationMeasuresString = newValue.joined(separator: ",") }
    }
}

@Model
class MedicationRequirement {
    var id: UUID
    var medicationName: String
    var dosage: String
    var frequency: String
    var route: MedicationRoute
    var startDate: Date
    var endDate: Date?
    var prescribedBy: String
    var specialInstructions: String?
    var isActive: Bool
    
    init(
        medicationName: String,
        dosage: String,
        frequency: String,
        route: MedicationRoute,
        startDate: Date,
        endDate: Date? = nil,
        prescribedBy: String,
        specialInstructions: String? = nil
    ) {
        self.id = UUID()
        self.medicationName = medicationName
        self.dosage = dosage
        self.frequency = frequency
        self.route = route
        self.startDate = startDate
        self.endDate = endDate
        self.prescribedBy = prescribedBy
        self.specialInstructions = specialInstructions
        self.isActive = true
    }
}

@Model
class IncidentReport {
    var id: UUID
    var incidentType: IncidentType
    var severity: IncidentSeverity
    var title: String
    var incidentDescription: String
    var residentId: UUID?
    var staffId: UUID?
    var location: String
    var incidentDate: Date
    var reportedDate: Date
    var reportedBy: String
    var witnesses: [String]
    var immediateActions: [String]
    var followUpActions: [String]
    var status: IncidentStatus
    var assignedTo: String?
    var resolutionDate: Date?
    var resolutionNotes: String?
    var photos: [IncidentPhoto]
    var comments: [IncidentComment]
    
    init(
        incidentType: IncidentType,
        severity: IncidentSeverity,
        title: String,
        description: String,
        residentId: UUID? = nil,
        staffId: UUID? = nil,
        location: String,
        incidentDate: Date,
        reportedBy: String,
        witnesses: [String] = [],
        immediateActions: [String] = [],
        followUpActions: [String] = []
    ) {
        self.id = UUID()
        self.incidentType = incidentType
        self.severity = severity
        self.title = title
        self.incidentDescription = description
        self.residentId = residentId
        self.staffId = staffId
        self.location = location
        self.incidentDate = incidentDate
        self.reportedDate = Date()
        self.reportedBy = reportedBy
        self.witnesses = witnesses
        self.immediateActions = immediateActions
        self.followUpActions = followUpActions
        self.status = .reported
        self.assignedTo = nil
        self.resolutionDate = nil
        self.resolutionNotes = nil
        self.photos = []
        self.comments = []
    }
}

@Model
class IncidentPhoto {
    var id: UUID
    var incidentId: UUID
    var imageData: Data
    var caption: String?
    var takenDate: Date
    var takenBy: String
    
    init(
        incidentId: UUID,
        imageData: Data,
        caption: String? = nil,
        takenBy: String
    ) {
        self.id = UUID()
        self.incidentId = incidentId
        self.imageData = imageData
        self.caption = caption
        self.takenDate = Date()
        self.takenBy = takenBy
    }
}

@Model
class IncidentComment {
    var id: UUID
    var incidentId: UUID
    var comment: String
    var addedDate: Date
    var addedBy: String
    var isInternal: Bool
    
    init(
        incidentId: UUID,
        comment: String,
        addedBy: String,
        isInternal: Bool = false
    ) {
        self.id = UUID()
        self.incidentId = incidentId
        self.comment = comment
        self.addedDate = Date()
        self.addedBy = addedBy
        self.isInternal = isInternal
    }
}

@Model
class ComplianceAudit {
    var id: UUID
    var auditType: AuditType
    var title: String
    var riskDescription: String
    var scheduledDate: Date
    var completedDate: Date?
    var completedBy: String?
    var status: AuditStatus
    var checklistItems: [AuditChecklistItem]
    var findings: [AuditFinding]
    var recommendations: [String]
    var nextAuditDate: Date?
    
    init(
        auditType: AuditType,
        title: String,
        description: String,
        scheduledDate: Date,
        checklistItems: [AuditChecklistItem] = [],
        recommendations: [String] = []
    ) {
        self.id = UUID()
        self.auditType = auditType
        self.title = title
        self.riskDescription = description
        self.scheduledDate = scheduledDate
        self.completedDate = nil
        self.completedBy = nil
        self.status = .scheduled
        self.checklistItems = checklistItems
        self.findings = []
        self.recommendations = recommendations
        self.nextAuditDate = nil
    }
}

@Model
class AuditChecklistItem {
    var id: UUID
    var auditId: UUID
    var title: String
    var riskDescription: String
    var isCompleted: Bool
    var completedDate: Date?
    var completedBy: String?
    var notes: String?
    var evidence: [AuditEvidence]
    
    init(
        auditId: UUID,
        title: String,
        description: String
    ) {
        self.id = UUID()
        self.auditId = auditId
        self.title = title
        self.riskDescription = description
        self.isCompleted = false
        self.completedDate = nil
        self.completedBy = nil
        self.notes = nil
        self.evidence = []
    }
}

@Model
class AuditFinding {
    var id: UUID
    var auditId: UUID
    var findingType: FindingType
    var title: String
    var riskDescription: String
    var severity: FindingSeverity
    var recommendation: String
    var assignedTo: String?
    var dueDate: Date?
    var status: FindingStatus
    var resolvedDate: Date?
    var resolvedBy: String?
    
    init(
        auditId: UUID,
        findingType: FindingType,
        title: String,
        description: String,
        severity: FindingSeverity,
        recommendation: String,
        assignedTo: String? = nil,
        dueDate: Date? = nil
    ) {
        self.id = UUID()
        self.auditId = auditId
        self.findingType = findingType
        self.title = title
        self.riskDescription = description
        self.severity = severity
        self.recommendation = recommendation
        self.assignedTo = assignedTo
        self.dueDate = dueDate
        self.status = .open
        self.resolvedDate = nil
        self.resolvedBy = nil
    }
}

@Model
class AuditEvidence {
    var id: UUID
    var checklistItemId: UUID
    var evidenceType: EvidenceType
    var title: String
    var riskDescription: String
    var fileData: Data?
    var fileURL: String?
    var addedDate: Date
    var addedBy: String
    
    init(
        checklistItemId: UUID,
        evidenceType: EvidenceType,
        title: String,
        description: String,
        fileData: Data? = nil,
        fileURL: String? = nil,
        addedBy: String
    ) {
        self.id = UUID()
        self.checklistItemId = checklistItemId
        self.evidenceType = evidenceType
        self.title = title
        self.riskDescription = description
        self.fileData = fileData
        self.fileURL = fileURL
        self.addedDate = Date()
        self.addedBy = addedBy
    }
}

// MARK: - Enums

enum CarePlanStatus: String, CaseIterable, Codable {
    case active = "Active"
    case underReview = "Under Review"
    case archived = "Archived"
    case suspended = "Suspended"
}

enum RiskType: String, CaseIterable, Codable {
    case falls = "Falls"
    case pressureUlcers = "Pressure Ulcers"
    case medication = "Medication"
    case nutrition = "Nutrition"
    case mobility = "Mobility"
    case behavior = "Behavior"
    case infection = "Infection"
    case fire = "Fire"
    case other = "Other"
}

enum RiskLevel: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
}

enum MedicationRoute: String, CaseIterable, Codable {
    case oral = "Oral"
    case topical = "Topical"
    case injection = "Injection"
    case inhalation = "Inhalation"
    case rectal = "Rectal"
    case other = "Other"
}

enum IncidentType: String, CaseIterable, Codable {
    case fall = "Fall"
    case medicationError = "Medication Error"
    case injury = "Injury"
    case behavior = "Behavioral Incident"
    case equipment = "Equipment Failure"
    case infection = "Infection Control"
    case fire = "Fire Safety"
    case security = "Security"
    case other = "Other"
}

enum IncidentSeverity: String, CaseIterable, Codable {
    case minor = "Minor"
    case moderate = "Moderate"
    case major = "Major"
    case critical = "Critical"
}

enum IncidentStatus: String, CaseIterable, Codable {
    case reported = "Reported"
    case investigating = "Investigating"
    case resolved = "Resolved"
    case closed = "Closed"
    case escalated = "Escalated"
}

enum AuditType: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case annual = "Annual"
    case cqc = "CQC Inspection"
    case infectionControl = "Infection Control"
    case fireSafety = "Fire Safety"
    case medication = "Medication"
    case other = "Other"
}

enum AuditStatus: String, CaseIterable, Codable {
    case scheduled = "Scheduled"
    case inProgress = "In Progress"
    case completed = "Completed"
    case overdue = "Overdue"
    case cancelled = "Cancelled"
}

enum FindingType: String, CaseIterable, Codable {
    case compliance = "Compliance"
    case safety = "Safety"
    case quality = "Quality"
    case documentation = "Documentation"
    case training = "Training"
    case other = "Other"
}

enum FindingSeverity: String, CaseIterable, Codable {
    case minor = "Minor"
    case moderate = "Moderate"
    case major = "Major"
    case critical = "Critical"
}

enum FindingStatus: String, CaseIterable, Codable {
    case open = "Open"
    case inProgress = "In Progress"
    case resolved = "Resolved"
    case closed = "Closed"
}

enum EvidenceType: String, CaseIterable, Codable {
    case photo = "Photo"
    case document = "Document"
    case video = "Video"
    case audio = "Audio"
    case other = "Other"
}

// MARK: - Mood Entry Model

@Model
class MoodEntry {
    var id: UUID
    var date: Date
    var overallMood: MoodLevel
    var energyLevel: EnergyLevel
    var socialEngagement: SocialEngagement
    var sleepQuality: SleepQuality
    var appetite: AppetiteLevel
    var anxietyLevel: AnxietyLevel
    var notes: String?
    var recordedBy: String
    
    init(
        overallMood: MoodLevel,
        energyLevel: EnergyLevel,
        socialEngagement: SocialEngagement,
        sleepQuality: SleepQuality,
        appetite: AppetiteLevel,
        anxietyLevel: AnxietyLevel,
        notes: String? = nil,
        recordedBy: String
    ) {
        self.id = UUID()
        self.date = Date()
        self.overallMood = overallMood
        self.energyLevel = energyLevel
        self.socialEngagement = socialEngagement
        self.sleepQuality = sleepQuality
        self.appetite = appetite
        self.anxietyLevel = anxietyLevel
        self.notes = notes
        self.recordedBy = recordedBy
    }
}

// MARK: - Diary Entry Model

@Model
class DiaryEntry {
    var id: UUID
    var date: Date
    var content: String
    var mood: MoodLevel?
    var activities: [String]
    var recordedBy: String
    
    init(
        content: String,
        mood: MoodLevel? = nil,
        activities: [String] = [],
        recordedBy: String
    ) {
        self.id = UUID()
        self.date = Date()
        self.content = content
        self.mood = mood
        self.activities = activities
        self.recordedBy = recordedBy
    }
}

// MARK: - Mood and Activity Enums

enum MoodLevel: String, CaseIterable, Codable {
    case veryHappy = "Very Happy"
    case happy = "Happy"
    case content = "Content"
    case neutral = "Neutral"
    case sad = "Sad"
    case verySad = "Very Sad"
    case anxious = "Anxious"
    case agitated = "Agitated"
    case confused = "Confused"
    case withdrawn = "Withdrawn"
    
    var emoji: String {
        switch self {
        case .veryHappy: return "😄"
        case .happy: return "😊"
        case .content: return "🙂"
        case .neutral: return "😐"
        case .sad: return "😢"
        case .verySad: return "😭"
        case .anxious: return "😰"
        case .agitated: return "😤"
        case .confused: return "😕"
        case .withdrawn: return "😔"
        }
    }
    
    var color: String {
        switch self {
        case .veryHappy, .happy: return "green"
        case .content: return "blue"
        case .neutral: return "gray"
        case .sad, .verySad: return "red"
        case .anxious, .agitated: return "orange"
        case .confused, .withdrawn: return "purple"
        }
    }
}

enum EnergyLevel: String, CaseIterable, Codable {
    case veryHigh = "Very High"
    case high = "High"
    case moderate = "Moderate"
    case low = "Low"
    case veryLow = "Very Low"
    
    var emoji: String {
        switch self {
        case .veryHigh: return "⚡"
        case .high: return "🔋"
        case .moderate: return "🔌"
        case .low: return "🪫"
        case .veryLow: return "💤"
        }
    }
}

enum SocialEngagement: String, CaseIterable, Codable {
    case veryEngaged = "Very Engaged"
    case engaged = "Engaged"
    case moderate = "Moderate"
    case withdrawn = "Withdrawn"
    case veryWithdrawn = "Very Withdrawn"
    
    var emoji: String {
        switch self {
        case .veryEngaged: return "👥"
        case .engaged: return "👤"
        case .moderate: return "👤"
        case .withdrawn: return "🚪"
        case .veryWithdrawn: return "🔒"
        }
    }
}

enum SleepQuality: String, CaseIterable, Codable {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    case veryPoor = "Very Poor"
    
    var emoji: String {
        switch self {
        case .excellent: return "😴"
        case .good: return "😊"
        case .fair: return "😐"
        case .poor: return "😴"
        case .veryPoor: return "😵"
        }
    }
}

enum AppetiteLevel: String, CaseIterable, Codable {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    case veryPoor = "Very Poor"
    
    var emoji: String {
        switch self {
        case .excellent: return "🍽️"
        case .good: return "😋"
        case .fair: return "🍴"
        case .poor: return "🥄"
        case .veryPoor: return "🚫"
        }
    }
}

enum AnxietyLevel: String, CaseIterable, Codable {
    case none = "None"
    case mild = "Mild"
    case moderate = "Moderate"
    case severe = "Severe"
    case extreme = "Extreme"
    
    var emoji: String {
        switch self {
        case .none: return "😌"
        case .mild: return "😐"
        case .moderate: return "😰"
        case .severe: return "😨"
        case .extreme: return "😱"
        }
    }
}
