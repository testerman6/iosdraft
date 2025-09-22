//
//  StaffListView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct StaffListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var staff: [Staff]
    
    @State private var searchText = ""
    @State private var selectedDepartment: Department?
    @State private var selectedRole: StaffRole?
    @State private var selectedEmploymentType: EmploymentType?
    @State private var showingAddStaff = false
    @State private var showingStaffDetails = false
    @State private var selectedStaff: Staff?
    @State private var sortOption: SortOption = .name
    
    enum SortOption: String, CaseIterable {
        case name = "Name"
        case role = "Role"
        case department = "Department"
        case hireDate = "Hire Date"
        case status = "Status"
    }
    
    var filteredStaff: [Staff] {
        var filtered = staff
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { staffMember in
                staffMember.fullName.localizedCaseInsensitiveContains(searchText) ||
                staffMember.email.localizedCaseInsensitiveContains(searchText) ||
                staffMember.employeeId.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by department
        if let department = selectedDepartment {
            filtered = filtered.filter { $0.department == department }
        }
        
        // Filter by role
        if let role = selectedRole {
            filtered = filtered.filter { $0.role == role }
        }
        
        // Filter by employment type
        if let employmentType = selectedEmploymentType {
            filtered = filtered.filter { $0.employmentType == employmentType }
        }
        
        // Sort
        switch sortOption {
        case .name:
            filtered = filtered.sorted { $0.fullName < $1.fullName }
        case .role:
            filtered = filtered.sorted { $0.role.rawValue < $1.role.rawValue }
        case .department:
            filtered = filtered.sorted { $0.department.rawValue < $1.department.rawValue }
        case .hireDate:
            filtered = filtered.sorted { $0.hireDate > $1.hireDate }
        case .status:
            filtered = filtered.sorted { $0.isActive && !$1.isActive }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with filters
                headerSection
                
                // Staff list
                if filteredStaff.isEmpty {
                    EmptyStateView(selectedTab: .active)
                } else {
                    List {
                        ForEach(filteredStaff) { staffMember in
                            StaffRowView(staff: staffMember) {
                                selectedStaff = staffMember
                                showingStaffDetails = true
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Staff")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddStaff = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddStaff) {
            AddStaffMemberView()
        }
        .sheet(isPresented: $showingStaffDetails) {
            if let staff = selectedStaff {
                StaffDetailView(staff: staff)
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Search bar
            ModernSearchBar(searchText: $searchText)
            
            // Filters
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Department filter
                    Menu {
                        Button("All Departments") {
                            selectedDepartment = nil
                        }
                        
                        ForEach(Department.allCases, id: \.self) { department in
                            Button(department.rawValue) {
                                selectedDepartment = department
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedDepartment?.rawValue ?? "All Departments")
                                .font(.system(size: 14, weight: .medium))
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(20)
                    }
                    
                    // Role filter
                    Menu {
                        Button("All Roles") {
                            selectedRole = nil
                        }
                        
                        ForEach(StaffRole.allCases, id: \.self) { role in
                            Button(role.rawValue) {
                                selectedRole = role
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedRole?.rawValue ?? "All Roles")
                                .font(.system(size: 14, weight: .medium))
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(20)
                    }
                    
                    // Employment type filter
                    Menu {
                        Button("All Types") {
                            selectedEmploymentType = nil
                        }
                        
                        ForEach(EmploymentType.allCases, id: \.self) { type in
                            Button(type.rawValue) {
                                selectedEmploymentType = type
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedEmploymentType?.rawValue ?? "All Types")
                                .font(.system(size: 14, weight: .medium))
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(20)
                    }
                    
                    // Sort option
                    Menu {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Button(option.rawValue) {
                                sortOption = option
                            }
                        }
                    } label: {
                        HStack {
                            Text("Sort: \(sortOption.rawValue)")
                                .font(.system(size: 14, weight: .medium))
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(20)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

// MARK: - Staff Row View
struct StaffRowView: View {
    let staff: Staff
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Profile photo or placeholder
                if let photoData = staff.profilePhoto,
                   let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(staff.fullName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if staff.isActive {
                            Text("Active")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.green)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(4)
                        } else {
                            Text("Inactive")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.red)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(staff.role.rawValue)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text(staff.department.rawValue)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(staff.employmentType.rawValue)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("ID: \(staff.employeeId)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("Hired: \(staff.hireDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Staff Detail View
struct StaffDetailView: View {
    let staff: Staff
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile header
                    profileHeader
                    
                    // Basic information
                    basicInfoSection
                    
                    // Employment details
                    employmentSection
                    
                    // Contact information
                    contactSection
                    
                    // Qualifications
                    qualificationsSection
                }
                .padding()
            }
            .navigationTitle("Staff Details")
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
    
    private var profileHeader: some View {
        ModernCard {
            VStack(spacing: 16) {
                // Profile photo
                if let photoData = staff.profilePhoto,
                   let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.blue)
                }
                
                VStack(spacing: 4) {
                    Text(staff.fullName)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(staff.role.rawValue)
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                    
                    Text(staff.department.rawValue)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 16) {
                    statusBadge("Active", staff.isActive ? .green : .red)
                    statusBadge(staff.employmentType.rawValue, .blue)
                }
            }
            .padding()
        }
    }
    
    private var basicInfoSection: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 16) {
                ModernSectionHeader(title: "Basic Information")
                
                VStack(alignment: .leading, spacing: 12) {
                    detailRow("Employee ID", staff.employeeId)
                    detailRow("Email", staff.email)
                    detailRow("Phone", staff.phoneNumber)
                    if !staff.address.isEmpty {
                        detailRow("Address", staff.address)
                    }
                }
            }
            .padding()
        }
    }
    
    private var employmentSection: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 16) {
                ModernSectionHeader(title: "Employment Details")
                
                VStack(alignment: .leading, spacing: 12) {
                    detailRow("Role", staff.role.rawValue)
                    detailRow("Department", staff.department.rawValue)
                    detailRow("Employment Type", staff.employmentType.rawValue)
                    detailRow("Hire Date", staff.hireDate.formatted(date: .abbreviated, time: .omitted))
                    detailRow("Hourly Rate", "£\(String(format: "%.2f", staff.hourlyRate))")
                    if let salary = staff.salary {
                        detailRow("Salary", "£\(String(format: "%.2f", salary))")
                    }
                    if !staff.niNumber.isEmpty {
                        detailRow("NI Number", staff.niNumber)
                    }
                    if !staff.taxCode.isEmpty {
                        detailRow("Tax Code", staff.taxCode)
                    }
                }
            }
            .padding()
        }
    }
    
    private var contactSection: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 16) {
                ModernSectionHeader(title: "Emergency Contacts")
                
                if staff.emergencyContacts.isEmpty {
                    Text("No emergency contacts on file")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(staff.emergencyContacts, id: \.id) { contact in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(contact.name)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text(contact.relationship)
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                                
                                Text(contact.phoneNumber)
                                    .font(.system(size: 14))
                                    .foregroundColor(.blue)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    private var qualificationsSection: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 16) {
                ModernSectionHeader(title: "Qualifications")
                
                if staff.qualifications.isEmpty {
                    Text("No qualifications on file")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(staff.qualifications, id: \.id) { qualification in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(qualification.qualificationName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text(qualification.issuingBody)
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Text("Issued: \(qualification.issueDate.formatted(date: .abbreviated, time: .omitted))")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    if let expiryDate = qualification.expiryDate {
                                        Text("Expires: \(expiryDate.formatted(date: .abbreviated, time: .omitted))")
                                            .font(.system(size: 12))
                                            .foregroundColor(expiryDate < Date() ? .red : .secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    private func statusBadge(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(color)
            .cornerRadius(12)
    }
    
    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
        }
    }
}

#Preview {
    StaffListView()
        .modelContainer(for: [Staff.self], inMemory: true)
}
