import SwiftUI
import SwiftData

struct WellbeingPlanDetailView: View {
    let carePlan: CarePlan
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditView = false
    
    var body: some View {
        ZStack {
            // Background gradient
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
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header with resident name
                    headerSection
                    
                    // Content sections
                    VStack(spacing: 24) {
                        // Plan Overview
                        planOverviewSection
                        
                        // Wellbeing Goals
                        if !carePlan.careGoals.isEmpty {
                            wellbeingGoalsSection
                        }
                        
                        // Holistic Care Requirements
                        holisticCareSection
                        
                        // Personal Information
                        if carePlan.pronouns != nil || carePlan.likesAndPreferences != nil {
                            personalInformationDetailSection
                        }
                        
                        // Encouragement Strategies
                        if let encouragement = carePlan.encouragementStrategies, !encouragement.isEmpty {
                            encouragementStrategiesDetailSection
                        }
                        
                        // Wellbeing Tracking Features
                        wellbeingTrackingSection
                        
                        // Mood Tracking
                        moodTrackingSection
                        
                        // Diary Entries
                        diarySection
                        
                        // Life Story Photos
                        lifeStorySection
                        
                        // Plan Information
                        planInfoSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingEditView) {
            EditWellbeingPlanView(carePlan: carePlan)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .background(.black.opacity(0.3), in: Circle())
                }
                
                Spacer()
                
                Button {
                    showingEditView = true
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .background(.black.opacity(0.3), in: Circle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            // Resident name and title
            VStack(spacing: 8) {
                Text(carePlan.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                
                Text("Wellbeing Plan")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 20)
            .padding(.bottom, 30)
        }
        .background(
            RoundedRectangle(cornerRadius: 0)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Plan Overview Section
    private var planOverviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Plan Overview", icon: "doc.text.fill")
            
            Text(carePlan.careDescription)
                .font(.body)
                .foregroundStyle(.primary)
                .lineSpacing(4)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
        )
    }
    
    // MARK: - Wellbeing Goals Section
    private var wellbeingGoalsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Wellbeing Goals", icon: "target")
            
            LazyVStack(spacing: 12) {
                ForEach(carePlan.careGoals, id: \.self) { goal in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.title3)
                            .padding(.top, 2)
                        
                        Text(goal)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.regularMaterial)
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
    
    // MARK: - Holistic Care Section
    private var holisticCareSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Holistic Care Requirements", icon: "leaf.fill")
            
            VStack(spacing: 16) {
                if let dietary = carePlan.dietaryRequirements, !dietary.isEmpty {
                    CareRequirementCard(
                        title: "Dietary Preferences",
                        content: dietary,
                        icon: "fork.knife",
                        color: .orange
                    )
                }
                
                if let mobility = carePlan.mobilityRequirements, !mobility.isEmpty {
                    CareRequirementCard(
                        title: "Mobility & Physical Needs",
                        content: mobility,
                        icon: "figure.walk",
                        color: .blue
                    )
                }
                
                if let social = carePlan.socialNeeds, !social.isEmpty {
                    CareRequirementCard(
                        title: "Social & Emotional Needs",
                        content: social,
                        icon: "heart.fill",
                        color: .pink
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
    
    // MARK: - Personal Information Detail Section
    private var personalInformationDetailSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Personal Information", icon: "person.circle.fill")
            
            VStack(spacing: 16) {
                if let pronouns = carePlan.pronouns, !pronouns.isEmpty {
                    CareRequirementCard(
                        title: "Pronouns",
                        content: pronouns,
                        icon: "person.fill",
                        color: .blue
                    )
                }
                
                if let likes = carePlan.likesAndPreferences, !likes.isEmpty {
                    CareRequirementCard(
                        title: "Likes & Preferences",
                        content: likes,
                        icon: "heart.fill",
                        color: .pink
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
    
    // MARK: - Encouragement Strategies Detail Section
    private var encouragementStrategiesDetailSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Encouragement Strategies", icon: "heart.fill")
            
            if let encouragement = carePlan.encouragementStrategies, !encouragement.isEmpty {
                CareRequirementCard(
                    title: "Best Ways to Encourage",
                    content: encouragement,
                    icon: "hand.thumbsup.fill",
                    color: .green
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
    
    // MARK: - Wellbeing Tracking Section
    private var wellbeingTrackingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Wellbeing Tracking", icon: "chart.line.uptrend.xyaxis")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                TrackingFeatureCard(
                    title: "Mood Tracking",
                    description: "Daily emotional wellbeing",
                    icon: "face.smiling.fill",
                    isEnabled: true
                )
                
                TrackingFeatureCard(
                    title: "Activity Engagement",
                    description: "Social participation",
                    icon: "figure.walk",
                    isEnabled: true
                )
                
                TrackingFeatureCard(
                    title: "Meal Tracking",
                    description: "Nutrition & enjoyment",
                    icon: "fork.knife",
                    isEnabled: true
                )
                
                TrackingFeatureCard(
                    title: "Family Updates",
                    description: "Share positive moments",
                    icon: "heart.fill",
                    isEnabled: true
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
    
    // MARK: - Mood Tracking Section
    private var moodTrackingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Mood Tracking", icon: "face.smiling.fill")
                
                Spacer()
                
                NavigationLink {
                    MoodTrackingView(carePlan: carePlan)
                } label: {
                    Text("Add Entry")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.blue)
                        )
                }
            }
            
            if carePlan.moodEntries.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "face.smiling")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    
                    Text("No mood entries yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("Start tracking \(carePlan.residentName)'s daily mood and wellbeing")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(carePlan.moodEntries.prefix(3), id: \.id) { entry in
                        MoodEntryCard(entry: entry)
                    }
                    
                    if carePlan.moodEntries.count > 3 {
                        Text("+ \(carePlan.moodEntries.count - 3) more entries")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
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
    
    // MARK: - Diary Section
    private var diarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Daily Diary", icon: "book.fill")
                
                Spacer()
                
                NavigationLink {
                    DiaryView(carePlan: carePlan)
                } label: {
                    Text("Add Entry")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.green)
                        )
                }
            }
            
            if carePlan.diaryEntries.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "book")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    
                    Text("No diary entries yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("Start documenting \(carePlan.residentName)'s daily activities and highlights")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(carePlan.diaryEntries.prefix(2), id: \.id) { entry in
                        DiaryEntryCard(entry: entry)
                    }
                    
                    if carePlan.diaryEntries.count > 2 {
                        Text("+ \(carePlan.diaryEntries.count - 2) more entries")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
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
    
    // MARK: - Life Story Section
    private var lifeStorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Life Story Photos", icon: "photo.fill")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(0..<6, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.regularMaterial)
                        .frame(height: 100)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.title2)
                                .foregroundStyle(.secondary)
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
    
    // MARK: - Plan Info Section
    private var planInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Plan Information", icon: "info.circle.fill")
            
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    Image(systemName: "doc.text")
                        .foregroundColor(.blue)
                        .font(.system(.body, weight: .medium))
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Version")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text("\(carePlan.version)")
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                HStack(spacing: 16) {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                        .font(.system(.body, weight: .medium))
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Created")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(carePlan.createdDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                HStack(spacing: 16) {
                    Image(systemName: "person.circle")
                        .foregroundColor(.blue)
                        .font(.system(.body, weight: .medium))
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Created By")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(carePlan.createdBy)
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                if let lastReview = carePlan.lastReviewDate {
                    HStack(spacing: 16) {
                        Image(systemName: "clock")
                            .foregroundColor(.blue)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Last Review")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(lastReview.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                    }
                }
                
                HStack(spacing: 16) {
                    Image(systemName: "calendar.badge.clock")
                        .foregroundColor(.blue)
                        .font(.system(.body, weight: .medium))
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Next Review")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(carePlan.nextReviewDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                if let reviewedBy = carePlan.reviewedBy {
                    HStack(spacing: 16) {
                        Image(systemName: "person.circle")
                            .foregroundColor(.blue)
                            .font(.system(.body, weight: .medium))
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Reviewed By")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(reviewedBy)
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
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
}

// MARK: - Supporting Views

struct CareRequirementCard: View {
    let title: String
    let content: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 24, height: 24)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text(content)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        )
    }
}

struct TrackingFeatureCard: View {
    let title: String
    let description: String
    let icon: String
    let isEnabled: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(isEnabled ? .green : .gray)
            
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
            
            Text(description)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        )
    }
}


// MARK: - Edit View Placeholder

struct EditWellbeingPlanView: View {
    let carePlan: CarePlan
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Text("Edit Wellbeing Plan - Coming Soon")
                .navigationTitle("Edit Plan")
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

// MARK: - Mood Entry Card

struct MoodEntryCard: View {
    let entry: MoodEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(entry.overallMood.emoji)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.overallMood.rawValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    
                    Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(entry.energyLevel.emoji)
                        .font(.caption)
                    Text(entry.energyLevel.rawValue)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            if let notes = entry.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        )
    }
}

// MARK: - Diary Entry Card

struct DiaryEntryCard: View {
    let entry: DiaryEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if let mood = entry.mood {
                    Text(mood.emoji)
                        .font(.title2)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    
                    if !entry.activities.isEmpty {
                        Text(entry.activities.joined(separator: ", "))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
            }
            
            Text(entry.content)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(3)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        )
    }
}

#Preview {
    WellbeingPlanDetailView(carePlan: CarePlan(
        residentId: UUID(),
        residentName: "John Smith",
        title: "John's Holistic Wellbeing Plan",
        careDescription: "A comprehensive approach to John's wellbeing, focusing on maintaining his independence while supporting his physical, emotional, and social needs.",
        careGoals: [
            "Maintain independence in daily activities",
            "Improve social engagement and reduce isolation",
            "Enhance physical mobility and strength"
        ],
        dietaryRequirements: "Prefers traditional home-cooked meals, requires assistance with cutting food",
        mobilityRequirements: "Uses walking frame for stability, benefits from regular physiotherapy sessions",
        socialNeeds: "Enjoys group activities, has close family relationships, benefits from reminiscence work",
        pronouns: "he/him",
        likesAndPreferences: "Loves classical music, enjoys gardening, fascinated by history and storytelling",
        encouragementStrategies: "Responds well to gentle encouragement and patience, motivated by praise and positive reinforcement",
        nextReviewDate: Date(),
        createdBy: "Sarah Johnson"
    ))
}
