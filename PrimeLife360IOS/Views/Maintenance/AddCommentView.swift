//
//  AddCommentView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct AddCommentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    let request: MaintenanceRequest
    
    @State private var commentText = ""
    @State private var isSubmitting = false
    
    private var isFormValid: Bool {
        !commentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header Section
                    VStack(spacing: 16) {
                        VStack(spacing: 8) {
                            Image(systemName: "bubble.left.fill")
                                .font(.system(.largeTitle, weight: .light))
                                .foregroundColor(.blue)
                            
                            Text("Add Comment")
                                .font(.system(.title, design: .rounded, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Text("Share updates or additional information about this maintenance request")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.ultraThinMaterial)
                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                    )
                    
                    // Request Info Section
                    VStack(alignment: .leading, spacing: 16) {
                        CommentSectionHeader(title: "Request Details", icon: "info.circle.fill")
                        
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 12) {
                                Image(systemName: "doc.text.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(.body, weight: .medium))
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Title")
                                        .font(.system(.caption, design: .rounded, weight: .medium))
                                        .foregroundColor(.secondary)
                                    
                                    Text(request.title)
                                        .font(.system(.body, design: .rounded, weight: .medium))
                                        .foregroundColor(.primary)
                                }
                                
                                Spacer()
                            }
                            
                            HStack(spacing: 12) {
                                Image(systemName: "location.fill")
                                    .foregroundColor(.green)
                                    .font(.system(.body, weight: .medium))
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Location")
                                        .font(.system(.caption, design: .rounded, weight: .medium))
                                        .foregroundColor(.secondary)
                                    
                                    Text(request.location + (request.roomNumber?.isEmpty == false ? " - Room \(request.roomNumber!)" : ""))
                                        .font(.system(.body, design: .rounded, weight: .medium))
                                        .foregroundColor(.primary)
                                }
                                
                                Spacer()
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                    )
                    
                    // Comment Input Section
                    VStack(alignment: .leading, spacing: 16) {
                        CommentSectionHeader(title: "Your Comment", icon: "pencil.circle.fill")
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Share your thoughts, updates, or additional information")
                                .font(.system(.caption, design: .rounded))
                                .foregroundColor(.secondary)
                            
                            ZStack(alignment: .topLeading) {
                                TextEditor(text: $commentText)
                                    .font(.system(.body, design: .rounded))
                                    .frame(minHeight: 120)
                                    .padding(16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.ultraThinMaterial)
                                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                                    )
                                
                                if commentText.isEmpty {
                                    Text("Enter your comment here...")
                                        .font(.system(.body, design: .rounded))
                                        .foregroundColor(.secondary)
                                        .padding(.top, 24)
                                        .padding(.leading, 20)
                                        .allowsHitTesting(false)
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                    )
                    
                    // Submit Button
                    Button(action: submitComment) {
                        HStack(spacing: 12) {
                            if isSubmitting {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .tint(.white)
                            } else {
                                Image(systemName: "paperplane.fill")
                                    .font(.system(.body, weight: .semibold))
                            }
                            
                            Text(isSubmitting ? "Adding Comment..." : "Add Comment")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(isFormValid ? .blue : .gray.opacity(0.3))
                        )
                        .foregroundColor(isFormValid ? .white : .gray)
                    }
                    .disabled(!isFormValid || isSubmitting)
                    
                    // Bottom Spacing
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.95)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("Add Comment")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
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
    
    private func submitComment() {
        isSubmitting = true
        
        let comment = MaintenanceComment(
            content: commentText.trimmingCharacters(in: .whitespacesAndNewlines),
            author: "Current User" // TODO: Get from user session
        )
        
        // Add comment to request
        request.comments.append(comment)
        request.updatedAt = Date()
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveMaintenanceRequest(request) // Save maintenance request with new comment
            
            // Send notification for new comment
            NotificationService.shared.sendMaintenanceCommentAdded(request, comment: comment)
            
            await MainActor.run {
                dismiss()
            }
        }
    }
}

// MARK: - Supporting Views

struct CommentSectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.system(.title3, weight: .semibold))
                .frame(width: 24)
            
            Text(title)
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

#Preview {
    AddCommentView(
        request: MaintenanceRequest(
            title: "Broken Light Fixture",
            description: "The light fixture in the main lounge is not working properly.",
            location: "Main Lounge",
            roomNumber: "Lounge A",
            careHome: "PrimeLife Care Home",
            category: .electrical,
            priority: .high,
            reportedBy: "John Smith"
        )
    )
    .modelContainer(for: [MaintenanceRequest.self], inMemory: true)
}
