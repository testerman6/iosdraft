//
//  TestDataService.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import SwiftData

class TestDataService {
    static let shared = TestDataService()
    
    private init() {}
    
    // MARK: - Sample Residents Data
    
    func createSampleResidents() -> [Resident] {
        let calendar = Calendar.current
        let today = Date()
        
        return [
            Resident(
                firstName: "Margaret",
                lastName: "Thompson",
                dateOfBirth: calendar.date(byAdding: .year, value: -78, to: today) ?? today,
                roomNumber: "101",
                admissionDate: calendar.date(byAdding: .month, value: -6, to: today) ?? today,
                medicalConditions: ["Hypertension", "Type 2 Diabetes"],
                allergies: ["Penicillin"],
                emergencyContact: "John Thompson",
                emergencyPhone: "+44 7700 900123",
                careLevel: .standard,
                mobilityStatus: .walkingAid,
                dietaryRequirements: "Diabetic diet, low sodium",
                medicationRequirements: ["Metformin 500mg twice daily", "Lisinopril 10mg daily"]
            ),
            
            Resident(
                firstName: "Arthur",
                lastName: "Williams",
                dateOfBirth: calendar.date(byAdding: .year, value: -82, to: today) ?? today,
                roomNumber: "102",
                admissionDate: calendar.date(byAdding: .month, value: -3, to: today) ?? today,
                medicalConditions: ["Dementia", "Arthritis"],
                allergies: ["Shellfish"],
                emergencyContact: "Sarah Williams",
                emergencyPhone: "+44 7700 900124",
                careLevel: .dementia,
                mobilityStatus: .wheelchair,
                dietaryRequirements: "Soft foods, no shellfish",
                medicationRequirements: ["Donepezil 5mg daily", "Paracetamol as needed"]
            ),
            
            Resident(
                firstName: "Edith",
                lastName: "Brown",
                dateOfBirth: calendar.date(byAdding: .year, value: -75, to: today) ?? today,
                roomNumber: "103",
                admissionDate: calendar.date(byAdding: .month, value: -1, to: today) ?? today,
                medicalConditions: ["Heart Disease", "Osteoporosis"],
                allergies: ["Latex"],
                emergencyContact: "Michael Brown",
                emergencyPhone: "+44 7700 900125",
                careLevel: .high,
                mobilityStatus: .independent,
                dietaryRequirements: "Heart-healthy diet",
                medicationRequirements: ["Atorvastatin 20mg daily", "Calcium supplements"]
            ),
            
            Resident(
                firstName: "Harold",
                lastName: "Davis",
                dateOfBirth: calendar.date(byAdding: .year, value: -88, to: today) ?? today,
                roomNumber: "104",
                admissionDate: calendar.date(byAdding: .month, value: -8, to: today) ?? today,
                medicalConditions: ["Parkinson's Disease", "Depression"],
                allergies: ["Aspirin"],
                emergencyContact: "Linda Davis",
                emergencyPhone: "+44 7700 900126",
                careLevel: .high,
                mobilityStatus: .walkingAid,
                dietaryRequirements: "High fiber, easy to swallow",
                medicationRequirements: ["Levodopa 100mg three times daily", "Sertraline 50mg daily"]
            ),
            
            Resident(
                firstName: "Florence",
                lastName: "Miller",
                dateOfBirth: calendar.date(byAdding: .year, value: -91, to: today) ?? today,
                roomNumber: "105",
                admissionDate: calendar.date(byAdding: .month, value: -12, to: today) ?? today,
                medicalConditions: ["Alzheimer's Disease", "Hearing Loss"],
                allergies: ["Nuts"],
                emergencyContact: "Robert Miller",
                emergencyPhone: "+44 7700 900127",
                careLevel: .dementia,
                mobilityStatus: .independent,
                dietaryRequirements: "Nut-free, finger foods",
                medicationRequirements: ["Memantine 10mg daily", "Hearing aid maintenance"]
            ),
            
            Resident(
                firstName: "George",
                lastName: "Wilson",
                dateOfBirth: calendar.date(byAdding: .year, value: -79, to: today) ?? today,
                roomNumber: "106",
                admissionDate: calendar.date(byAdding: .month, value: -2, to: today) ?? today,
                medicalConditions: ["COPD", "Anxiety"],
                allergies: ["Dust mites"],
                emergencyContact: "Patricia Wilson",
                emergencyPhone: "+44 7700 900128",
                careLevel: .standard,
                mobilityStatus: .walkingAid,
                dietaryRequirements: "High protein, small frequent meals",
                medicationRequirements: ["Salbutamol inhaler", "Lorazepam 0.5mg as needed"]
            )
        ]
    }
    
