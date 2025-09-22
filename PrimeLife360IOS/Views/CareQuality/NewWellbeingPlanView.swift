import SwiftUI
import SwiftData
import PhotosUI

struct NewWellbeingPlanView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var selectedResident: Resident?
    @State private var residents: [Resident] = []
    @State private var title = ""
    @State private var careDescription = ""
    @State private var careGoals: [String] = []
    @State private var newCareGoal = ""
    @State private var dietaryRequirements = ""
    @State private var mobilityRequirements = ""
    @State private var socialNeeds = ""
    @State private var pronouns = ""
    @State private var likesAndPreferences = ""
    @State private var encouragementStrategies = ""
    @State private var showingTemplates = false
    @State private var selectedTemplateCategory: TemplateCategory = .careGoals
    @State private var nextReviewDate = Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date()
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var photoData: [Data] = []
    @State private var showingPhotoPicker = false
    @State private var isSubmitting = false
    
    // Wellbeing tracking states
    @State private var moodTrackingEnabled = true
    @State private var activityTrackingEnabled = true
    @State private var mealTrackingEnabled = true
    @State private var familyUpdatesEnabled = true
    
    private var isFormValid: Bool {
        selectedResident != nil && !title.isEmpty && !careDescription.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header with glassmorphism
                    headerSection
                    
                    // Resident Information
                    residentInfoSection
                    
                    // Wellbeing Plan Details
                    wellbeingPlanSection
                    
                    // Care Goals
                    careGoalsSection
                    
                    // Holistic Care Requirements
                    holisticCareSection
                    
                    // Personal Information
                    personalInformationSection
                    
                    // Encouragement Strategies
                    encouragementStrategiesSection
                    
                    // Wellbeing Tracking Features
                    wellbeingTrackingSection
                    
                    // Photo Documentation
                    photoSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.95),
                        Color.blue.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .navigationTitle("New Wellbeing Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createWellbeingPlan()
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
        .onAppear {
            Task {
                await loadResidents()
            }
        }
        }
        .photosPicker(
            isPresented: $showingPhotoPicker,
            selection: $selectedPhotos,
            maxSelectionCount: 5,
            matching: .images
        )
        .onChange(of: selectedPhotos) { _, newValue in
            Task {
                await loadPhotos()
            }
        }
        .sheet(isPresented: $showingTemplates) {
            TemplateSelectionView(
                category: selectedTemplateCategory,
                onTemplateSelected: { template in
                    applyTemplate(template)
                }
            )
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundStyle(.pink)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Wellbeing Plan")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Create a holistic care plan focused on wellbeing")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Resident Information Section
    private var residentInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Resident Information", icon: "person.circle.fill")
            
            VStack(spacing: 16) {
                // Resident Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Select Resident")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Menu {
                        ForEach(residents, id: \.id) { resident in
                            Button(action: {
                                selectedResident = resident
                            }) {
                                HStack {
                                    Text("\(resident.fullName) - Room \(resident.roomNumber)")
                                    Spacer()
                                    if selectedResident?.id == resident.id {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            if let resident = selectedResident {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(resident.fullName)
                                        .foregroundStyle(.primary)
                                    Text("Room \(resident.roomNumber) • \(resident.careLevel.rawValue)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } else {
                                Text("Select a resident")
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .foregroundStyle(.secondary)
                                .font(.caption)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.blue.opacity(0.3), lineWidth: 1)
                                )
                        )
                    }
                }
                
                // Plan Title
                VStack(alignment: .leading, spacing: 8) {
                    Text("Plan Title")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    TextField("e.g., John's Holistic Wellbeing Plan", text: $title)
                        .textFieldStyle(.plain)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.blue.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
                
                // Next Review Date
                VStack(alignment: .leading, spacing: 8) {
                    Text("Next Review Date")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    DatePicker("", selection: $nextReviewDate, displayedComponents: [.date])
                        .datePickerStyle(.compact)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.blue.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Wellbeing Plan Section
    private var wellbeingPlanSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Wellbeing Plan Overview", icon: "doc.text.fill")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Plan Description")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                TextField("Describe the holistic approach to this resident's wellbeing, including their preferences, interests, and unique needs...", text: $careDescription, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(5...12)
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.regularMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.blue.opacity(0.3), lineWidth: 1)
                            )
                    )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Care Goals Section
    private var careGoalsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(title: "Wellbeing Goals", icon: "target")
            
            VStack(spacing: 16) {
                // Add care goal with template button
                VStack(spacing: 12) {
                    HStack {
                        Text("Add Wellbeing Goal")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Button {
                            selectedTemplateCategory = .careGoals
                            showingTemplates = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "text.bubble.fill")
                                Text("Templates")
                            }
                            .font(.caption)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.blue)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    
                    VStack(spacing: 8) {
                        TextField("Enter a wellbeing goal for this resident...", text: $newCareGoal, axis: .vertical)
                            .textFieldStyle(.plain)
                            .lineLimit(2...6)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.regularMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(.blue.opacity(0.3), lineWidth: 1)
                                    )
                            )
                        
                        HStack {
                            Spacer()
                            
                            Button("Add Goal") {
                                if !newCareGoal.isEmpty {
                                    careGoals.append(newCareGoal)
                                    newCareGoal = ""
                                }
                            }
                            .disabled(newCareGoal.isEmpty)
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                }
                
                // Care goals list
                if !careGoals.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Current Goals (\(careGoals.count))")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        
                        LazyVStack(spacing: 12) {
                            ForEach(careGoals.indices, id: \.self) { index in
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: "target")
                                        .font(.title3)
                                        .foregroundStyle(.blue)
                                        .padding(.top, 2)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(careGoals[index])
                                            .font(.subheadline)
                                            .foregroundStyle(.primary)
                                            .multilineTextAlignment(.leading)
                                        
                                        Text("Goal \(index + 1)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Button {
                                        careGoals.remove(at: index)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.title3)
                                            .foregroundStyle(.red)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.regularMaterial)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(.blue.opacity(0.2), lineWidth: 1)
                                        )
                                )
                            }
                        }
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Holistic Care Section
    private var holisticCareSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Holistic Care Requirements", icon: "leaf.fill")
            
            VStack(spacing: 16) {
                // Dietary Requirements
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Dietary Preferences & Requirements")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Button {
                            selectedTemplateCategory = .dietary
                            showingTemplates = true
                        } label: {
                            Image(systemName: "text.bubble.fill")
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    
                    TextField("Food preferences, allergies, cultural requirements...", text: $dietaryRequirements, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...8)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.green.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
                
                // Mobility Requirements
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Mobility & Physical Needs")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Button {
                            selectedTemplateCategory = .mobility
                            showingTemplates = true
                        } label: {
                            Image(systemName: "text.bubble.fill")
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    
                    TextField("Mobility aids, exercise preferences, physical limitations...", text: $mobilityRequirements, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...8)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.orange.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
                
                // Social Needs
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Social & Emotional Needs")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Button {
                            selectedTemplateCategory = .social
                            showingTemplates = true
                        } label: {
                            Image(systemName: "text.bubble.fill")
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    
                    TextField("Social preferences, family connections, emotional support needs...", text: $socialNeeds, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...8)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.purple.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Personal Information Section
    private var personalInformationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Personal Information", icon: "person.circle.fill")
            
            VStack(spacing: 16) {
                // Pronouns
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pronouns")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    TextField("e.g., she/her, he/him, they/them", text: $pronouns)
                        .textFieldStyle(.plain)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.blue.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
                
                // Likes and Preferences
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Likes & Preferences")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Button {
                            selectedTemplateCategory = .likes
                            showingTemplates = true
                        } label: {
                            Image(systemName: "text.bubble.fill")
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    
                    TextField("What does the resident enjoy? Favorite activities, foods, music, etc.", text: $likesAndPreferences, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...8)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.pink.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Encouragement Strategies Section
    private var encouragementStrategiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Encouragement Strategies", icon: "heart.fill")
            
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Best Ways to Encourage")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Button {
                            selectedTemplateCategory = .encouragement
                            showingTemplates = true
                        } label: {
                            Image(systemName: "text.bubble.fill")
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    
                    TextField("What motivates the resident? How do they respond best to encouragement?", text: $encouragementStrategies, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...8)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.green.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Wellbeing Tracking Section
    private var wellbeingTrackingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Wellbeing Tracking Features", icon: "chart.line.uptrend.xyaxis")
            
            VStack(spacing: 16) {
                // Mood Tracking
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Mood Tracking")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Text("Track daily mood and emotional wellbeing")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $moodTrackingEnabled)
                        .toggleStyle(.switch)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.regularMaterial)
                )
                
                // Activity Tracking
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Activity Engagement")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Text("Monitor participation in activities and social events")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $activityTrackingEnabled)
                        .toggleStyle(.switch)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.regularMaterial)
                )
                
                // Meal Tracking
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Meal & Nutrition Tracking")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Text("Track meals enjoyed and nutritional intake")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $mealTrackingEnabled)
                        .toggleStyle(.switch)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.regularMaterial)
                )
                
                // Family Updates
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Family Updates")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Text("Share positive moments and milestones with family")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $familyUpdatesEnabled)
                        .toggleStyle(.switch)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.regularMaterial)
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Photo Section
    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Life Story Photos", icon: "camera.fill")
            
            VStack(spacing: 12) {
                Button {
                    showingPhotoPicker = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                        
                        Text("Add Photos")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.blue)
                        
                        Spacer()
                        
                        Text("Family photos, favorite places, memories")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.regularMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(.blue, lineWidth: 1)
                            )
                    )
                }
                
                if !photoData.isEmpty {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach(photoData.indices, id: \.self) { index in
                            if let image = UIImage(data: photoData[index]) {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 80, height: 80)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(
                                        Button {
                                            photoData.remove(at: index)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.white)
                                                .background(.black.opacity(0.6), in: Circle())
                                        }
                                        .padding(4),
                                        alignment: .topTrailing
                                    )
                            }
                        }
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Helper Methods
    private func loadResidents() async {
        residents = await dataManager.loadResidents()
        
        // If no residents are loaded, create some test data
        if residents.isEmpty {
            let testDataService = TestDataService.shared
            residents = testDataService.createSampleResidents()
        }
    }
    
    private func loadPhotos() async {
        photoData.removeAll()
        
        for item in selectedPhotos {
            if let data = try? await item.loadTransferable(type: Data.self) {
                photoData.append(data)
            }
        }
    }
    
    private func createWellbeingPlan() {
        guard let selectedResident = selectedResident else { return }
        
        isSubmitting = true
        
        let carePlan = CarePlan(
            residentId: selectedResident.id,
            residentName: selectedResident.fullName,
            title: title,
            careDescription: careDescription,
            careGoals: careGoals,
            dietaryRequirements: dietaryRequirements.isEmpty ? nil : dietaryRequirements,
            mobilityRequirements: mobilityRequirements.isEmpty ? nil : mobilityRequirements,
            socialNeeds: socialNeeds.isEmpty ? nil : socialNeeds,
            pronouns: pronouns.isEmpty ? nil : pronouns,
            likesAndPreferences: likesAndPreferences.isEmpty ? nil : likesAndPreferences,
            encouragementStrategies: encouragementStrategies.isEmpty ? nil : encouragementStrategies,
            nextReviewDate: nextReviewDate,
            createdBy: "Current User" // This would be the actual logged-in user
        )
        
        // DataManager will handle both Firebase and local storage
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveCarePlan(carePlan)
            
            await MainActor.run {
                dismiss()
            }
        }
        
        isSubmitting = false
    }
    
    private func applyTemplate(_ template: String) {
        switch selectedTemplateCategory {
        case .careGoals:
            if newCareGoal.isEmpty {
                newCareGoal = template
            } else {
                newCareGoal += "\n" + template
            }
        case .dietary:
            if dietaryRequirements.isEmpty {
                dietaryRequirements = template
            } else {
                dietaryRequirements += "\n" + template
            }
        case .mobility:
            if mobilityRequirements.isEmpty {
                mobilityRequirements = template
            } else {
                mobilityRequirements += "\n" + template
            }
        case .social:
            if socialNeeds.isEmpty {
                socialNeeds = template
            } else {
                socialNeeds += "\n" + template
            }
        case .likes:
            if likesAndPreferences.isEmpty {
                likesAndPreferences = template
            } else {
                likesAndPreferences += "\n" + template
            }
        case .encouragement:
            if encouragementStrategies.isEmpty {
                encouragementStrategies = template
            } else {
                encouragementStrategies += "\n" + template
            }
        case .diary:
            // This will be used in the diary view
            break
        }
    }
}

