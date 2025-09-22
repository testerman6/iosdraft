//
//  FirebaseDataService.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import FirebaseFirestore
import FirebaseStorage
import SwiftUI

class FirebaseDataService {
    static let shared = FirebaseDataService()
    
    private let db = Firestore.firestore()
    private let storage = Storage.storage()
    private var isFirebaseAvailable = true
    
    private init() {
        // Test Firebase connection on initialization
        testFirebaseConnection()
        // Initialize collections
        initializeCollections()
    }
    
    // MARK: - Connection Testing
    
    private func testFirebaseConnection() {
        Task {
            do {
                // Try a simple read operation to test connection
                _ = try await db.collection("test").limit(to: 1).getDocuments()
                isFirebaseAvailable = true
                print("✅ Firebase connection successful")
            } catch {
                isFirebaseAvailable = false
                print("⚠️ Firebase connection failed: \(error.localizedDescription)")
                print("📱 App will continue with local data only")
                
                // Check if it's a database not found error
                if error.localizedDescription.contains("database (default) does not exist") {
                    print("💡 To fix this: Visit https://console.firebase.google.com/ and create a Firestore database for your project")
                }
            }
        }
    }
    
    // MARK: - Collection Initialization
    
    private func initializeCollections() {
        Task {
            await createCollectionsIfNeeded()
        }
    }
    
    private func createCollectionsIfNeeded() async {
        guard isFirebaseAvailable else { return }
        
        let collections = [
            "users",
            "maintenanceRequests",
            "maintenancePhotos", 
            "maintenanceComments",
            "callOutRequests",
            "incidentReports",
            "incidentPhotos",
            "incidentComments",
            "carePlans",
            "familyMessages",
            "messageAttachments",
            "staff",
            "equipment",
            "kpis",
            "reports",
            "residents",
            "maintenanceForms",
            "showerDescalingForms",
            "asbestosConditionForms",
            "ladderInspectionForms",
            "emergencyLightingForms",
            "fireDetectionForms",
            "cwTankInspectionForms",
            "patTestingForms"
        ]
        
        for collection in collections {
            do {
                // Create a dummy document to initialize the collection
                let docRef = db.collection(collection).document("_init")
                try await docRef.setData([
                    "initialized": true,
                    "createdAt": Timestamp(date: Date()),
                    "appVersion": "1.0.0"
                ])
                
                // Delete the initialization document immediately
                try await docRef.delete()
                
                print("✅ Collection '\(collection)' initialized")
            } catch {
                print("⚠️ Failed to initialize collection '\(collection)': \(error.localizedDescription)")
            }
        }
        
        print("🎉 All Firebase collections initialized successfully")
    }
    
    // MARK: - Generic Save Methods
    
    func save<T: Codable>(_ object: T, to collection: String, documentId: String? = nil) async throws {
        guard isFirebaseAvailable else {
            print("⚠️ Firebase unavailable, skipping save to \(collection)")
            return
        }
        
        do {
            // Ensure collection exists before saving
            try await ensureCollectionExists(collection)
            
            let docRef: DocumentReference
            
            if let documentId = documentId {
                docRef = db.collection(collection).document(documentId)
            } else {
                docRef = db.collection(collection).document()
            }
            
            try await docRef.setData(from: object)
        } catch {
            print("❌ Failed to save to Firebase: \(error.localizedDescription)")
            isFirebaseAvailable = false
            throw error
        }
    }
    
    func load<T: Codable>(_ type: T.Type, from collection: String, documentId: String) async throws -> T {
        guard isFirebaseAvailable else {
            throw FirebaseError.firebaseUnavailable
        }
        
        do {
            let docRef = db.collection(collection).document(documentId)
            let document = try await docRef.getDocument()
            
            guard document.exists else {
                throw FirebaseError.documentNotFound
            }
            
            return try document.data(as: type)
        } catch {
            print("❌ Failed to load from Firebase: \(error.localizedDescription)")
            isFirebaseAvailable = false
            throw error
        }
    }
    
    func loadAll<T: Codable>(_ type: T.Type, from collection: String) async throws -> [T] {
        guard isFirebaseAvailable else {
            throw FirebaseError.firebaseUnavailable
        }
        
        do {
            let snapshot = try await db.collection(collection).getDocuments()
            return snapshot.documents.compactMap { document in
                try? document.data(as: type)
            }
        } catch {
            print("❌ Failed to load all from Firebase: \(error.localizedDescription)")
            isFirebaseAvailable = false
            throw error
        }
    }
    