    // MARK: - Sample Family Members Data
    
    func createSampleFamilyMembers(for residents: [Resident]) -> [FamilyMember] {
        var familyMembers: [FamilyMember] = []
        
        for resident in residents {
            switch resident.lastName {
            case "Thompson":
                familyMembers.append(contentsOf: [
                    FamilyMember(
                        firstName: "John",
                        lastName: "Thompson",
                        email: "john.thompson@email.com",
                        phoneNumber: "+44 7700 900123",
                        relationship: "Son",
                        isPrimaryContact: true,
                        residentId: resident.id
                    ),
                    FamilyMember(
                        firstName: "Mary",
                        lastName: "Thompson",
                        email: "mary.thompson@email.com",
                        phoneNumber: "+44 7700 900129",
                        relationship: "Daughter",
                        isPrimaryContact: false,
                        residentId: resident.id
                    )
                ])
                
            case "Williams":
                familyMembers.append(contentsOf: [
                    FamilyMember(
                        firstName: "Sarah",
                        lastName: "Williams",
                        email: "sarah.williams@email.com",
                        phoneNumber: "+44 7700 900124",
                        relationship: "Daughter",
                        isPrimaryContact: true,
                        residentId: resident.id
                    ),
                    FamilyMember(
                        firstName: "David",
                        lastName: "Williams",
                        email: "david.williams@email.com",
                        phoneNumber: "+44 7700 900130",
                        relationship: "Son",
                        isPrimaryContact: false,
                        residentId: resident.id
                    )
                ])
                
            case "Brown":
                familyMembers.append(contentsOf: [
                    FamilyMember(
                        firstName: "Michael",
                        lastName: "Brown",
                        email: "michael.brown@email.com",
                        phoneNumber: "+44 7700 900125",
                        relationship: "Son",
                        isPrimaryContact: true,
                        residentId: resident.id
                    )
                ])
                
            case "Davis":
                familyMembers.append(contentsOf: [
                    FamilyMember(
                        firstName: "Linda",
                        lastName: "Davis",
                        email: "linda.davis@email.com",
                        phoneNumber: "+44 7700 900126",
                        relationship: "Daughter",
                        isPrimaryContact: true,
                        residentId: resident.id
                    ),
                    FamilyMember(
                        firstName: "James",
                        lastName: "Davis",
                        email: "james.davis@email.com",
                        phoneNumber: "+44 7700 900131",
                        relationship: "Son",
                        isPrimaryContact: false,
                        residentId: resident.id
                    )
                ])
                
            case "Miller":
                familyMembers.append(contentsOf: [
                    FamilyMember(
                        firstName: "Robert",
                        lastName: "Miller",
                        email: "robert.miller@email.com",
                        phoneNumber: "+44 7700 900127",
                        relationship: "Son",
                        isPrimaryContact: true,
                        residentId: resident.id
                    ),
                    FamilyMember(
                        firstName: "Jennifer",
                        lastName: "Miller",
                        email: "jennifer.miller@email.com",
                        phoneNumber: "+44 7700 900132",
                        relationship: "Daughter-in-law",
                        isPrimaryContact: false,
                        residentId: resident.id
                    )
                ])
                
            case "Wilson":
                familyMembers.append(contentsOf: [
                    FamilyMember(
                        firstName: "Patricia",
                        lastName: "Wilson",
                        email: "patricia.wilson@email.com",
                        phoneNumber: "+44 7700 900128",
                        relationship: "Daughter",
                        isPrimaryContact: true,
                        residentId: resident.id
                    )
                ])
                
            default:
                break
            }
        }
        
        return familyMembers
    }
    
    // MARK: - Sample Family Messages Data
    
