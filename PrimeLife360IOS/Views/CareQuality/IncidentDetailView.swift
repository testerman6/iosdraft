import SwiftUI
import SwiftData
import Charts

struct IncidentDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let incident: IncidentReport
    @State private var showingEditView = false
    @State private var showingAddComment = false
    @State private var showingPhotoViewer = false
    @State private var selectedPhotoIndex = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection
                
                // Status and Priority
                statusSection
                
                // Incident Details
                detailsSection
                
                // Photos
                if !incident.photos.isEmpty {
                    photosSection
                }
                
                // Timeline
                timelineSection
                
                // Comments
                commentsSection
            }
            .padding()
        }
        .navigationTitle("Incident Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Edit Incident") {
                        showingEditView = true
                    }
                    
                    Button("Add Comment") {
                        showingAddComment = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(Color.accentColor)
                }
            }
        }
        .sheet(isPresented: $showingEditView) {
            EditIncidentReportView(incident: incident)
        }
        .sheet(isPresented: $showingAddComment) {
            AddIncidentCommentView(incident: incident)
        }
        .sheet(isPresented: $showingPhotoViewer) {
            // Create a simple photo viewer for incident photos
            IncidentPhotoViewerView(photos: incident.photos, selectedIndex: $selectedPhotoIndex)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(incident.title)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(incident.incidentType.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(incident.severity.rawValue)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(incident.severity.color)
                        )
                    
                    Text(incident.incidentDate, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(incident.incidentDescription)
                .font(.body)
                .foregroundColor(.primary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
    }
    
    // MARK: - Status Section
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Status & Priority")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                StatusCard(
                    title: "Status",
                    value: incident.status.rawValue,
                    color: .blue
                )
                
                StatusCard(
                    title: "Severity",
                    value: incident.severity.rawValue,
                    color: incident.severity.color
                )
            }
        }
    }
    
    // MARK: - Details Section
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Incident Details")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    Image(systemName: "location.fill")
                        .foregroundColor(.blue)
                        .font(.system(.body, weight: .medium))
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Location")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(incident.location)
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                if let residentId = incident.residentId {
                    InfoRow(
                        icon: "person.fill",
                        title: "Resident",
                        value: "Resident \(residentId.uuidString.prefix(8))",
                        iconColor: Color.green
                    )
                }
                
                if let staffId = incident.staffId {
                    InfoRow(
                        icon: "person.badge.clock.fill",
                        title: "Staff Member",
                        value: "Staff \(staffId.uuidString.prefix(8))",
                        iconColor: .orange
                    )
                }
                
                InfoRow(
                    icon: "calendar.fill",
                    title: "Date & Time",
                    value: incident.incidentDate.formatted(date: .abbreviated, time: .shortened),
                    iconColor: .purple
                )
            }
        }
    }
    
    // MARK: - Photos Section
    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Photos")
                .font(.headline)
                .fontWeight(.semibold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(incident.photos.enumerated()), id: \.element.id) { index, photo in
                        Button(action: {
                            selectedPhotoIndex = index
                            showingPhotoViewer = true
                        }) {
                            Image(uiImage: UIImage(data: photo.imageData) ?? UIImage(systemName: "photo")!)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Timeline Section
    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Timeline")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                TimelineItem(
                    title: "Incident Reported",
                    subtitle: "By \(incident.reportedBy)",
                    timestamp: incident.incidentDate,
                    icon: "exclamationmark.triangle.fill",
                    color: .red
                )
                
                // Investigation timeline item removed as investigationDate is not available in the model
                
                if incident.status == .resolved, let resolutionDate = incident.resolutionDate {
                    TimelineItem(
                        title: "Incident Resolved",
                        subtitle: "By \(incident.assignedTo ?? "Unknown")",
                        timestamp: resolutionDate,
                        icon: "checkmark.circle.fill",
                        color: .green
                    )
                }
            }
        }
    }
    
    // MARK: - Comments Section
    private var commentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Comments")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Add Comment") {
                    showingAddComment = true
                }
                .font(.caption)
                .foregroundColor(Color.accentColor)
            }
            
            if incident.comments.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "bubble.left")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("No comments yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                VStack(spacing: 12) {
                    ForEach(incident.comments) { comment in
                        IncidentCommentCard(comment: comment)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct StatusCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct TimelineItem: View {
    let title: String
    let subtitle: String
    let timestamp: Date
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(timestamp, style: .relative)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
    }
}

struct IncidentCommentCard: View {
    let comment: IncidentComment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(comment.addedBy)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Text(comment.addedDate, style: .relative)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Text(comment.comment)
                .font(.subheadline)
                .foregroundStyle(.primary)
            
            if comment.isInternal {
                HStack {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                    
                    Text("Internal Note")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
    }
}

struct IncidentPhotoViewerView: View {
    let photos: [IncidentPhoto]
    @Binding var selectedIndex: Int
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            TabView(selection: $selectedIndex) {
                ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                    Image(uiImage: UIImage(data: photo.imageData) ?? UIImage(systemName: "photo")!)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                    .tag(index)
                }
            }
            .tabViewStyle(.page)
            .navigationTitle("Photo \(selectedIndex + 1) of \(photos.count)")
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
    NavigationView {
        IncidentDetailView(incident: IncidentReport(
            incidentType: .fall,
            severity: .moderate,
            title: "Sample Incident",
            description: "This is a sample incident description",
            residentId: nil,
            staffId: nil,
            location: "Room 101",
            incidentDate: Date(),
            reportedBy: "John Doe",
            witnesses: [],
            immediateActions: [],
            followUpActions: []
        ))
    }
    .modelContainer(for: [IncidentReport.self, IncidentPhoto.self, IncidentComment.self])
}