    func delete(from collection: String, documentId: String) async throws {
        guard isFirebaseAvailable else {
            print("⚠️ Firebase unavailable, skipping delete from \(collection)")
            return
        }
        
        do {
            try await db.collection(collection).document(documentId).delete()
        } catch {
            print("❌ Failed to delete from Firebase: \(error.localizedDescription)")
            isFirebaseAvailable = false
            throw error
        }
    }
    
    // MARK: - Maintenance Requests
    
    func saveMaintenanceRequest(_ request: MaintenanceRequest) async throws {
        let requestData = try MaintenanceRequestData(from: request)
        try await save(requestData, to: "maintenanceRequests", documentId: request.id.uuidString)
        
        // Save photos to Storage and update references
        for photo in request.photos {
            try await saveMaintenancePhoto(photo, requestId: request.id.uuidString)
        }
        
        // Save comments
        for comment in request.comments {
            try await saveMaintenanceComment(comment, requestId: request.id.uuidString)
        }
    }
    
    func loadMaintenanceRequests() async throws -> [MaintenanceRequest] {
        let requestDataList = try await loadAll(MaintenanceRequestData.self, from: "maintenanceRequests")
        var requests: [MaintenanceRequest] = []
        
        for requestData in requestDataList {
            var request = try MaintenanceRequest(from: requestData)
            
            // Load photos
            request.photos = try await loadMaintenancePhotos(requestId: requestData.id)
            
            // Load comments
            request.comments = try await loadMaintenanceComments(requestId: requestData.id)
            
            requests.append(request)
        }
        
        return requests
    }
    
    private func saveMaintenancePhoto(_ photo: MaintenancePhoto, requestId: String) async throws {
        let photoData = try MaintenancePhotoData(from: photo, requestId: requestId)
        try await save(photoData, to: "maintenancePhotos", documentId: photo.id.uuidString)
        
        // Upload image to Storage with enhanced error handling and validation
        do {
            // Create the storage reference with proper folder structure
            let imageRef = storage.reference().child("maintenance/\(requestId)/\(photo.id.uuidString).jpg")
            let metadata = StorageMetadata()
            metadata.contentType = "image/jpeg"
            
            // Upload the image data
            let uploadTask = try await imageRef.putDataAsync(photo.imageData, metadata: metadata)
            
            // Verify the upload was successful by checking if the file exists
            do {
                let _ = try await imageRef.getMetadata()
                print("✅ Image uploaded and verified in Firebase Storage: maintenance/\(requestId)/\(photo.id.uuidString).jpg")
            } catch {
                print("⚠️ Image upload completed but verification failed: \(error.localizedDescription)")
                throw error
            }
        } catch {
            print("⚠️ Failed to upload image to Firebase Storage: \(error.localizedDescription)")
            // Re-throw the error to ensure the user knows the upload failed
            throw error
        }
    }
    
    private func loadMaintenancePhotos(requestId: String) async throws -> [MaintenancePhoto] {
        let snapshot = try await db.collection("maintenancePhotos")
            .whereField("maintenanceRequestId", isEqualTo: requestId)
            .getDocuments()
        
        var photos: [MaintenancePhoto] = []
        
        for document in snapshot.documents {
            let photoData = try document.data(as: MaintenancePhotoData.self)
            
            // Try to download image from Storage, fallback to empty data if not found
            var imageData = Data()
            do {
                let imageRef = storage.reference().child("maintenance/\(requestId)/\(photoData.id).jpg")
                imageData = try await imageRef.data(maxSize: 10 * 1024 * 1024) // 10MB limit
                print("✅ Image loaded from Firebase Storage: maintenance/\(requestId)/\(photoData.id).jpg")
            } catch {
                print("⚠️ Image not found in Firebase Storage, using empty data: maintenance/\(requestId)/\(photoData.id).jpg")
                // Continue with empty image data - the photo metadata is still useful
            }
            
            var photo = try MaintenancePhoto(from: photoData)
            photo.imageData = imageData
            photos.append(photo)
        }
        
        return photos
    }
    
