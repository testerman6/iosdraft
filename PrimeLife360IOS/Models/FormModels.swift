//
//  FormModels.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import Foundation

// MARK: - MaintenanceForm Protocol
protocol MaintenanceForm {
    var id: UUID { get }
    var formType: MaintenanceFormType { get }
    var title: String { get }
    var location: String { get }
    var date: Date { get }
    var completedBy: String { get }
    var status: FormStatus { get }
    var createdAt: Date { get }
    var updatedAt: Date { get }
}

// MARK: - Form Types
enum MaintenanceFormType: String, CaseIterable, Codable, Hashable {
    case showerDescaling = "Shower Descaling Log"
    case asbestosCondition = "Asbestos Condition Review"
    case ladderInspection = "Ladder and Stepladder Inspection"
    case emergencyLighting = "Emergency Lighting Log"
    case fireDetection = "Fire Detection Alarm System"
    case cwTankInspection = "CW Tank Inspection"
    case patTesting = "PAT Testing Log"
    
    var icon: String {
        switch self {
        case .showerDescaling: return "shower.fill"
        case .asbestosCondition: return "exclamationmark.triangle.fill"
        case .ladderInspection: return "ladder"
        case .emergencyLighting: return "lightbulb.fill"
        case .fireDetection: return "flame.fill"
        case .cwTankInspection: return "drop.fill"
        case .patTesting: return "bolt.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .showerDescaling: return .blue
        case .asbestosCondition: return .orange
        case .ladderInspection: return .green
        case .emergencyLighting: return .yellow
        case .fireDetection: return .red
        case .cwTankInspection: return .cyan
        case .patTesting: return .purple
        }
    }
    
    var description: String {
        switch self {
        case .showerDescaling: return "Record shower descaling activities and maintenance"
        case .asbestosCondition: return "Review and document asbestos condition assessments"
        case .ladderInspection: return "Inspect ladders and stepladders for safety compliance"
        case .emergencyLighting: return "Test and maintain emergency lighting systems"
        case .fireDetection: return "Inspect and test fire detection alarm systems"
        case .cwTankInspection: return "Inspect cold water tanks and systems"
        case .patTesting: return "Test portable appliances for electrical safety"
        }
    }
}

enum FormStatus: String, CaseIterable, Codable, Hashable {
    case draft = "Draft"
    case submitted = "Submitted"
    case approved = "Approved"
    case rejected = "Rejected"
    
    var color: Color {
        switch self {
        case .draft: return .gray
        case .submitted: return .blue
        case .approved: return .green
        case .rejected: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .draft: return "doc.text"
        case .submitted: return "paperplane.fill"
        case .approved: return "checkmark.circle.fill"
        case .rejected: return "xmark.circle.fill"
        }
    }
}

// MARK: - Shower Descaling Form
@Model
class ShowerDescalingForm {
    var id: UUID
    var formType: MaintenanceFormType
    var title: String
    var location: String
    var date: Date
    var completedBy: String
    var status: FormStatus
    var createdAt: Date
    var updatedAt: Date
    var submittedAt: Date?
    var isDeleted: Bool
    var deletedAt: Date?
    var entries: [ShowerDescalingEntry]
    
    init(location: String, completedBy: String) {
        self.id = UUID()
        self.formType = .showerDescaling
        self.title = "Shower Descaling Log"
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.status = .draft
        self.createdAt = Date()
        self.updatedAt = Date()
        self.submittedAt = nil
        self.isDeleted = false
        self.deletedAt = nil
        self.entries = []
    }
}

@Model
class ShowerDescalingEntry {
    var id: UUID
    var reference: String
    var location: String
    var date: Date
    var completedBy: String
    var form: ShowerDescalingForm?
    
    init(reference: String, location: String, completedBy: String) {
        self.id = UUID()
        self.reference = reference
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.form = nil
    }
}

// MARK: - Asbestos Condition Review Form
@Model
class AsbestosConditionForm {
    var id: UUID
    var formType: MaintenanceFormType
    var title: String
    var location: String
    var date: Date
    var completedBy: String
    var status: FormStatus
    var createdAt: Date
    var updatedAt: Date
    var submittedAt: Date?
    var isDeleted: Bool
    var deletedAt: Date?
    var entries: [AsbestosConditionEntry]
    var reviewedBy: String
    var managerSignature: String
    
