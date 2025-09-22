//
//  PrimeLife360IOSApp.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import UserNotifications
import FirebaseCore
import FirebaseMessaging

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        do {
            FirebaseApp.configure()
            print("✅ Firebase configured successfully")
        } catch {
            print("⚠️ Firebase configuration failed: \(error.localizedDescription)")
            print("📱 App will continue with local data only")
        }
        return true
    }
    
    // Handle APNS token registration
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("✅ APNS token received")
        Messaging.messaging().apnsToken = deviceToken
        
        // Retry FCM token setup now that APNS token is available
        Task {
            await AuthenticationService.shared.retryFCMTokenSetup()
        }
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("❌ Failed to register for remote notifications: \(error.localizedDescription)")
    }
}

@main
struct PrimeLife360IOSApp: App {
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var dataManager = DataManager.shared
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
            Resident.self,
            UserProfile.self,
            AppNotification.self,
            MaintenanceRequest.self,
            MaintenancePhoto.self,
            MaintenanceComment.self,
            MaintenanceAuditLog.self,
            Equipment.self,
            PreventiveEquipment.self,
            MaintenanceHistory.self,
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
            FamilyMember.self,
            FamilyMessage.self,
            MessageAttachment.self,
            FamilyNotification.self,
            CareActivity.self,
            CareActivityPhoto.self,
            VirtualVisit.self,
            FamilyEvent.self,
            EventPhoto.self,
            FamilyFeedback.self,
            Staff.self,
            Shift.self,
            Schedule.self,
            StaffQualification.self,
            StaffSkill.self,
            TrainingRecord.self,
            StaffPerformance.self,
            PerformanceGoal.self,
            StaffCommunication.self,
            CommunicationAttachment.self,
            StaffAvailability.self,
            MaintenanceRecord.self,
            ServiceSchedule.self,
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
            DashboardWidget.self,
            CallOutRequest.self,
            CallOutNote.self,
            CallOutTrackingUpdate.self,
            CallOutLocation.self,
            MaintenancePerson.self,
            OnCallSchedule.self,
                ShowerDescalingForm.self,
                ShowerDescalingEntry.self,
                AsbestosConditionForm.self,
                AsbestosConditionEntry.self,
                LadderInspectionForm.self,
                LadderCheck.self,
                EmergencyLightingForm.self,
                EmergencyLightingEntry.self,
                FireDetectionForm.self,
                FireInspectionItem.self,
                FireTestItem.self,
                FireZoneTest.self,
                CWTankInspectionForm.self,
                PATTestingForm.self,
                PATTestingEntry.self
        ])
        
        // Ensure Application Support directory exists
        let fileManager = FileManager.default
        let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        
        do {
            try fileManager.createDirectory(at: appSupportURL, withIntermediateDirectories: true, attributes: nil)
            print("✅ Application Support directory created/verified")
        } catch {
            print("⚠️ Failed to create Application Support directory: \(error)")
        }
        
        let modelConfiguration = ModelConfiguration(
            schema: schema, 
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .none
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            // If migration fails, delete the existing store and create a fresh one
            print("Migration failed, deleting existing store and creating fresh one: \(error)")
            
            // Delete the existing store file
            let storeURL = modelConfiguration.url
            try? FileManager.default.removeItem(at: storeURL)
            
            // Create a fresh configuration
            let freshConfiguration = ModelConfiguration(
                schema: schema, 
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .none
            )
            
            do {
                return try ModelContainer(for: schema, configurations: [freshConfiguration])
            } catch {
                fatalError("Could not create ModelContainer even with fresh store: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            AuthenticationWrapper()
                .onAppear {
                    setupNotifications()
                    setupDataManager()
                }
        }
        .modelContainer(sharedModelContainer)
    }
    
    private func setupNotifications() {
        // Set up notification delegate
        UNUserNotificationCenter.current().delegate = NotificationDelegate()
        
        // Set up notification categories
        NotificationService.shared.setupNotificationCategories()
        
        // Set up call-out notification categories
        OnCallService.shared.setupCallOutNotificationCategories()
        
        // Request notification permission
        NotificationService.shared.requestPermission()
        OnCallService.shared.requestNotificationPermission()
        
        // Register for remote notifications to get APNS token
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
    
    private func setupDataManager() {
        // Set up the data manager with the model context
        if let context = sharedModelContainer.mainContext as? ModelContext {
            dataManager.setModelContext(context)
        }
        
        // Initialize Firebase collections first
        Task {
            await dataManager.initializeFirebaseCollections()
        }
        
        // Load test data if no residents exist
        loadTestDataIfNeeded()
        
        // Sync all data from Firebase on app launch (with error handling)
        Task {
            do {
                await dataManager.syncAllData()
            } catch {
                print("⚠️ Data sync failed: \(error.localizedDescription)")
                print("📱 App will continue with local data")
            }
        }
    }
    
    private func loadTestDataIfNeeded() {
        let context = sharedModelContainer.mainContext
        
        // Check if we already have residents
        let descriptor = FetchDescriptor<Resident>()
        let existingResidents = (try? context.fetch(descriptor)) ?? []
        
        // Only load test data if no residents exist
        if existingResidents.isEmpty {
            let testData = TestDataService.shared.loadAllTestData()
            
            // Insert residents
            for resident in testData.residents {
                context.insert(resident)
            }
            
            // Insert family members
            for familyMember in testData.familyMembers {
                context.insert(familyMember)
            }
            
            // Insert family messages
            for message in testData.familyMessages {
                context.insert(message)
            }
            
            // Insert care plans
            for carePlan in testData.carePlans {
                context.insert(carePlan)
            }
            
            // Save the context
            do {
                try context.save()
                print("✅ Test data loaded successfully!")
            } catch {
                print("❌ Failed to save test data: \(error)")
            }
        }
        
        // Initialize on-call schedule
        OnCallService.shared.initializeOnCallSchedule(context: context)
    }
}
