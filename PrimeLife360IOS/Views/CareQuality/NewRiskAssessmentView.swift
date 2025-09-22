import SwiftUI
import SwiftData

struct NewRiskAssessmentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var riskType: RiskType = .falls
    @State private var riskLevel: RiskLevel = .low
    @State private var riskDescription = ""
    @State private var mitigationMeasures: [String] = []
    @State private var newMitigationMeasure = ""
    @State private var nextReviewDate = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    @State private var isSubmitting = false
    
    private var isFormValid: Bool {
        !riskDescription.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header with glassmorphism
                    headerSection
                    
                    // Basic Information
                    basicInfoSection
                    
                    // Risk Details
                    riskDetailsSection
                    
                    // Mitigation Measures
                    mitigationMeasuresSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("New Risk Assessment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createRiskAssessment()
                    }
                    .disabled(!isFormValid || isSubmitting)
                    .fontWeight(.semibold)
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
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.octagon.fill")
                    .font(.title2)
                    .foregroundStyle(.red)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Risk Assessment")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Assess and document potential risks")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Basic Information Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Basic Information", icon: "info.circle.fill")
            
            VStack(spacing: 16) {
                // Risk Type
                VStack(alignment: .leading, spacing: 8) {
                    Text("Risk Type")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Picker("Risk Type", selection: $riskType) {
                        ForEach(RiskType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.regularMaterial)
                    )
                }
                
                // Risk Level
                VStack(alignment: .leading, spacing: 8) {
                    Text("Risk Level")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Picker("Risk Level", selection: $riskLevel) {
                        ForEach(RiskLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Next Review Date
                VStack(alignment: .leading, spacing: 8) {
                    Text("Next Review Date")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    DatePicker("", selection: $nextReviewDate, displayedComponents: [.date])
                        .datePickerStyle(.compact)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Risk Details Section
    private var riskDetailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Risk Details", icon: "doc.text.fill")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Risk Description")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                TextField("Describe the identified risk in detail...", text: $riskDescription, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(5...10)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.regularMaterial)
                    )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Mitigation Measures Section
    private var mitigationMeasuresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Mitigation Measures", icon: "shield.fill")
            
            VStack(spacing: 12) {
                // Add mitigation measure
                HStack {
                    TextField("Add mitigation measure", text: $newMitigationMeasure)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.regularMaterial)
                        )
                    
                    Button("Add") {
                        if !newMitigationMeasure.isEmpty {
                            mitigationMeasures.append(newMitigationMeasure)
                            newMitigationMeasure = ""
                        }
                    }
                    .disabled(newMitigationMeasure.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                
                // Mitigation measures list
                if !mitigationMeasures.isEmpty {
                    LazyVStack(spacing: 8) {
                        ForEach(mitigationMeasures.indices, id: \.self) { index in
                            HStack {
                                Text(mitigationMeasures[index])
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                
                                Spacer()
                                
                                Button {
                                    mitigationMeasures.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.red)
                                }
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.regularMaterial)
                            )
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Helper Methods
    private func createRiskAssessment() {
        isSubmitting = true
        
        let assessment = RiskAssessment(
            riskType: riskType,
            riskLevel: riskLevel,
            description: riskDescription,
            mitigationMeasures: mitigationMeasures,
            assessedBy: "Current User", // This would be the actual logged-in user
            nextReviewDate: nextReviewDate
        )
        
        // DataManager will handle both Firebase and local storage
        
        // Save to local storage
        modelContext.insert(assessment)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            // Handle error if needed
            print("Failed to save risk assessment: \(error)")
        }
        
        isSubmitting = false
    }
}

#Preview {
    NewRiskAssessmentView()
        .modelContainer(for: [RiskAssessment.self])
}
