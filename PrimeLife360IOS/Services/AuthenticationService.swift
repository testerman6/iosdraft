//
//  AuthenticationService.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore
import FirebaseMessaging
import SwiftUI

@MainActor
class AuthenticationService: ObservableObject {
    static let shared = AuthenticationService()
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var userProfile: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private var userProfileListener: ListenerRegistration?
    
    private init() {
        // Listen for authentication state changes
        auth.addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user
                self?.isAuthenticated = user != nil
                
                if let user = user {
                    await self?.setupUserProfileListener(userId: user.uid)
                    await self?.setupFCMToken(for: user.uid)
                    
                    // Check for pending notifications if this is b@b.com
                    if let email = user.email, email.lowercased() == "b@b.com" {
                        await NotificationService.shared.checkForPendingNotifications()
                    }
                } else {
                    self?.removeUserProfileListener()
                    self?.userProfile = nil
                }
            }
        }
    }
    
    deinit {
        // Clean up the listener when the service is deallocated
        userProfileListener?.remove()
        userProfileListener = nil
    }
    
    // MARK: - Sign Up
    func signUp(email: String, password: String, firstName: String, lastName: String, role: UserRole, careHomeId: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await auth.createUser(withEmail: email, password: password)
            let user = result.user
            
            // Create user profile in Firestore
            let userProfile = UserProfile(
                firstName: firstName,
                lastName: lastName,
                email: email,
                phoneNumber: "",
                role: role,
                department: "",
                employeeId: "",
                hireDate: Date(),
                careHomeId: careHomeId
            )
            
            // Special handling for b@b.com - auto-approve as admin
            if email.lowercased() == "b@b.com" {
                userProfile.role = .admin
                userProfile.department = "Administration"
                userProfile.employeeId = "ADMIN-\(Int.random(in: 1000...9999))"
                userProfile.verificationStatus = .approved
                userProfile.familyApprovalStatus = .notRequired
                print("✅ Special admin account created for b@b.com")
            } else {
                // Set family approval status based on role
                let familyApprovalStatus: FamilyApprovalStatus = role == .family ? .pending : .notRequired
                userProfile.familyApprovalStatus = familyApprovalStatus
            }
            
            // Store Firebase UID for later document operations
            userProfile.firebaseUID = user.uid
            
            // Save to Firestore
            try await db.collection("users").document(user.uid).setData([
                "id": userProfile.id.uuidString,
                "firebaseUID": user.uid,
                "firstName": userProfile.firstName,
                "lastName": userProfile.lastName,
                "email": userProfile.email,
                "phoneNumber": userProfile.phoneNumber,
                "role": userProfile.role.rawValue,
                "department": userProfile.department,
                "employeeId": userProfile.employeeId,
                "hireDate": userProfile.hireDate,
                "isActive": userProfile.isActive,
                "createdAt": userProfile.createdAt,
                "updatedAt": userProfile.updatedAt,
                "careHomeId": userProfile.careHomeId,
                "verificationStatus": userProfile.verificationStatus.rawValue,
                "familyApprovalStatus": userProfile.familyApprovalStatus?.rawValue,
                "approvedBy": userProfile.approvedBy,
                "approvedAt": userProfile.approvedAt
            ])
            
            self.userProfile = userProfile
            print("✅ User signed up successfully: \(email)")
            
            // Send push notification to admins for new account request (except for b@b.com)
            if email.lowercased() != "b@b.com" {
                Task {
                    await NotificationService.shared.sendNewAccountNotification(userProfile: userProfile)
                }
            } else {
                // For b@b.com, process any pending notifications that were sent before it existed
                Task {
                    await NotificationService.shared.processPendingNotificationsForSpecialAdmin(userId: user.uid)
                }
            }
            
            // Ensure authentication state is updated
            self.isAuthenticated = true
            
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Sign up failed: \(error.localizedDescription)")
            throw error
        }
        
        isLoading = false
    }
    
    // MARK: - Sign In
    func signIn(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await auth.signIn(withEmail: email, password: password)
            print("✅ User signed in successfully: \(email)")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Sign in failed: \(error.localizedDescription)")
            throw error
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Out
    func signOut() async throws {
        do {
            // Remove the real-time listener before signing out
            removeUserProfileListener()
            
            try auth.signOut()
            currentUser = nil
            userProfile = nil
            isAuthenticated = false
            print("✅ User signed out successfully")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Sign out failed: \(error.localizedDescription)")
            throw error
        }
    }
    
    // MARK: - Real-time User Profile Listener
    private func setupUserProfileListener(userId: String) async {
        // Remove existing listener if any
        removeUserProfileListener()
        
        // Set up real-time listener for user profile changes
        userProfileListener = db.collection("users").document(userId).addSnapshotListener { [weak self] documentSnapshot, error in
            Task { @MainActor in
                if let error = error {
                    print("❌ User profile listener error: \(error.localizedDescription)")
                    return
                }
                
                guard let document = documentSnapshot, document.exists else {
                    print("⚠️ User profile document not found")
                    return
                }
                
                guard let data = document.data() else {
                    print("⚠️ User profile document has no data")
                    return
                }
                
                // Create user profile from document data
                let userProfile = UserProfile(
                    firstName: data["firstName"] as? String ?? "",
                    lastName: data["lastName"] as? String ?? "",
                    email: data["email"] as? String ?? "",
                    phoneNumber: data["phoneNumber"] as? String ?? "",
                    role: UserRole(rawValue: data["role"] as? String ?? "carer") ?? .carer,
                    department: data["department"] as? String ?? "",
                    employeeId: data["employeeId"] as? String ?? "",
                    hireDate: (data["hireDate"] as? Timestamp)?.dateValue() ?? Date(),
                    careHomeId: data["careHomeId"] as? String ?? ""
                )
                
                // Update the profile with stored data
                userProfile.id = UUID(uuidString: data["id"] as? String ?? "") ?? UUID()
                userProfile.firebaseUID = data["firebaseUID"] as? String
                userProfile.isActive = data["isActive"] as? Bool ?? true
                userProfile.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
                userProfile.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
                userProfile.verificationStatus = UserVerificationStatus(rawValue: data["verificationStatus"] as? String ?? "pending") ?? .pending
                userProfile.familyApprovalStatus = FamilyApprovalStatus(rawValue: data["familyApprovalStatus"] as? String ?? "notRequired")
                userProfile.approvedBy = data["approvedBy"] as? String
                userProfile.approvedAt = (data["approvedAt"] as? Timestamp)?.dateValue()
                
                // Check if this is a status change
                let previousStatus = self?.userProfile?.verificationStatus
                let previousFamilyStatus = self?.userProfile?.familyApprovalStatus
                
                self?.userProfile = userProfile
                
                // Log status changes
                if previousStatus != userProfile.verificationStatus {
                    print("🔄 User verification status changed: \(previousStatus?.rawValue ?? "nil") → \(userProfile.verificationStatus.rawValue)")
                }
                
                if previousFamilyStatus != userProfile.familyApprovalStatus {
                    print("🔄 Family approval status changed: \(previousFamilyStatus?.rawValue ?? "nil") → \(userProfile.familyApprovalStatus?.rawValue ?? "nil")")
                }
                
                print("✅ User profile updated via real-time listener")
            }
        }
    }
    
    // MARK: - Remove User Profile Listener
    private func removeUserProfileListener() {
        userProfileListener?.remove()
        userProfileListener = nil
    }
    
    // MARK: - Load User Profile (Legacy method for one-time loading)
    private func loadUserProfile(userId: String) async {
        do {
            let document = try await db.collection("users").document(userId).getDocument()
            
            if document.exists {
                let data = document.data()!
                let userProfile = UserProfile(
                    firstName: data["firstName"] as? String ?? "",
                    lastName: data["lastName"] as? String ?? "",
                    email: data["email"] as? String ?? "",
                    phoneNumber: data["phoneNumber"] as? String ?? "",
                    role: UserRole(rawValue: data["role"] as? String ?? "carer") ?? .carer,
                    department: data["department"] as? String ?? "",
                    employeeId: data["employeeId"] as? String ?? "",
                    hireDate: (data["hireDate"] as? Timestamp)?.dateValue() ?? Date(),
                    careHomeId: data["careHomeId"] as? String ?? ""
                )
                
                // Update the profile with stored data
                userProfile.id = UUID(uuidString: data["id"] as? String ?? "") ?? UUID()
                userProfile.firebaseUID = data["firebaseUID"] as? String
                userProfile.isActive = data["isActive"] as? Bool ?? true
                userProfile.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
                userProfile.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
                userProfile.verificationStatus = UserVerificationStatus(rawValue: data["verificationStatus"] as? String ?? "pending") ?? .pending
                userProfile.familyApprovalStatus = FamilyApprovalStatus(rawValue: data["familyApprovalStatus"] as? String ?? "notRequired")
                userProfile.approvedBy = data["approvedBy"] as? String
                userProfile.approvedAt = (data["approvedAt"] as? Timestamp)?.dateValue()
                
                self.userProfile = userProfile
                print("✅ User profile loaded successfully")
            } else {
                print("⚠️ User profile not found in Firestore")
            }
        } catch {
            print("❌ Failed to load user profile: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Admin Account Creation
    func createAdminAccount(email: String, password: String, firstName: String, lastName: String, careHomeId: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await auth.createUser(withEmail: email, password: password)
            let user = result.user
            
            // Create admin user profile
            let adminProfile = UserProfile(
                firstName: firstName,
                lastName: lastName,
                email: email,
                phoneNumber: "",
                role: .admin,
                department: "Administration",
                employeeId: "ADMIN-\(Int.random(in: 1000...9999))",
                hireDate: Date(),
                careHomeId: careHomeId
            )
            
            // Admin accounts are automatically approved
            adminProfile.verificationStatus = .approved
            adminProfile.familyApprovalStatus = .notRequired
            
            // Store Firebase UID for later document operations
            adminProfile.firebaseUID = user.uid
            
            // Save to Firestore
            try await db.collection("users").document(user.uid).setData([
                "id": adminProfile.id.uuidString,
                "firebaseUID": user.uid,
                "firstName": adminProfile.firstName,
                "lastName": adminProfile.lastName,
                "email": adminProfile.email,
                "phoneNumber": adminProfile.phoneNumber,
                "role": adminProfile.role.rawValue,
                "department": adminProfile.department,
                "employeeId": adminProfile.employeeId,
                "hireDate": adminProfile.hireDate,
                "isActive": adminProfile.isActive,
                "createdAt": adminProfile.createdAt,
                "updatedAt": adminProfile.updatedAt,
                "careHomeId": adminProfile.careHomeId,
                "verificationStatus": adminProfile.verificationStatus.rawValue,
                "familyApprovalStatus": adminProfile.familyApprovalStatus?.rawValue,
                "approvedBy": adminProfile.approvedBy,
                "approvedAt": adminProfile.approvedAt
            ])
            
            print("✅ Admin account created successfully: \(email)")
            
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Admin account creation failed: \(error.localizedDescription)")
            throw error
        }
        
        isLoading = false
    }
    
    // MARK: - Password Reset
    func resetPassword(email: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            try await auth.sendPasswordReset(withEmail: email)
            print("✅ Password reset email sent to: \(email)")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Password reset failed: \(error.localizedDescription)")
            throw error
        }
        
        isLoading = false
    }
    
    // MARK: - Update Profile
    func updateProfile(firstName: String, lastName: String, phoneNumber: String, department: String) async throws {
        guard let currentUser = currentUser else {
            throw AuthError.notAuthenticated
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await db.collection("users").document(currentUser.uid).updateData([
                "firstName": firstName,
                "lastName": lastName,
                "phoneNumber": phoneNumber,
                "department": department,
                "updatedAt": Timestamp(date: Date())
            ])
            
            // Update local profile
            if var profile = userProfile {
                profile.firstName = firstName
                profile.lastName = lastName
                profile.phoneNumber = phoneNumber
                profile.department = department
                profile.updatedAt = Date()
                self.userProfile = profile
            }
            
            print("✅ Profile updated successfully")
            
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Profile update failed: \(error.localizedDescription)")
            throw error
        }
        
        isLoading = false
    }
    
    // MARK: - Check if User is Admin
    var isAdmin: Bool {
        // Special case: b@b.com is always considered admin
        if let email = userProfile?.email, email.lowercased() == "b@b.com" {
            return true
        }
        return userProfile?.role == .admin
    }
    
    // MARK: - Check if User is Manager or Admin
    var isManagerOrAdmin: Bool {
        // Special case: b@b.com is always considered admin
        if let email = userProfile?.email, email.lowercased() == "b@b.com" {
            return true
        }
        guard let role = userProfile?.role else { return false }
        return role == .admin || role == .manager
    }
    
    // MARK: - Helper Methods
    nonisolated func isSpecialAdminEmail(_ email: String) -> Bool {
        return email.lowercased() == "b@b.com"
    }
    
    // MARK: - Check if User is Verified
    var isVerified: Bool {
        // Special case: b@b.com is always considered verified
        if let email = userProfile?.email, email.lowercased() == "b@b.com" {
            return true
        }
        return userProfile?.verificationStatus == .approved
    }
    
    // MARK: - Check if Family User is Approved
    var isFamilyApproved: Bool {
        guard let role = userProfile?.role else { return false }
        if role == .family {
            return userProfile?.familyApprovalStatus == .approved
        }
        return true // Non-family users don't need family approval
    }
    
    // MARK: - Check if User Can Access App
    var canAccessApp: Bool {
        // Special case: b@b.com admin account can always access
        if let email = userProfile?.email, email.lowercased() == "b@b.com" {
            return true
        }
        return isVerified && isFamilyApproved
    }
    
    // MARK: - User Verification Methods
    func approveUser(userId: String, approvedBy: String) async throws {
        guard isAdmin else {
            throw AuthError.notAuthenticated
        }
        
        // Try to find the correct document ID if the provided ID doesn't work
        let documentId = try await findUserDocumentId(userId: userId)
        
        // Get user profile before updating for notification
        let userDoc = try await db.collection("users").document(documentId).getDocument()
        guard let userData = userDoc.data() else {
            throw AuthError.userNotFound
        }
        
        let userProfile = UserProfile(
            firstName: userData["firstName"] as? String ?? "",
            lastName: userData["lastName"] as? String ?? "",
            email: userData["email"] as? String ?? "",
            phoneNumber: userData["phoneNumber"] as? String ?? "",
            role: UserRole(rawValue: userData["role"] as? String ?? "carer") ?? .carer,
            department: userData["department"] as? String ?? "",
            employeeId: userData["employeeId"] as? String ?? "",
            hireDate: (userData["hireDate"] as? Timestamp)?.dateValue() ?? Date(),
            careHomeId: userData["careHomeId"] as? String ?? ""
        )
        userProfile.id = UUID(uuidString: userData["id"] as? String ?? "") ?? UUID()
        userProfile.firebaseUID = userData["firebaseUID"] as? String
        
        try await db.collection("users").document(documentId).updateData([
            "verificationStatus": UserVerificationStatus.approved.rawValue,
            "approvedBy": approvedBy,
            "approvedAt": Timestamp(date: Date()),
            "updatedAt": Timestamp(date: Date())
        ])
        
        // Send push notification to user about approval
        await NotificationService.shared.sendAccountApprovedNotification(
            userProfile: userProfile,
            approvedBy: approvedBy
        )
        
        // If this is the current user, refresh their profile to unlock access immediately
        if let currentUser = currentUser, currentUser.uid == documentId {
            await loadUserProfile(userId: currentUser.uid)
        }
        
        print("✅ User approved: \(documentId)")
    }
    
    func rejectUser(userId: String, approvedBy: String) async throws {
        guard isAdmin else {
            throw AuthError.notAuthenticated
        }
        
        // Try to find the correct document ID if the provided ID doesn't work
        let documentId = try await findUserDocumentId(userId: userId)
        
        // Get user profile before updating for notification
        let userDoc = try await db.collection("users").document(documentId).getDocument()
        guard let userData = userDoc.data() else {
            throw AuthError.userNotFound
        }
        
        let userProfile = UserProfile(
            firstName: userData["firstName"] as? String ?? "",
            lastName: userData["lastName"] as? String ?? "",
            email: userData["email"] as? String ?? "",
            phoneNumber: userData["phoneNumber"] as? String ?? "",
            role: UserRole(rawValue: userData["role"] as? String ?? "carer") ?? .carer,
            department: userData["department"] as? String ?? "",
            employeeId: userData["employeeId"] as? String ?? "",
            hireDate: (userData["hireDate"] as? Timestamp)?.dateValue() ?? Date(),
            careHomeId: userData["careHomeId"] as? String ?? ""
        )
        userProfile.id = UUID(uuidString: userData["id"] as? String ?? "") ?? UUID()
        userProfile.firebaseUID = userData["firebaseUID"] as? String
        
        try await db.collection("users").document(documentId).updateData([
            "verificationStatus": UserVerificationStatus.rejected.rawValue,
            "approvedBy": approvedBy,
            "approvedAt": Timestamp(date: Date()),
            "updatedAt": Timestamp(date: Date())
        ])
        
        // Send push notification to user about rejection
        await NotificationService.shared.sendAccountRejectedNotification(
            userProfile: userProfile,
            rejectedBy: approvedBy
        )
        
        print("✅ User rejected: \(documentId)")
    }
    
    func approveFamilyAccess(userId: String, approvedBy: String) async throws {
        guard isManagerOrAdmin else {
            throw AuthError.notAuthenticated
        }
        
        // Try to find the correct document ID if the provided ID doesn't work
        let documentId = try await findUserDocumentId(userId: userId)
        
        try await db.collection("users").document(documentId).updateData([
            "familyApprovalStatus": FamilyApprovalStatus.approved.rawValue,
            "approvedBy": approvedBy,
            "approvedAt": Timestamp(date: Date()),
            "updatedAt": Timestamp(date: Date())
        ])
        
        print("✅ Family access approved: \(documentId)")
    }
    
    func rejectFamilyAccess(userId: String, approvedBy: String) async throws {
        guard isManagerOrAdmin else {
            throw AuthError.notAuthenticated
        }
        
        // Try to find the correct document ID if the provided ID doesn't work
        let documentId = try await findUserDocumentId(userId: userId)
        
        try await db.collection("users").document(documentId).updateData([
            "familyApprovalStatus": FamilyApprovalStatus.rejected.rawValue,
            "approvedBy": approvedBy,
            "approvedAt": Timestamp(date: Date()),
            "updatedAt": Timestamp(date: Date())
        ])
        
        print("✅ Family access rejected: \(documentId)")
    }
    
    // MARK: - Get Pending Users
    func getPendingUsers() async throws -> [UserProfile] {
        guard isAdmin else {
            throw AuthError.notAuthenticated
        }
        
        let snapshot = try await db.collection("users")
            .whereField("verificationStatus", isEqualTo: UserVerificationStatus.pending.rawValue)
            .getDocuments()
        
        var users: [UserProfile] = []
        for document in snapshot.documents {
            let data = document.data()
            let userProfile = UserProfile(
                firstName: data["firstName"] as? String ?? "",
                lastName: data["lastName"] as? String ?? "",
                email: data["email"] as? String ?? "",
                phoneNumber: data["phoneNumber"] as? String ?? "",
                role: UserRole(rawValue: data["role"] as? String ?? "carer") ?? .carer,
                department: data["department"] as? String ?? "",
                employeeId: data["employeeId"] as? String ?? "",
                hireDate: (data["hireDate"] as? Timestamp)?.dateValue() ?? Date(),
                careHomeId: data["careHomeId"] as? String ?? ""
            )
            
            userProfile.id = UUID(uuidString: data["id"] as? String ?? "") ?? UUID()
            userProfile.firebaseUID = data["firebaseUID"] as? String
            userProfile.isActive = data["isActive"] as? Bool ?? true
            userProfile.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
            userProfile.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
            userProfile.verificationStatus = UserVerificationStatus(rawValue: data["verificationStatus"] as? String ?? "pending") ?? .pending
            userProfile.familyApprovalStatus = FamilyApprovalStatus(rawValue: data["familyApprovalStatus"] as? String ?? "notRequired")
            userProfile.approvedBy = data["approvedBy"] as? String
            userProfile.approvedAt = (data["approvedAt"] as? Timestamp)?.dateValue()
            
            users.append(userProfile)
        }
        
        return users
    }
    
    // MARK: - Helper Methods for Document ID Resolution
    private func findUserDocumentId(userId: String) async throws -> String {
        // First, try the provided ID directly
        let document = try await db.collection("users").document(userId).getDocument()
        if document.exists {
            return userId
        }
        
        // If not found, try to find by Swift UUID in the 'id' field
        let snapshot = try await db.collection("users")
            .whereField("id", isEqualTo: userId)
            .limit(to: 1)
            .getDocuments()
        
        if let document = snapshot.documents.first {
            return document.documentID
        }
        
        // If still not found, try to find by Firebase UID in the 'firebaseUID' field
        let firebaseSnapshot = try await db.collection("users")
            .whereField("firebaseUID", isEqualTo: userId)
            .limit(to: 1)
            .getDocuments()
        
        if let document = firebaseSnapshot.documents.first {
            return document.documentID
        }
        
        throw AuthError.userNotFound
    }
    
    // MARK: - Permission Checking
    func hasPermission(for feature: String) -> Bool {
        guard let role = userProfile?.role else { return false }
        let permissions = role.permissions
        
        switch feature {
        case "familyEngagement":
            return permissions.familyEngagement
        case "maintenance":
            return permissions.maintenance
        case "incidentReports":
            return permissions.incidentReports
        case "wellbeingPlans":
            return permissions.wellbeingPlans
        case "riskAssessments":
            return permissions.riskAssessments
        case "audits":
            return permissions.audits
        case "staffing":
            return permissions.staffing
        case "preventiveMaintenance":
            return permissions.preventiveMaintenance
        case "careQuality":
            return permissions.careQuality
        case "analytics":
            return permissions.analytics
        default:
            return false
        }
    }
    
    // MARK: - FCM Token Management
    private func setupFCMToken(for userId: String) async {
        // Check if APNS token is available first
        let apnsToken = Messaging.messaging().apnsToken
        guard apnsToken != nil else {
            print("⚠️ APNS token not available yet, deferring FCM token setup")
            // Store a placeholder token for now
            let placeholderToken = "fcm_token_\(userId)_\(Int.random(in: 100000...999999))"
            await NotificationService.shared.storeFCMToken(for: userId, token: placeholderToken)
            print("✅ Placeholder FCM token stored for user: \(userId)")
            return
        }
        
        do {
            // Get the actual FCM token
            let token = try await Messaging.messaging().token()
            await NotificationService.shared.storeFCMToken(for: userId, token: token)
            print("✅ FCM token setup for user: \(userId)")
        } catch {
            print("❌ Failed to setup FCM token: \(error.localizedDescription)")
            // Fallback to placeholder token if FCM fails
            let placeholderToken = "fcm_token_\(userId)_\(Int.random(in: 100000...999999))"
            await NotificationService.shared.storeFCMToken(for: userId, token: placeholderToken)
            print("✅ Placeholder FCM token stored for user: \(userId)")
        }
    }
    
    /// Retry FCM token setup when APNS token becomes available
    func retryFCMTokenSetup() async {
        guard let userId = currentUser?.uid else { return }
        await setupFCMToken(for: userId)
    }
}

// MARK: - Authentication Errors
enum AuthError: Error, LocalizedError {
    case notAuthenticated
    case invalidEmail
    case weakPassword
    case userNotFound
    case wrongPassword
    case emailAlreadyInUse
    case networkError
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User is not authenticated"
        case .invalidEmail:
            return "Invalid email address"
        case .weakPassword:
            return "Password is too weak"
        case .userNotFound:
            return "User not found"
        case .wrongPassword:
            return "Incorrect password"
        case .emailAlreadyInUse:
            return "Email is already in use"
        case .networkError:
            return "Network error occurred"
        case .unknownError:
            return "An unknown error occurred"
        }
    }
}
