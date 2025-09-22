//
//  SimpleJobDetailView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct SimpleJobDetailView: View {
    let job: MaintenanceRequest
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var showingCompletionConfirmation = false
    @State private var isCompleting = false
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header with job title and status
                VStack(spacing: 16) {
                    HStack {
                        Button(action: { dismiss() }) {
                            HStack(spacing: 8) {
                                Image(systemName: "chevron.left")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                Text("BACK")
                                    .font(.headline)
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white.opacity(0.2))
                            )
                        }
                        
                        Spacer()
                        
                        // Status Badge
                        HStack(spacing: 8) {
                            Image(systemName: job.status.icon)
                                .font(.title3)
                                .fontWeight(.bold)
                            
                            Text(job.status.rawValue.uppercased())
                                .font(.headline)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(job.status.color.opacity(0.8))
                        )
                    }
                    
                    // Job Title
                    Text(job.title)
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                    
                    // Priority Badge
                    if job.priority == .urgent || job.priority == .emergency {
                        HStack(spacing: 8) {
                            Image(systemName: job.priority.icon)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("\(job.priority.rawValue.uppercased()) PRIORITY")
                                .font(.title3)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(.red.opacity(0.9))
                                .shadow(color: .red.opacity(0.3), radius: 8, x: 0, y: 4)
                        )
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 30)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.blue.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                // Main Content
                ScrollView {
                    VStack(spacing: 30) {
                        // Job Information Section
                        jobInformationSection
                        
                        // Description Section
                        descriptionSection
                        
                        // Location Section
                        locationSection
                        
                        // Photos Section
                        if !job.photos.isEmpty {
                            photosSection
                        }
                        
                        // Comments Section
                        if !job.comments.isEmpty {
                            commentsSection
                        }
                        
                        // Action Buttons
                        actionButtonsSection
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 30)
                }
                .background(Color(.systemBackground))
            }
        }
        .ignoresSafeArea(.all)
        .alert("Complete Job", isPresented: $showingCompletionConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Complete Job") {
                completeJob()
            }
        } message: {
            Text("Are you sure you want to mark this job as completed?")
        }
    }
    
    // MARK: - View Sections
    
    private var jobInformationSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            JobDetailSectionHeader(title: "JOB INFORMATION", icon: "info.circle.fill", color: .blue)
            
            VStack(spacing: 16) {
                JobDetailInfoRow(
                    title: "CATEGORY",
                    value: job.category.rawValue,
                    icon: job.category.icon,
                    color: job.category.color
                )
                
                JobDetailInfoRow(
                    title: "PRIORITY",
                    value: job.priority.rawValue,
                    icon: job.priority.icon,
                    color: job.priority.color
                )
                
                JobDetailInfoRow(
                    title: "CARE HOME",
                    value: job.careHome,
                    icon: "building.2.fill",
                    color: Color("AppGreen")
                )
                
                JobDetailInfoRow(
                    title: "REPORTED BY",
                    value: job.reportedBy,
                    icon: "person.fill",
                    color: Color("AppGreen")
                )
                
                if let assignedTo = job.assignedTo {
                    JobDetailInfoRow(
                        title: "ASSIGNED TO",
                        value: assignedTo,
                        icon: "person.badge.plus",
                        color: Color("AppOrange")
                    )
                }
                
                JobDetailInfoRow(
                    title: "CREATED",
                    value: formatDate(job.createdAt),
                    icon: "calendar",
                    color: .purple
                )
                
                if job.updatedAt != job.createdAt {
                    JobDetailInfoRow(
                        title: "LAST UPDATED",
                        value: formatDate(job.updatedAt),
                        icon: "clock",
                        color: .gray
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            JobDetailSectionHeader(title: "DESCRIPTION", icon: "doc.text.fill", color: Color("AppGreen"))
            
            Text(job.requestDescription)
                .font(.system(.title3, design: .rounded, weight: .medium))
                .foregroundColor(.primary)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
    
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            JobDetailSectionHeader(title: "LOCATION", icon: "location.fill", color: Color("AppOrange"))
            
            VStack(spacing: 16) {
                JobDetailInfoRow(
                    title: "LOCATION",
                    value: job.location,
                    icon: "location.fill",
                    color: Color("AppOrange")
                )
                
                if let roomNumber = job.roomNumber, !roomNumber.isEmpty {
                    JobDetailInfoRow(
                        title: "ROOM NUMBER",
                        value: roomNumber,
                        icon: "door.garage.open",
                        color: .blue
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
    
    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            JobDetailSectionHeader(title: "PHOTOS", icon: "camera.fill", color: .purple)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(job.photos, id: \.id) { photo in
                        PhotoCard(photo: photo)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
    
    private var commentsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            JobDetailSectionHeader(title: "COMMENTS", icon: "bubble.left.fill", color: .teal)
            
            VStack(spacing: 16) {
                ForEach(job.comments, id: \.id) { comment in
                    CommentCard(comment: comment)
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
    
    private var actionButtonsSection: some View {
        VStack(spacing: 20) {
            // Complete Job Button (only show if not already completed)
            if job.status != .completed {
                Button(action: {
                    showingCompletionConfirmation = true
                }) {
                    HStack(spacing: 16) {
                        if isCompleting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(1.2)
                        } else {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(.title2, weight: .bold))
                        }
                        
                        Text(isCompleting ? "COMPLETING..." : "MARK AS COMPLETED")
                            .font(.system(.title2, design: .rounded, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [Color("AppGreen"), Color("AppGreen").opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Color("AppGreen").opacity(0.3), radius: 10, x: 0, y: 5)
                    )
                }
                .disabled(isCompleting)
                .scaleEffect(isCompleting ? 0.98 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isCompleting)
            } else {
                // Job Completed Status
                HStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(.title2, weight: .bold))
                        .foregroundColor(Color("AppGreen"))
                    
                    Text("JOB COMPLETED")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundColor(Color("AppGreen"))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 70)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color("AppGreen").opacity(0.1))
                        .stroke(Color("AppGreen"), lineWidth: 2)
                )
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func completeJob() {
        isCompleting = true
        
        // Update job status
        job.status = .completed
        job.completedAt = Date()
        job.updatedAt = Date()
        
        // Add audit log entry
        let completionAuditLog = MaintenanceAuditLog(
            action: .completed,
            performedBy: "Current User", // TODO: Get from user session
            notes: "Job marked as completed"
        )
        completionAuditLog.maintenanceRequest = job
        job.auditLog.append(completionAuditLog)
        
        // Save changes
        do {
            try modelContext.save()
            print("✅ Job completed successfully: \(job.title) - Status: \(job.status.rawValue) - CompletedAt: \(job.completedAt?.description ?? "nil")")
            
            // Send completion notification
            NotificationService.shared.sendMaintenanceCompleted(job)
            
            // Post notification to refresh other views
            NotificationCenter.default.post(name: .maintenanceRequestUpdated, object: job)
            print("📢 Posted maintenanceRequestUpdated notification")
            
            // Dismiss after a short delay to show completion
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dismiss()
            }
        } catch {
            print("❌ Error completing job: \(error)")
            isCompleting = false
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Supporting Views

struct JobDetailSectionHeader: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(.title2, weight: .bold))
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(title)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

struct JobDetailInfoRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(.title3, weight: .bold))
                .foregroundColor(color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                
                Text(value)
                    .font(.system(.title3, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

struct PhotoCard: View {
    let photo: MaintenancePhoto
    @State private var showingFullScreen = false
    
    var body: some View {
        Button(action: {
            showingFullScreen = true
        }) {
            VStack(spacing: 8) {
                if let uiImage = UIImage(data: photo.imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 120, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.separator.opacity(0.3), lineWidth: 1)
                        )
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.gray.opacity(0.3))
                        .frame(width: 120, height: 120)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.title2)
                                .foregroundColor(.gray)
                        )
                }
                
                if let caption = photo.caption, !caption.isEmpty {
                    Text(caption)
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .frame(width: 120)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingFullScreen) {
            if let uiImage = UIImage(data: photo.imageData) {
                FullScreenPhotoView(image: uiImage, caption: photo.caption)
            }
        }
    }
}

struct CommentCard: View {
    let comment: MaintenanceComment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(comment.author)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(formatDate(comment.createdAt))
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Text(comment.content)
                .font(.system(.body, design: .rounded, weight: .medium))
                .foregroundColor(.primary)
                .lineSpacing(2)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.quaternary.opacity(0.3))
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct FullScreenPhotoView: View {
    let image: UIImage
    let caption: String?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipped()
                
                if let caption = caption, !caption.isEmpty {
                    Text(caption)
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
            .navigationTitle("Photo")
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
    let sampleJob = MaintenanceRequest(
        title: "Leaky Faucet in Room 205",
        description: "The bathroom faucet in room 205 is dripping continuously. Water is pooling on the counter and needs immediate attention to prevent water damage.",
        location: "Room 205",
        roomNumber: "205",
        careHome: "Sunrise Care Home",
        category: .plumbing,
        priority: .high,
        reportedBy: "Sarah Johnson"
    )
    
    return SimpleJobDetailView(job: sampleJob)
        .modelContainer(for: [MaintenanceRequest.self], inMemory: true)
}
