//
//  MainTabView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    var body: some View {
        MainContainerView()
    }
}

// MARK: - Placeholder Views (to be implemented)

struct StaffingView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                Text("Staffing Module")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Staffing")
        }
    }
}

struct FamilyEngagementView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "house.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                Text("Family Engagement Module")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Family")
        }
    }
}

struct AnalyticsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.purple)
                Text("Analytics Module")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Analytics")
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [MaintenanceRequest.self, PreventiveEquipment.self, MaintenancePhoto.self, MaintenanceComment.self, MaintenanceHistory.self, CarePlan.self, RiskAssessment.self, MedicationRequirement.self, IncidentReport.self, IncidentPhoto.self, IncidentComment.self, ComplianceAudit.self, AuditChecklistItem.self, AuditFinding.self, AuditEvidence.self, FamilyMember.self, FamilyMessage.self, MessageAttachment.self, FamilyNotification.self, CareActivity.self, CareActivityPhoto.self, VirtualVisit.self, FamilyEvent.self, EventPhoto.self, FamilyFeedback.self, Staff.self, Shift.self, Schedule.self, StaffQualification.self, StaffSkill.self, TrainingRecord.self, StaffPerformance.self, PerformanceGoal.self, StaffCommunication.self, CommunicationAttachment.self, StaffAvailability.self, MaintenanceRecord.self, ServiceSchedule.self, PreventiveMaintenancePhoto.self, EnergyUsage.self, SafetyIncident.self, SafetyIncidentPhoto.self, SafetyIncidentComment.self, KPI.self, Report.self, Benchmark.self, Alert.self, Dashboard.self, DashboardWidget.self], inMemory: true)
}