// MARK: - Template Models

enum TemplateCategory: String, CaseIterable {
    case careGoals = "Care Goals"
    case dietary = "Dietary"
    case mobility = "Mobility"
    case social = "Social"
    case likes = "Likes & Preferences"
    case encouragement = "Encouragement"
    case diary = "Diary"
    
    var templates: [String] {
        switch self {
        case .careGoals:
            return [
                "Maintain independence in daily activities",
                "Improve social engagement and reduce isolation",
                "Enhance physical mobility and strength",
                "Support emotional wellbeing and mental health",
                "Encourage participation in meaningful activities",
                "Promote healthy eating and nutrition",
                "Maintain cognitive function and memory",
                "Build positive relationships with staff and residents",
                "Support spiritual and cultural needs",
                "Ensure safety and prevent falls"
            ]
        case .dietary:
            return [
                "Prefers traditional home-cooked meals",
                "Has specific cultural dietary requirements",
                "Requires soft or pureed foods due to swallowing difficulties",
                "Needs assistance with cutting food",
                "Has diabetes and requires low-sugar options",
                "Prefers smaller, more frequent meals",
                "Has food allergies (specify: nuts, dairy, gluten)",
                "Enjoys trying new cuisines and flavors",
                "Needs encouragement to maintain healthy eating",
                "Requires thickened liquids for safety"
            ]
        case .mobility:
            return [
                "Uses walking frame for stability and support",
                "Requires wheelchair for longer distances",
                "Needs assistance with transfers and positioning",
                "Benefits from regular physiotherapy sessions",
                "Enjoys gentle exercise and movement activities",
                "Requires fall prevention strategies",
                "Needs adapted equipment for daily activities",
                "Benefits from outdoor walks and fresh air",
                "Requires pain management for mobility issues",
                "Needs encouragement to maintain independence"
            ]
        case .social:
            return [
                "Enjoys group activities and social interaction",
                "Prefers one-to-one conversations",
                "Has close family relationships and regular visits",
                "Benefits from reminiscence and life story work",
                "Enjoys music, art, and creative activities",
                "Needs support during difficult emotional times",
                "Has specific cultural or religious needs",
                "Enjoys helping others and feeling useful",
                "Benefits from pet therapy and animal interaction",
                "Needs encouragement to maintain friendships"
            ]
        case .likes:
            return [
                "Loves classical music and opera",
                "Enjoys gardening and outdoor activities",
                "Fascinated by history and storytelling",
                "Loves cooking and trying new recipes",
                "Enjoys puzzles, crosswords, and brain games",
                "Loves animals and nature documentaries",
                "Enjoys reading mystery novels",
                "Loves dancing and movement activities",
                "Enjoys art and creative expression",
                "Loves family photos and reminiscing"
            ]
        case .encouragement:
            return [
                "Responds well to gentle encouragement and patience",
                "Motivated by praise and positive reinforcement",
                "Enjoys being given choices and feeling in control",
                "Responds best to familiar routines and structure",
                "Motivated by helping others and feeling useful",
                "Enjoys gentle humor and light conversation",
                "Responds well to physical comfort and touch",
                "Motivated by family connections and memories",
                "Enjoys being included in group activities",
                "Responds best to one-on-one attention"
            ]
        case .diary:
            return [
                "Had a wonderful morning walk in the garden",
                "Enjoyed a lovely conversation with family",
                "Participated enthusiastically in group activities",
                "Had a peaceful afternoon reading",
                "Shared stories and memories with staff",
                "Enjoyed a delicious meal with friends",
                "Had a restful nap and felt refreshed",
                "Engaged in creative activities and crafts",
                "Spent time listening to favorite music",
                "Had a good day with lots of smiles"
            ]
        }
    }
}