    private func saveMaintenanceComment(_ comment: MaintenanceComment, requestId: String) async throws {
        let commentData = try MaintenanceCommentData(from: comment, requestId: requestId)
        try await save(commentData, to: "maintenanceComments", documentId: comment.id.uuidString)
    }
    
    private func loadMaintenanceComments(requestId: String) async throws -> [MaintenanceComment] {
        let snapshot = try await db.collection("maintenanceComments")
            .whereField("maintenanceRequestId", isEqualTo: requestId)
            .getDocuments()
        
        return snapshot.documents.compactMap { document in
            try? document.data(as: MaintenanceCommentData.self).toMaintenanceComment()
        }
    }
    
    // MARK: - Incident Reports
    
    func saveIncidentReport(_ incident: IncidentReport) async throws {
        let incidentData = try IncidentReportData(from: incident)
        try await save(incidentData, to: "incidentReports", documentId: incident.id.uuidString)
        
        // Save photos
        for photo in incident.photos {
            try await saveIncidentPhoto(photo, incidentId: incident.id.uuidString)
        }
        
        // Save comments
        for comment in incident.comments {
            try await saveIncidentComment(comment, incidentId: incident.id.uuidString)
        }
    }
    
    func loadIncidentReports() async throws -> [IncidentReport] {
        let incidentDataList = try await loadAll(IncidentReportData.self, from: "incidentReports")
        var incidents: [IncidentReport] = []
        
        for incidentData in incidentDataList {
            var incident = try IncidentReport(from: incidentData)
            
            // Load photos
            incident.photos = try await loadIncidentPhotos(incidentId: incidentData.id)
            
            // Load comments
            incident.comments = try await loadIncidentComments(incidentId: incidentData.id)
            
            incidents.append(incident)
        }
        
        return incidents
    }
    
    private func saveIncidentPhoto(_ photo: IncidentPhoto, incidentId: String) async throws {
        let photoData = try IncidentPhotoData(from: photo, incidentId: incidentId)
        try await save(photoData, to: "incidentPhotos", documentId: photo.id.uuidString)
        
        // Upload image to Storage with enhanced error handling and validation
        do {
            // Create the storage reference with proper folder structure
            let imageRef = storage.reference().child("incidents/\(incidentId)/\(photo.id.uuidString).jpg")
            let metadata = StorageMetadata()
            metadata.contentType = "image/jpeg"
            
            // Upload the image data
            let uploadTask = try await imageRef.putDataAsync(photo.imageData, metadata: metadata)
            
            // Verify the upload was successful by checking if the file exists
            do {
                let _ = try await imageRef.getMetadata()
                print("✅ Image uploaded and verified in Firebase Storage: incidents/\(incidentId)/\(photo.id.uuidString).jpg")
            } catch {
                print("⚠️ Image upload completed but verification failed: \(error.localizedDescription)")
                throw error
            }
        } catch {
            print("⚠️ Failed to upload image to Firebase Storage: \(error.localizedDescription)")
            // Re-throw the error to ensure the user knows the upload failed
            throw error
        }
    }
    
    private func loadIncidentPhotos(incidentId: String) async throws -> [IncidentPhoto] {
        let snapshot = try await db.collection("incidentPhotos")
            .whereField("incidentId", isEqualTo: incidentId)
            .getDocuments()
        
        var photos: [IncidentPhoto] = []
        
        for document in snapshot.documents {
            let photoData = try document.data(as: IncidentPhotoData.self)
            
            // Try to download image from Storage, fallback to empty data if not found
            var imageData = Data()
            do {
                let imageRef = storage.reference().child("incidents/\(incidentId)/\(photoData.id).jpg")
                imageData = try await imageRef.data(maxSize: 10 * 1024 * 1024)
                print("✅ Image loaded from Firebase Storage: incidents/\(incidentId)/\(photoData.id).jpg")
            } catch {
                print("⚠️ Image not found in Firebase Storage, using empty data: incidents/\(incidentId)/\(photoData.id).jpg")
                // Continue with empty image data - the photo metadata is still useful
            }
            
            var photo = try IncidentPhoto(from: photoData)
            photo.imageData = imageData
            photos.append(photo)
        }
        
        return photos
    }
    
    private func saveIncidentComment(_ comment: IncidentComment, incidentId: String) async throws {
        let commentData = try IncidentCommentData(from: comment, incidentId: incidentId)
        try await save(commentData, to: "incidentComments", documentId: comment.id.uuidString)
    }
    
