//
//  AdminAccountCreationView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI

struct AdminAccountCreationView: View {
    @StateObject private var authService = AuthenticationService.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var adminCode = ""
    @State private var selectedCareHome: CareHome?
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    // Admin creation code - in production, this should be more secure
    private let validAdminCode = "ADMIN2025"
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "person.badge.shield.checkmark")
                            .font(.system(size: 80))
                            .foregroundColor(.purple)
                        
                        VStack(spacing: 8) {
                            Text("Create Admin Account")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            Text("Set up an administrator account for PrimeLife360")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 40)
                    
                    // Admin Code Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Administrator Access")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Admin Code")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            SecureField("Enter admin code", text: $adminCode)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                        }
                        
                        Text("Enter the administrator code to create an admin account")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal, 24)
                    
                    // Form (only show if admin code is valid)
                    if isAdminCodeValid {
                        VStack(spacing: 24) {
                            // Name Fields
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("First Name")
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    
                                    TextField("Enter first name", text: $firstName)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .autocapitalization(.words)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Last Name")
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    
                                    TextField("Enter last name", text: $lastName)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .autocapitalization(.words)
                                }
                            }
                            
                            // Email Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email Address")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                TextField("Enter email address", text: $email)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .autocorrectionDisabled()
                            }
                            
                            // Password Fields
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                SecureField("Enter password", text: $password)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm Password")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                SecureField("Confirm password", text: $confirmPassword)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            
                            // Care Home Selection
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Care Home")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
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
                                    .cornerRadius(8)
                                }
                            }
                            
                            // Admin Info
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundColor(.blue)
                                    
                                    Text("Administrator Privileges")
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("• Full system access and control")
                                    Text("• User management capabilities")
                                    Text("• System configuration rights")
                                    Text("• Data export and backup access")
                                }
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                        }
                        .padding(.horizontal, 24)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                    
                    // Create Admin Button
                    if isAdminCodeValid {
                        Button(action: createAdminAccount) {
                            HStack {
                                if authService.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "person.badge.shield.checkmark")
                                }
                                
                                Text("Create Admin Account")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isFormValid ? Color.purple : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(!isFormValid || authService.isLoading)
                        .padding(.horizontal, 24)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            .navigationTitle("Admin Setup")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        hideKeyboard()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(Color("PrimaryGreen"))
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
            .alert(isSuccess ? "Success" : "Admin Account Creation", isPresented: $showingAlert) {
                Button("OK") {
                    if isSuccess {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
            .animation(.easeInOut(duration: 0.3), value: isAdminCodeValid)
        }
    }
    
    // MARK: - Computed Properties
    private var isAdminCodeValid: Bool {
        adminCode == validAdminCode
    }
    
    private var isFormValid: Bool {
        !firstName.isEmpty &&
        !lastName.isEmpty &&
        !email.isEmpty &&
        email.contains("@") &&
        !password.isEmpty &&
        password.count >= 6 &&
        password == confirmPassword &&
        selectedCareHome != nil
    }
    
    // MARK: - Actions
    private func createAdminAccount() {
        guard let careHome = selectedCareHome else { return }
        
        Task {
            do {
                try await authService.createAdminAccount(
                    email: email,
                    password: password,
                    firstName: firstName,
                    lastName: lastName,
                    careHomeId: careHome.id
                )
                
                alertMessage = "Admin account created successfully! You can now sign in with the administrator credentials."
                isSuccess = true
                showingAlert = true
                
            } catch {
                alertMessage = error.localizedDescription
                isSuccess = false
                showingAlert = true
            }
        }
    }
}

#Preview {
    AdminAccountCreationView()
}
