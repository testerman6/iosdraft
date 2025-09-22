import SwiftUI
import SwiftData

struct ResidentWellbeingDashboardView: View {
    let resident: Resident
    @Environment(\.modelContext) private var modelContext
    @Query private var carePlans: [CarePlan]
    
    @State private var selectedTimeframe: TimeframeFilter = .thisWeek
    @State private var showingMoodEntry = false
    @State private var showingActivityEntry = false
    @State private var showingMealEntry = false
    @State private var showingDiaryEntry = false
    @State private var showingEditPlan = false
    
    private var residentCarePlan: CarePlan? {
        carePlans.first { $0.residentId == resident.id }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header with resident info
                residentHeaderSection
                
                // Plan Status
                planStatusSection
                
                // Today's Highlights
                todaysHighlightsSection
                
                // Mood Snapshot
                moodSnapshotSection
                
                // Recent Activities
                recentActivitiesSection
                
                // Meal Moments
                mealMomentsSection
                
                // Milestones & Achievements
                milestonesSection
                
                // Family Connection
                familyConnectionSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom) {
            // Floating action buttons
            HStack(spacing: 16) {
                Spacer()
                
                Button {
                    showingMoodEntry = true
                } label: {
                    Image(systemName: "face.smiling.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .background(
                            Circle()
                                .fill(Color.pink)
                                .frame(width: 50, height: 50)
                        )
                }
                
                Button {
                    showingActivityEntry = true
                } label: {
                    Image(systemName: "figure.walk")
                        .font(.title2)
                        .foregroundColor(.white)
                        .background(
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 50, height: 50)
                        )
                }
                
                Button {
                    showingMealEntry = true
                } label: {
                    Image(systemName: "fork.knife")
                        .font(.title2)
                        .foregroundColor(.white)
                        .background(
                            Circle()
                                .fill(Color.green)
                                .frame(width: 50, height: 50)
                        )
                }
                
                Button {
                    showingDiaryEntry = true
                } label: {
                    Image(systemName: "book.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .background(
                            Circle()
                                .fill(Color.orange)
                                .frame(width: 50, height: 50)
                        )
                }
            }
            .padding(.trailing, 20)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: $showingMoodEntry) {
            MoodEntryView(resident: resident)
        }
        .sheet(isPresented: $showingActivityEntry) {
            ActivityEntryView(resident: resident)
        }
        .sheet(isPresented: $showingMealEntry) {
            MealEntryView(resident: resident)
        }
        .sheet(isPresented: $showingDiaryEntry) {
            DiaryEntryView(resident: resident)
        }
        .sheet(isPresented: $showingEditPlan) {
            if let carePlan = residentCarePlan {
                EditWellbeingPlanView(carePlan: carePlan)
            } else {
                NewWellbeingPlanView()
            }
        }
    }
    
    // MARK: - Resident Header Section
    private var residentHeaderSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(resident.fullName)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Wellbeing Dashboard")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button {
                    showingEditPlan = true
                } label: {
                    Image(systemName: residentCarePlan != nil ? "pencil.circle.fill" : "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
            }
            
            // Resident Info Cards
            HStack(spacing: 12) {
                InfoCard(
                    title: "Room",
                    value: resident.roomNumber,
                    icon: "door.left.hand.open",
                    color: .blue
                )
                
                InfoCard(
                    title: "Age",
                    value: "\(resident.age)",
                    icon: "calendar",
                    color: .green
                )
                
                InfoCard(
                    title: "Care Level",
                    value: resident.careLevel.rawValue,
                    icon: resident.careLevel.icon,
                    color: Color(resident.careLevel.color)
                )
            }
        }
    }
    
    // MARK: - Plan Status Section
    private var planStatusSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("📋 Wellbeing Plan Status")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let carePlan = residentCarePlan {
                PlanStatusCard(carePlan: carePlan)
            } else {
                NoPlanCard {
                    showingEditPlan = true
                }
            }
        }
    }
    
    // MARK: - Today's Highlights Section
    private var todaysHighlightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("📝 Today's Highlights")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                HighlightCard(
                    icon: "sun.max.fill",
                    title: "Morning Walk",
                    description: "Enjoyed a peaceful walk in the garden",
                    time: "9:30 AM",
                    color: Color.orange
                )
                
                HighlightCard(
                    icon: "music.note",
                    title: "Music Therapy",
                    description: "Sang along to favorite songs during group session",
                    time: "2:00 PM",
                    color: .purple
                )
                
                HighlightCard(
                    icon: "heart.fill",
                    title: "Family Video Call",
                    description: "Had a wonderful chat with family",
                    time: "4:30 PM",
                    color: .pink
                )
            }
        }
    }
    
    // MARK: - Mood Snapshot Section
    private var moodSnapshotSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("😊 Mood Snapshot")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let carePlan = residentCarePlan, !carePlan.moodEntries.isEmpty {
                let latestMood = carePlan.moodEntries.sorted { $0.date > $1.date }.first!
                
                HStack(spacing: 16) {
                    MoodIndicator(mood: latestMood.overallMood, isSelected: true)
                    MoodIndicator(mood: .content, isSelected: false)
                    MoodIndicator(mood: .neutral, isSelected: false)
                    MoodIndicator(mood: .sad, isSelected: false)
                    MoodIndicator(mood: .anxious, isSelected: false)
                }
                
                Text("Updated \(latestMood.date.formatted(date: .abbreviated, time: .shortened)) by \(latestMood.recordedBy)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "face.smiling")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    
                    Text("No mood entries yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("Start tracking \(resident.firstName)'s daily mood and wellbeing")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Recent Activities Section
    private var recentActivitiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("🎵 Recent Activities")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All") {
                    CarePlansListView()
                }
                .font(.caption)
                .foregroundColor(Color.accentColor)
            }
            
            VStack(spacing: 12) {
                ActivityCard(
                    activity: "Flower Arranging",
                    time: "10:00 AM",
                    participants: "8 residents",
                    engagement: "High"
                )
                
                ActivityCard(
                    activity: "Bingo",
                    time: "3:00 PM",
                    participants: "12 residents",
                    engagement: "Very High"
                )
            }
        }
    }
    
    // MARK: - Meal Moments Section
    private var mealMomentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("🍲 Meal Moments")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                MealCard(
                    meal: "Breakfast",
                    items: "Porridge with berries, toast, orange juice",
                    enjoyment: "Loved the porridge",
                    time: "8:30 AM"
                )
                
                MealCard(
                    meal: "Lunch",
                    items: "Fish and chips, garden salad, apple crumble",
                    enjoyment: "Finished everything",
                    time: "12:30 PM"
                )
            }
        }
    }
    
    // MARK: - Milestones Section
    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("🎉 Milestones & Achievements")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                MilestoneCard(
                    title: "6 Months in Poetry Club",
                    description: "\(resident.firstName) has been actively participating in the poetry club for 6 months",
                    date: "Today",
                    icon: "book.fill",
                    color: Color.blue
                )
                
                MilestoneCard(
                    title: "100 Days Walking",
                    description: "Consistent daily walks for 100 days",
                    date: "Yesterday",
                    icon: "figure.walk",
                    color: .green
                )
            }
        }
    }
    
    // MARK: - Family Connection Section
    private var familyConnectionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("👨‍👩‍👧‍👦 Family Connection")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                FamilyUpdateCard(
                    title: "Weekly Summary Sent",
                    description: "Family received this week's wellbeing summary",
                    time: "2 hours ago",
                    recipients: "3 family members"
                )
                
                FamilyUpdateCard(
                    title: "Photo Album Updated",
                    description: "Added 5 new photos from today's activities",
                    time: "1 hour ago",
                    recipients: "All family members"
                )
            }
        }
    }
}

