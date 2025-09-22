//
//  AuthenticationView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI

struct AuthenticationView: View {
    @StateObject private var authService = AuthenticationService.shared
    @State private var showingSignUp = false
    @State private var showingAdminCreation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // App Logo and Title
                VStack(spacing: 20) {
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.primary)
                    
                    VStack(spacing: 8) {
                        Text("PrimeLife360")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Comprehensive Care Management")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                Spacer()
                
                // Authentication Options
                VStack(spacing: 16) {
                    // Sign In Button
                    NavigationLink(destination: ProfessionalSignInView()) {
                        HStack {
                            Image(systemName: "arrow.right.circle.fill")
                            Text("Sign In")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.purple]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    // Sign Up Button
                    Button(action: { showingSignUp = true }) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                            Text("Create Account")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                    }
                    
                    // Admin Account Creation (for initial setup)
                    Button(action: { showingAdminCreation = true }) {
                        HStack {
                            Image(systemName: "person.badge.shield.checkmark")
                            Text("Create Admin Account")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple.opacity(0.1))
                        .foregroundColor(.purple)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Footer
                VStack(spacing: 8) {
                    Text("Secure • Reliable • Professional")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Version 1.0.0")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 20)
            }
            }
        }
        .sheet(isPresented: $showingSignUp) {
            ProfessionalSignUpView()
        }
        .sheet(isPresented: $showingAdminCreation) {
            AdminAccountCreationView()
        }
    }
}

// MARK: - Authentication Wrapper
struct AuthenticationWrapper: View {
    @StateObject private var authService = AuthenticationService.shared
    @State private var showingVerificationPending = false
    
    var body: some View {
        Group {
            if authService.isAuthenticated {
                if authService.canAccessApp {
                    ContentView()
                } else {
                    VerificationPendingView()
                }
            } else {
                AuthenticationView()
            }
        }
        .onAppear {
            // Check authentication state on app launch
            authService.isAuthenticated = authService.currentUser != nil
        }
    }
}

// MARK: - Verification Pending View
struct VerificationPendingView: View {
    @StateObject private var authService = AuthenticationService.shared
    @State private var lastStatusUpdate = Date()
    @State private var showingStatusChange = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon with animation
            ZStack {
                Circle()
                    .fill(iconBackgroundColor.opacity(0.1))
                    .frame(width: 100, height: 100)
                    .scaleEffect(showingStatusChange ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.3), value: showingStatusChange)
                
