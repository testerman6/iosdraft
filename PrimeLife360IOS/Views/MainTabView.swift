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
        .modelContainer(for: [MaintenanceRequest.self, PreventiveEquipment.self, MaintenancePhoto.self, MaintenanceComment.self, MaintenanceHistory.self, CarePlan.self, RiskAssessment.self, MedicationRequirement.self, IncidentReport.self, IncidentPhoto.self, IncidentComment.self, ComplianceAudit.self, AuditChecklistItem.self, AuditFinding.self, AuditEvidence.self, MaintenanceRecord.self, ServiceSchedule.self, PreventiveMaintenancePhoto.self, EnergyUsage.self, SafetyIncident.self, SafetyIncidentPhoto.self, SafetyIncidentComment.self, KPI.self, Report.self, Benchmark.self, Alert.self, Dashboard.self, DashboardWidget.self], inMemory: true)
}