    func createSampleFamilyMessages(for familyMembers: [FamilyMember], residents: [Resident]) -> [FamilyMessage] {
        var messages: [FamilyMessage] = []
        let calendar = Calendar.current
        let today = Date()
        
        for familyMember in familyMembers {
            guard let resident = residents.first(where: { $0.id == familyMember.residentId }) else { continue }
            
            // Add some sample messages
            messages.append(contentsOf: [
                FamilyMessage(
                    familyMemberId: familyMember.id,
                    residentId: resident.id,
                    messageContent: "Hi, just wanted to check how \(resident.firstName) is doing today. Hope they're having a good day!",
                    messageType: .general,
                    isFromFamily: true,
                    senderName: "\(familyMember.firstName) \(familyMember.lastName)",
                    isUrgent: false
                ),
                
                FamilyMessage(
                    familyMemberId: familyMember.id,
                    residentId: resident.id,
                    messageContent: "\(resident.firstName) had a wonderful day today! They participated in the morning exercise class and enjoyed their lunch. Their mood has been very positive.",
                    messageType: .activityUpdate,
                    isFromFamily: false,
                    senderName: "Care Team",
                    isUrgent: false
                ),
                
                FamilyMessage(
                    familyMemberId: familyMember.id,
                    residentId: resident.id,
                    messageContent: "We've scheduled a family meeting for next week to discuss \(resident.firstName)'s care plan. Please let us know your availability.",
                    messageType: .appointment,
                    isFromFamily: false,
                    senderName: "Care Team",
                    isUrgent: false
                )
            ])
        }
        
        return messages
    }
    
    // MARK: - Sample Care Plans Data
    
    func createSampleCarePlans(for residents: [Resident]) -> [CarePlan] {
        var carePlans: [CarePlan] = []
        let calendar = Calendar.current
        let today = Date()
        
        for resident in residents {
            let nextReviewDate = calendar.date(byAdding: .month, value: 3, to: today) ?? today
            
            carePlans.append(CarePlan(
                residentId: resident.id,
                residentName: resident.fullName,
                title: "\(resident.firstName)'s Care Plan",
                careDescription: "Comprehensive care plan for \(resident.fullName) including medical, social, and personal care needs.",
                careGoals: [
                    "Maintain independence where possible",
                    "Ensure medication compliance",
                    "Promote social engagement",
                    "Monitor health conditions regularly"
                ],
                riskAssessments: [
                    RiskAssessment(
                        riskType: .falls,
                        riskLevel: resident.mobilityStatus == .wheelchair ? .low : .medium,
                        description: "Risk assessment for falls based on mobility status",
                        mitigationMeasures: ["Regular mobility assessments", "Environmental safety checks"],
                        assessedBy: "Care Team",
                        nextReviewDate: calendar.date(byAdding: .month, value: 6, to: today) ?? today
                    )
                ],
                medicationRequirements: resident.medicationRequirements.map { medication in
                    MedicationRequirement(
                        medicationName: medication,
                        dosage: "As prescribed",
                        frequency: "Daily",
                        route: .oral,
                        startDate: today,
                        prescribedBy: "Dr. Smith"
                    )
                },
                dietaryRequirements: resident.dietaryRequirements,
                mobilityRequirements: "Support with \(resident.mobilityStatus.rawValue.lowercased())",
                socialNeeds: "Encourage participation in group activities and maintain family connections",
                pronouns: "they/them",
                likesAndPreferences: "Enjoys reading, music, and spending time in the garden",
                encouragementStrategies: "Positive reinforcement and gentle encouragement",
                nextReviewDate: nextReviewDate,
                createdBy: "Care Team"
            ))
        }
        
        return carePlans
    }
    
    // MARK: - Load All Test Data
    
    func loadAllTestData() -> (residents: [Resident], familyMembers: [FamilyMember], familyMessages: [FamilyMessage], carePlans: [CarePlan]) {
        let residents = createSampleResidents()
        let familyMembers = createSampleFamilyMembers(for: residents)
        let familyMessages = createSampleFamilyMessages(for: familyMembers, residents: residents)
        let carePlans = createSampleCarePlans(for: residents)
        
        return (residents, familyMembers, familyMessages, carePlans)
    }
}