// MARK: - Supporting Views

struct InfoCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        )
    }
}

struct PlanStatusCard: View {
    let carePlan: CarePlan
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundColor(.green)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Active Wellbeing Plan")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("Version \(carePlan.version) • Created \(carePlan.createdDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            NavigationLink {
                WellbeingPlanDetailView(carePlan: carePlan)
            } label: {
                Text("View Plan")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.blue)
                    )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        )
    }
}

struct NoPlanCard: View {
    let onCreatePlan: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.badge.plus")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Wellbeing Plan")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("Create a personalized wellbeing plan for this resident")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("Create Plan") {
                onCreatePlan()
            }
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(.blue)
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        )
    }
}

// MARK: - Placeholder Views

struct MoodEntryView: View {
    let resident: Resident
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Text("Mood Entry for \(resident.fullName) - Coming Soon")
                .navigationTitle("Log Mood")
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

struct ActivityEntryView: View {
    let resident: Resident
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Text("Activity Entry for \(resident.fullName) - Coming Soon")
                .navigationTitle("Log Activity")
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

struct MealEntryView: View {
    let resident: Resident
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Text("Meal Entry for \(resident.fullName) - Coming Soon")
                .navigationTitle("Log Meal")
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

struct DiaryEntryView: View {
    let resident: Resident
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Text("Diary Entry for \(resident.fullName) - Coming Soon")
                .navigationTitle("Add Diary Entry")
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
    ResidentWellbeingDashboardView(resident: Resident(
        firstName: "John",
        lastName: "Smith",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -75, to: Date()) ?? Date(),
        roomNumber: "101",
        admissionDate: Date(),
        careLevel: .standard,
        mobilityStatus: .walkingAid
    ))
    .modelContainer(for: [CarePlan.self, Resident.self])
}
