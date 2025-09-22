//
//  TestDataView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI
import SwiftData

struct TestDataView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var residents: [Resident]
    @Query private var carePlans: [CarePlan]
    
    var body: some View {
        NavigationView {
            List {
                residentsSection
                carePlansSection
            }
            .navigationTitle("Test Data")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var residentsSection: some View {
        Section("Residents (\(residents.count))") {
            ForEach(residents, id: \.id) { resident in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(resident.fullName)
                                    .font(.headline)
                                Spacer()
                                Text("Room \(resident.roomNumber)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            HStack {
                                Label(resident.careLevel.rawValue, systemImage: resident.careLevel.icon)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Label(resident.mobilityStatus.rawValue, systemImage: resident.mobilityStatus.icon)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            if !resident.medicalConditions.isEmpty {
                                Text("Conditions: \(resident.medicalConditions.joined(separator: ", "))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
    }
    
    
    private var carePlansSection: some View {
        Section("Care Plans (\(carePlans.count))") {
            ForEach(carePlans, id: \.id) { carePlan in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(carePlan.title)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Spacer()
                                
                                Text(carePlan.status.rawValue)
                                    .font(.caption)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(statusColor(for: carePlan.status).opacity(0.2))
                                    .foregroundColor(statusColor(for: carePlan.status))
                                    .cornerRadius(4)
                            }
                            
                            Text(carePlan.careDescription)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                            
                            if !carePlan.careGoals.isEmpty {
                                Text("Goals: \(carePlan.careGoals.count)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
    }
    
    private func statusColor(for status: CarePlanStatus) -> Color {
        switch status {
        case .active:
            return .green
        case .underReview:
            return .orange
        case .archived:
            return .gray
        case .suspended:
            return .red
        }
    }
}

#Preview {
    TestDataView()
        .modelContainer(for: [Resident.self, CarePlan.self])
}
