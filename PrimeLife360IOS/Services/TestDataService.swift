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
                dietaryRequirements: "Soft diet, thickened liquids",
                medicationRequirements: ["Donepezil 5mg daily", "Paracetamol 500mg as needed"]
            ),
            
            Resident(
                firstName: "Edith",
                lastName: "Brown",
                dateOfBirth: calendar.date(byAdding: .year, value: -85, to: today) ?? today,
                roomNumber: "103",
                admissionDate: calendar.date(byAdding: .month, value: -8, to: today) ?? today,
                medicalConditions: ["Heart Disease", "Osteoporosis"],
                allergies: ["Latex"],
                emergencyContact: "Michael Brown",
                emergencyPhone: "+44 7700 900125",
                careLevel: .high,
                mobilityStatus: .walkingAid,
                dietaryRequirements: "Heart healthy diet, calcium rich",
                medicationRequirements: ["Atorvastatin 20mg daily", "Calcium 600mg daily"]
            ),
            
            Resident(
                firstName: "Harold",
                lastName: "Davis",
                dateOfBirth: calendar.date(byAdding: .year, value: -79, to: today) ?? today,
                roomNumber: "104",
                admissionDate: calendar.date(byAdding: .month, value: -2, to: today) ?? today,
                medicalConditions: ["COPD", "Depression"],
                allergies: ["Aspirin"],
                emergencyContact: "Linda Davis",
                emergencyPhone: "+44 7700 900126",
                careLevel: .standard,
                mobilityStatus: .independent,
                dietaryRequirements: "High protein, small frequent meals",
                medicationRequirements: ["Salbutamol inhaler", "Sertraline 50mg daily"]
            ),
            
            Resident(
                firstName: "Florence",
                lastName: "Miller",
                dateOfBirth: calendar.date(byAdding: .year, value: -91, to: today) ?? today,
                roomNumber: "105",
                admissionDate: calendar.date(byAdding: .month, value: -12, to: today) ?? today,
                medicalConditions: ["Alzheimer's", "Parkinson's"],
                allergies: ["Nuts"],
                emergencyContact: "Robert Miller",
                emergencyPhone: "+44 7700 900127",
                careLevel: .dementia,
                mobilityStatus: .wheelchair,
                dietaryRequirements: "Pureed diet, finger foods",
                medicationRequirements: ["Memantine 10mg daily", "Levodopa 100mg three times daily"]
            ),
            
            Resident(
                firstName: "George",
                lastName: "Wilson",
                dateOfBirth: calendar.date(byAdding: .year, value: -76, to: today) ?? today,
                roomNumber: "106",
                admissionDate: calendar.date(byAdding: .month, value: -1, to: today) ?? today,
                medicalConditions: ["Stroke", "Hypertension"],
                allergies: ["Iodine"],
                emergencyContact: "Patricia Wilson",
                emergencyPhone: "+44 7700 900128",
                careLevel: .high,
                mobilityStatus: .walkingAid,
                dietaryRequirements: "Low sodium, texture modified",
                medicationRequirements: ["Warfarin 3mg daily", "Amlodipine 5mg daily"]
            ),
            
            Resident(
                firstName: "Dorothy",
                lastName: "Taylor",
                dateOfBirth: calendar.date(byAdding: .year, value: -88, to: today) ?? today,
                roomNumber: "107",
                admissionDate: calendar.date(byAdding: .month, value: -4, to: today) ?? today,
                medicalConditions: ["Dementia", "UTI"],
                allergies: ["Sulfa"],
                emergencyContact: "David Taylor",
                emergencyPhone: "+44 7700 900129",
                careLevel: .dementia,
                mobilityStatus: .walkingAid,
                dietaryRequirements: "Regular diet, increased fluids",
                medicationRequirements: ["Rivastigmine 4.5mg twice daily", "Trimethoprim 200mg twice daily"]
            ),
            
            Resident(
                firstName: "Stanley",
                lastName: "Anderson",
                dateOfBirth: calendar.date(byAdding: .year, value: -83, to: today) ?? today,
                roomNumber: "108",
                admissionDate: calendar.date(byAdding: .month, value: -7, to: today) ?? today,
                medicalConditions: ["Heart Failure", "Diabetes"],
                allergies: ["Penicillin"],
                emergencyContact: "Susan Anderson",
                emergencyPhone: "+44 7700 900130",
                careLevel: .high,
                mobilityStatus: .wheelchair,
                dietaryRequirements: "Low sodium, diabetic diet",
                medicationRequirements: ["Furosemide 40mg daily", "Insulin glargine 20 units daily"]
            ),
            
            Resident(
                firstName: "Gladys",
                lastName: "Thomas",
                dateOfBirth: calendar.date(byAdding: .year, value: -86, to: today) ?? today,
                roomNumber: "109",
                admissionDate: calendar.date(byAdding: .month, value: -5, to: today) ?? today,
                medicalConditions: ["Dementia", "Anxiety"],
                allergies: ["Codeine"],
                emergencyContact: "Peter Thomas",
                emergencyPhone: "+44 7700 900131",
                careLevel: .dementia,
                mobilityStatus: .independent,
                dietaryRequirements: "Regular diet, comfort foods",
                medicationRequirements: ["Galantamine 8mg twice daily", "Lorazepam 0.5mg as needed"]
            ),
            
            Resident(
                firstName: "Cyril",
                lastName: "Jackson",
                dateOfBirth: calendar.date(byAdding: .year, value: -80, to: today) ?? today,
                roomNumber: "110",
                admissionDate: calendar.date(byAdding: .month, value: -9, to: today) ?? today,
                medicalConditions: ["COPD", "Depression"],
                allergies: ["Aspirin"],
                emergencyContact: "Margaret Jackson",
                emergencyPhone: "+44 7700 900132",
                careLevel: .standard,
                mobilityStatus: .walkingAid,
                dietaryRequirements: "High protein, small frequent meals",
                medicationRequirements: ["Salbutamol inhaler", "Lorazepam 0.5mg as needed"]
            )
        ]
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
    
    func loadAllTestData() -> (residents: [Resident], carePlans: [CarePlan]) {
        let residents = createSampleResidents()
        let carePlans = createSampleCarePlans(for: residents)
        
        return (residents, carePlans)
    }
}