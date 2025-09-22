//
//  AccountVerificationView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI

struct AccountVerificationView: View {
    @StateObject private var authService = AuthenticationService.shared
    @State private var pendingUsers: [UserProfile] = []
    @State private var isLoading = true
    @State private var showingUserDetail = false
    @State private var selectedUser: UserProfile?
    @State private var searchText = ""
    @State private var selectedFilter: VerificationFilter = .all
    
    enum VerificationFilter: String, CaseIterable {
        case all = "All"
        case pending = "Pending"
        case approved = "Approved"
        case rejected = "Rejected"
        case familyPending = "Family Pending"
    }
    
    var filteredUsers: [UserProfile] {
        let filtered = pendingUsers.filter { user in
            let matchesSearch = searchText.isEmpty || 
                user.fullName.localizedCaseInsensitiveContains(searchText) ||
                user.email.localizedCaseInsensitiveContains(searchText)
            
            let matchesFilter: Bool
            switch selectedFilter {
            case .all:
                matchesFilter = true
            case .pending:
                matchesFilter = user.verificationStatus == .pending
            case .approved:
                matchesFilter = user.verificationStatus == .approved
            case .rejected:
                matchesFilter = user.verificationStatus == .rejected
            case .familyPending:
                matchesFilter = user.familyApprovalStatus == .pending
            }
            
            return matchesSearch && matchesFilter
        }
        
        return filtered.sorted { $0.createdAt > $1.createdAt }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Search and filter
                searchAndFilterView
                
                // Content
                if isLoading {
                    loadingView
                } else if filteredUsers.isEmpty {
                    emptyStateView
                } else {
                    usersListView
                }
            }
            .navigationTitle("Account Verification")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await loadPendingUsers()
            }
            .sheet(isPresented: $showingUserDetail) {
                if let user = selectedUser {
                    UserDetailView(user: user) {
                        await loadPendingUsers()
                    }
                }
            }
        }
        .onAppear {
            Task {
                await loadPendingUsers()
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Account Verification")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Review and approve new user accounts")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Stats
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(pendingUsers.filter { $0.verificationStatus == .pending }.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    Text("Pending")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Search and Filter View
    private var searchAndFilterView: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search users...", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            // Filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(VerificationFilter.allCases, id: \.self) { filter in
                        FilterChip(
                            title: filter.rawValue,
                            isSelected: selectedFilter == filter
                        ) {
                            selectedFilter = filter
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            
            Text("Loading users...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.badge.plus")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No Users Found")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text("No users match your current search and filter criteria")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 40)
    }
    
    // MARK: - Users List View
    private var usersListView: some View {
        List {
            ForEach(filteredUsers, id: \.id) { user in
                UserVerificationCard(user: user) {
                    selectedUser = user
                    showingUserDetail = true
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(PlainListStyle())
    }
    
    // MARK: - Methods
    private func loadPendingUsers() async {
        isLoading = true
        
        do {
            let users = try await authService.getPendingUsers()
            await MainActor.run {
                self.pendingUsers = users
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
                print("Failed to load pending users: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Filter Chip

// MARK: - User Verification Card
struct UserVerificationCard: View {
    let user: UserProfile
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Text(user.initials)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                // User info
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.fullName)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 8) {
                        // Role badge
                        HStack(spacing: 4) {
                            Image(systemName: user.role.icon)
                                .font(.caption)
                            Text(user.role.displayName)
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.systemGray5))
                        .cornerRadius(8)
                        
                        // Verification status
                        VerificationStatusBadge(status: user.verificationStatus)
                        
                        // Family approval status (if applicable)
                        if user.role == .family {
                            FamilyStatusBadge(status: user.familyApprovalStatus ?? .notRequired)
                        }
                    }
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Verification Status Badge
struct VerificationStatusBadge: View {
    let status: UserVerificationStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.caption)
            Text(status.rawValue)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(status.color).opacity(0.1))
        .foregroundColor(Color(status.color))
        .cornerRadius(8)
    }
}

// MARK: - Family Status Badge
struct FamilyStatusBadge: View {
    let status: FamilyApprovalStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.caption)
            Text(status.rawValue)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(status.color).opacity(0.1))
        .foregroundColor(Color(status.color))
        .cornerRadius(8)
    }
}

// MARK: - User Detail View
struct UserDetailView: View {
    let user: UserProfile
    let onUpdate: () async -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = AuthenticationService.shared
    @State private var isProcessing = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // User header
                    userHeaderView
                    
                    // User details
                    userDetailsView
                    
                    // Care home info
                    careHomeView
                    
                    // Action buttons
                    actionButtonsView
                }
                .padding(20)
            }
            .navigationTitle("User Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var userHeaderView: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Text(user.initials)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            VStack(spacing: 4) {
                Text(user.fullName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var userDetailsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("User Information")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                DetailRow(title: "Role", value: user.role.displayName)
                DetailRow(title: "Department", value: user.department.isEmpty ? "Not specified" : user.department)
                DetailRow(title: "Employee ID", value: user.employeeId.isEmpty ? "Not assigned" : user.employeeId)
                DetailRow(title: "Hire Date", value: DateFormatter.shortDate.string(from: user.hireDate))
                DetailRow(title: "Created", value: DateFormatter.mediumDate.string(from: user.createdAt))
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var careHomeView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Care Home")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let careHome = PrimeLifeCareHomes.allCareHomes.first(where: { $0.id == user.careHomeId }) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(careHome.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(careHome.fullAddress)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Manager: \(careHome.managerName)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                Text("Care home not found")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            if user.verificationStatus == .pending {
                HStack(spacing: 12) {
                    Button("Approve") {
                        approveUser()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(isProcessing)
                    
                    Button("Reject") {
                        rejectUser()
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(isProcessing)
                }
            }
            
            if user.role == .family && user.familyApprovalStatus == .pending {
                HStack(spacing: 12) {
                    Button("Approve Family Access") {
                        approveFamilyAccess()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(isProcessing)
                    
                    Button("Reject Family Access") {
                        rejectFamilyAccess()
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(isProcessing)
                }
            }
        }
    }
    
    private func approveUser() {
        isProcessing = true
        Task {
            do {
                // Use Firebase UID if available, fallback to Swift UUID
                let userId = user.firebaseUID ?? user.id.uuidString
                try await authService.approveUser(userId: userId, approvedBy: authService.userProfile?.fullName ?? "Admin")
                await onUpdate()
                await MainActor.run {
                    isProcessing = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                }
            }
        }
    }
    
    private func rejectUser() {
        isProcessing = true
        Task {
            do {
                // Use Firebase UID if available, fallback to Swift UUID
                let userId = user.firebaseUID ?? user.id.uuidString
                try await authService.rejectUser(userId: userId, approvedBy: authService.userProfile?.fullName ?? "Admin")
                await onUpdate()
                await MainActor.run {
                    isProcessing = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                }
            }
        }
    }
    
    private func approveFamilyAccess() {
        isProcessing = true
        Task {
            do {
                // Use Firebase UID if available, fallback to Swift UUID
                let userId = user.firebaseUID ?? user.id.uuidString
                try await authService.approveFamilyAccess(userId: userId, approvedBy: authService.userProfile?.fullName ?? "Manager")
                await onUpdate()
                await MainActor.run {
                    isProcessing = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                }
            }
        }
    }
    
    private func rejectFamilyAccess() {
        isProcessing = true
        Task {
            do {
                // Use Firebase UID if available, fallback to Swift UUID
                let userId = user.firebaseUID ?? user.id.uuidString
                try await authService.rejectFamilyAccess(userId: userId, approvedBy: authService.userProfile?.fullName ?? "Manager")
                await onUpdate()
                await MainActor.run {
                    isProcessing = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                }
            }
        }
    }
}


// MARK: - Date Formatter Extensions
extension DateFormatter {
    static let mediumDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

#Preview {
    AccountVerificationView()
}
