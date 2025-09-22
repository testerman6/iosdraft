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
    @Query private var familyMembers: [FamilyMember]
    @Query private var familyMessages: [FamilyMessage]
    @Query private var carePlans: [CarePlan]
    
    var body: some View {
        NavigationView {
            List {
                residentsSection
                familyMembersSection
                familyMessagesSection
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
    
    private var familyMembersSection: some View {
        Section("Family Members (\(familyMembers.count))") {
            ForEach(familyMembers, id: \.id) { familyMember in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(familyMember.fullName)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Text(familyMember.relationship)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                if familyMember.isPrimaryContact {
                                    Text("Primary Contact")
                                        .font(.caption2)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.2))
                                        .foregroundColor(.blue)
                                        .cornerRadius(4)
                                }
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(familyMember.phoneNumber)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text(familyMember.email)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
    }
    
    private var familyMessagesSection: some View {
        Section("Family Messages (\(familyMessages.count))") {
            ForEach(familyMessages.prefix(5), id: \.id) { message in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(message.senderName)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Spacer()
                                
                                Text(message.sentAt, style: .relative)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Text(message.messageContent)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                            
                            HStack {
                                Text(message.messageType.rawValue)
                                    .font(.caption2)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(3)
                                
                                if message.isUrgent {
                                    Text("URGENT")
                                        .font(.caption2)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1)
                                        .background(Color.red.opacity(0.2))
                                        .foregroundColor(.red)
                                        .cornerRadius(3)
                                }
                                
                                Spacer()
                                
                                Text(message.isFromFamily ? "From Family" : "From Staff")
                                    .font(.caption2)
                                    .foregroundColor(message.isFromFamily ? .blue : .green)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    
                    if familyMessages.count > 5 {
                        Text("... and \(familyMessages.count - 5) more messages")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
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
        .modelContainer(for: [Resident.self, FamilyMember.self, FamilyMessage.self, CarePlan.self])
}
