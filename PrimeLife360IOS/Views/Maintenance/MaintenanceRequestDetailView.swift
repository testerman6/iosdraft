//
//  MaintenanceRequestDetailView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct MaintenanceRequestDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    let request: MaintenanceRequest
    
    @State private var showingEditView = false
    @State private var showingAddComment = false
    @State private var newComment = ""
    @State private var showingPhotoViewer = false
    @State private var selectedPhotoIndex = 0
    @State private var showingStatusUpdate = false
    @State private var showingDeleteConfirmation = false
    @State private var newStatus: MaintenanceStatus = .open
    @State private var statusUpdateNotes = ""
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 24) {
                // Hero Header Section
                heroHeaderSection
                
                // Quick Actions Section
                quickActionsSection
                
                // Request Information Section
                requestInfoSection
                
                // Details Section
                detailsSection
                
                // Photos Section
                if !request.photos.isEmpty {
                    photosSection
                }
                
                // Comments Section
                commentsSection
                
                // Timeline Section
                timelineSection
                
                // Audit Log Section
                if !request.auditLog.isEmpty {
                    auditLogSection
                }
                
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
        .navigationTitle("Request Details")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { showingDeleteConfirmation = true }) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash.fill")
                            .font(.system(.caption, weight: .semibold))
                        Text("Delete")
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.red)
                    )
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 8) {
                    Button(action: {
                        newStatus = request.status
                        showingStatusUpdate = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise.circle.fill")
                                .font(.system(.caption, weight: .semibold))
                            Text("Status")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(.blue)
                        )
                    }
                    
                    Button(action: { showingEditView = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(.caption, weight: .semibold))
                            Text("Edit")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(.green)
                        )
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditView) {
            EditMaintenanceRequestView(request: request)
        }
        .sheet(isPresented: $showingAddComment) {
            AddCommentView(request: request)
        }
        .fullScreenCover(isPresented: $showingPhotoViewer) {
            PhotoViewerView(
                photos: request.photos,
                selectedIndex: $selectedPhotoIndex
            )
        }
        .sheet(isPresented: $showingStatusUpdate) {
            MaintenanceStatusUpdateView(
                request: request,
                newStatus: $newStatus,
                notes: $statusUpdateNotes,
                onSave: updateStatus
            )
        }
        .alert("Delete Request", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteRequest()
            }
        } message: {
            Text("Are you sure you want to delete this maintenance request? This action cannot be undone.")
        }
    }
    
    // MARK: - Hero Header Section
    private var heroHeaderSection: some View {
        VStack(spacing: 20) {
            // Status and Priority Badges
            HStack {
                Spacer()
                HStack(spacing: 12) {
                    // Priority Badge
                    HStack(spacing: 6) {
                        Image(systemName: request.priority.icon)
                            .font(.system(.caption, weight: .semibold))
                        Text(request.priority.rawValue)
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(request.priority.color)
                    )
                    
                    // Status Badge
                    HStack(spacing: 6) {
                        Image(systemName: request.status.icon)
                            .font(.system(.caption, weight: .semibold))
                        Text(request.status.rawValue)
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(request.status.color)
                    )
                }
                Spacer()
            }
            
            // Title and Location
            VStack(spacing: 8) {
                Text(request.title)
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 8) {
                    Image(systemName: "location.fill")
                        .foregroundColor(.blue)
                        .font(.system(.subheadline, weight: .medium))
                    
                    Text(request.location + (request.roomNumber?.isEmpty == false ? " - Room \(request.roomNumber!)" : ""))
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            // Description
            Text(request.requestDescription)
                .font(.system(.body, design: .rounded))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(spacing: 16) {
            // Primary Action Buttons
            HStack(spacing: 16) {
                // Update Button - Primary Action
                Button(action: { showingEditView = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(.body, weight: .semibold))
                        Text("Update")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.green)
                    )
                }
                
                // Resolve Button - Only show if not completed
                if request.status != .completed {
                    Button(action: { resolveRequest() }) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(.body, weight: .semibold))
                            Text("Resolve")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.blue)
                        )
                    }
                }
            }
            
            // Secondary Action Buttons
            HStack(spacing: 16) {
                // Add Comment Button
                Button(action: { showingAddComment = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "bubble.left.fill")
                            .font(.system(.body, weight: .semibold))
                        Text("Add Comment")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.orange)
                    )
                }
                
                // View Photos Button (if photos exist)
                if !request.photos.isEmpty {
                    Button(action: { 
                        selectedPhotoIndex = 0
                        showingPhotoViewer = true 
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "photo.fill")
                                .font(.system(.body, weight: .semibold))
                            Text("View Photos")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.purple)
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Request Information Section
    private var requestInfoSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            DetailSectionHeader(title: "Request Information", icon: "info.circle.fill")
            
            VStack(spacing: 16) {
                MaintenanceInfoRow(
                    icon: "person.fill",
                    title: "Reported By",
                    value: request.reportedBy,
                    iconColor: .blue
                )
                
                if let assignedTo = request.assignedTo {
                    MaintenanceInfoRow(
                        icon: "person.badge.plus",
                        title: "Assigned To",
                        value: assignedTo,
                        iconColor: .green
                    )
                }
                
                MaintenanceInfoRow(
                    icon: "calendar",
                    title: "Created",
                    value: request.createdAt.formatted(date: .abbreviated, time: .shortened),
                    iconColor: .orange
                )
                
                MaintenanceInfoRow(
                    icon: "clock",
                    title: "Last Updated",
                    value: request.updatedAt.formatted(date: .abbreviated, time: .shortened),
                    iconColor: .purple
                )
                
                if let completedAt = request.completedAt {
                    MaintenanceInfoRow(
                        icon: "checkmark.circle.fill",
                        title: "Completed",
                        value: completedAt.formatted(date: .abbreviated, time: .shortened),
                        iconColor: .green
                    )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Details Section
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            DetailSectionHeader(title: "Details", icon: "list.bullet.rectangle.fill")
            
            VStack(spacing: 16) {
                MaintenanceInfoRow(
                    icon: request.category.icon,
                    title: "Category",
                    value: request.category.rawValue,
                    iconColor: request.category.color
                )
                
                if let estimatedCost = request.estimatedCost {
                    MaintenanceInfoRow(
                        icon: "poundsign.circle.fill",
                        title: "Estimated Cost",
                        value: "£\(String(format: "%.2f", estimatedCost))",
                        iconColor: .orange
                    )
                }
                
                if let actualCost = request.actualCost {
                    MaintenanceInfoRow(
                        icon: "poundsign.circle.fill",
                        title: "Actual Cost",
                        value: "£\(String(format: "%.2f", actualCost))",
                        iconColor: .green
                    )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Photos Section
    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            DetailSectionHeader(title: "Photos", icon: "photo.fill")
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Array(request.photos.enumerated()), id: \.offset) { index, photo in
                        Button(action: {
                            selectedPhotoIndex = index
                            showingPhotoViewer = true
                        }) {
                            if let image = UIImage(data: photo.imageData) {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 140, height: 140)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                                    )
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Comments Section
    private var commentsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            DetailSectionHeader(title: "Comments", icon: "bubble.left.fill")
            
            if request.comments.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "bubble.left")
                        .font(.system(.title2, weight: .light))
                        .foregroundColor(.secondary)
                    
                    Text("No comments yet")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("Be the first to add a comment")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                VStack(spacing: 16) {
                    ForEach(request.comments.sorted(by: { $0.createdAt < $1.createdAt })) { comment in
                        DetailCommentCard(comment: comment)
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
    }
    
    // MARK: - Timeline Section
    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            DetailSectionHeader(title: "Timeline", icon: "clock.fill")
            
            VStack(spacing: 16) {
                // Show audit log entries in chronological order
                let sortedAuditLogs = request.auditLog.sorted(by: { $0.performedAt < $1.performedAt })
                
                if sortedAuditLogs.isEmpty {
                    // Fallback to basic timeline if no audit logs
                    DetailTimelineItem(
                        title: "Request Created",
                        subtitle: "Maintenance request was created by \(request.reportedBy)",
                        timestamp: request.createdAt,
                        icon: "plus.circle.fill",
                        color: .blue
                    )
                    
                    if request.updatedAt != request.createdAt {
                        DetailTimelineItem(
                            title: "Request Updated",
                            subtitle: "Request details were modified",
                            timestamp: request.updatedAt,
                            icon: "pencil.circle.fill",
                            color: .orange
                        )
                    }
                    
                    if let completedAt = request.completedAt {
                        DetailTimelineItem(
                            title: "Request Completed",
                            subtitle: "Maintenance work was completed",
                            timestamp: completedAt,
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                    }
                } else {
                    // Show detailed audit log timeline
                    ForEach(sortedAuditLogs, id: \.id) { log in
                        DetailTimelineItem(
                            title: log.action.rawValue,
                            subtitle: "By \(log.performedBy)" + (log.notes != nil ? " - \(log.notes!)" : ""),
                            timestamp: log.performedAt,
                            icon: log.action.icon,
                            color: log.action.color
                        )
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
    }
    
    // MARK: - Audit Log Section
    private var auditLogSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            DetailSectionHeader(title: "Activity Log", icon: "list.clipboard.fill")
            
            VStack(spacing: 16) {
                ForEach(request.auditLog.sorted(by: { $0.performedAt > $1.performedAt })) { log in
                    DetailAuditLogCard(log: log)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
    
    // MARK: - Functions
    
    private func updateStatus() {
        let oldStatus = request.status
        request.status = newStatus
        request.updatedAt = Date()
        
        if newStatus == .completed {
            request.completedAt = Date()
        }
        
        // Create audit log entry
        let auditLog = MaintenanceAuditLog(
            action: .statusChanged,
            fieldName: "status",
            oldValue: oldStatus.rawValue,
            newValue: newStatus.rawValue,
            performedBy: "Current User", // In a real app, this would be the logged-in user
            notes: statusUpdateNotes.isEmpty ? nil : statusUpdateNotes
        )
        auditLog.maintenanceRequest = request
        request.auditLog.append(auditLog)
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveMaintenanceRequest(request)
            
            await MainActor.run {
                showingStatusUpdate = false
                statusUpdateNotes = ""
            }
        }
    }
    
    private func resolveRequest() {
        // Create audit log entry for resolution
        let auditLog = MaintenanceAuditLog(
            action: .completed,
            fieldName: "status",
            oldValue: request.status.rawValue,
            newValue: MaintenanceStatus.completed.rawValue,
            performedBy: "Current User", // In a real app, this would be the logged-in user
            notes: "Request resolved and marked as completed"
        )
        auditLog.maintenanceRequest = request
        request.auditLog.append(auditLog)
        
        // Update request status
        request.status = .completed
        request.completedAt = Date()
        request.updatedAt = Date()
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveMaintenanceRequest(request)
            
            // Send completion notification
            NotificationService.shared.sendMaintenanceCompleted(request)
            
            await MainActor.run {
                dismiss()
            }
        }
    }
    
    private func deleteRequest() {
        // Create audit log entry before deletion
        let auditLog = MaintenanceAuditLog(
            action: .deleted,
            performedBy: "Current User", // In a real app, this would be the logged-in user
            notes: "Request deleted"
        )
        auditLog.maintenanceRequest = request
        request.auditLog.append(auditLog)
        
        // Soft delete
        request.isDeleted = true
        request.deletedAt = Date()
        request.deletedBy = "Current User"
        request.updatedAt = Date()
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveMaintenanceRequest(request)
            
            await MainActor.run {
                dismiss()
            }
        }
    }
}

// MARK: - Supporting Views

struct DetailSectionHeader: View {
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

struct MaintenanceInfoRow: View {
    let icon: String
    let title: String
    let value: String
    var iconColor: Color = .secondary
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.system(.body, weight: .medium))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct DetailCommentCard: View {
    let comment: MaintenanceComment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                // Author Avatar
                Circle()
                    .fill(.blue.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(String(comment.author.prefix(1)).uppercased())
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundColor(.blue)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(comment.author)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(comment.createdAt, style: .relative)
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Text(comment.content)
                .font(.system(.body, design: .rounded))
                .foregroundColor(.primary)
                .lineLimit(nil)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .stroke(.separator.opacity(0.3), lineWidth: 0.5)
        )
    }
}

struct DetailAuditLogCard: View {
    let log: MaintenanceAuditLog
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                // Action Icon
                Circle()
                    .fill(log.action.color.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: log.action.icon)
                            .font(.system(.body, weight: .semibold))
                            .foregroundColor(log.action.color)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(log.action.rawValue)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text("By \(log.performedBy)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text(log.performedAt, style: .relative)
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(.secondary.opacity(0.1))
                    )
            }
            
            if let fieldName = log.fieldName, let oldValue = log.oldValue, let newValue = log.newValue {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(fieldName.capitalized): \(oldValue) → \(newValue)")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(log.action.color.opacity(0.1))
                        )
                }
            }
            
            if let notes = log.notes, !notes.isEmpty {
                Text(notes)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
                    .italic()
                    .padding(.top, 4)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .stroke(log.action.color.opacity(0.3), lineWidth: 1)
        )
    }
}

struct DetailTimelineItem: View {
    let title: String
    let subtitle: String
    let timestamp: Date
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Timeline Icon
            Circle()
                .fill(color.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(.body, weight: .semibold))
                        .foregroundColor(color)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(timestamp, style: .relative)
                .font(.system(.caption, design: .rounded, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(.secondary.opacity(0.1))
                )
        }
        .padding(.vertical, 4)
    }
}

struct MaintenanceStatusUpdateView: View {
    let request: MaintenanceRequest
    @Binding var newStatus: MaintenanceStatus
    @Binding var notes: String
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Current Status Section
                    VStack(alignment: .leading, spacing: 16) {
                        DetailSectionHeader(title: "Current Status", icon: "info.circle.fill")
                        
                        HStack(spacing: 12) {
                            Image(systemName: request.status.icon)
                                .font(.system(.title2, weight: .semibold))
                                .foregroundColor(request.status.color)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(request.status.rawValue)
                                    .font(.system(.title3, design: .rounded, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text("Current status of this request")
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(request.status.color.opacity(0.1))
                                .stroke(request.status.color.opacity(0.3), lineWidth: 1)
                        )
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                    )
                    
                    // New Status Section
                    VStack(alignment: .leading, spacing: 16) {
                        DetailSectionHeader(title: "New Status", icon: "arrow.clockwise.circle.fill")
                        
                        StatusSelectionView(selectedStatus: $newStatus)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                    )
                    
                    // Notes Section
                    VStack(alignment: .leading, spacing: 16) {
                        DetailSectionHeader(title: "Notes (Optional)", icon: "note.text")
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Add any additional notes about this status change")
                                .font(.system(.caption, design: .rounded))
                                .foregroundColor(.secondary)
                            
                            TextField("Enter notes...", text: $notes, axis: .vertical)
                                .font(.system(.body, design: .rounded))
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.ultraThinMaterial)
                                        .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                                )
                                .lineLimit(3...6)
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                    )
                    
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
            .navigationTitle("Update Status")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                    }
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(.blue)
                    )
                }
            }
        }
    }
}


