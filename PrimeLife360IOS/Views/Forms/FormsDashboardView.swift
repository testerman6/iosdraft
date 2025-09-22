//
//  FormsDashboardView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct FormsDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var showerForms: [ShowerDescalingForm]
    @Query private var asbestosForms: [AsbestosConditionForm]
    @Query private var ladderForms: [LadderInspectionForm]
    @Query private var lightingForms: [EmergencyLightingForm]
    @Query private var fireForms: [FireDetectionForm]
    @Query private var tankForms: [CWTankInspectionForm]
    @Query private var patForms: [PATTestingForm]
    @State private var selectedMaintenanceFormType: MaintenanceFormType?
    @State private var showingNewForm = false
    @State private var searchText = ""
    
    var allForms: [any MaintenanceForm] {
        var forms: [any MaintenanceForm] = []
        forms.append(contentsOf: showerForms)
        forms.append(contentsOf: asbestosForms)
        forms.append(contentsOf: ladderForms)
        forms.append(contentsOf: lightingForms)
        forms.append(contentsOf: fireForms)
        forms.append(contentsOf: tankForms)
        forms.append(contentsOf: patForms)
        return forms
    }
    
    var filteredForms: [any MaintenanceForm] {
        if searchText.isEmpty {
            return allForms.sorted { $0.createdAt > $1.createdAt }
        } else {
            return allForms.filter { form in
                form.title.localizedCaseInsensitiveContains(searchText) ||
                form.location.localizedCaseInsensitiveContains(searchText) ||
                form.completedBy.localizedCaseInsensitiveContains(searchText)
            }.sorted { $0.createdAt > $1.createdAt }
        }
    }
    
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                FormsHeaderView()
                
                // Search Bar
                SearchBarView(searchText: $searchText)
                
                // Forms Grid
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ForEach(MaintenanceFormType.allCases, id: \.self) { formType in
                            MaintenanceFormTypeCard(
                                formType: formType,
                                formCount: allForms.filter { $0.formType == formType }.count,
                                action: {
                                    selectedMaintenanceFormType = formType
                                    showingNewForm = true
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Recent Forms Section
                    if !filteredForms.isEmpty {
                        RecentFormsSection(forms: filteredForms)
                    }
                }
            }
            .navigationTitle("Forms")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingNewForm) {
                if let formType = selectedMaintenanceFormType {
                    FormCreationView(formType: formType)
                }
            }
        }
    }
}

// MARK: - Forms Header View
struct FormsHeaderView: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Maintenance Forms")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Fill out and submit maintenance forms")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Quick Stats
                VStack(alignment: .trailing, spacing: 4) {
                    Text("7")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text("Form Types")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .background(Color(.systemBackground))
    }
}

// MARK: - Search Bar View
struct SearchBarView: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search forms...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }
}

// MARK: - Form Type Card
struct MaintenanceFormTypeCard: View {
    let formType: MaintenanceFormType
    let formCount: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                // Icon and Count
                HStack {
                    ZStack {
                        Circle()
                            .fill(formType.color.opacity(0.1))
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: formType.icon)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(formType.color)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(formCount)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Forms")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Title and Description
                VStack(alignment: .leading, spacing: 4) {
                    Text(formType.rawValue)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Text(formType.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
                
                Spacer()
                
                // Action Button
                HStack {
                    Text("Create Form")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(formType.color)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title3)
                        .foregroundColor(formType.color)
                }
            }
            .padding(16)
            .frame(height: 180)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(formType.color.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Recent Forms Section
struct RecentFormsSection: View {
    let forms: [any MaintenanceForm]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Forms")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                NavigationLink(destination: AllFormsView()) {
                    Text("View All")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
            
            LazyVStack(spacing: 12) {
                ForEach(forms.prefix(5), id: \.id) { form in
                    FormListItem(form: form)
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Form List Item
struct FormListItem: View {
    let form: any MaintenanceForm
    
    var body: some View {
        HStack(spacing: 16) {
            // Form Icon
            ZStack {
                Circle()
                    .fill(form.formType.color.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: form.formType.icon)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(form.formType.color)
            }
            
            // Form Details
            VStack(alignment: .leading, spacing: 4) {
                Text(form.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(form.location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text("By: \(form.completedBy)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(form.date, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Status Badge
            HStack {
                Image(systemName: form.status.icon)
                    .font(.caption)
                    .foregroundColor(form.status.color)
                
                Text(form.status.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(form.status.color)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(form.status.color.opacity(0.1))
            .cornerRadius(8)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
        )
    }
}

// MARK: - All Forms View
struct AllFormsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var showerForms: [ShowerDescalingForm]
    @Query private var asbestosForms: [AsbestosConditionForm]
    @Query private var ladderForms: [LadderInspectionForm]
    @Query private var lightingForms: [EmergencyLightingForm]
    @Query private var fireForms: [FireDetectionForm]
    @Query private var tankForms: [CWTankInspectionForm]
    @Query private var patForms: [PATTestingForm]
    @State private var searchText = ""
    @State private var selectedMaintenanceFormType: MaintenanceFormType?
    
    var allForms: [any MaintenanceForm] {
        var forms: [any MaintenanceForm] = []
        forms.append(contentsOf: showerForms)
        forms.append(contentsOf: asbestosForms)
        forms.append(contentsOf: ladderForms)
        forms.append(contentsOf: lightingForms)
        forms.append(contentsOf: fireForms)
        forms.append(contentsOf: tankForms)
        forms.append(contentsOf: patForms)
        return forms
    }
    
    var filteredForms: [any MaintenanceForm] {
        var filtered = allForms
        
        if let selectedType = selectedMaintenanceFormType {
            filtered = filtered.filter { $0.formType == selectedType }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { form in
                form.title.localizedCaseInsensitiveContains(searchText) ||
                form.location.localizedCaseInsensitiveContains(searchText) ||
                form.completedBy.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered.sorted { $0.createdAt > $1.createdAt }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Filter Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterChip(
                        title: "All",
                        isSelected: selectedMaintenanceFormType == nil,
                        action: { selectedMaintenanceFormType = nil }
                    )
                    
                    ForEach(MaintenanceFormType.allCases, id: \.self) { formType in
                        FilterChip(
                            title: formType.rawValue,
                            isSelected: selectedMaintenanceFormType == formType,
                            action: { selectedMaintenanceFormType = formType }
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 16)
            
            // Forms List
            if filteredForms.isEmpty {
                EmptyFormsView()
            } else {
                List(filteredForms, id: \.id) { form in
                    FormListItem(form: form)
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowSeparator(.hidden)
                }
                .listStyle(PlainListStyle())
            }
        }
        .navigationTitle("All Forms")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "Search forms...")
    }
}


// MARK: - Empty Forms View
struct EmptyFormsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Forms Found")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Create your first maintenance form to get started")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

// MARK: - Scale Button Style
// ScaleButtonStyle is now defined in Extensions/ButtonStyles.swift

#Preview {
    FormsDashboardView()
        .modelContainer(for: [ShowerDescalingForm.self, AsbestosConditionForm.self, LadderInspectionForm.self, EmergencyLightingForm.self, FireDetectionForm.self, CWTankInspectionForm.self, PATTestingForm.self], inMemory: true)
}
