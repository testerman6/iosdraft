//
//  NotificationNames.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation

extension Notification.Name {
    // Maintenance related notifications
    static let callOutRequestCreated = Notification.Name("callOutRequestCreated")
    static let maintenanceRequestCreated = Notification.Name("maintenanceRequestCreated")
    static let maintenanceRequestUpdated = Notification.Name("maintenanceRequestUpdated")
    static let maintenanceRequestCompleted = Notification.Name("maintenanceRequestCompleted")
    
    // Care Quality related notifications
    static let incidentReportCreated = Notification.Name("incidentReportCreated")
    static let incidentReportUpdated = Notification.Name("incidentReportUpdated")
    static let carePlanCreated = Notification.Name("carePlanCreated")
    static let carePlanUpdated = Notification.Name("carePlanUpdated")
    
    // Family Engagement related notifications
    static let familyMessageCreated = Notification.Name("familyMessageCreated")
    static let familyMessageUpdated = Notification.Name("familyMessageUpdated")
    
    // Staffing related notifications
    static let shiftCreated = Notification.Name("shiftCreated")
    static let shiftUpdated = Notification.Name("shiftUpdated")
    static let staffMemberAdded = Notification.Name("staffMemberAdded")
    
    // System notifications
    static let dataRefreshRequired = Notification.Name("dataRefreshRequired")
    static let userLoggedIn = Notification.Name("userLoggedIn")
    static let userLoggedOut = Notification.Name("userLoggedOut")
}
