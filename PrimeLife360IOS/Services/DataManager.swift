//
//  DataManager.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    private let firebaseService = FirebaseDataService.shared
    private var modelContext: ModelContext?
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private init() {}
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - Firebase Initialization
    
    func initializeFirebaseCollections() async {
        await firebaseService.initializeCollectionsManually()
    }
    
    // MARK: - Maintenance Requests
    
    func saveMaintenanceRequest(_ request: MaintenanceRequest) async {
        isLoading = true
        errorMessage = nil
        
        // Always save to local SwiftData first for offline resilience
        do {
            if let context = modelContext {
                context.insert(request)
                try context.save()
                print("✅ Maintenance request saved locally")
            }
        } catch {
            errorMessage = "Failed to save maintenance request locally: \(error.localizedDescription)"
            isLoading = false
            return
        }
        
        // Then attempt to sync with Firebase
        do {
            try await firebaseService.saveMaintenanceRequest(request)
            print("✅ Maintenance request and photos synced to Firebase")
        } catch {
            print("⚠️ Firebase sync failed: \(error.localizedDescription)")
            // Don't set error message for Firebase failures - local save succeeded
            // The request is saved locally and can be synced later
        }
        
        isLoading = false
    }
    
    func loadMaintenanceRequests() async -> [MaintenanceRequest] {
        isLoading = true
        errorMessage = nil
        
        do {
            // Try to load from Firebase
            let requests = try await firebaseService.loadMaintenanceRequests()
            
            // Update local SwiftData with proper context management
            if let context = modelContext {
                // Clear existing data
                let descriptor = FetchDescriptor<MaintenanceRequest>()
                let existingRequests = try context.fetch(descriptor)
                for request in existingRequests {
                    context.delete(request)
                }
                
                // Create new objects in the current context to avoid detachment issues
                for firebaseRequest in requests {
                    let newRequest = MaintenanceRequest(
                        title: firebaseRequest.title,
                        description: firebaseRequest.requestDescription,
                        location: firebaseRequest.location,
                        roomNumber: firebaseRequest.roomNumber,
                        careHome: firebaseRequest.careHome,
                        category: firebaseRequest.category,
                        priority: firebaseRequest.priority,
                        reportedBy: firebaseRequest.reportedBy,
                        assignedTo: firebaseRequest.assignedTo
                    )
                    // Set additional properties that aren't in the constructor
                    newRequest.id = firebaseRequest.id
                    newRequest.status = firebaseRequest.status
                    newRequest.createdAt = firebaseRequest.createdAt
                    newRequest.updatedAt = firebaseRequest.updatedAt
                    newRequest.completedAt = firebaseRequest.completedAt
                    newRequest.isDeleted = firebaseRequest.isDeleted
                    context.insert(newRequest)
                }
                
                try context.save()
            }
            
            print("✅ Maintenance requests loaded from Firebase")
            return requests
            
        } catch {
            print("⚠️ Firebase load failed, using local data: \(error.localizedDescription)")
            
            // Fallback to local data
            if let context = modelContext {
                let descriptor = FetchDescriptor<MaintenanceRequest>()
                let localRequests = (try? context.fetch(descriptor)) ?? []
                print("📱 Loaded \(localRequests.count) maintenance requests from local storage")
                return localRequests
            }
            
            return []
        }
        
        isLoading = false
    }
    
    // MARK: - Incident Reports
    
    func saveIncidentReport(_ incident: IncidentReport) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Save to Firebase
            try await firebaseService.saveIncidentReport(incident)
            
            // Save to local SwiftData
            if let context = modelContext {
                context.insert(incident)
                try context.save()
            }
            
        } catch {
            errorMessage = "Failed to save incident report: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadIncidentReports() async -> [IncidentReport] {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load from Firebase
            let incidents = try await firebaseService.loadIncidentReports()
            
            // Update local SwiftData
            if let context = modelContext {
                // Clear existing data
                let descriptor = FetchDescriptor<IncidentReport>()
                let existingIncidents = try context.fetch(descriptor)
                for incident in existingIncidents {
                    context.delete(incident)
                }
                
                // Insert new data
                for incident in incidents {
                    context.insert(incident)
                }
                
                try context.save()
            }
            
            return incidents
            
        } catch {
            errorMessage = "Failed to load incident reports: \(error.localizedDescription)"
            
            // Fallback to local data
            if let context = modelContext {
                let descriptor = FetchDescriptor<IncidentReport>()
                return (try? context.fetch(descriptor)) ?? []
            }
            
            return []
        }
        
        isLoading = false
    }
    
    // MARK: - Care Plans
    
    func saveCarePlan(_ carePlan: CarePlan) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Save to Firebase
            try await firebaseService.saveCarePlan(carePlan)
            
            // Save to local SwiftData
            if let context = modelContext {
                context.insert(carePlan)
                try context.save()
            }
            
        } catch {
            errorMessage = "Failed to save care plan: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadCarePlans() async -> [CarePlan] {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load from Firebase
            let carePlans = try await firebaseService.loadCarePlans()
            
            // Update local SwiftData
            if let context = modelContext {
                // Clear existing data
                let descriptor = FetchDescriptor<CarePlan>()
                let existingCarePlans = try context.fetch(descriptor)
                for carePlan in existingCarePlans {
                    context.delete(carePlan)
                }
                
                // Insert new data
                for carePlan in carePlans {
                    context.insert(carePlan)
                }
                
                try context.save()
            }
            
            return carePlans
            
        } catch {
            errorMessage = "Failed to load care plans: \(error.localizedDescription)"
            
            // Fallback to local data
            if let context = modelContext {
                let descriptor = FetchDescriptor<CarePlan>()
                return (try? context.fetch(descriptor)) ?? []
            }
            
            return []
        }
        
        isLoading = false
    }
    
    
    // MARK: - Equipment
    
    func saveEquipment(_ equipment: Equipment) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Save to Firebase
            try await firebaseService.saveEquipment(equipment)
            
            // Save to local SwiftData
            if let context = modelContext {
                context.insert(equipment)
                try context.save()
            }
            
        } catch {
            errorMessage = "Failed to save equipment: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadEquipment() async -> [Equipment] {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load from Firebase
            let equipment = try await firebaseService.loadEquipment()
            
            // Update local SwiftData
            if let context = modelContext {
                // Clear existing data
                let descriptor = FetchDescriptor<Equipment>()
                let existingEquipment = try context.fetch(descriptor)
                for item in existingEquipment {
                    context.delete(item)
                }
                
                // Insert new data
                for item in equipment {
                    context.insert(item)
                }
                
                try context.save()
            }
            
            return equipment
            
        } catch {
            errorMessage = "Failed to load equipment: \(error.localizedDescription)"
            
            // Fallback to local data
            if let context = modelContext {
                let descriptor = FetchDescriptor<Equipment>()
                return (try? context.fetch(descriptor)) ?? []
            }
            
            return []
        }
        
        isLoading = false
    }
    
    // MARK: - Call-Out Requests
    
    func saveCallOutRequest(_ request: CallOutRequest) async {
        isLoading = true
        errorMessage = nil
        
        // Note: Firebase save for call-out requests is temporarily disabled
        
        // Always save to local SwiftData
        do {
            if let context = modelContext {
                context.insert(request)
                try context.save()
                print("✅ Call-out request saved locally")
            }
        } catch {
            errorMessage = "Failed to save call-out request locally: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadCallOutRequests() async -> [CallOutRequest] {
        isLoading = true
        errorMessage = nil
        
        // Note: Firebase load for call-out requests is temporarily disabled
        // Load from local SwiftData only
        do {
            if let context = modelContext {
                let descriptor = FetchDescriptor<CallOutRequest>()
                let localRequests = try context.fetch(descriptor)
                print("📱 Loaded \(localRequests.count) call-out requests from local storage")
                return localRequests
            }
            return []
        } catch {
            errorMessage = "Failed to load call-out requests: \(error.localizedDescription)"
            return []
        }
        
        isLoading = false
    }
    
    // MARK: - Analytics Data
    
    func saveKPI(_ kpi: KPI) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Save to Firebase
            try await firebaseService.saveKPI(kpi)
            
            // Save to local SwiftData
            if let context = modelContext {
                context.insert(kpi)
                try context.save()
            }
            
        } catch {
            errorMessage = "Failed to save KPI: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadKPIs() async -> [KPI] {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load from Firebase
            let kpis = try await firebaseService.loadKPIs()
            
            // Update local SwiftData
            if let context = modelContext {
                // Clear existing data
                let descriptor = FetchDescriptor<KPI>()
                let existingKPIs = try context.fetch(descriptor)
                for kpi in existingKPIs {
                    context.delete(kpi)
                }
                
                // Insert new data
                for kpi in kpis {
                    context.insert(kpi)
                }
                
                try context.save()
            }
            
            return kpis
            
        } catch {
            errorMessage = "Failed to load KPIs: \(error.localizedDescription)"
            
            // Fallback to local data
            if let context = modelContext {
                let descriptor = FetchDescriptor<KPI>()
                return (try? context.fetch(descriptor)) ?? []
            }
            
            return []
        }
        
        isLoading = false
    }
    
    func saveReport(_ report: Report) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Save to Firebase
            try await firebaseService.saveReport(report)
            
            // Save to local SwiftData
            if let context = modelContext {
                context.insert(report)
                try context.save()
            }
            
        } catch {
            errorMessage = "Failed to save report: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadReports() async -> [Report] {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load from Firebase
            let reports = try await firebaseService.loadReports()
            
            // Update local SwiftData
            if let context = modelContext {
                // Clear existing data
                let descriptor = FetchDescriptor<Report>()
                let existingReports = try context.fetch(descriptor)
                for report in existingReports {
                    context.delete(report)
                }
                
                // Insert new data
                for report in reports {
                    context.insert(report)
                }
                
                try context.save()
            }
            
            return reports
            
        } catch {
            errorMessage = "Failed to load reports: \(error.localizedDescription)"
            
            // Fallback to local data
            if let context = modelContext {
                let descriptor = FetchDescriptor<Report>()
                return (try? context.fetch(descriptor)) ?? []
            }
            
            return []
        }
        
        isLoading = false
    }
    
    // MARK: - Residents
    
    func loadResidents() async -> [Resident] {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load from Firebase
            let residents = try await firebaseService.loadResidents()
            
            // Update local SwiftData
            if let context = modelContext {
                // Clear existing data
                let descriptor = FetchDescriptor<Resident>()
                let existingResidents = try context.fetch(descriptor)
                for resident in existingResidents {
                    context.delete(resident)
                }
                
                // Insert new data
                for resident in residents {
                    context.insert(resident)
                }
                
                try context.save()
            }
            
            return residents
            
        } catch {
            errorMessage = "Failed to load residents: \(error.localizedDescription)"
            
            // Fallback to local data
            if let context = modelContext {
                let descriptor = FetchDescriptor<Resident>()
                return (try? context.fetch(descriptor)) ?? []
            }
            
            return []
        }
        
        isLoading = false
    }
    
    // MARK: - Sync All Data
    
    func syncAllData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load all data types from Firebase
            async let maintenanceRequests = loadMaintenanceRequests()
            async let incidentReports = loadIncidentReports()
            async let carePlans = loadCarePlans()
            async let equipment = loadEquipment()
            async let kpis = loadKPIs()
            async let reports = loadReports()
            async let residents = loadResidents()
            
            // Wait for all to complete
            _ = await (maintenanceRequests, incidentReports, carePlans, equipment, kpis, reports, residents)
            
        } catch {
            errorMessage = "Failed to sync data: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
