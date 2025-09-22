//
//  ProfileView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var dataManager = DataManager.shared
    @StateObject private var authService = AuthenticationService.shared
    @Query private var userProfiles: [UserProfile]
    @State private var showingEditProfile = false
    @State private var showingSettings = false
    @State private var showingPreferences = false
    @State private var showingAbout = false
    @State private var showingSignOutAlert = false
    @State private var isLoading = true
    
    private var currentUser: UserProfile? {
        authService.userProfile ?? userProfiles.first
    }
    
    private var isDataLoaded: Bool {
        currentUser != nil || !isLoading
    }
    
    var body: some View {
        NavigationView {
            if isDataLoaded {
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header
                        ProfileHeaderView(user: currentUser) {
                            showingEditProfile = true
                        }
                        
                        // Quick Stats
                        QuickStatsView()
                        
                        // Menu Sections
                        VStack(spacing: 16) {
                            ProfileMenuSection(
                                title: "Account",
                                items: [
                                    ProfileMenuItem(
                                        icon: "person.circle",
                                        title: "Edit Profile",
                                        subtitle: "Update your personal information",
                                        action: { showingEditProfile = true }
                                    ),
                                    ProfileMenuItem(
                                        icon: "bell",
                                        title: "Notifications",
                                        subtitle: "Manage notification preferences",
                                        action: { showingPreferences = true }
                                    ),
                                    ProfileMenuItem(
                                        icon: "lock.shield",
                                        title: "Privacy & Security",
                                        subtitle: "Control your privacy settings",
                                        action: { }
                                    )
                                ]
                            )
                            
                            ProfileMenuSection(
                                title: "App",
                                items: [
                                    ProfileMenuItem(
                                        icon: "gearshape",
                                        title: "Settings",
                                        subtitle: "App preferences and configuration",
                                        action: { showingSettings = true }
                                    ),
                                    ProfileMenuItem(
                                        icon: "questionmark.circle",
                                        title: "Help & Support",
                                        subtitle: "Get help and contact support",
                                        action: { }
                                    ),
                                    ProfileMenuItem(
                                        icon: "info.circle",
                                        title: "About",
                                        subtitle: "App version and information",
                                        action: { showingAbout = true }
                                    )
                                ]
                            )
                            
                            ProfileMenuSection(
                                title: "Account Actions",
                                items: [
                                    ProfileMenuItem(
                                        icon: "arrow.clockwise",
                                        title: "Sync Data",
                                        subtitle: "Sync with cloud services",
                                        action: { }
                                    ),
                                    ProfileMenuItem(
                                        icon: "square.and.arrow.up",
                                        title: "Export Data",
                                        subtitle: "Download your data",
                                        action: { }
                                    ),
                                    ProfileMenuItem(
                                        icon: "rectangle.portrait.and.arrow.right",
                                        title: "Sign Out",
                                        subtitle: "Sign out of your account",
                                        isDestructive: true,
                                        action: { showingSignOutAlert = true }
                                    )
                                ]
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .navigationBarHidden(true)
                .background(Color(.systemGroupedBackground))
            } else {
                // Loading state
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.2)
                    
                    Text("Loading Profile...")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground))
            }
        }
        .sheet(isPresented: $showingEditProfile) {
            EditProfileView(user: currentUser)
        }
        .sheet(isPresented: $showingSettings) {
            AppSettingsView()
        }
        .sheet(isPresented: $showingPreferences) {
            NotificationSettingsView()
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                signOut()
            }
        } message: {
            Text("Are you sure you want to sign out? You will need to sign in again to access your account.")
        }
        .onAppear {
            if userProfiles.isEmpty && authService.userProfile == nil {
                createDefaultUser()
            }
            
            // Set loading to false after a short delay to allow data to load
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isLoading = false
            }
        }
        .onChange(of: currentUser) { _, _ in
            // Update loading state when user data becomes available
            if currentUser != nil {
                isLoading = false
            }
        }
    }
    
    private func createDefaultUser() {
        let defaultUser = UserProfile(
            firstName: "John",
            lastName: "Doe",
            email: "john.doe@primelife360.com",
            phoneNumber: "+1 (555) 123-4567",
            role: .manager,
            department: "Administration",
            employeeId: "EMP001",
            hireDate: Date().addingTimeInterval(-365 * 24 * 60 * 60), careHomeId: "carehome001" // 1 year ago
        )
        // Save to local SwiftData
        modelContext.insert(defaultUser)
        try? modelContext.save()
    }
    
    private func signOut() {
        Task {
            do {
                try await authService.signOut()
                print("✅ User signed out successfully")
            } catch {
                print("❌ Sign out failed: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Profile Header
struct ProfileHeaderView: View {
    let user: UserProfile?
    let onEditTap: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Profile")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Manage your account and preferences")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: onEditTap) {
                    Image(systemName: "pencil")
                        .font(.title3)
                        .foregroundColor(.primary)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(.horizontal, 20)
            
            // Profile Card
            VStack(spacing: 16) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(.blue.gradient)
                        .frame(width: 100, height: 100)
                    
                    if let user = user {
                        if let profileImageData = user.profileImageData,
                           let uiImage = UIImage(data: profileImageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                        } else {
                            Text(user.initials)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    } else {
                        Image(systemName: "person.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
                
                // User Info
                VStack(spacing: 4) {
                    Text(user?.fullName ?? "Guest User")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    if let user = user {
                        HStack(spacing: 8) {
                            Text(user.role.rawValue)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Text(user.department)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text("No profile data available")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(24)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Quick Stats
struct QuickStatsView: View {
    var body: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Days Active",
                value: "365",
                icon: "calendar",
                color: .blue
            )
            
            StatCard(
                title: "Tasks Completed",
                value: "1,247",
                icon: "checkmark.circle",
                color: .green
            )
            
            StatCard(
                title: "Rating",
                value: "4.9",
                icon: "star.fill",
                color: .orange
            )
        }
        .padding(.horizontal, 20)
    }
}



// MARK: - Profile Menu Section
struct ProfileMenuSection: View {
    let title: String
    let items: [ProfileMenuItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .padding(.horizontal, 4)
            
            VStack(spacing: 1) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    ProfileMenuItemView(item: item)
                    
                    if index < items.count - 1 {
                        Divider()
                            .padding(.leading, 56)
                    }
                }
            }
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

// MARK: - Profile Menu Item
struct ProfileMenuItem {
    let icon: String
    let title: String
    let subtitle: String
    let isDestructive: Bool
    let action: () -> Void
    
    init(icon: String, title: String, subtitle: String, isDestructive: Bool = false, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.isDestructive = isDestructive
        self.action = action
    }
}

// MARK: - Profile Menu Item View
struct ProfileMenuItemView: View {
    let item: ProfileMenuItem
    
    var body: some View {
        Button(action: item.action) {
            HStack(spacing: 16) {
                Image(systemName: item.icon)
                    .font(.title3)
                    .foregroundColor(item.isDestructive ? .red : .blue)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(item.isDestructive ? .red : .primary)
                    
                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var authService = AuthenticationService.shared
    let user: UserProfile?
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var email: String = ""
    @State private var phoneNumber: String = ""
    @State private var department: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Personal Information") {
                    HStack {
                        Text("First Name")
                        Spacer()
                        TextField("First Name", text: $firstName)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Last Name")
                        Spacer()
                        TextField("Last Name", text: $lastName)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Email")
                        Spacer()
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Phone")
                        Spacer()
                        TextField("Phone Number", text: $phoneNumber)
                            .keyboardType(.phonePad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section("Work Information") {
                    HStack {
                        Text("Department")
                        Spacer()
                        TextField("Department", text: $department)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Role")
                        Spacer()
                        Text(user?.role.rawValue ?? "")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Employee ID")
                        Spacer()
                        Text(user?.employeeId ?? "")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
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
        }
        .onAppear {
            loadUserData()
        }
    }
    
    private func loadUserData() {
        if let user = user {
            firstName = user.firstName
            lastName = user.lastName
            email = user.email
            phoneNumber = user.phoneNumber
            department = user.department
        }
    }
    
    private func saveProfile() {
        guard let user = user else { return }
        
        // Update local SwiftData
        user.firstName = firstName
        user.lastName = lastName
        user.email = email
        user.phoneNumber = phoneNumber
        user.department = department
        user.updatedAt = Date()
        
        try? modelContext.save()
        
        // Update Firebase if authenticated
        if authService.isAuthenticated {
            Task {
                do {
                    try await authService.updateProfile(
                        firstName: firstName,
                        lastName: lastName,
                        phoneNumber: phoneNumber,
                        department: department
                    )
                } catch {
                    print("❌ Failed to update profile in Firebase: \(error.localizedDescription)")
                }
            }
        }
    }
}

// MARK: - App Settings View
struct AppSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var settings = UserPreferences()
    
    var body: some View {
        NavigationView {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $settings.theme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }
                }
                
                Section("Accessibility") {
                    Toggle("Larger Text", isOn: $settings.accessibility.largerText)
                    Toggle("High Contrast", isOn: $settings.accessibility.highContrast)
                    Toggle("Reduce Motion", isOn: $settings.accessibility.reduceMotion)
                    Toggle("VoiceOver", isOn: $settings.accessibility.voiceOver)
                }
                
                Section("Privacy") {
                    Toggle("Share Location", isOn: $settings.privacy.shareLocation)
                    Toggle("Share Activity", isOn: $settings.privacy.shareActivity)
                    Toggle("Allow Analytics", isOn: $settings.privacy.allowAnalytics)
                    Toggle("Allow Crash Reports", isOn: $settings.privacy.allowCrashReports)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}


// MARK: - About View
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("PrimeLife 360")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Version 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 16) {
                    Text("Comprehensive care management platform for senior living communities.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    Text("© 2025 PrimeLife 360. All rights reserved.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(32)
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [UserProfile.self], inMemory: true)
}
