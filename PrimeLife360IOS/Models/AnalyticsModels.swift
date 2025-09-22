import Foundation
import SwiftData
import SwiftUI

// MARK: - KPI Model
@Model
class KPI {
    var id: UUID
    var name: String
    var category: KPICategory
    var value: Double
    var target: Double?
    var unit: String
    var period: KPIPeriod
    var date: Date
    var trend: KPITrend
    var reportDescription: String
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(name: String, category: KPICategory, value: Double, target: Double? = nil, unit: String, period: KPIPeriod, date: Date = Date(), trend: KPITrend = .stable, description: String = "") {
        self.id = UUID()
        self.name = name
        self.category = category
        self.value = value
        self.target = target
        self.unit = unit
        self.period = period
        self.date = date
        self.trend = trend
        self.reportDescription = description
        self.isActive = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Report Model
@Model
class Report {
    var id: UUID
    var reportId: String
    var title: String
    var reportType: ReportType
    var category: ReportCategory
    var generatedBy: String
    var generatedAt: Date
    var periodStart: Date
    var periodEnd: Date
    var status: ReportStatus
    var data: Data // JSON data
    var summary: String
    var recommendations: [String]
    var recipients: [String]
    var isScheduled: Bool
    var scheduleFrequency: ReportFrequency?
    var nextScheduledDate: Date?
    var createdAt: Date
    var updatedAt: Date
    
    init(reportId: String, title: String, reportType: ReportType, category: ReportCategory, generatedBy: String, periodStart: Date, periodEnd: Date, summary: String = "", recommendations: [String] = [], recipients: [String] = []) {
        self.id = UUID()
        self.reportId = reportId
        self.title = title
        self.reportType = reportType
        self.category = category
        self.generatedBy = generatedBy
        self.generatedAt = Date()
        self.periodStart = periodStart
        self.periodEnd = periodEnd
        self.status = .draft
        self.data = Data()
        self.summary = summary
        self.recommendations = recommendations
        self.recipients = recipients
        self.isScheduled = false
        self.scheduleFrequency = nil
        self.nextScheduledDate = nil
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Benchmark Model
@Model
class Benchmark {
    var id: UUID
    var name: String
    var category: BenchmarkCategory
    var metric: String
    var value: Double
    var unit: String
    var industryAverage: Double?
    var bestPractice: Double?
    var source: String
    var date: Date
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(name: String, category: BenchmarkCategory, metric: String, value: Double, unit: String, industryAverage: Double? = nil, bestPractice: Double? = nil, source: String = "") {
        self.id = UUID()
        self.name = name
        self.category = category
        self.metric = metric
        self.value = value
        self.unit = unit
        self.industryAverage = industryAverage
        self.bestPractice = bestPractice
        self.source = source
        self.date = Date()
        self.isActive = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Alert Model
@Model
class Alert {
    var id: UUID
    var alertId: String
    var title: String
    var message: String
    var alertType: AlertType
    var severity: AlertSeverity
    var status: AlertStatus
    var triggeredBy: String
    var triggeredAt: Date
    var acknowledgedBy: String?
    var acknowledgedAt: Date?
    var resolvedBy: String?
    var resolvedAt: Date?
    var dismissedBy: String?
    var dismissedAt: Date?
    var relatedEntityId: String?
    var relatedEntityType: String?
    var actions: [String]
    var createdAt: Date
    var updatedAt: Date
    
    init(alertId: String, title: String, message: String, alertType: AlertType, severity: AlertSeverity, triggeredBy: String, relatedEntityId: String? = nil, relatedEntityType: String? = nil, actions: [String] = []) {
        self.id = UUID()
        self.alertId = alertId
        self.title = title
        self.message = message
        self.alertType = alertType
        self.severity = severity
        self.status = .active
        self.triggeredBy = triggeredBy
        self.triggeredAt = Date()
        self.acknowledgedBy = nil
        self.acknowledgedAt = nil
        self.resolvedBy = nil
        self.resolvedAt = nil
        self.dismissedBy = nil
        self.dismissedAt = nil
        self.relatedEntityId = relatedEntityId
        self.relatedEntityType = relatedEntityType
        self.actions = actions
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Dashboard Model
@Model
class Dashboard {
    var id: UUID
    var name: String
    var reportDescription: String
    var layout: Data // JSON layout data
    var widgets: [DashboardWidget]
    var isDefault: Bool
    var isPublic: Bool
    var createdBy: String
    var createdAt: Date
    var updatedAt: Date
    
    init(name: String, description: String = "", layout: Data = Data(), widgets: [DashboardWidget] = [], isDefault: Bool = false, isPublic: Bool = false, createdBy: String) {
        self.id = UUID()
        self.name = name
        self.reportDescription = description
        self.layout = layout
        self.widgets = widgets
        self.isDefault = isDefault
        self.isPublic = isPublic
        self.createdBy = createdBy
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Dashboard Widget Model
@Model
class DashboardWidget {
    var id: UUID
    var dashboardId: String
    var widgetType: WidgetType
    var title: String
    var position: Data // JSON position data
    var size: Data // JSON size data
    var configuration: Data // JSON configuration data
    var isVisible: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(dashboardId: String, widgetType: WidgetType, title: String, position: Data = Data(), size: Data = Data(), configuration: Data = Data()) {
        self.id = UUID()
        self.dashboardId = dashboardId
        self.widgetType = widgetType
        self.title = title
        self.position = position
        self.size = size
        self.configuration = configuration
        self.isVisible = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Enums

enum KPICategory: String, CaseIterable, Codable {
    case financial = "Financial"
    case operational = "Operational"
    case quality = "Quality"
    case compliance = "Compliance"
    case safety = "Safety"
    case customer = "Customer"
    case staff = "Staff"
    case maintenance = "Maintenance"
}

enum KPIPeriod: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case annually = "Annually"
}

enum KPITrend: String, CaseIterable, Codable {
    case improving = "Improving"
    case stable = "Stable"
    case declining = "Declining"
}

enum ReportType: String, CaseIterable, Codable {
    case cqc = "CQC"
    case financial = "Financial"
    case operational = "Operational"
    case quality = "Quality"
    case compliance = "Compliance"
    case custom = "Custom"
}

enum ReportCategory: String, CaseIterable, Codable {
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case annual = "Annual"
    case adHoc = "Ad Hoc"
    case regulatory = "Regulatory"
    case performance = "Performance"
}

enum ReportStatus: String, CaseIterable, Codable {
    case draft = "Draft"
    case generating = "Generating"
    case completed = "Completed"
    case failed = "Failed"
    case archived = "Archived"
}

enum ReportFrequency: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case annually = "Annually"
}

enum BenchmarkCategory: String, CaseIterable, Codable {
    case industry = "Industry"
    case regional = "Regional"
    case `internal` = "Internal"
    case bestPractice = "Best Practice"
    case regulatory = "Regulatory"
}

enum AlertType: String, CaseIterable, Codable {
    case performance = "Performance"
    case compliance = "Compliance"
    case budget = "Budget"
    case quality = "Quality"
    case safety = "Safety"
    case system = "System"
}

enum AlertSeverity: String, CaseIterable, Codable {
    case info = "Info"
    case warning = "Warning"
    case critical = "Critical"
}

enum AlertStatus: String, CaseIterable, Codable {
    case active = "Active"
    case acknowledged = "Acknowledged"
    case resolved = "Resolved"
    case dismissed = "Dismissed"
}

enum WidgetType: String, CaseIterable, Codable {
    case kpi = "KPI"
    case chart = "Chart"
    case table = "Table"
    case alert = "Alert"
    case calendar = "Calendar"
    case map = "Map"
}

// MARK: - Extensions

extension KPICategory {
    var icon: String {
        switch self {
        case .financial: return "dollarsign.circle"
        case .operational: return "gear"
        case .quality: return "star"
        case .compliance: return "checkmark.shield"
        case .safety: return "shield"
        case .customer: return "person"
        case .staff: return "person.2"
        case .maintenance: return "wrench"
        }
    }
}

extension KPITrend {
    var color: Color {
        switch self {
        case .improving: return .green
        case .stable: return .blue
        case .declining: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .improving: return "arrow.up"
        case .stable: return "arrow.right"
        case .declining: return "arrow.down"
        }
    }
}

extension BenchmarkCategory {
    var icon: String {
        switch self {
        case .industry: return "building.2"
        case .regional: return "map"
        case .`internal`: return "house"
        case .bestPractice: return "star"
        case .regulatory: return "doc.text"
        }
    }
}

extension ReportType {
    var icon: String {
        switch self {
        case .cqc: return "checkmark.shield"
        case .financial: return "dollarsign.circle"
        case .operational: return "chart.line.uptrend.xyaxis"
        case .quality: return "star"
        case .compliance: return "doc.text"
        case .custom: return "doc"
        }
    }
}

extension ReportCategory {
    var color: Color {
        switch self {
        case .monthly: return .blue
        case .quarterly: return .green
        case .annual: return .purple
        case .adHoc: return .orange
        case .regulatory: return .red
        case .performance: return .teal
        }
    }
}

extension ReportStatus {
    var color: Color {
        switch self {
        case .draft: return .gray
        case .generating: return .orange
        case .completed: return .green
        case .failed: return .red
        case .archived: return .brown
        }
    }
}

extension AlertType {
    var icon: String {
        switch self {
        case .performance: return "chart.line.downtrend.xyaxis"
        case .compliance: return "exclamationmark.triangle"
        case .budget: return "dollarsign.circle"
        case .quality: return "star"
        case .safety: return "shield"
        case .system: return "gear"
        }
    }
}

extension AlertSeverity {
    var color: Color {
        switch self {
        case .info: return .blue
        case .warning: return .orange
        case .critical: return .red
        }
    }
}

extension AlertStatus {
    var color: Color {
        switch self {
        case .active: return .red
        case .acknowledged: return .orange
        case .resolved: return .green
        case .dismissed: return .gray
        }
    }
}