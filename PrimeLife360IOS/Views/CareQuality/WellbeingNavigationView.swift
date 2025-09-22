import SwiftUI
import SwiftData

struct WellbeingNavigationView: View {
    @State private var selectedResident: Resident?
    @State private var showingResidentSelection = false
    
    var body: some View {
        NavigationStack {
            if let resident = selectedResident {
                ResidentWellbeingDashboardView(resident: resident)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button("Back to Overview") {
                                selectedResident = nil
                            }
                        }
                        
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Switch Resident") {
                                showingResidentSelection = true
                            }
                        }
                    }
            } else {
                WellbeingDashboardView()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Select Resident") {
                                showingResidentSelection = true
                            }
                        }
                    }
            }
        }
        .sheet(isPresented: $showingResidentSelection) {
            ResidentSelectionView { resident in
                selectedResident = resident
                showingResidentSelection = false
            }
        }
    }
}

#Preview {
    WellbeingNavigationView()
        .modelContainer(for: [CarePlan.self, RiskAssessment.self, MedicationRequirement.self, Resident.self])
}
