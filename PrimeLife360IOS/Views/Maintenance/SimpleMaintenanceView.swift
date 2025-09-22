//
//  SimpleMaintenanceView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct SimpleMaintenanceView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<MaintenanceRequest> { !$0.isDeleted }) private var maintenanceRequests: [MaintenanceRequest]
    @State private var showingNewRequest = false
    @State private var showingJobsList = false
    @State private var showingCompleteJob = false
    
    private var urgentJobs: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.priority == .urgent || $0.priority == .emergency }
    }
    
    private var openJobs: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .open }
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 6) {
                    Text("MAINTENANCE")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Simple & Easy to Use")
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.top, 20)
                .padding(.bottom, 16)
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
                    VStack(spacing: 20) {
                        Spacer(minLength: 10)
                        
                        // Quick Status
                        if !urgentJobs.isEmpty {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.title2)
                                        .foregroundColor(.red)
                                    Text("\(urgentJobs.count) URGENT JOBS")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.red)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.red.opacity(0.1))
                                        .stroke(.red.opacity(0.3), lineWidth: 2)
                                )
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Three Main Buttons
                        VStack(spacing: 16) {
                            // REPORT PROBLEM Button
                            BigActionButton(
                                title: "REPORT PROBLEM",
                                subtitle: "Something needs fixing?",
                                icon: "exclamationmark.triangle.fill",
                                color: .red,
                                action: {
                                    showingNewRequest = true
                                }
                            )
                            
                            // VIEW JOBS Button
                            BigActionButton(
                                title: "VIEW JOBS",
                                subtitle: "See your assigned work",
                                icon: "list.bullet.rectangle.fill",
                                color: .blue,
                                action: {
                                    showingJobsList = true
                                }
                            )
                            
                            // COMPLETE JOB Button
                            BigActionButton(
                                title: "COMPLETE JOB",
                                subtitle: "Mark work as finished",
                                icon: "checkmark.circle.fill",
                                color: Color("AppGreen"),
                                action: {
                                    showingCompleteJob = true
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 10)
                        
                        // Footer Info
                        VStack(spacing: 8) {
                            Text("Need Help?")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            Text("Call: 555-MAINT (555-62468)")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                        .padding(.bottom, 30)
                    }
                    .frame(maxWidth: .infinity)
                }
                .background(Color(.systemBackground))
            }
        }
        .ignoresSafeArea(.all)
        .sheet(isPresented: $showingNewRequest) {
            SimpleNewMaintenanceRequestView()
        }
        .sheet(isPresented: $showingJobsList) {
            SimpleJobsListView()
        }
        .sheet(isPresented: $showingCompleteJob) {
            SimpleCompleteJobView()
        }
    }
}

// MARK: - Big Action Button
// BigActionButton is now defined in Extensions/ButtonStyles.swift

// MARK: - Simple Jobs List View
struct SimpleJobsListView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<MaintenanceRequest> { !$0.isDeleted }) private var maintenanceRequests: [MaintenanceRequest]
    @State private var selectedJob: MaintenanceRequest?
    @State private var showingJobDetail = false
    
    private var openJobs: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .open }
    }
    
    private var inProgressJobs: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .inProgress }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Text("YOUR JOBS")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Tap a job to see details")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.top, 20)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.blue.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                // Jobs List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        // In Progress Jobs
                        if !inProgressJobs.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("IN PROGRESS")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("AppOrange"))
                                    .padding(.horizontal, 20)
                                
                                ForEach(inProgressJobs) { job in
                                    Button(action: {
                                        selectedJob = job
                                        showingJobDetail = true
                                    }) {
                                        SimpleJobCard(job: job, status: "IN PROGRESS", color: Color("AppOrange"))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        
                        // Open Jobs
                        if !openJobs.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("NEW JOBS")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 20)
                                
                                ForEach(openJobs) { job in
                                    Button(action: {
                                        selectedJob = job
                                        showingJobDetail = true
                                    }) {
                                        SimpleJobCard(job: job, status: "NEW", color: .blue)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        
                        if openJobs.isEmpty && inProgressJobs.isEmpty {
                            VStack(spacing: 20) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(Color("AppGreen"))
                                
                                Text("NO JOBS")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.secondary)
                                
                                Text("All caught up!")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 60)
                        }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationBarHidden(true)
        .overlay(
            // Close button
            VStack {
                HStack {
                    Spacer()
                    Button("DONE") {
                        dismiss()
                    }
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white.opacity(0.2))
                    )
                    .padding(.trailing, 20)
                    .padding(.top, 10)
                }
                Spacer()
            }
        )
        .sheet(isPresented: $showingJobDetail) {
            if let job = selectedJob {
                SimpleJobDetailView(job: job)
            }
        }
    }
}