    init(location: String, completedBy: String, reviewedBy: String, managerSignature: String) {
        self.id = UUID()
        self.formType = .asbestosCondition
        self.title = "Asbestos Condition Review"
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.status = .draft
        self.createdAt = Date()
        self.updatedAt = Date()
        self.submittedAt = nil
        self.isDeleted = false
        self.deletedAt = nil
        self.entries = []
        self.reviewedBy = reviewedBy
        self.managerSignature = managerSignature
    }
}

@Model
class AsbestosConditionEntry {
    var id: UUID
    var sampleNumber: String
    var location: String
    var condition: AsbestosCondition
    var signageInPlace: Bool
    var form: AsbestosConditionForm?
    
    init(sampleNumber: String, location: String, condition: AsbestosCondition, signageInPlace: Bool) {
        self.id = UUID()
        self.sampleNumber = sampleNumber
        self.location = location
        self.condition = condition
        self.signageInPlace = signageInPlace
        self.form = nil
    }
}

enum AsbestosCondition: String, CaseIterable, Codable, Hashable {
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    case damaged = "Damaged"
}

// MARK: - Ladder Inspection Form
@Model
class LadderInspectionForm {
    var id: UUID
    var formType: MaintenanceFormType
    var title: String
    var location: String
    var date: Date
    var completedBy: String
    var status: FormStatus
    var createdAt: Date
    var updatedAt: Date
    var submittedAt: Date?
    var isDeleted: Bool
    var deletedAt: Date?
    var ladderNumber: String
    var inspectionType: LadderInspectionType
    var straightLadderChecks: [LadderCheck]
    var stepladderChecks: [LadderCheck]
    var extensionLadderChecks: [LadderCheck]
    var trestleLadderChecks: [LadderCheck]
    var fixedLadderChecks: [LadderCheck]
    var generalChecks: [LadderCheck]
    var overallCondition: String
    var comments: String
    var inspectedBy: String
    
    init(location: String, completedBy: String, ladderNumber: String, inspectionType: LadderInspectionType, inspectedBy: String) {
        self.id = UUID()
        self.formType = .ladderInspection
        self.title = "Ladder and Stepladder Inspection"
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.status = .draft
        self.createdAt = Date()
        self.updatedAt = Date()
        self.submittedAt = nil
        self.isDeleted = false
        self.deletedAt = nil
        self.ladderNumber = ladderNumber
        self.inspectionType = inspectionType
        self.straightLadderChecks = []
        self.stepladderChecks = []
        self.extensionLadderChecks = []
        self.trestleLadderChecks = []
        self.fixedLadderChecks = []
        self.generalChecks = []
        self.overallCondition = ""
        self.comments = ""
        self.inspectedBy = inspectedBy
    }
}

@Model
class LadderCheck {
    var id: UUID
    var checkType: String
    var condition: LadderCondition
    var signageInPlace: Bool
    var form: LadderInspectionForm?
    
    init(checkType: String, condition: LadderCondition, signageInPlace: Bool) {
        self.id = UUID()
        self.checkType = checkType
        self.condition = condition
        self.signageInPlace = signageInPlace
        self.form = nil
    }
}

enum LadderInspectionType: String, CaseIterable, Codable, Hashable {
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case annually = "Annually"
}

enum LadderCondition: String, CaseIterable, Codable, Hashable {
    case good = "Good"
    case satisfactory = "Satisfactory"
    case poor = "Poor"
    case failed = "Failed"
    case notApplicable = "N/A"
    
    var color: Color {
        switch self {
        case .good: return .green
        case .satisfactory: return .blue
        case .poor: return .orange
        case .failed: return .red
        case .notApplicable: return .gray
        }
    }
}

// MARK: - Emergency Lighting Form
@Model
class EmergencyLightingForm {
    var id: UUID
    var formType: MaintenanceFormType
    var title: String
    var location: String
    var date: Date
    var completedBy: String
    var status: FormStatus
    var createdAt: Date
    var updatedAt: Date
    var submittedAt: Date?
    var isDeleted: Bool
    var deletedAt: Date?
    var entries: [EmergencyLightingEntry]
    
    init(location: String, completedBy: String) {
        self.id = UUID()
        self.formType = .emergencyLighting
        self.title = "Emergency Lighting Log"
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.status = .draft
        self.createdAt = Date()
        self.updatedAt = Date()
        self.submittedAt = nil
        self.isDeleted = false
        self.deletedAt = nil
        self.entries = []
    }
}

