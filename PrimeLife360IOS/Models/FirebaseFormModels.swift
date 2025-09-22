//
//  FirebaseFormModels.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import Foundation
import FirebaseFirestore

// MARK: - MaintenanceForm Conversion (removed - using independent form classes)

// MARK: - Shower Descaling Form Data Models

struct ShowerDescalingFormData: Codable {
    let id: String
    let location: String
    let completedBy: String
    let date: Timestamp
    let status: String
    let createdAt: Timestamp
    let updatedAt: Timestamp
    
    init(from form: ShowerDescalingForm) throws {
        self.id = form.id.uuidString
        self.location = form.location
        self.completedBy = form.completedBy
        self.date = Timestamp(date: form.date)
        self.status = form.status.rawValue
        self.createdAt = Timestamp(date: form.createdAt)
        self.updatedAt = Timestamp(date: form.updatedAt)
    }
}

// MARK: - ShowerDescalingForm Conversion
extension ShowerDescalingForm {
    static func from(data: ShowerDescalingFormData) -> ShowerDescalingForm {
        let form = ShowerDescalingForm(
            location: data.location,
            completedBy: data.completedBy
        )
        form.id = UUID(uuidString: data.id) ?? UUID()
        form.date = data.date.dateValue()
        form.status = FormStatus(rawValue: data.status) ?? .draft
        form.createdAt = data.createdAt.dateValue()
        form.updatedAt = data.updatedAt.dateValue()
        form.entries = []
        return form
    }
}

struct ShowerDescalingEntryData: Codable {
    let id: String
    var reference: String
    var location: String
    var date: Timestamp
    var completedBy: String
    let formId: String
    
    init() {
        self.id = UUID().uuidString
        self.reference = ""
        self.location = ""
        self.date = Timestamp(date: Date())
        self.completedBy = ""
        self.formId = ""
    }
    
    init(from entry: ShowerDescalingEntry, formId: String) throws {
        self.id = entry.id.uuidString
        self.reference = entry.reference
        self.location = entry.location
        self.date = Timestamp(date: entry.date)
        self.completedBy = entry.completedBy
        self.formId = formId
    }
    
    func toShowerDescalingEntry() -> ShowerDescalingEntry {
        let entry = ShowerDescalingEntry(
            reference: self.reference,
            location: self.location,
            completedBy: self.completedBy
        )
        entry.id = UUID(uuidString: self.id) ?? UUID()
        entry.date = self.date.dateValue()
        return entry
    }
}

// MARK: - Asbestos Condition Form Data Models

struct AsbestosConditionFormData: Codable {
    let id: String
    let location: String
    let completedBy: String
    let date: Timestamp
    let status: String
    let createdAt: Timestamp
    let updatedAt: Timestamp
    let reviewedBy: String
    let managerSignature: String
    
    init(from form: AsbestosConditionForm) throws {
        self.id = form.id.uuidString
        self.location = form.location
        self.completedBy = form.completedBy
        self.date = Timestamp(date: form.date)
        self.status = form.status.rawValue
        self.createdAt = Timestamp(date: form.createdAt)
        self.updatedAt = Timestamp(date: form.updatedAt)
        self.reviewedBy = form.reviewedBy
        self.managerSignature = form.managerSignature
    }
}

// MARK: - AsbestosConditionForm Conversion
extension AsbestosConditionForm {
    static func from(data: AsbestosConditionFormData) -> AsbestosConditionForm {
        let form = AsbestosConditionForm(
            location: data.location,
            completedBy: data.completedBy,
            reviewedBy: data.reviewedBy,
            managerSignature: data.managerSignature
        )
        form.id = UUID(uuidString: data.id) ?? UUID()
        form.date = data.date.dateValue()
        form.status = FormStatus(rawValue: data.status) ?? .draft
        form.createdAt = data.createdAt.dateValue()
        form.updatedAt = data.updatedAt.dateValue()
        form.entries = []
        return form
    }
}

// MARK: - Ladder Inspection Form Data Models

struct LadderInspectionFormData: Codable {
    let id: String
    let location: String
    let completedBy: String
    let date: Timestamp
    let status: String
    let createdAt: Timestamp
    let updatedAt: Timestamp
    let ladderNumber: String
    let inspectionType: String
    let overallCondition: String
    let comments: String
    let inspectedBy: String
    