                Image(systemName: iconName)
                    .font(.system(size: 40, weight: .medium))
                    .foregroundColor(iconColor)
                    .scaleEffect(showingStatusChange ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.3), value: showingStatusChange)
            }
            
            VStack(spacing: 16) {
                Text(statusTitle)
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(iconColor)
                
                Text(verificationMessage)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            // Status badges with real-time updates
            VStack(spacing: 12) {
                StatusRow(
                    title: "Account Verification",
                    status: authService.userProfile?.verificationStatus ?? .pending
                )
                
                if authService.userProfile?.role == .family {
                    StatusRow(
                        title: "Family Access",
                        status: authService.userProfile?.familyApprovalStatus ?? .pending
                    )
                }
            }
            .padding(.horizontal, 40)
            
            // Real-time indicator
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 8, height: 8)
                    .scaleEffect(1.0)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: lastStatusUpdate)
                
                Text("Listening for updates...")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 16)
            
            Spacer()
            
            // Sign out button
            Button("Sign Out") {
                Task {
                    try? await authService.signOut()
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(.systemBackground),
                    iconBackgroundColor.opacity(0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .onChange(of: authService.userProfile?.verificationStatus) { _, newStatus in
            handleStatusChange()
        }
        .onChange(of: authService.userProfile?.familyApprovalStatus) { _, newStatus in
            handleStatusChange()
        }
    }
    
    // MARK: - Computed Properties
    private var iconName: String {
        guard let userProfile = authService.userProfile else {
            return "clock"
        }
        
        if userProfile.verificationStatus == .rejected {
            return "xmark.circle"
        }
        
        if userProfile.role == .family && userProfile.familyApprovalStatus == .rejected {
            return "xmark.circle"
        }
        
        if userProfile.verificationStatus == .approved && (userProfile.role != .family || userProfile.familyApprovalStatus == .approved) {
            return "checkmark.circle"
        }
        
        return "clock"
    }
    
    private var iconColor: Color {
        guard let userProfile = authService.userProfile else {
            return .orange
        }
        
        if userProfile.verificationStatus == .rejected {
            return .red
        }
        
        if userProfile.role == .family && userProfile.familyApprovalStatus == .rejected {
            return .red
        }
        
        if userProfile.verificationStatus == .approved && (userProfile.role != .family || userProfile.familyApprovalStatus == .approved) {
            return .green
        }
        
        return .orange
    }
    
    private var iconBackgroundColor: Color {
        return iconColor
    }
    
    private var statusTitle: String {
        guard let userProfile = authService.userProfile else {
            return "Account Pending Approval"
        }
        
        if userProfile.verificationStatus == .rejected {
            return "Account Rejected"
        }
        
        if userProfile.role == .family && userProfile.familyApprovalStatus == .rejected {
            return "Family Access Rejected"
        }
        
        if userProfile.verificationStatus == .approved && (userProfile.role != .family || userProfile.familyApprovalStatus == .approved) {
            return "Account Approved!"
        }
        
        return "Account Pending Approval"
    }
    
    // MARK: - Methods
    private func handleStatusChange() {
        lastStatusUpdate = Date()
        showingStatusChange = true
        
        // Provide haptic feedback for status changes
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Check if account is now fully approved
        if let userProfile = authService.userProfile {
            if userProfile.verificationStatus == .approved && (userProfile.role != .family || userProfile.familyApprovalStatus == .approved) {
                // Success haptic feedback
                let successFeedback = UINotificationFeedbackGenerator()
                successFeedback.notificationOccurred(.success)
            } else if userProfile.verificationStatus == .rejected || (userProfile.role == .family && userProfile.familyApprovalStatus == .rejected) {
                // Error haptic feedback
                let errorFeedback = UINotificationFeedbackGenerator()
                errorFeedback.notificationOccurred(.error)
            }
        }
        
        // Reset the animation after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            showingStatusChange = false
        }
    }
    
    private var verificationMessage: String {
        guard let userProfile = authService.userProfile else {
            return "Your account is being processed. Please wait for admin approval."
        }
        
        if userProfile.verificationStatus == .rejected {
            return "Your account has been rejected. Please contact your administrator for more information."
        }
        
        if userProfile.role == .family && userProfile.familyApprovalStatus == .rejected {
            return "Your family access has been rejected. Please contact the care home manager for more information."
        }
        
        if userProfile.verificationStatus == .pending {
            return "Your account is pending admin approval. You'll receive an email notification once approved."
        }
        
        if userProfile.role == .family && userProfile.familyApprovalStatus == .pending {
            return "Your family access is pending manager approval. You'll receive an email notification once approved."
        }
        
        return "Your account is being processed. Please wait for approval."
    }
}

// MARK: - Status Row
struct StatusRow: View {
    let title: String
    let status: Any
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Group {
                if let verificationStatus = status as? UserVerificationStatus {
                    HStack(spacing: 6) {
                        Image(systemName: verificationStatus.icon)
                            .font(.caption)
                        Text(verificationStatus.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(verificationStatus.color).opacity(0.1))
                    .foregroundColor(Color(verificationStatus.color))
                    .cornerRadius(8)
                } else if let familyStatus = status as? FamilyApprovalStatus {
                    HStack(spacing: 6) {
                        Image(systemName: familyStatus.icon)
                            .font(.caption)
                        Text(familyStatus.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(familyStatus.color).opacity(0.1))
                    .foregroundColor(Color(familyStatus.color))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    AuthenticationView()
}
