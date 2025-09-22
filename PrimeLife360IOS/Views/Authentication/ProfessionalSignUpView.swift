//
//  ProfessionalSignUpView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI

struct ProfessionalSignUpView: View {
    @StateObject private var authService = AuthenticationService.shared
    @Environment(\.dismiss) private var dismiss
    
    // Form fields
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedRole: UserRole = .carer
    @State private var selectedCareHome: CareHome?
    
    // UI State
    @State private var showingPassword = false
    @State private var showingConfirmPassword = false
    @State private var isSigningUp = false
    @State private var currentStep = 0
    
    // Animation states
    @State private var animateIn = false
    @State private var animateFields = false
    @State private var animateButton = false
    
    private let totalSteps = 3
    
    var body: some View {
        NavigationView {
            ZStack {
                // Premium gradient background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(.systemBackground),
                        Color.blue.opacity(0.05),
                        Color.purple.opacity(0.05)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 0) {
                            // Header
                            headerView
                                .padding(.top, 20)
                            
                            // Progress indicator
                            progressView
                                .padding(.horizontal, 24)
                                .padding(.top, 30)
                            
                            // Form content (without navigation buttons)
                            formContentWithoutButtons
                                .padding(.horizontal, 24)
                                .padding(.top, 40)
                            
                            Spacer(minLength: 20)
                        }
                    }
                    
                    // Navigation buttons outside ScrollView
                    navigationButtons
                        .padding(.horizontal, 24)
                        .padding(.bottom, 20)
                        .background(Color(.systemBackground))
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 16) {
            // Logo with animation
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .scaleEffect(animateIn ? 1.0 : 0.5)
                    .opacity(animateIn ? 1.0 : 0.0)
                
                Image(systemName: "person.badge.plus")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(.white)
                    .scaleEffect(animateIn ? 1.0 : 0.5)
                    .opacity(animateIn ? 1.0 : 0.0)
            }
            