@Model
class EmergencyLightingEntry {
    var id: UUID
    var date: Date
    var monthlyFlashTest: Bool
    var annualFullDischarge: Bool
    var result: EmergencyLightingTestResult
    var actionRequired: String
    var initials: String
    var form: EmergencyLightingForm?
    
    init(monthlyFlashTest: Bool, annualFullDischarge: Bool, result: EmergencyLightingTestResult, actionRequired: String, initials: String) {
        self.id = UUID()
        self.date = Date()
        self.monthlyFlashTest = monthlyFlashTest
        self.annualFullDischarge = annualFullDischarge
        self.result = result
        self.actionRequired = actionRequired
        self.initials = initials
        self.form = nil
    }
}

enum EmergencyLightingTestResult: String, CaseIterable, Codable, Hashable {
    case pass = "Pass"
    case fail = "Fail"
    case notApplicable = "N/A"
    
    var color: Color {
        switch self {
        case .pass: return .green
        case .fail: return .red
        case .notApplicable: return .gray
        }
    }
}

// MARK: - Fire Detection Form
@Model
class FireDetectionForm {
    var id: UUID
    var formType: MaintenanceFormType
    var title: String
    var location: String
    var date: Date
    var completedBy: String
    var status: FormStatus
    var createdAt: Date
    var updatedAt: Date
    var submittedAt: Date?
    var isDeleted: Bool
    var deletedAt: Date?
    var inspectionSchedule: InspectionSchedule
    var inspectionItems: [FireInspectionItem]
    var testSchedule: [FireTestItem]
    var zoneTests: [FireZoneTest]
    var systemCondition: SystemCondition
    var certifiedBy: String
    
    init(location: String, completedBy: String, inspectionSchedule: InspectionSchedule, certifiedBy: String) {
        self.id = UUID()
        self.formType = .fireDetection
        self.title = "Fire Detection Alarm System"
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.status = .draft
        self.createdAt = Date()
        self.updatedAt = Date()
        self.submittedAt = nil
        self.isDeleted = false
        self.deletedAt = nil
        self.inspectionSchedule = inspectionSchedule
        self.inspectionItems = []
        self.testSchedule = []
        self.zoneTests = []
        self.systemCondition = .satisfactory
        self.certifiedBy = certifiedBy
    }
}

@Model
class FireInspectionItem {
    var id: UUID
    var item: String
    var condition: SystemCondition
    var form: FireDetectionForm?
    
    init(item: String, condition: SystemCondition) {
        self.id = UUID()
        self.item = item
        self.condition = condition
        self.form = nil
    }
}

@Model
class FireTestItem {
    var id: UUID
    var test: String
    var result: FireDetectionTestResult
    var form: FireDetectionForm?
    
    init(test: String, result: FireDetectionTestResult) {
        self.id = UUID()
        self.test = test
        self.result = result
        self.form = nil
    }
}

@Model
class FireZoneTest {
    var id: UUID
    var zone: String
    var result: FireDetectionTestResult
    var form: FireDetectionForm?
    
    init(zone: String, result: FireDetectionTestResult) {
        self.id = UUID()
        self.zone = zone
        self.result = result
        self.form = nil
    }
}

enum InspectionSchedule: String, CaseIterable, Codable, Hashable {
    case annually = "Annually"
    case quarterly = "Quarterly"
}

enum SystemCondition: String, CaseIterable, Codable, Hashable {
    case excellent = "Excellent"
    case good = "Good"
    case satisfactory = "Satisfactory"
    case poor = "Poor"
    case failed = "Failed"
    case notApplicable = "N/A"
    
    var color: Color {
        switch self {
        case .excellent: return .green
        case .good: return .blue
        case .satisfactory: return .yellow
        case .poor: return .orange
        case .failed: return .red
        case .notApplicable: return .gray
        }
    }
}

enum FireDetectionTestResult: String, CaseIterable, Codable, Hashable {
    case pass = "Pass"
    case fail = "Fail"
    case notApplicable = "N/A"
    
    var color: Color {
        switch self {
        case .pass: return .green
        case .fail: return .red
        case .notApplicable: return .gray
        }
    }
}

