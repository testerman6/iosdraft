import SwiftUI
import SwiftData

struct SimpleMainContainerView: View {
    @StateObject private var authService = AuthenticationService.shared
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Main content - just the simple maintenance view
                SimpleMaintenanceView()
                    .safeFrame(
                        maxWidth: max(geometry.size.width, 320),
                        maxHeight: max(geometry.size.height, 400)
                    )
                    .clipped()
            }
        }
        .background(
            // Simple, clean background
            ZStack {
                Color(.systemBackground)
                
                // Subtle gradient for depth
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.05),
                        Color.clear,
                        Color.green.opacity(0.03)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
    }
}

#Preview {
    SimpleMainContainerView()
        .modelContainer(for: [
            MaintenanceRequest.self,
            MaintenanceHistory.self,
            MaintenancePhoto.self,
            MaintenanceComment.self,
            CarePlan.self,
            RiskAssessment.self,
            MedicationRequirement.self,
            IncidentReport.self,
            IncidentPhoto.self,
            IncidentComment.self,
            ComplianceAudit.self,
            AuditChecklistItem.self,
            AuditFinding.self,
            AuditEvidence.self,
            PreventiveEquipment.self,
            ServiceSchedule.self,
            MaintenanceRecord.self,
            PreventiveMaintenancePhoto.self,
            EnergyUsage.self,
            SafetyIncident.self,
            SafetyIncidentPhoto.self,
            SafetyIncidentComment.self,
            KPI.self,
            Report.self,
            Benchmark.self,
            Alert.self,
            Dashboard.self,
            DashboardWidget.self
        ])
}