// MARK: - Simple Job Card
struct SimpleJobCard: View {
    let job: MaintenanceRequest
    let status: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    Text(job.location)
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(spacing: 8) {
                    Text(status)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(color)
                        )
                    
                    if job.priority == .urgent || job.priority == .emergency {
                        Text("URGENT")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.red)
                            )
                    }
                }
            }
            
            Text(job.requestDescription)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(3)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .stroke(color.opacity(0.3), lineWidth: 2)
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Simple Complete Job View
struct SimpleCompleteJobView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<MaintenanceRequest> { !$0.isDeleted }) private var maintenanceRequests: [MaintenanceRequest]
    @State private var selectedJob: MaintenanceRequest?
    @State private var showingJobSelection = true
    
    private var inProgressJobs: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .inProgress }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Text("COMPLETE JOB")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Mark a job as finished")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.top, 20)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color("AppGreen"), Color("AppGreen").opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                if showingJobSelection {
                    // Job Selection
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if inProgressJobs.isEmpty {
                                VStack(spacing: 20) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 60))
                                        .foregroundColor(Color("AppGreen"))
                                    
                                    Text("NO JOBS TO COMPLETE")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.secondary)
                                    
                                    Text("All jobs are already finished!")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.top, 60)
                            } else {
                                ForEach(inProgressJobs) { job in
                                    Button(action: {
                                        selectedJob = job
                                        showingJobSelection = false
                                    }) {
                                        SimpleJobCard(job: job, status: "IN PROGRESS", color: Color("AppOrange"))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 20)
                    }
                } else if let job = selectedJob {
                    // Job Completion Form
                    ScrollView {
                        VStack(spacing: 30) {
                            // Job Details
                            VStack(alignment: .leading, spacing: 16) {
                                Text("JOB DETAILS")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(job.title)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    
                                    Text(job.location)
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                    
                                    Text(job.requestDescription)
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                            )
                            
                            // Completion Actions
                            VStack(spacing: 20) {
                                Button(action: {
                                    // Mark as completed
                                    job.status = .completed
                                    job.completedAt = Date()
                                    job.updatedAt = Date()
                                    
                                    do {
                                        try modelContext.save()
                                        print("✅ SimpleCompleteJobView: Job completed successfully: \(job.title) - Status: \(job.status.rawValue) - CompletedAt: \(job.completedAt?.description ?? "nil")")
                                        
                                        // Send completion notification
                                        NotificationService.shared.sendMaintenanceCompleted(job)
                                        
                                        // Post notification to refresh other views
                                        NotificationCenter.default.post(name: .maintenanceRequestUpdated, object: job)
                                        print("📢 SimpleCompleteJobView: Posted maintenanceRequestUpdated notification")
                                        
                                        dismiss()
                                    } catch {
                                        print("❌ SimpleCompleteJobView: Error saving: \(error)")
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title2)
                                        Text("MARK AS COMPLETED")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 60)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color("AppGreen"))
                                    )
                                }
                                
                                Button(action: {
                                    showingJobSelection = true
                                    selectedJob = nil
                                }) {
                                    Text("BACK TO JOBS")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.blue)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 50)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(.blue, lineWidth: 2)
                                        )
                                }
                            }
                        }
                        .padding(20)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .overlay(
            // Close button
            VStack {
                HStack {
                    Spacer()
                    Button("DONE") {
                        dismiss()
                    }
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white.opacity(0.2))
                    )
                    .padding(.trailing, 20)
                    .padding(.top, 10)
                }
                Spacer()
            }
        )
    }
}

#Preview {
    SimpleMaintenanceView()
        .modelContainer(for: [MaintenanceRequest.self], inMemory: true)
}