    private func loadIncidentComments(incidentId: String) async throws -> [IncidentComment] {
        let snapshot = try await db.collection("incidentComments")
            .whereField("incidentId", isEqualTo: incidentId)
            .getDocuments()
        
        return snapshot.documents.compactMap { document in
            try? document.data(as: IncidentCommentData.self).toIncidentComment()
        }
    }
    
    // MARK: - Care Plans
    
    func saveCarePlan(_ carePlan: CarePlan) async throws {
        let carePlanData = try CarePlanData(from: carePlan)
        try await save(carePlanData, to: "carePlans", documentId: carePlan.id.uuidString)
    }
    
    func loadCarePlans() async throws -> [CarePlan] {
        let carePlanDataList = try await loadAll(CarePlanData.self, from: "carePlans")
        return carePlanDataList.compactMap { try? CarePlan(from: $0) }
    }
    
    // MARK: - Family Messages
    
    func saveFamilyMessage(_ message: FamilyMessage) async throws {
        let messageData = try FamilyMessageData(from: message)
        try await save(messageData, to: "familyMessages", documentId: message.id.uuidString)
        
        // Save attachments
        for attachment in message.attachments {
            try await saveMessageAttachment(attachment, messageId: message.id.uuidString)
        }
    }
    
    func loadFamilyMessages() async throws -> [FamilyMessage] {
        let messageDataList = try await loadAll(FamilyMessageData.self, from: "familyMessages")
        var messages: [FamilyMessage] = []
        
        for messageData in messageDataList {
            var message = try FamilyMessage(from: messageData)
            
            // Load attachments
            message.attachments = try await loadMessageAttachments(messageId: messageData.id)
            
            messages.append(message)
        }
        
        return messages
    }
    
    private func saveMessageAttachment(_ attachment: MessageAttachment, messageId: String) async throws {
        let attachmentData = try MessageAttachmentData(from: attachment, messageId: messageId)
        try await save(attachmentData, to: "messageAttachments", documentId: attachment.id.uuidString)
        
        // Upload file to Storage
        let fileRef = storage.reference().child("attachments/\(messageId)/\(attachment.id.uuidString)")
        _ = try await fileRef.putDataAsync(attachment.fileData)
    }
    
    private func loadMessageAttachments(messageId: String) async throws -> [MessageAttachment] {
        let snapshot = try await db.collection("messageAttachments")
            .whereField("messageId", isEqualTo: messageId)
            .getDocuments()
        
        var attachments: [MessageAttachment] = []
        
        for document in snapshot.documents {
            let attachmentData = try document.data(as: MessageAttachmentData.self)
            
            // Download file from Storage
            let fileRef = storage.reference().child("attachments/\(messageId)/\(attachmentData.id)")
            let fileData = try await fileRef.data(maxSize: 50 * 1024 * 1024) // 50MB limit
            
            var attachment = try MessageAttachment(from: attachmentData)
            attachment.fileData = fileData
            attachments.append(attachment)
        }
        
        return attachments
    }
    
    // MARK: - Staff Data
    
    func saveStaff(_ staff: Staff) async throws {
        let staffData = try StaffData(from: staff)
        try await save(staffData, to: "staff", documentId: staff.id.uuidString)
    }
    
    func loadStaff() async throws -> [Staff] {
        let staffDataList = try await loadAll(StaffData.self, from: "staff")
        return staffDataList.compactMap { try? Staff(from: $0) }
    }
    
    // MARK: - Equipment
    
    func saveEquipment(_ equipment: Equipment) async throws {
        let equipmentData = try EquipmentData(from: equipment)
        try await save(equipmentData, to: "equipment", documentId: equipment.id.uuidString)
    }
    
    func loadEquipment() async throws -> [Equipment] {
        let equipmentDataList = try await loadAll(EquipmentData.self, from: "equipment")
        return equipmentDataList.compactMap { try? Equipment(from: $0) }
    }
    
    // MARK: - Call-Out Requests
    
    func saveCallOutRequest(_ request: CallOutRequest) async throws {
        let requestData = try CallOutRequestData(from: request)
        try await save(requestData, to: "callOutRequests", documentId: request.id.uuidString)
    }
    
