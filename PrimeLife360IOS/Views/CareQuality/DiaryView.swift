import SwiftUI
import SwiftData

struct DiaryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @State private var content = ""
    @State private var selectedMood: MoodLevel?
    @State private var selectedActivities: Set<String> = []
    @State private var showingTemplates = false
    @State private var isSubmitting = false
    
    let carePlan: CarePlan
    
    private let availableActivities = [
        "Morning walk", "Breakfast", "Group activities", "Reading", "Music",
        "Art & crafts", "Family visit", "Exercise", "Garden time", "Games",
        "Lunch", "Nap", "Tea time", "Conversation", "TV time", "Dinner",
        "Evening activities", "Bedtime routine"
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Diary Entry Section
                    diaryEntrySection
                    
                    // Mood Selection
                    moodSelectionSection
                    
                    // Activities Section
                    activitiesSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.95),
                        Color.green.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .navigationTitle("Daily Diary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveDiaryEntry()
                    }
                    .disabled(isSubmitting || content.isEmpty)
                }
                
                // Removed problematic keyboard accessory view to prevent AutoLayout constraint conflicts
            }
            .onTapGesture {
                hideKeyboard()
            }
        }
        .sheet(isPresented: $showingTemplates) {
            DiaryTemplateSelectionView { template in
                content = template
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("What did \(carePlan.residentName) do today?")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
            
            Text("Share the highlights and moments from their day")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Diary Entry Section
    private var diaryEntrySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Today's Highlights", icon: "book.fill")
                
                Spacer()
                
                Button {
                    showingTemplates = true
                } label: {
                    Image(systemName: "text.bubble.fill")
                        .foregroundStyle(.blue)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            
            TextField("Write about what happened today, how the resident felt, special moments, activities they enjoyed...", text: $content, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(5...12)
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
    
    // MARK: - Mood Selection Section
    private var moodSelectionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "How did they feel today?", icon: "face.smiling.fill")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(MoodLevel.allCases, id: \.self) { mood in
                    DiaryMoodButton(
                        mood: mood,
                        isSelected: selectedMood == mood,
                        action: { 
                            selectedMood = selectedMood == mood ? nil : mood
                        }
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
    
    // MARK: - Activities Section
    private var activitiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Activities Today", icon: "list.bullet.clipboard.fill")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(availableActivities, id: \.self) { activity in
                    Button {
                        if selectedActivities.contains(activity) {
                            selectedActivities.remove(activity)
                        } else {
                            selectedActivities.insert(activity)
                        }
                    } label: {
                        Text(activity)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(selectedActivities.contains(activity) ? .white : .primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedActivities.contains(activity) ? Color.accentColor : Color(.systemGray6))
                            )
                    }
                    .buttonStyle(.plain)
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
    
    // MARK: - Save Function
    private func saveDiaryEntry() {
        isSubmitting = true
        
        let diaryEntry = DiaryEntry(
            content: content,
            mood: selectedMood,
            activities: Array(selectedActivities),
            recordedBy: "Current User" // This would be the actual logged-in user
        )
        
        carePlan.diaryEntries.append(diaryEntry)
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveCarePlan(carePlan) // Save care plan with updated diary entries
            
            await MainActor.run {
                dismiss()
            }
        }
        
        isSubmitting = false
    }
}

// MARK: - Diary Template Selection View

struct DiaryTemplateSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    let onTemplateSelected: (String) -> Void
    
    private let diaryTemplates = [
        "Had a wonderful morning walk in the garden",
        "Enjoyed a lovely conversation with family",
        "Participated enthusiastically in group activities",
        "Had a peaceful afternoon reading",
        "Shared stories and memories with staff",
        "Enjoyed a delicious meal with friends",
        "Had a restful nap and felt refreshed",
        "Engaged in creative activities and crafts",
        "Spent time listening to favorite music",
        "Had a good day with lots of smiles",
        "Enjoyed the beautiful weather outside",
        "Had fun playing games with other residents",
        "Felt energetic and participated in exercise",
        "Enjoyed a special treat for dessert",
        "Had a meaningful conversation about the past",
        "Felt proud of completing a puzzle",
        "Enjoyed watching birds in the garden",
        "Had a relaxing evening with soft music",
        "Felt grateful for the care received",
        "Enjoyed a surprise visit from family"
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(diaryTemplates, id: \.self) { template in
                        Button {
                            onTemplateSelected(template)
                            dismiss()
                        } label: {
                            HStack {
                                Text(template)
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                    .multilineTextAlignment(.leading)
                                
                                Spacer()
                                
                                Image(systemName: "arrow.right.circle.fill")
                                    .foregroundStyle(.blue)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.ultraThinMaterial)
                                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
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
            .navigationTitle("Diary Templates")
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

// MARK: - Diary Mood Button

struct DiaryMoodButton: View {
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

#Preview {
    DiaryView(carePlan: CarePlan(
        residentId: UUID(),
        residentName: "John Smith",
        title: "John's Wellbeing Plan",
        careDescription: "A comprehensive wellbeing plan",
        nextReviewDate: Date(),
        createdBy: "Sarah Johnson"
    ))
}
