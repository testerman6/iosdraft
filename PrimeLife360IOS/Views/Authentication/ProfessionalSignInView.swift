//
//  ProfessionalSignInView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI

struct ProfessionalSignInView: View {
    @StateObject private var authService = AuthenticationService.shared
    @Environment(\.dismiss) private var dismiss
    
    // Form fields
    @State private var email = ""
    @State private var password = ""
    @State private var isSigningIn = false
    @State private var showingForgotPassword = false
    
    // UI State
    @State private var showingPassword = false
    @State private var animateIn = false
    @State private var animateFields = false
    @State private var animateButton = false
    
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
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Header
                        headerView
                            .padding(.top, 60)
                        
                        // Form content
                        formContent
                            .padding(.horizontal, 24)
                            .padding(.top, 60)
                        
                        Spacer(minLength: 100)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            startAnimations()
        }
        .sheet(isPresented: $showingForgotPassword) {
            ForgotPasswordView()
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 24) {
            // Logo with premium animation
            ZStack {
                // Outer glow effect
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.blue.opacity(0.3),
                                Color.purple.opacity(0.1),
                                Color.clear
                            ]),
                            center: .center,
                            startRadius: 20,
                            endRadius: 60
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(animateIn ? 1.0 : 0.5)
                    .opacity(animateIn ? 1.0 : 0.0)
                
                // Main circle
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
                
                // Icon
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(.white)
                    .scaleEffect(animateIn ? 1.0 : 0.5)
                    .opacity(animateIn ? 1.0 : 0.0)
            }
            
            VStack(spacing: 12) {
                Text("Welcome Back")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .opacity(animateIn ? 1.0 : 0.0)
                    .offset(y: animateIn ? 0 : 20)
                
                Text("Sign in to your PrimeLife360 account")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .opacity(animateIn ? 1.0 : 0.0)
                    .offset(y: animateIn ? 0 : 20)
            }
        }
    }
    
    // MARK: - Form Content
    private var formContent: some View {
        VStack(spacing: 32) {
            // Sign in form
            VStack(spacing: 24) {
                // Email field
                CustomTextField(
                    title: "Email Address",
                    text: $email,
                    icon: "envelope",
                    keyboardType: .emailAddress
                )
                
                // Password field
                CustomSecureField(
                    title: "Password",
                    text: $password,
                    icon: "lock"
                )
                
                // Forgot password
                HStack {
                    Spacer()
                    Button("Forgot Password?") {
                        showingForgotPassword = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
            }
            .opacity(animateFields ? 1.0 : 0.0)
            .offset(y: animateFields ? 0 : 30)
            
            // Sign in button
            Button(action: signIn) {
                HStack {
                    if isSigningIn {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }
                    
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
            .disabled(!canSignIn || isSigningIn)
            .opacity(canSignIn ? 1.0 : 0.6)
            .opacity(animateButton ? 1.0 : 0.0)
            .offset(y: animateButton ? 0 : 20)
            
            // Error message
            if let errorMessage = authService.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                    .transition(.opacity.combined(with: .scale))
            }
            
            // Divider
            HStack {
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(height: 1)
                
                Text("or")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
                
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(height: 1)
            }
            .opacity(animateButton ? 1.0 : 0.0)
            
            // Create account button
            Button("Create New Account") {
                dismiss()
            }
            .font(.subheadline)
            .foregroundColor(.blue)
            .opacity(animateButton ? 1.0 : 0.0)
            .offset(y: animateButton ? 0 : 20)
        }
    }
    
    // MARK: - Computed Properties
    private var canSignIn: Bool {
        return !email.isEmpty && !password.isEmpty && email.contains("@")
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
    
    private func signIn() {
        isSigningIn = true
        
        Task {
            do {
                try await authService.signIn(email: email, password: password)
                await MainActor.run {
                    isSigningIn = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isSigningIn = false
                }
            }
        }
    }
}

// MARK: - Forgot Password View
struct ForgotPasswordView: View {
    @StateObject private var authService = AuthenticationService.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var isResetting = false
    @State private var showingSuccess = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "lock.rotation")
                        .font(.system(size: 48))
                        .foregroundColor(.blue)
                    
                    Text("Reset Password")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Enter your email address and we'll send you a link to reset your password")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                // Form
                VStack(spacing: 24) {
                    CustomTextField(
                        title: "Email Address",
                        text: $email,
                        icon: "envelope",
                        keyboardType: .emailAddress
                    )
                    
                    Button(action: resetPassword) {
                        HStack {
                            if isResetting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            }
                            
                            Text("Send Reset Link")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(!email.contains("@") || isResetting)
                }
                
                Spacer()
            }
            .padding(.horizontal, 24)
            .navigationTitle("Forgot Password")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .alert("Reset Link Sent", isPresented: $showingSuccess) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("We've sent a password reset link to \(email)")
        }
    }
    
    private func resetPassword() {
        isResetting = true
        
        Task {
            do {
                try await authService.resetPassword(email: email)
                await MainActor.run {
                    isResetting = false
                    showingSuccess = true
                }
            } catch {
                await MainActor.run {
                    isResetting = false
                }
            }
        }
    }
}

#Preview {
    ProfessionalSignInView()
}
