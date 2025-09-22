import Foundation
import SwiftData
import SwiftUI

// MARK: - Testing Record Model
@Model
class TestingRecord {
    var id: UUID
    var equipmentId: String
    var testType: ServiceType
    var testDate: Date
    var performedBy: String
    var testResult: TestResult
    var testDetails: String
    var nextTestDate: Date?
    var photos: [PreventiveMaintenancePhoto]
    var notes: String
    var complianceStatus: ComplianceStatus
    var createdAt: Date
    var updatedAt: Date
    
    init(equipmentId: String, testType: ServiceType, testDate: Date, performedBy: String, testResult: TestResult, testDetails: String, nextTestDate: Date? = nil, notes: String = "", complianceStatus: ComplianceStatus = .compliant) {
        self.id = UUID()
        self.equipmentId = equipmentId
        self.testType = testType
        self.testDate = testDate
        self.performedBy = performedBy
        self.testResult = testResult
        self.testDetails = testDetails
        self.nextTestDate = nextTestDate
        self.photos = []
        self.notes = notes
        self.complianceStatus = complianceStatus
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Preventive Equipment Model
@Model
class PreventiveEquipment {
    var id: UUID
    var equipmentId: String
    var name: String
    var category: PreventiveEquipmentCategory
    var manufacturer: String
    var model: String
    var serialNumber: String
    var location: String
    var room: String
    var floor: String
    var purchaseDate: Date
    var warrantyExpiry: Date?
    var lastServiceDate: Date?
    var nextServiceDate: Date?
    var serviceInterval: Int // in days
    var isActive: Bool
    var barcode: String
    var qrCode: String
    var maintenanceHistory: [MaintenanceRecord]
    var serviceSchedule: [ServiceSchedule]
    var testingHistory: [TestingRecord]
    var createdAt: Date
    var updatedAt: Date
    
    init(equipmentId: String, name: String, category: PreventiveEquipmentCategory, manufacturer: String, model: String, serialNumber: String, location: String, room: String = "", floor: String = "", purchaseDate: Date, warrantyExpiry: Date? = nil, serviceInterval: Int = 365) {
        self.id = UUID()
        self.equipmentId = equipmentId
        self.name = name
        self.category = category
        self.manufacturer = manufacturer
        self.model = model
        self.serialNumber = serialNumber
        self.location = location
        self.room = room
        self.floor = floor
        self.purchaseDate = purchaseDate
        self.warrantyExpiry = warrantyExpiry
        self.serviceInterval = serviceInterval
        self.isActive = true
        self.barcode = UUID().uuidString
        self.qrCode = QRCodeService.shared.generateUniqueQRCodeId()
        self.maintenanceHistory = []
        self.serviceSchedule = []
        self.testingHistory = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Maintenance Record Model
@Model
class MaintenanceRecord {
    var id: UUID
    var equipmentId: String
    var serviceDate: Date
    var serviceType: ServiceType
    var performedBy: String
    var serviceDescription: String
    var partsReplaced: [String]
    var cost: Double
    var nextServiceDate: Date?
    var photos: [PreventiveMaintenancePhoto]
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    
    init(equipmentId: String, serviceDate: Date, serviceType: ServiceType, performedBy: String, serviceDescription: String, partsReplaced: [String] = [], cost: Double = 0.0, nextServiceDate: Date? = nil, notes: String = "") {
        self.id = UUID()
        self.equipmentId = equipmentId
        self.serviceDate = serviceDate
        self.serviceType = serviceType
        self.performedBy = performedBy
        self.serviceDescription = serviceDescription
        self.partsReplaced = partsReplaced
        self.cost = cost
        self.nextServiceDate = nextServiceDate
        self.photos = []
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Service Schedule Model
@Model
class ServiceSchedule {
    var id: UUID
    var equipmentId: String
    var serviceType: ServiceType
    var scheduledDate: Date
    var frequency: ServiceFrequency
    var assignedTo: String?
    var status: ScheduleStatus
    var priority: ServicePriority
    var estimatedDuration: Int // in minutes
    var actualDuration: Int?
    var completedDate: Date?
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    
    init(equipmentId: String, serviceType: ServiceType, scheduledDate: Date, frequency: ServiceFrequency, assignedTo: String? = nil, priority: ServicePriority = .medium, estimatedDuration: Int = 60, notes: String = "") {
        self.id = UUID()
        self.equipmentId = equipmentId
        self.serviceType = serviceType
        self.scheduledDate = scheduledDate
        self.frequency = frequency
        self.assignedTo = assignedTo
        self.status = .scheduled
        self.priority = priority
        self.estimatedDuration = estimatedDuration
        self.actualDuration = nil
        self.completedDate = nil
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Preventive Maintenance Photo Model
@Model
class PreventiveMaintenancePhoto {
    var id: UUID
    var maintenanceRecordId: String
    var imageData: Data
    var caption: String
    var takenAt: Date
    var createdAt: Date
    
    init(maintenanceRecordId: String, imageData: Data, caption: String = "", takenAt: Date = Date()) {
        self.id = UUID()
        self.maintenanceRecordId = maintenanceRecordId
        self.imageData = imageData
        self.caption = caption
        self.takenAt = takenAt
        self.createdAt = Date()
    }
}

// MARK: - Energy Usage Model
@Model
class EnergyUsage {
    var id: UUID
    var equipmentId: String
    var date: Date
    var energyType: EnergyType
    var consumption: Double
    var unit: String
    var cost: Double
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    
    init(equipmentId: String, date: Date, energyType: EnergyType, consumption: Double, unit: String, cost: Double = 0.0, notes: String = "") {
        self.id = UUID()
        self.equipmentId = equipmentId
        self.date = date
        self.energyType = energyType
        self.consumption = consumption
        self.unit = unit
        self.cost = cost
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Safety Incident Model
@Model
class SafetyIncident {
    var id: UUID
    var incidentId: String
    var equipmentId: String?
    var incidentType: SafetyIncidentType
    var severity: IncidentSeverity
    var title: String
    var incidentDescription: String
    var location: String
    var incidentDate: Date
    var reportedBy: String
    var witnesses: [String]
    var immediateActions: [String]
    var followUpActions: [String]
    var status: IncidentStatus
    var assignedTo: String?
    var resolvedDate: Date?
    var photos: [SafetyIncidentPhoto]
    var comments: [SafetyIncidentComment]
    var createdAt: Date
    var updatedAt: Date
    
    init(incidentId: String, equipmentId: String? = nil, incidentType: SafetyIncidentType, severity: IncidentSeverity, title: String, incidentDescription: String, location: String, incidentDate: Date, reportedBy: String, witnesses: [String] = [], immediateActions: [String] = [], followUpActions: [String] = []) {
        self.id = UUID()
        self.incidentId = incidentId
        self.equipmentId = equipmentId
        self.incidentType = incidentType
        self.severity = severity
        self.title = title
        self.incidentDescription = incidentDescription
        self.location = location
        self.incidentDate = incidentDate
        self.reportedBy = reportedBy
        self.witnesses = witnesses
        self.immediateActions = immediateActions
        self.followUpActions = followUpActions
        self.status = .reported
        self.assignedTo = nil
        self.resolvedDate = nil
        self.photos = []
        self.comments = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Safety Incident Photo Model
@Model
class SafetyIncidentPhoto {
    var id: UUID
    var incidentId: String
    var imageData: Data
    var caption: String
    var takenAt: Date
    var createdAt: Date
    
    init(incidentId: String, imageData: Data, caption: String = "", takenAt: Date = Date()) {
        self.id = UUID()
        self.incidentId = incidentId
        self.imageData = imageData
        self.caption = caption
        self.takenAt = takenAt
        self.createdAt = Date()
    }
}

// MARK: - Safety Incident Comment Model
@Model
class SafetyIncidentComment {
    var id: UUID
    var incidentId: String
    var comment: String
    var author: String
    var createdAt: Date
    
    init(incidentId: String, comment: String, author: String) {
        self.id = UUID()
        self.incidentId = incidentId
        self.comment = comment
        self.author = author
        self.createdAt = Date()
    }
}

// MARK: - Enums

enum PreventiveEquipmentCategory: String, CaseIterable, Codable {
    case hvac = "HVAC"
    case electrical = "Electrical"
    case plumbing = "Plumbing"
    case medical = "Medical"
    case kitchen = "Kitchen"
    case laundry = "Laundry"
    case security = "Security"
    case fireSafety = "Fire Safety"
    case emergencyLighting = "Emergency Lighting"
    case boiler = "Boiler"
    case radiator = "Radiator"
    case smokeAlarm = "Smoke Alarm"
    case fireAlarm = "Fire Alarm"
    case waterSystem = "Water System"
    case other = "Other"
}

enum ServiceType: String, CaseIterable, Codable {
    case preventive = "Preventive"
    case corrective = "Corrective"
    case emergency = "Emergency"
    case inspection = "Inspection"
    case calibration = "Calibration"
    case replacement = "Replacement"
    case fireTesting = "Fire Testing"
    case emergencyLightTesting = "Emergency Light Testing"
    case waterTesting = "Water Testing"
    case legionellaTesting = "Legionella Testing"
    case smokeAlarmTesting = "Smoke Alarm Testing"
    case fireAlarmTesting = "Fire Alarm Testing"
    case boilerService = "Boiler Service"
    case radiatorService = "Radiator Service"
}

enum ServiceFrequency: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case annually = "Annually"
    case asNeeded = "As Needed"
}

enum ScheduleStatus: String, CaseIterable, Codable {
    case scheduled = "Scheduled"
    case inProgress = "In Progress"
    case completed = "Completed"
    case overdue = "Overdue"
    case cancelled = "Cancelled"
}

enum ServicePriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
}

enum TestResult: String, CaseIterable, Codable {
    case passed = "Passed"
    case failed = "Failed"
    case warning = "Warning"
    case notApplicable = "Not Applicable"
}

enum ComplianceStatus: String, CaseIterable, Codable {
    case compliant = "Compliant"
    case nonCompliant = "Non-Compliant"
    case pending = "Pending"
    case overdue = "Overdue"
}

enum EnergyType: String, CaseIterable, Codable {
    case electricity = "Electricity"
    case gas = "Gas"
    case water = "Water"
    case heating = "Heating"
    case cooling = "Cooling"
}

enum SafetyIncidentType: String, CaseIterable, Codable {
    case equipmentFailure = "Equipment Failure"
    case electrical = "Electrical"
    case fire = "Fire"
    case waterDamage = "Water Damage"
    case structural = "Structural"
    case security = "Security"
    case other = "Other"
}

// MARK: - Extensions

extension PreventiveEquipmentCategory {
    var icon: String {
        switch self {
        case .hvac: return "thermometer"
        case .electrical: return "bolt"
        case .plumbing: return "drop"
        case .medical: return "cross"
        case .kitchen: return "fork.knife"
        case .laundry: return "washer"
        case .security: return "lock"
        case .fireSafety: return "flame"
        case .emergencyLighting: return "lightbulb"
        case .boiler: return "flame.circle"
        case .radiator: return "thermometer.sun"
        case .smokeAlarm: return "smoke"
        case .fireAlarm: return "alarm"
        case .waterSystem: return "drop.circle"
        case .other: return "wrench"
        }
    }
}

extension ServiceType {
    var color: Color {
        switch self {
        case .preventive: return .blue
        case .corrective: return .orange
        case .emergency: return .red
        case .inspection: return .green
        case .calibration: return .purple
        case .replacement: return .brown
        case .fireTesting: return .red
        case .emergencyLightTesting: return .yellow
        case .waterTesting: return .blue
        case .legionellaTesting: return .orange
        case .smokeAlarmTesting: return .red
        case .fireAlarmTesting: return .red
        case .boilerService: return .orange
        case .radiatorService: return .blue
        }
    }
    
    var icon: String {
        switch self {
        case .preventive: return "shield"
        case .corrective: return "wrench"
        case .emergency: return "exclamationmark.triangle"
        case .inspection: return "magnifyingglass"
        case .calibration: return "slider.horizontal.3"
        case .replacement: return "arrow.2.squarepath"
        case .fireTesting: return "flame"
        case .emergencyLightTesting: return "lightbulb"
        case .waterTesting: return "drop"
        case .legionellaTesting: return "drop.circle"
        case .smokeAlarmTesting: return "smoke"
        case .fireAlarmTesting: return "alarm"
        case .boilerService: return "flame.circle"
        case .radiatorService: return "thermometer.sun"
        }
    }
}

extension ServicePriority {
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        case .critical: return .purple
        }
    }
}

extension SafetyIncidentType {
    var icon: String {
        switch self {
        case .equipmentFailure: return "exclamationmark.triangle"
        case .electrical: return "bolt"
        case .fire: return "flame"
        case .waterDamage: return "drop"
        case .structural: return "building"
        case .security: return "lock"
        case .other: return "questionmark"
        }
    }
}

extension TestResult {
    var color: Color {
        switch self {
        case .passed: return .green
        case .failed: return .red
        case .warning: return .orange
        case .notApplicable: return .gray
        }
    }
    
    var icon: String {
        switch self {
        case .passed: return "checkmark.circle.fill"
        case .failed: return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .notApplicable: return "minus.circle.fill"
        }
    }
}

extension ComplianceStatus {
    var color: Color {
        switch self {
        case .compliant: return .green
        case .nonCompliant: return .red
        case .pending: return .orange
        case .overdue: return .purple
        }
    }
    
    var icon: String {
        switch self {
        case .compliant: return "checkmark.shield.fill"
        case .nonCompliant: return "xmark.shield.fill"
        case .pending: return "clock.fill"
        case .overdue: return "exclamationmark.shield.fill"
        }
    }
}