// MARK: - CW Tank Inspection Form
@Model
class CWTankInspectionForm {
    var id: UUID
    var formType: MaintenanceFormType
    var title: String
    var location: String
    var date: Date
    var completedBy: String
    var status: FormStatus
    var createdAt: Date
    var updatedAt: Date
    var submittedAt: Date?
    var isDeleted: Bool
    var deletedAt: Date?
    var tankReference: String
    var tankLocation: String
    var makeUpTemperature: Double?
    var storageTemperature: Double?
    var waterTurnover: WaterTurnover
    var waterCondition: WaterCondition
    var sedimentLevel: SedimentLevel
    var internalCondition: String
    var externalCondition: String
    var additionalComments: String
    
    init(location: String, completedBy: String, tankReference: String, tankLocation: String) {
        self.id = UUID()
        self.formType = .cwTankInspection
        self.title = "CW Tank Inspection"
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.status = .draft
        self.createdAt = Date()
        self.updatedAt = Date()
        self.submittedAt = nil
        self.isDeleted = false
        self.deletedAt = nil
        self.tankReference = tankReference
        self.tankLocation = tankLocation
        self.makeUpTemperature = nil
        self.storageTemperature = nil
        self.waterTurnover = .low
        self.waterCondition = .clear
        self.sedimentLevel = .light
        self.internalCondition = ""
        self.externalCondition = ""
        self.additionalComments = ""
    }
}

enum WaterTurnover: String, CaseIterable, Codable, Hashable {
    case low = "Low"
    case moderate = "Moderate"
    case high = "High"
}

enum WaterCondition: String, CaseIterable, Codable, Hashable {
    case clear = "Clear"
    case cloudy = "Cloudy"
    case discolored = "Discolored"
}

enum SedimentLevel: String, CaseIterable, Codable, Hashable {
    case light = "Light"
    case moderate = "Moderate"
    case heavy = "Heavy"
}

// MARK: - PAT Testing Form
@Model
class PATTestingForm {
    var id: UUID
    var formType: MaintenanceFormType
    var title: String
    var location: String
    var date: Date
    var completedBy: String
    var status: FormStatus
    var createdAt: Date
    var updatedAt: Date
    var submittedAt: Date?
    var isDeleted: Bool
    var deletedAt: Date?
    var entries: [PATTestingEntry]
    var comments: String
    
    init(location: String, completedBy: String) {
        self.id = UUID()
        self.formType = .patTesting
        self.title = "PAT Testing Log"
        self.location = location
        self.date = Date()
        self.completedBy = completedBy
        self.status = .draft
        self.createdAt = Date()
        self.updatedAt = Date()
        self.submittedAt = nil
        self.isDeleted = false
        self.deletedAt = nil
        self.entries = []
        self.comments = ""
    }
}

@Model
class PATTestingEntry {
    var id: UUID
    var itemNumber: String
    var itemDescription: String
    var location: String
    var operative: String
    var visualCheck: Bool
    var continuityCheck: Bool
    var insulationCheck: Bool
    var earthBondCheck: Bool
    var earthBondNA: Bool
    var passFail: PATTestResult
    var form: PATTestingForm?
    
    init(itemNumber: String, description: String, location: String, operative: String) {
        self.id = UUID()
        self.itemNumber = itemNumber
        self.itemDescription = description
        self.location = location
        self.operative = operative
        self.visualCheck = false
        self.continuityCheck = false
        self.insulationCheck = false
        self.earthBondCheck = false
        self.earthBondNA = false
        self.passFail = .pass
        self.form = nil
    }
}

enum PATTestResult: String, CaseIterable, Codable, Hashable {
    case pass = "Pass"
    case fail = "Fail"
    
    var color: Color {
        switch self {
        case .pass: return .green
        case .fail: return .red
        }
    }
}

enum PATTestOutcome: String, CaseIterable, Codable, Hashable {
    case pass = "Pass"
    case fail = "Fail"
    case notApplicable = "N/A"
}

// MARK: - MaintenanceForm Protocol Conformance
extension ShowerDescalingForm: MaintenanceForm {}
extension AsbestosConditionForm: MaintenanceForm {}
extension LadderInspectionForm: MaintenanceForm {}
extension EmergencyLightingForm: MaintenanceForm {}
extension FireDetectionForm: MaintenanceForm {}
extension CWTankInspectionForm: MaintenanceForm {}
extension PATTestingForm: MaintenanceForm {}