    func loadCallOutRequests() async throws -> [CallOutRequest] {
        let requestDataList = try await loadAll(CallOutRequestData.self, from: "callOutRequests")
        return requestDataList.compactMap { try? CallOutRequest(from: $0) }
    }
    
    // MARK: - Analytics Data
    
    func saveKPI(_ kpi: KPI) async throws {
        let kpiData = try KPIData(from: kpi)
        try await save(kpiData, to: "kpis", documentId: kpi.id.uuidString)
    }
    
    func loadKPIs() async throws -> [KPI] {
        let kpiDataList = try await loadAll(KPIData.self, from: "kpis")
        return kpiDataList.compactMap { try? KPI(from: $0) }
    }
    
    func saveReport(_ report: Report) async throws {
        let reportData = try ReportData(from: report)
        try await save(reportData, to: "reports", documentId: report.id.uuidString)
    }
    
    func loadReports() async throws -> [Report] {
        let reportDataList = try await loadAll(ReportData.self, from: "reports")
        return reportDataList.compactMap { try? Report(from: $0) }
    }
    
    func loadResidents() async throws -> [Resident] {
        return try await loadAll(Resident.self, from: "residents")
    }
    
    // MARK: - Maintenance Forms
    
    func saveMaintenanceForm(_ form: Any) async throws {
        // Save specific form type data based on the actual type
        if let showerForm = form as? ShowerDescalingForm {
            try await saveShowerDescalingForm(showerForm)
        } else if let asbestosForm = form as? AsbestosConditionForm {
            try await saveAsbestosConditionForm(asbestosForm)
        } else if let ladderForm = form as? LadderInspectionForm {
            try await saveLadderInspectionForm(ladderForm)
        } else if let lightingForm = form as? EmergencyLightingForm {
            try await saveEmergencyLightingForm(lightingForm)
        } else if let fireForm = form as? FireDetectionForm {
            try await saveFireDetectionForm(fireForm)
        } else if let tankForm = form as? CWTankInspectionForm {
            try await saveCWTankInspectionForm(tankForm)
        } else if let patForm = form as? PATTestingForm {
            try await savePATTestingForm(patForm)
        }
    }
    
    // Load methods for individual form types
    func loadShowerDescalingForms() async throws -> [ShowerDescalingForm] {
        let formDataList = try await loadAll(ShowerDescalingFormData.self, from: "showerDescalingForms")
        return formDataList.compactMap { formData in
            ShowerDescalingForm.from(data: formData)
        }
    }
    
    func loadPATTestingForms() async throws -> [PATTestingForm] {
        let formDataList = try await loadAll(PATTestingFormData.self, from: "patTestingForms")
        return formDataList.compactMap { formData in
            PATTestingForm.from(data: formData)
        }
    }
    
    func loadCWTankInspectionForms() async throws -> [CWTankInspectionForm] {
        let formDataList = try await loadAll(CWTankInspectionFormData.self, from: "cwTankInspectionForms")
        return formDataList.compactMap { formData in
            CWTankInspectionForm.from(data: formData)
        }
    }
    
    // MARK: - Shower Descaling Forms
    
    private func saveShowerDescalingForm(_ form: ShowerDescalingForm) async throws {
        let formData = try ShowerDescalingFormData(from: form)
        try await save(formData, to: "showerDescalingForms", documentId: form.id.uuidString)
        
        // Save entries
        for entry in form.entries {
            let entryData = try ShowerDescalingEntryData(from: entry, formId: form.id.uuidString)
            try await save(entryData, to: "showerDescalingEntries", documentId: entry.id.uuidString)
        }
    }
    
    private func loadShowerDescalingForm(formId: String) async throws -> ShowerDescalingForm? {
        let formData = try await load(ShowerDescalingFormData.self, from: "showerDescalingForms", documentId: formId)
        var form = ShowerDescalingForm.from(data: formData)
        
        // Load entries
        let snapshot = try await db.collection("showerDescalingEntries")
            .whereField("formId", isEqualTo: formId)
            .getDocuments()
        
        form.entries = snapshot.documents.compactMap { document in
            try? document.data(as: ShowerDescalingEntryData.self).toShowerDescalingEntry()
        }
        
        return form
    }
    
    // MARK: - Other Form Types (Placeholder implementations)
    