    init(from form: LadderInspectionForm) throws {
        self.id = form.id.uuidString
        self.location = form.location
        self.completedBy = form.completedBy
        self.date = Timestamp(date: form.date)
        self.status = form.status.rawValue
        self.createdAt = Timestamp(date: form.createdAt)
        self.updatedAt = Timestamp(date: form.updatedAt)
        self.ladderNumber = form.ladderNumber
        self.inspectionType = form.inspectionType.rawValue
        self.overallCondition = form.overallCondition
        self.comments = form.comments
        self.inspectedBy = form.inspectedBy
    }
}

// MARK: - LadderInspectionForm Conversion
extension LadderInspectionForm {
    static func from(data: LadderInspectionFormData) -> LadderInspectionForm {
        let form = LadderInspectionForm(
            location: data.location,
            completedBy: data.completedBy,
            ladderNumber: data.ladderNumber,
            inspectionType: LadderInspectionType(rawValue: data.inspectionType) ?? .monthly,
            inspectedBy: data.inspectedBy
        )
        form.id = UUID(uuidString: data.id) ?? UUID()
        form.date = data.date.dateValue()
        form.status = FormStatus(rawValue: data.status) ?? .draft
        form.createdAt = data.createdAt.dateValue()
        form.updatedAt = data.updatedAt.dateValue()
        form.overallCondition = data.overallCondition
        form.comments = data.comments
        form.straightLadderChecks = []
        form.stepladderChecks = []
        form.extensionLadderChecks = []
        form.trestleLadderChecks = []
        form.fixedLadderChecks = []
        form.generalChecks = []
        return form
    }
}

// MARK: - Emergency Lighting Form Data Models

struct EmergencyLightingFormData: Codable {
    let id: String
    let location: String
    let completedBy: String
    let date: Timestamp
    let status: String
    let createdAt: Timestamp
    let updatedAt: Timestamp
    
    init(from form: EmergencyLightingForm) throws {
        self.id = form.id.uuidString
        self.location = form.location
        self.completedBy = form.completedBy
        self.date = Timestamp(date: form.date)
        self.status = form.status.rawValue
        self.createdAt = Timestamp(date: form.createdAt)
        self.updatedAt = Timestamp(date: form.updatedAt)
    }
}

// MARK: - EmergencyLightingForm Conversion
extension EmergencyLightingForm {
    static func from(data: EmergencyLightingFormData) -> EmergencyLightingForm {
        let form = EmergencyLightingForm(
            location: data.location,
            completedBy: data.completedBy
        )
        form.id = UUID(uuidString: data.id) ?? UUID()
        form.date = data.date.dateValue()
        form.status = FormStatus(rawValue: data.status) ?? .draft
        form.createdAt = data.createdAt.dateValue()
        form.updatedAt = data.updatedAt.dateValue()
        form.entries = []
        return form
    }
}

// MARK: - Fire Detection Form Data Models

struct FireDetectionFormData: Codable {
    let id: String
    let location: String
    let completedBy: String
    let date: Timestamp
    let status: String
    let createdAt: Timestamp
    let updatedAt: Timestamp
    let inspectionSchedule: String
    let systemCondition: String
    let certifiedBy: String
    
    init(from form: FireDetectionForm) throws {
        self.id = form.id.uuidString
        self.location = form.location
        self.completedBy = form.completedBy
        self.date = Timestamp(date: form.date)
        self.status = form.status.rawValue
        self.createdAt = Timestamp(date: form.createdAt)
        self.updatedAt = Timestamp(date: form.updatedAt)
        self.inspectionSchedule = form.inspectionSchedule.rawValue
        self.systemCondition = form.systemCondition.rawValue
        self.certifiedBy = form.certifiedBy
    }
}

// MARK: - FireDetectionForm Conversion
extension FireDetectionForm {
    static func from(data: FireDetectionFormData) -> FireDetectionForm {
        let form = FireDetectionForm(
            location: data.location,
            completedBy: data.completedBy,
            inspectionSchedule: InspectionSchedule(rawValue: data.inspectionSchedule) ?? .quarterly,
            certifiedBy: data.certifiedBy
        )
        form.id = UUID(uuidString: data.id) ?? UUID()
        form.date = data.date.dateValue()
        form.status = FormStatus(rawValue: data.status) ?? .draft
        form.createdAt = data.createdAt.dateValue()
        form.updatedAt = data.updatedAt.dateValue()
        form.systemCondition = SystemCondition(rawValue: data.systemCondition) ?? .satisfactory
        form.inspectionItems = []
        form.testSchedule = []
        form.zoneTests = []
        return form
    }
}