            VStack(spacing: 8) {
                Text("Create Account")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .opacity(animateIn ? 1.0 : 0.0)
                    .offset(y: animateIn ? 0 : 20)
                
                Text("Join the PrimeLife360 community")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .opacity(animateIn ? 1.0 : 0.0)
                    .offset(y: animateIn ? 0 : 20)
            }
        }
    }
    
    // MARK: - Progress View
    private var progressView: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { step in
                RoundedRectangle(cornerRadius: 4)
                    .fill(step <= currentStep ? Color.blue : Color(.systemGray5))
                    .frame(height: 4)
                    .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
    }
    
    // MARK: - Form Content
    private var formContent: some View {
        VStack(spacing: 24) {
            switch currentStep {
            case 0:
                personalInfoStep
            case 1:
                roleSelectionStep
            case 2:
                careHomeSelectionStep
            default:
                EmptyView()
            }
            
            // Navigation buttons
            navigationButtons
                .padding(.top, 20)
        }
        .opacity(animateFields ? 1.0 : 0.0)
        .offset(y: animateFields ? 0 : 30)
    }
    
    // MARK: - Form Content Without Buttons
    private var formContentWithoutButtons: some View {
        VStack(spacing: 24) {
            switch currentStep {
            case 0:
                personalInfoStep
            case 1:
                roleSelectionStep
            case 2:
                careHomeSelectionStep
            default:
                EmptyView()
            }
        }
        .opacity(animateFields ? 1.0 : 0.0)
        .offset(y: animateFields ? 0 : 30)
    }
    
    // MARK: - Personal Info Step
    private var personalInfoStep: some View {
        VStack(spacing: 20) {
            Text("Personal Information")
                .font(.title2)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 16) {
                // First Name
                CustomTextField(
                    title: "First Name",
                    text: $firstName,
                    icon: "person"
                )
                
                // Last Name
                CustomTextField(
                    title: "Last Name",
                    text: $lastName,
                    icon: "person"
                )
                
                // Email
                CustomTextField(
                    title: "Email Address",
                    text: $email,
                    icon: "envelope",
                    keyboardType: .emailAddress
                )
            }
        }
    }
    
    // MARK: - Role Selection Step
    private var roleSelectionStep: some View {
        VStack(spacing: 20) {
            Text("Select Your Role")
                .font(.title2)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("Choose the role that best describes your position")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(UserRole.allCases, id: \.self) { role in
                    RoleSelectionCard(
                        role: role,
                        isSelected: selectedRole == role
                    ) {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            selectedRole = role
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Care Home Selection Step
    private var careHomeSelectionStep: some View {
        VStack(spacing: 20) {
            Text("Select Care Home")
                .font(.title2)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("Choose the PrimeLife care home you'll be working with")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Care Home Dropdown
            Menu {
                ForEach(PrimeLifeCareHomes.allCareHomes) { careHome in
                    Button(action: {
                        selectedCareHome = careHome
                    }) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(careHome.name)
                                .font(.headline)
                            Text(careHome.fullAddress)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        if let careHome = selectedCareHome {
                            Text(careHome.name)
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text(careHome.fullAddress)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            Text("Select a care home")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            
            // Password fields
            VStack(spacing: 16) {
                CustomSecureField(
                    title: "Password",
                    text: $password,
                    icon: "lock"
                )
                
                CustomSecureField(
                    title: "Confirm Password",
                    text: $confirmPassword,
                    icon: "lock"
                )
            }
        }
    }
    
    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentStep > 0 {
                Button("Back") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep -= 1
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
            }
            
            Spacer()
            
            Button(currentStep == totalSteps - 1 ? "Create Account" : "Continue") {
                print("🔘 Button tapped - Current step: \(currentStep), Total steps: \(totalSteps)")
                print("🔘 Can proceed: \(canProceed)")
                if currentStep == totalSteps - 1 {
                    print("🔘 Calling signUp()")
                    signUp()
                } else {
                    print("🔘 Moving to next step")
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep += 1
                    }
                }
            }
            .buttonStyle(PrimaryButtonStyle(isLoading: isSigningUp))
            .disabled(!canProceed)
            .opacity(canProceed ? 1.0 : 0.5)
            .overlay(
                // Add a visible indicator when disabled
                RoundedRectangle(cornerRadius: 12)
                    .stroke(canProceed ? Color.clear : Color.red, lineWidth: 2)
            )
        }
    }
    
    
    // MARK: - Computed Properties
    private var canProceed: Bool {
        let result: Bool
        switch currentStep {
        case 0:
            result = !firstName.isEmpty && !lastName.isEmpty && !email.isEmpty && email.contains("@")
        case 1:
            result = true // Role is always selected
        case 2:
            result = selectedCareHome != nil && !password.isEmpty && password == confirmPassword && password.count >= 6
        default:
            result = false
        }
        
        // Debug logging
        if currentStep == 2 {
            print("🔍 Form validation for step 2:")
            print("   - selectedCareHome: \(selectedCareHome?.name ?? "nil")")
            print("   - password.isEmpty: \(password.isEmpty)")
            print("   - confirmPassword.isEmpty: \(confirmPassword.isEmpty)")
            print("   - passwords match: \(password == confirmPassword)")
            print("   - password length: \(password.count)")
            print("   - canProceed: \(result)")
        }
        
        return result
    }
    
    // MARK: - Methods
    private func startAnimations() {
        withAnimation(.easeOut(duration: 0.8)) {
            animateIn = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.6)) {
                animateFields = true
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation(.easeOut(duration: 0.4)) {
                animateButton = true
            }
        }
    }
    
    private func signUp() {
        print("🚀 signUp() called")
        guard let careHome = selectedCareHome else { 
            print("❌ No care home selected")
            return 
        }
        
        print("🚀 Starting sign up process for: \(email)")
        isSigningUp = true
        
        Task {
            do {
                print("🚀 Calling authService.signUp")
                try await authService.signUp(
                    email: email,
                    password: password,
                    firstName: firstName,
                    lastName: lastName,
                    role: selectedRole,
                    careHomeId: careHome.id
                )
                
                print("✅ Sign up successful")
                await MainActor.run {
                    isSigningUp = false
                    // Let the authentication state change handle navigation
                    // The AuthenticationWrapper will automatically show the main app
                    dismiss()
                }
            } catch {
                print("❌ Sign up failed: \(error.localizedDescription)")
                await MainActor.run {
                    isSigningUp = false
                    // Handle error - could show alert
                    print("Sign up error: \(error.localizedDescription)")
                }
            }
        }
    }
}


#Preview {
    ProfessionalSignUpView()
}