// MARK: - Template Selection View

struct TemplateSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    let category: TemplateCategory
    let onTemplateSelected: (String) -> Void
    
    @State private var selectedTemplates: Set<String> = []
    @State private var isMultiSelectMode = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Multi-select toggle for care goals
                if category == .careGoals {
                    HStack {
                        Toggle("Select Multiple", isOn: $isMultiSelectMode)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        if isMultiSelectMode && !selectedTemplates.isEmpty {
                            Button("Add Selected (\(selectedTemplates.count))") {
                                let combinedTemplates = selectedTemplates.joined(separator: "\n")
                                onTemplateSelected(combinedTemplates)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(.systemBackground))
                }
                
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(category.templates, id: \.self) { template in
                            TemplateRowView(
                                template: template,
                                category: category,
                                isMultiSelectMode: isMultiSelectMode,
                                isSelected: selectedTemplates.contains(template),
                                onTap: {
                                    if category == .careGoals && isMultiSelectMode {
                                        if selectedTemplates.contains(template) {
                                            selectedTemplates.remove(template)
                                        } else {
                                            selectedTemplates.insert(template)
                                        }
                                    } else {
                                        onTemplateSelected(template)
                                        dismiss()
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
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
            .navigationTitle("\(category.rawValue) Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TemplateRowView: View {
    let template: String
    let category: TemplateCategory
    let isMultiSelectMode: Bool
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                if category == .careGoals && isMultiSelectMode {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? .blue : .secondary)
                        .font(.title3)
                }
                
                Text(template)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if category != .careGoals || !isMultiSelectMode {
                    Image(systemName: "arrow.right.circle.fill")
                        .foregroundStyle(.blue)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? .blue : .clear, lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NewWellbeingPlanView()
        .modelContainer(for: [CarePlan.self, RiskAssessment.self, MedicationRequirement.self])
}