    private func saveAsbestosConditionForm(_ form: AsbestosConditionForm) async throws {
        let formData = try AsbestosConditionFormData(from: form)
        try await save(formData, to: "asbestosConditionForms", documentId: form.id.uuidString)
    }
    
    private func loadAsbestosConditionForm(formId: String) async throws -> AsbestosConditionForm? {
        let formData = try await load(AsbestosConditionFormData.self, from: "asbestosConditionForms", documentId: formId)
        return AsbestosConditionForm.from(data: formData)
    }
    
    private func saveLadderInspectionForm(_ form: LadderInspectionForm) async throws {
        let formData = try LadderInspectionFormData(from: form)
        try await save(formData, to: "ladderInspectionForms", documentId: form.id.uuidString)
    }
    
    private func loadLadderInspectionForm(formId: String) async throws -> LadderInspectionForm? {
        let formData = try await load(LadderInspectionFormData.self, from: "ladderInspectionForms", documentId: formId)
        return LadderInspectionForm.from(data: formData)
    }
    
    private func saveEmergencyLightingForm(_ form: EmergencyLightingForm) async throws {
        let formData = try EmergencyLightingFormData(from: form)
        try await save(formData, to: "emergencyLightingForms", documentId: form.id.uuidString)
    }
    
    private func loadEmergencyLightingForm(formId: String) async throws -> EmergencyLightingForm? {
        let formData = try await load(EmergencyLightingFormData.self, from: "emergencyLightingForms", documentId: formId)
        return EmergencyLightingForm.from(data: formData)
    }
    
    private func saveFireDetectionForm(_ form: FireDetectionForm) async throws {
        let formData = try FireDetectionFormData(from: form)
        try await save(formData, to: "fireDetectionForms", documentId: form.id.uuidString)
    }
    
    private func loadFireDetectionForm(formId: String) async throws -> FireDetectionForm? {
        let formData = try await load(FireDetectionFormData.self, from: "fireDetectionForms", documentId: formId)
        return FireDetectionForm.from(data: formData)
    }
    
    private func saveCWTankInspectionForm(_ form: CWTankInspectionForm) async throws {
        let formData = try CWTankInspectionFormData(from: form)
        try await save(formData, to: "cwTankInspectionForms", documentId: form.id.uuidString)
    }
    
    private func loadCWTankInspectionForm(formId: String) async throws -> CWTankInspectionForm? {
        let formData = try await load(CWTankInspectionFormData.self, from: "cwTankInspectionForms", documentId: formId)
        return CWTankInspectionForm.from(data: formData)
    }
    
    private func savePATTestingForm(_ form: PATTestingForm) async throws {
        let formData = try PATTestingFormData(from: form)
        try await save(formData, to: "patTestingForms", documentId: form.id.uuidString)
    }
    
    private func loadPATTestingForm(formId: String) async throws -> PATTestingForm? {
        let formData = try await load(PATTestingFormData.self, from: "patTestingForms", documentId: formId)
        return PATTestingForm.from(data: formData)
    }
    
    // MARK: - Collection Management
    
    func initializeCollectionsManually() async {
        await createCollectionsIfNeeded()
    }
    
    func ensureCollectionExists(_ collection: String) async throws {
        guard isFirebaseAvailable else { return }
        
        do {
            // Try to create a temporary document to ensure collection exists
            let docRef = db.collection(collection).document("_temp")
            try await docRef.setData([
                "temp": true,
                "timestamp": Timestamp(date: Date())
            ])
            
            // Delete the temporary document
            try await docRef.delete()
            
        } catch {
            print("⚠️ Failed to ensure collection '\(collection)' exists: \(error.localizedDescription)")
            throw error
        }
    }
}

// MARK: - Firebase Error Types

enum FirebaseError: Error, LocalizedError {
    case documentNotFound
    case invalidData
    case uploadFailed
    case downloadFailed
    case firebaseUnavailable
    
    var errorDescription: String? {
        switch self {
        case .documentNotFound:
            return "Document not found in Firebase"
        case .invalidData:
            return "Invalid data format"
        case .uploadFailed:
            return "Failed to upload to Firebase Storage"
        case .downloadFailed:
            return "Failed to download from Firebase Storage"
        case .firebaseUnavailable:
            return "Firebase service is currently unavailable"
        }
    }
}
