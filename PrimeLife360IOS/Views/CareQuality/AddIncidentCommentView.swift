import SwiftUI
import SwiftData

struct AddIncidentCommentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    let incident: IncidentReport
    
    @State private var comment = ""
    @State private var isInternal = false
    @State private var isSubmitting = false
    
    private var isFormValid: Bool {
        !comment.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Comment Section
                    commentSection
                    
                    // Options Section
                    optionsSection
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
            .navigationTitle("Add Comment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add Comment") {
                        addComment()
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
                Image(systemName: "bubble.left.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Add Comment")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Add a comment to this incident report")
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
    
    // MARK: - Comment Section
    private var commentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Comment", icon: "text.bubble.fill")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Comment Details")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                TextField("Enter your comment here...", text: $comment, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(5...15)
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
    
    // MARK: - Options Section
    private var optionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Options", icon: "gear")
            
            VStack(spacing: 16) {
                // Internal Comment Toggle
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Internal Comment")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Text("Mark this comment as internal (not visible to families)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $isInternal)
                        .tint(.blue)
                }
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
    
    // MARK: - Helper Methods
    private func addComment() {
        isSubmitting = true
        
        let newComment = IncidentComment(
            incidentId: incident.id,
            comment: comment,
            addedBy: "Current User", // This would be the actual logged-in user
            isInternal: isInternal
        )
        
        // Add comment to incident
        incident.comments.append(newComment)
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveIncidentReport(incident) // Save incident report with new comment
            
            await MainActor.run {
                dismiss()
            }
        }
        
        isSubmitting = false
    }
}

#Preview {
    let incident = IncidentReport(
        incidentType: .fall,
        severity: .moderate,
        title: "Resident Fall in Common Area",
        description: "Resident fell while walking to the dining room. No visible injuries but resident was shaken.",
        location: "Main Corridor",
        incidentDate: Date(),
        reportedBy: "Sarah Johnson",
        witnesses: ["John Smith", "Mary Brown"],
        immediateActions: ["Assisted resident to chair", "Checked for injuries", "Notified nurse"],
        followUpActions: ["Review mobility assessment", "Consider additional support"]
    )
    
    return AddIncidentCommentView(incident: incident)
        .modelContainer(for: [IncidentReport.self, IncidentPhoto.self, IncidentComment.self])
}
