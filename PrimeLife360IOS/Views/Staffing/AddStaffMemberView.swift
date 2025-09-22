//
//  AddStaffMemberView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import PhotosUI

struct AddStaffMemberView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var dataManager: DataManager
    
    // MARK: - Form State
    @State private var employeeId = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var phoneNumber = ""
    @State private var address = ""
    @State private var selectedRole: StaffRole = .careAssistant
    @State private var selectedDepartment: Department = .care
    @State private var selectedEmploymentType: EmploymentType = .fullTime
    @State private var hireDate = Date()
    @State private var hourlyRate = ""
    @State private var niNumber = ""
    @State private var taxCode = ""
    
    // MARK: - Emergency Contacts
    @State private var emergencyContactName = ""
    @State private var emergencyContactRelationship = ""
    @State private var emergencyContactPhone = ""
    @State private var emergencyContactEmail = ""
    
    // MARK: - Next of Kin
    @State private var nextOfKinName = ""
    @State private var nextOfKinRelationship = ""
    @State private var nextOfKinPhone = ""
    @State private var nextOfKinAddress = ""
    
    // MARK: - Banking Details
    @State private var bankName = ""
    @State private var accountNumber = ""
    @State private var sortCode = ""
    @State private var accountHolderName = ""
    
    // MARK: - DBS Check
    @State private var dbsCheckNumber = ""
    @State private var dbsIssueDate = Date()
    @State private var dbsExpiryDate = Date()
    @State private var selectedDBSStatus: DBSCheckStatus = .pending
    @State private var selectedDBSLevel: DBSCheckLevel = .enhanced
    
    // MARK: - Right to Work
    @State private var selectedRightToWorkType: RightToWorkType = .passport
    @State private var rightToWorkNumber = ""
    @State private var rightToWorkIssueDate = Date()
    @State private var rightToWorkExpiryDate: Date?
    @State private var issuingCountry = "United Kingdom"
    
    // MARK: - UI State
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var profilePhotoData: Data?
    @State private var currentStep = 0
    @State private var isLoading = false
    @State private var showingSuccessAlert = false
    @State private var errorMessage = ""
    @State private var showingErrorAlert = false
    
    private let steps = [
        "Personal Info",
        "Employment",
        "Emergency Contacts",
        "Banking & Documents",
        "Review & Save"
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Indicator
                progressIndicator
                
                // Form Content
                TabView(selection: $currentStep) {
                    personalInfoStep
                        .tag(0)
                    
                    employmentStep
                        .tag(1)
                    
                    emergencyContactsStep
                        .tag(2)
                    
                    bankingDocumentsStep
                        .tag(3)
                    
                    reviewStep
                        .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Navigation Buttons
                navigationButtons
            }
            .navigationTitle("Add Staff Member")
            .navigationBarTitleDisplayMode(.inline)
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
        }
        .alert("Success", isPresented: $showingSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Staff member has been added successfully!")
        }
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Progress Indicator
    private var progressIndicator: some View {
        VStack(spacing: 8) {
            HStack {
                ForEach(0..<steps.count, id: \.self) { index in
                    Circle()
                        .fill(index <= currentStep ? Color.blue : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                        .animation(.easeInOut(duration: 0.3), value: currentStep)
                }
            }
            
            Text(steps[currentStep])
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Personal Info Step
    private var personalInfoStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Profile Photo
                profilePhotoSection
                
                // Basic Information
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Basic Information")
                        
                        ModernTextField(
                            title: "Employee ID",
                            placeholder: "Enter employee ID",
                            text: $employeeId
                        )
                        
                        HStack(spacing: 16) {
                            ModernTextField(
                                title: "First Name",
                                placeholder: "Enter first name",
                                text: $firstName
                            )
                            
                            ModernTextField(
                                title: "Last Name",
                                placeholder: "Enter last name",
                                text: $lastName
                            )
                        }
                        
                        ModernTextField(
                            title: "Email Address",
                            placeholder: "Enter email address",
                            text: $email,
                            keyboardType: .emailAddress
                        )
                        
                        ModernTextField(
                            title: "Phone Number",
                            placeholder: "Enter phone number",
                            text: $phoneNumber,
                            keyboardType: .phonePad
                        )
                        
                        ModernTextField(
                            title: "Address",
                            placeholder: "Enter full address",
                            text: $address
                        )
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Employment Step
    private var employmentStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Employment Details")
                        
                        ModernPicker(
                            title: "Role",
                            selection: $selectedRole,
                            options: StaffRole.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        ModernPicker(
                            title: "Department",
                            selection: $selectedDepartment,
                            options: Department.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        ModernPicker(
                            title: "Employment Type",
                            selection: $selectedEmploymentType,
                            options: EmploymentType.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        ModernDatePicker(
                            title: "Hire Date",
                            date: $hireDate,
                            displayedComponents: .date
                        )
                        
                        ModernTextField(
                            title: "Hourly Rate (£)",
                            placeholder: "Enter hourly rate",
                            text: $hourlyRate,
                            keyboardType: .decimalPad
                        )
                        
                        HStack(spacing: 16) {
                            ModernTextField(
                                title: "NI Number",
                                placeholder: "Enter NI number",
                                text: $niNumber
                            )
                            
                            ModernTextField(
                                title: "Tax Code",
                                placeholder: "Enter tax code",
                                text: $taxCode
                            )
                        }
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Emergency Contacts Step
    private var emergencyContactsStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Emergency Contact
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Emergency Contact")
                        
                        ModernTextField(
                            title: "Full Name",
                            placeholder: "Enter full name",
                            text: $emergencyContactName
                        )
                        
                        ModernTextField(
                            title: "Relationship",
                            placeholder: "e.g., Spouse, Parent, Sibling",
                            text: $emergencyContactRelationship
                        )
                        
                        ModernTextField(
                            title: "Phone Number",
                            placeholder: "Enter phone number",
                            text: $emergencyContactPhone,
                            keyboardType: .phonePad
                        )
                        
                        ModernTextField(
                            title: "Email (Optional)",
                            placeholder: "Enter email address",
                            text: $emergencyContactEmail,
                            keyboardType: .emailAddress
                        )
                    }
                    .padding()
                }
                
                // Next of Kin
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Next of Kin")
                        
                        ModernTextField(
                            title: "Full Name",
                            placeholder: "Enter full name",
                            text: $nextOfKinName
                        )
                        
                        ModernTextField(
                            title: "Relationship",
                            placeholder: "e.g., Spouse, Parent, Sibling",
                            text: $nextOfKinRelationship
                        )
                        
                        ModernTextField(
                            title: "Phone Number",
                            placeholder: "Enter phone number",
                            text: $nextOfKinPhone,
                            keyboardType: .phonePad
                        )
                        
                        ModernTextField(
                            title: "Address",
                            placeholder: "Enter full address",
                            text: $nextOfKinAddress
                        )
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Banking & Documents Step
    private var bankingDocumentsStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Banking Details
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Banking Details")
                        
                        ModernTextField(
                            title: "Bank Name",
                            placeholder: "Enter bank name",
                            text: $bankName
                        )
                        
                        ModernTextField(
                            title: "Account Holder Name",
                            placeholder: "Enter account holder name",
                            text: $accountHolderName
                        )
                        
                        HStack(spacing: 16) {
                            ModernTextField(
                                title: "Account Number",
                                placeholder: "Enter account number",
                                text: $accountNumber,
                                keyboardType: .numberPad
                            )
                            
                            ModernTextField(
                                title: "Sort Code",
                                placeholder: "XX-XX-XX",
                                text: $sortCode,
                                keyboardType: .numberPad
                            )
                        }
                    }
                    .padding()
                }
                
                // DBS Check
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "DBS Check")
                        
                        ModernTextField(
                            title: "DBS Check Number",
                            placeholder: "Enter DBS check number",
                            text: $dbsCheckNumber
                        )
                        
                        HStack(spacing: 16) {
                            ModernPicker(
                                title: "Status",
                                selection: $selectedDBSStatus,
                                options: DBSCheckStatus.allCases,
                                displayText: { $0.rawValue }
                            )
                            
                            ModernPicker(
                                title: "Level",
                                selection: $selectedDBSLevel,
                                options: DBSCheckLevel.allCases,
                                displayText: { $0.rawValue }
                            )
                        }
                        
                        HStack(spacing: 16) {
                            ModernDatePicker(
                                title: "Issue Date",
                                date: $dbsIssueDate,
                                displayedComponents: .date
                            )
                            
                            ModernDatePicker(
                                title: "Expiry Date",
                                date: $dbsExpiryDate,
                                displayedComponents: .date
                            )
                        }
                    }
                    .padding()
                }
                
                // Right to Work
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Right to Work")
                        
                        ModernPicker(
                            title: "Document Type",
                            selection: $selectedRightToWorkType,
                            options: RightToWorkType.allCases,
                            displayText: { $0.rawValue }
                        )
                        
                        ModernTextField(
                            title: "Document Number",
                            placeholder: "Enter document number",
                            text: $rightToWorkNumber
                        )
                        
                        HStack(spacing: 16) {
                            ModernDatePicker(
                                title: "Issue Date",
                                date: $rightToWorkIssueDate,
                                displayedComponents: .date
                            )
                            
                            if selectedRightToWorkType != .passport {
                                ModernDatePicker(
                                    title: "Expiry Date",
                                    date: Binding(
                                        get: { rightToWorkExpiryDate ?? Date() },
                                        set: { rightToWorkExpiryDate = $0 }
                                    ),
                                    displayedComponents: .date
                                )
                            }
                        }
                        
                        ModernTextField(
                            title: "Issuing Country",
                            placeholder: "Enter issuing country",
                            text: $issuingCountry
                        )
                    }
                    .padding()
                }
            }
            .padding()
        }
    }
    
    // MARK: - Review Step
    private var reviewStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                ModernCard {
                    VStack(spacing: 16) {
                        ModernSectionHeader(title: "Review Information")
                        
                        VStack(alignment: .leading, spacing: 12) {
                            reviewRow("Employee ID", employeeId)
                            reviewRow("Name", "\(firstName) \(lastName)")
                            reviewRow("Email", email)
                            reviewRow("Phone", phoneNumber)
                            reviewRow("Role", selectedRole.rawValue)
                            reviewRow("Department", selectedDepartment.rawValue)
                            reviewRow("Employment Type", selectedEmploymentType.rawValue)
                            reviewRow("Hourly Rate", "£\(hourlyRate)")
                        }
                    }
                    .padding()
                }
                
                if isLoading {
                    LoadingView(message: "Saving staff member...")
                } else {
                    GradientButton(
                        title: "Save Staff Member",
                        icon: "person.badge.plus",
                        gradient: LinearGradient(
                            colors: [Color.green, Color.green.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    ) {
                        saveStaffMember()
                    }
                    .padding(.horizontal)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Profile Photo Section
    private var profilePhotoSection: some View {
        ModernCard {
            VStack(spacing: 16) {
                ModernSectionHeader(title: "Profile Photo")
                
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    VStack(spacing: 12) {
                        if let profilePhotoData = profilePhotoData,
                           let uiImage = UIImage(data: profilePhotoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.blue)
                        }
                        
                        Text("Tap to add photo")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding()
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    profilePhotoData = data
                }
            }
        }
    }
    
    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentStep > 0 {
                GradientButton(
                    title: "Previous",
                    icon: "chevron.left",
                    gradient: LinearGradient(
                        colors: [Color.gray, Color.gray.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                ) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep -= 1
                    }
                }
            }
            
            Spacer()
            
            if currentStep < steps.count - 1 {
                GradientButton(title: "Next", icon: "chevron.right") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep += 1
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 16)
    }
    
    // MARK: - Helper Methods
    private func reviewRow(_ title: String, _ value: String) -> some View {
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
    
    private func saveStaffMember() {
        guard validateForm() else { return }
        
        isLoading = true
        
        // Create staff member
        let staff = Staff(
            employeeId: employeeId,
            firstName: firstName,
            lastName: lastName,
            email: email,
            phoneNumber: phoneNumber,
            role: selectedRole,
            department: selectedDepartment,
            employmentType: selectedEmploymentType,
            hourlyRate: Double(hourlyRate) ?? 0.0,
            hireDate: hireDate
        )
        
        // Set additional properties
        staff.address = address
        staff.profilePhoto = profilePhotoData
        staff.niNumber = niNumber
        staff.taxCode = taxCode
        
        // Create emergency contact
        if !emergencyContactName.isEmpty {
            let emergencyContact = EmergencyContact(
                name: emergencyContactName,
                relationship: emergencyContactRelationship,
                phoneNumber: emergencyContactPhone,
                email: emergencyContactEmail.isEmpty ? nil : emergencyContactEmail,
                isPrimary: true
            )
            staff.emergencyContacts.append(emergencyContact)
        }
        
        // Create next of kin
        if !nextOfKinName.isEmpty {
            let nextOfKin = NextOfKin(
                name: nextOfKinName,
                relationship: nextOfKinRelationship,
                phoneNumber: nextOfKinPhone,
                address: nextOfKinAddress
            )
            staff.nextOfKin = nextOfKin
        }
        
        // Create banking details
        if !bankName.isEmpty {
            let bankingDetails = BankingDetails(
                bankName: bankName,
                accountNumber: accountNumber,
                sortCode: sortCode,
                accountHolderName: accountHolderName
            )
            staff.bankingDetails = bankingDetails
        }
        
        // Create DBS check
        if !dbsCheckNumber.isEmpty {
            let dbsCheck = DBSCheck(
                checkNumber: dbsCheckNumber,
                issueDate: dbsIssueDate,
                expiryDate: dbsExpiryDate,
                status: selectedDBSStatus,
                level: selectedDBSLevel
            )
            staff.dbsCheck = dbsCheck
        }
        
        // Create right to work document
        if !rightToWorkNumber.isEmpty {
            let rightToWork = RightToWorkDocument(
                documentType: selectedRightToWorkType,
                documentNumber: rightToWorkNumber,
                issueDate: rightToWorkIssueDate,
                expiryDate: rightToWorkExpiryDate,
                issuingCountry: issuingCountry
            )
            staff.rightToWork = rightToWork
        }
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveStaff(staff)
            
            await MainActor.run {
                isLoading = false
                showingSuccessAlert = true
            }
        }
    }
    
    private func validateForm() -> Bool {
        if employeeId.isEmpty {
            errorMessage = "Employee ID is required"
            showingErrorAlert = true
            return false
        }
        
        if firstName.isEmpty {
            errorMessage = "First name is required"
            showingErrorAlert = true
            return false
        }
        
        if lastName.isEmpty {
            errorMessage = "Last name is required"
            showingErrorAlert = true
            return false
        }
        
        if email.isEmpty {
            errorMessage = "Email is required"
            showingErrorAlert = true
            return false
        }
        
        if phoneNumber.isEmpty {
            errorMessage = "Phone number is required"
            showingErrorAlert = true
            return false
        }
        
        if hourlyRate.isEmpty {
            errorMessage = "Hourly rate is required"
            showingErrorAlert = true
            return false
        }
        
        return true
    }
}

#Preview {
    AddStaffMemberView()
        .modelContainer(for: [Staff.self, EmergencyContact.self, NextOfKin.self, BankingDetails.self, DBSCheck.self, RightToWorkDocument.self], inMemory: true)
}