// MARK: - CW Tank Inspection Form Data Models

struct CWTankInspectionFormData: Codable {
    let id: String
    let location: String
    let completedBy: String
    let date: Timestamp
    let status: String
    let createdAt: Timestamp
    let updatedAt: Timestamp
    let tankReference: String
    let tankLocation: String
    let makeUpTemperature: Double?
    let storageTemperature: Double?
    let waterTurnover: String
    let waterCondition: String
    let sedimentLevel: String
    let internalCondition: String
    let externalCondition: String
    let additionalComments: String
    
    init(from form: CWTankInspectionForm) throws {
        self.id = form.id.uuidString
        self.location = form.location
        self.completedBy = form.completedBy
        self.date = Timestamp(date: form.date)
        self.status = form.status.rawValue
        self.createdAt = Timestamp(date: form.createdAt)
        self.updatedAt = Timestamp(date: form.updatedAt)
        self.tankReference = form.tankReference
        self.tankLocation = form.tankLocation
        self.makeUpTemperature = form.makeUpTemperature
        self.storageTemperature = form.storageTemperature
        self.waterTurnover = form.waterTurnover.rawValue
        self.waterCondition = form.waterCondition.rawValue
        self.sedimentLevel = form.sedimentLevel.rawValue
        self.internalCondition = form.internalCondition
        self.externalCondition = form.externalCondition
        self.additionalComments = form.additionalComments
    }
}

// MARK: - CWTankInspectionForm Conversion
extension CWTankInspectionForm {
    static func from(data: CWTankInspectionFormData) -> CWTankInspectionForm {
        let form = CWTankInspectionForm(
            location: data.location,
            completedBy: data.completedBy,
            tankReference: data.tankReference,
            tankLocation: data.tankLocation
        )
        form.id = UUID(uuidString: data.id) ?? UUID()
        form.date = data.date.dateValue()
        form.status = FormStatus(rawValue: data.status) ?? .draft
        form.createdAt = data.createdAt.dateValue()
        form.updatedAt = data.updatedAt.dateValue()
        form.makeUpTemperature = data.makeUpTemperature
        form.storageTemperature = data.storageTemperature
        form.waterTurnover = WaterTurnover(rawValue: data.waterTurnover) ?? .low
        form.waterCondition = WaterCondition(rawValue: data.waterCondition) ?? .clear
        form.sedimentLevel = SedimentLevel(rawValue: data.sedimentLevel) ?? .light
        form.internalCondition = data.internalCondition
        form.externalCondition = data.externalCondition
        form.additionalComments = data.additionalComments
        return form
    }
}

// MARK: - PAT Testing Form Data Models

struct PATTestingFormData: Codable {
    let id: String
    let location: String
    let completedBy: String
    let date: Timestamp
    let status: String
    let createdAt: Timestamp
    let updatedAt: Timestamp
    let comments: String
    
    init(from form: PATTestingForm) throws {
        self.id = form.id.uuidString
        self.location = form.location
        self.completedBy = form.completedBy
        self.date = Timestamp(date: form.date)
        self.status = form.status.rawValue
        self.createdAt = Timestamp(date: form.createdAt)
        self.updatedAt = Timestamp(date: form.updatedAt)
        self.comments = form.comments
    }
}

// MARK: - PATTestingForm Conversion
extension PATTestingForm {
    static func from(data: PATTestingFormData) -> PATTestingForm {
        let form = PATTestingForm(
            location: data.location,
            completedBy: data.completedBy
        )
        form.id = UUID(uuidString: data.id) ?? UUID()
        form.date = data.date.dateValue()
        form.status = FormStatus(rawValue: data.status) ?? .draft
        form.createdAt = data.createdAt.dateValue()
        form.updatedAt = data.updatedAt.dateValue()
        form.comments = data.comments
        form.entries = []
        return form
    }
}