// MARK: - Status Selection View
struct StatusSelectionView: View {
    @Binding var selectedStatus: MaintenanceStatus
    
    var body: some View {
        VStack(spacing: 12) {
            StatusButton(status: .open, selectedStatus: $selectedStatus)
            StatusButton(status: .inProgress, selectedStatus: $selectedStatus)
            StatusButton(status: .pendingApproval, selectedStatus: $selectedStatus)
            StatusButton(status: .completed, selectedStatus: $selectedStatus)
            StatusButton(status: .cancelled, selectedStatus: $selectedStatus)
            StatusButton(status: .onHold, selectedStatus: $selectedStatus)
        }
    }
}

struct StatusButton: View {
    let status: MaintenanceStatus
    @Binding var selectedStatus: MaintenanceStatus
    
    var body: some View {
        Button(action: { selectedStatus = status }) {
            HStack(spacing: 12) {
                Image(systemName: status.icon)
                    .font(.system(.title3, weight: .semibold))
                    .foregroundColor(status.color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(status.rawValue)
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Text("Status: \(status.rawValue)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if selectedStatus == status {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(.title3, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selectedStatus == status ? status.color.opacity(0.1) : .clear)
                    .stroke(selectedStatus == status ? status.color.opacity(0.3) : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationView {
        MaintenanceRequestDetailView(
            request: MaintenanceRequest(
                title: "Broken Light Fixture",
                description: "The light fixture in the main lounge is not working properly. It flickers and sometimes doesn't turn on at all.",
                location: "Main Lounge",
                roomNumber: "Lounge A",
                careHome: "PrimeLife Care Home",
                category: .electrical,
                priority: .high,
                reportedBy: "John Smith"
            )
        )
    }
    .modelContainer(for: [MaintenanceRequest.self], inMemory: true)
}

