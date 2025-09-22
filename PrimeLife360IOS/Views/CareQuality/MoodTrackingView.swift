import SwiftUI
import SwiftData

struct MoodTrackingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var dataManager: DataManager
    
    @State private var overallMood: MoodLevel = .neutral
    @State private var energyLevel: EnergyLevel = .moderate
    @State private var socialEngagement: SocialEngagement = .moderate
    @State private var sleepQuality: SleepQuality = .good
    @State private var appetite: AppetiteLevel = .good
    @State private var anxietyLevel: AnxietyLevel = .none
    @State private var notes = ""
    @State private var isSubmitting = false
    
    let carePlan: CarePlan
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Overall Mood Section
                    overallMoodSection
                    
                    // Detailed Tracking Sections
                    detailedTrackingSection
                    
                    // Notes Section
                    notesSection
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
            )
            .navigationTitle("Mood Tracking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveMoodEntry()
                    }
                    .disabled(isSubmitting)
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
        VStack(spacing: 8) {
            Text("How is \(carePlan.residentName) feeling today?")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
            
            Text("Track their wellbeing across multiple dimensions")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Overall Mood Section
    private var overallMoodSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Overall Mood", icon: "face.smiling.fill")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(MoodLevel.allCases, id: \.self) { mood in
                    MoodTrackingMoodButton(
                        mood: mood,
                        isSelected: overallMood == mood,
                        action: { overallMood = mood }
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
    
    // MARK: - Detailed Tracking Section
    private var detailedTrackingSection: some View {
        VStack(spacing: 20) {
            // Energy Level
            TrackingSection(
                title: "Energy Level",
                icon: "bolt.fill",
                selectedValue: energyLevel.rawValue,
                options: EnergyLevel.allCases.map { $0.rawValue },
                onSelection: { energyLevel = EnergyLevel(rawValue: $0) ?? .moderate }
            )
            
            // Social Engagement
            TrackingSection(
                title: "Social Engagement",
                icon: "person.2.fill",
                selectedValue: socialEngagement.rawValue,
                options: SocialEngagement.allCases.map { $0.rawValue },
                onSelection: { socialEngagement = SocialEngagement(rawValue: $0) ?? .moderate }
            )
            
            // Sleep Quality
            TrackingSection(
                title: "Sleep Quality",
                icon: "moon.fill",
                selectedValue: sleepQuality.rawValue,
                options: SleepQuality.allCases.map { $0.rawValue },
                onSelection: { sleepQuality = SleepQuality(rawValue: $0) ?? .good }
            )
            
            // Appetite
            TrackingSection(
                title: "Appetite",
                icon: "fork.knife",
                selectedValue: appetite.rawValue,
                options: AppetiteLevel.allCases.map { $0.rawValue },
                onSelection: { appetite = AppetiteLevel(rawValue: $0) ?? .good }
            )
            
            // Anxiety Level
            TrackingSection(
                title: "Anxiety Level",
                icon: "heart.fill",
                selectedValue: anxietyLevel.rawValue,
                options: AnxietyLevel.allCases.map { $0.rawValue },
                onSelection: { anxietyLevel = AnxietyLevel(rawValue: $0) ?? .none }
            )
        }
    }
    
    // MARK: - Notes Section
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Additional Notes", icon: "note.text")
            
            TextField("Any additional observations or notes about today's mood and wellbeing...", text: $notes, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(3...8)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.regularMaterial)
                )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Save Function
    private func saveMoodEntry() {
        isSubmitting = true
        
        let moodEntry = MoodEntry(
            overallMood: overallMood,
            energyLevel: energyLevel,
            socialEngagement: socialEngagement,
            sleepQuality: sleepQuality,
            appetite: appetite,
            anxietyLevel: anxietyLevel,
            notes: notes.isEmpty ? nil : notes,
            recordedBy: "Current User" // This would be the actual logged-in user
        )
        
        carePlan.moodEntries.append(moodEntry)
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveCarePlan(carePlan) // Save care plan with updated mood entries
            
            await MainActor.run {
                dismiss()
            }
        }
        
        isSubmitting = false
    }
}

// MARK: - Supporting Views

struct MoodTrackingMoodButton: View {
    let mood: MoodLevel
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.title)
                
                Text(mood.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.accentColor.opacity(0.2) : Color(.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.accentColor : .clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct TrackingSection: View {
    let title: String
    let icon: String
    let selectedValue: String
    let options: [String]
    let onSelection: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(.blue)
                    .font(.title3)
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(options, id: \.self) { option in
                    Button {
                        onSelection(option)
                    } label: {
                        Text(option)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(selectedValue == option ? .white : .primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedValue == option ? Color.accentColor : Color(.systemGray6))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
    }
}

#Preview {
    MoodTrackingView(carePlan: CarePlan(
        residentId: UUID(),
        residentName: "John Smith",
        title: "John's Wellbeing Plan",
        careDescription: "A comprehensive wellbeing plan",
        nextReviewDate: Date(),
        createdBy: "Sarah Johnson"
    ))
}
