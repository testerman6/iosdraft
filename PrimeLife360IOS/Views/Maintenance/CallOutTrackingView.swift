//
//  CallOutTrackingView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData
import MapKit
import CoreLocation
import Combine

struct CallOutTrackingView: View {
    let callOutRequest: CallOutRequest
    @Environment(\.modelContext) private var modelContext
    @StateObject private var locationManager = LocationManager()
    @StateObject private var dataManager = DataManager.shared
    
    @State private var showingMaps = false
    @State private var estimatedArrival: Date?
    @State private var distanceFromDestination: Double?
    @State private var isTracking = false
    @State private var currentStatus: CallOutStatus = .requested
    @State private var showingStatusUpdate = false
    @State private var showingNotes = false
    @State private var newNote = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background with subtle gradient
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemGray6).opacity(0.2),
                        Color(.systemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 24) {
                        // Header Section
                        headerSection
                        
                        // Status Section
                        statusSection
                        
                        // Location & Navigation Section
                        locationSection
                        
                        // Tracking Section
                        if isTracking {
                            trackingSection
                        }
                        
                        // Actions Section
                        actionsSection
                        
                        // Notes Section
                        notesSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 50)
                }
            }
            .navigationTitle("Call Out Tracking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        // Dismiss or navigate back
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
                }
            }
            .onAppear {
                setupLocationTracking()
            }
            .sheet(isPresented: $showingMaps) {
                NavigationView {
                    CallOutMapsView(callOutRequest: callOutRequest)
                }
            }
            .sheet(isPresented: $showingStatusUpdate) {
                StatusUpdateView(callOutRequest: callOutRequest, currentStatus: $currentStatus)
            }
            .sheet(isPresented: $showingNotes) {
                NotesView(callOutRequest: callOutRequest, newNote: $newNote)
            }
        }
    }
    
    // MARK: - View Sections
    
    private var headerSection: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(callOutRequest.title)
                        .font(.system(.title, design: .rounded, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primary, .primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("\(callOutRequest.careHome) - Room \(callOutRequest.room)")
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    // Priority Badge
                    HStack(spacing: 6) {
                        Image(systemName: callOutRequest.priority.icon)
                            .font(.system(.caption, weight: .semibold))
                        Text(callOutRequest.priority.rawValue)
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(callOutRequest.priority.color)
                    )
                    
                    // Status Badge
                    HStack(spacing: 6) {
                        Image(systemName: currentStatus.icon)
                            .font(.system(.caption, weight: .semibold))
                        Text(currentStatus.rawValue)
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(currentStatus.color)
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "clock.fill")
                    .font(.system(.body, weight: .semibold))
                    .foregroundColor(.blue)
                
                Text("Status Timeline")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(spacing: 16) {
                StatusTimelineItem(
                    status: .requested,
                    title: "Request Created",
                    timestamp: callOutRequest.createdAt,
                    isCompleted: true,
                    isCurrent: currentStatus == .requested
                )
                
                StatusTimelineItem(
                    status: .assigned,
                    title: "Assigned to Technician",
                    timestamp: callOutRequest.assignedAt,
                    isCompleted: callOutRequest.assignedAt != nil,
                    isCurrent: currentStatus == .assigned
                )
                
                StatusTimelineItem(
                    status: .enRoute,
                    title: "En Route to Location",
                    timestamp: callOutRequest.startedAt,
                    isCompleted: callOutRequest.startedAt != nil,
                    isCurrent: currentStatus == .enRoute
                )
                
                StatusTimelineItem(
                    status: .arrived,
                    title: "Arrived at Location",
                    timestamp: callOutRequest.actualArrival,
                    isCompleted: callOutRequest.actualArrival != nil,
                    isCurrent: currentStatus == .arrived
                )
                
                StatusTimelineItem(
                    status: .inProgress,
                    title: "Work in Progress",
                    timestamp: nil,
                    isCompleted: false,
                    isCurrent: currentStatus == .inProgress
                )
                
                StatusTimelineItem(
                    status: .completed,
                    title: "Work Completed",
                    timestamp: callOutRequest.completedAt,
                    isCompleted: callOutRequest.completedAt != nil,
                    isCurrent: currentStatus == .completed
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "location.fill")
                    .font(.system(.body, weight: .semibold))
                    .foregroundColor(.blue)
                
                Text("Location & Navigation")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(spacing: 16) {
                // Destination Info
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.red.opacity(0.1), .orange.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "location.fill")
                            .font(.system(.title2, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.red, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(callOutRequest.location.name)
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text(callOutRequest.location.address)
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.quaternary.opacity(0.2))
                )
                
                // Navigation Button
                Button(action: { showingMaps = true }) {
                    HStack(spacing: 12) {
                        Image(systemName: "map.fill")
                            .font(.system(.body, weight: .semibold))
                        
                        Text("Open in Apple Maps")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                        
                        Spacer()
                        
                        Image(systemName: "arrow.up.right")
                            .font(.system(.body, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .blue.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var trackingSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "location.circle.fill")
                    .font(.system(.body, weight: .semibold))
                    .foregroundColor(.green)
                
                Text("Live Tracking")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                // Tracking indicator
                HStack(spacing: 6) {
                    Circle()
                        .fill(.green)
                        .frame(width: 8, height: 8)
                        .scaleEffect(1.0)
                        .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isTracking)
                    
                    Text("Live")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.green)
                }
            }
            
            VStack(spacing: 16) {
                // ETA Card
                if let eta = estimatedArrival {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.green.opacity(0.1), .blue.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 50, height: 50)
                            
                            Image(systemName: "clock.fill")
                                .font(.system(.title2, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, .blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Estimated Arrival")
                                .font(.system(.caption, design: .rounded, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(eta, style: .time)
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.green.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.green.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                
                // Distance Card
                if let distance = distanceFromDestination {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 50, height: 50)
                            
                            Image(systemName: "location.circle.fill")
                                .font(.system(.title2, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Distance to Destination")
                                .font(.system(.caption, design: .rounded, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(formatDistance(distance))
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.blue.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.blue.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "gearshape.fill")
                    .font(.system(.body, weight: .semibold))
                    .foregroundColor(.blue)
                
                Text("Actions")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                // Start Tracking Button
                Button(action: startTracking) {
                    HStack(spacing: 12) {
                        Image(systemName: isTracking ? "stop.circle.fill" : "play.circle.fill")
                            .font(.system(.body, weight: .semibold))
                        
                        Text(isTracking ? "Stop Tracking" : "Start Tracking")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                        
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: isTracking ? [.red, .red.opacity(0.8)] : [.green, .green.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: isTracking ? .red.opacity(0.3) : .green.opacity(0.3), radius: 4, x: 0, y: 2)
                    )
                }
                .buttonStyle(.plain)
                
                // Update Status Button
                Button(action: { showingStatusUpdate = true }) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .font(.system(.body, weight: .semibold))
                        
                        Text("Update Status")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                        
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .blue.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
                    )
                }
                .buttonStyle(.plain)
                
                // Add Notes Button
                Button(action: { showingNotes = true }) {
                    HStack(spacing: 12) {
                        Image(systemName: "note.text.badge.plus")
                            .font(.system(.body, weight: .semibold))
                        
                        Text("Add Notes")
                            .font(.system(.body, design: .rounded, weight: .semibold))
                        
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [.purple, .purple.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .purple.opacity(0.3), radius: 4, x: 0, y: 2)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "note.text")
                    .font(.system(.body, weight: .semibold))
                    .foregroundColor(.blue)
                
                Text("Notes")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            if callOutRequest.notes.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "note.text")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("No notes yet")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundColor(.secondary)
                    
                    Text("Add notes to track progress and updates")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.quaternary.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 1, dash: [8, 4])
                                )
                        )
                )
            } else {
                VStack(spacing: 12) {
                    ForEach(callOutRequest.notes, id: \.id) { note in
                        NoteCardView(note: note)
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    // MARK: - Helper Functions
    
    private func setupLocationTracking() {
        currentStatus = callOutRequest.status
        locationManager.requestLocationPermission()
    }
    
    private func startTracking() {
        isTracking.toggle()
        
        if isTracking {
            locationManager.startLocationUpdates()
            locationManager.onLocationUpdate = { location in
                updateLocationTracking(location)
            }
        } else {
            locationManager.stopLocationUpdates()
        }
    }
    
    private func updateLocationTracking(_ location: CLLocation) {
        let destination = CLLocation(
            latitude: callOutRequest.location.latitude,
            longitude: callOutRequest.location.longitude
        )
        
        let distance = location.distance(from: destination)
        distanceFromDestination = distance
        
        // Calculate ETA based on distance and average speed
        let averageSpeed: Double = 30 // km/h
        let timeInHours = distance / 1000 / averageSpeed
        estimatedArrival = Date().addingTimeInterval(timeInHours * 3600)
        
        // Create tracking update
        let trackingUpdate = CallOutTrackingUpdate(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            estimatedArrival: estimatedArrival,
            distanceFromDestination: distance
        )
        
        callOutRequest.trackingUpdates.append(trackingUpdate)
        
        // Save to database
        Task {
            await dataManager.saveCallOutRequest(callOutRequest)
        }
    }
    
    private func formatDistance(_ distance: Double) -> String {
        if distance < 1000 {
            return String(format: "%.0f m", distance)
        } else {
            return String(format: "%.1f km", distance / 1000)
        }
    }
}

// MARK: - Supporting Views

struct StatusTimelineItem: View {
    let status: CallOutStatus
    let title: String
    let timestamp: Date?
    let isCompleted: Bool
    let isCurrent: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Status Icon
            ZStack {
                Circle()
                    .fill(
                        isCurrent ? status.color :
                        isCompleted ? .green :
                        .gray.opacity(0.3)
                    )
                    .frame(width: 32, height: 32)
                
                Image(systemName: status.icon)
                    .font(.system(.caption, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
                
                if let timestamp = timestamp {
                    Text(timestamp, style: .time)
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                } else if isCurrent {
                    Text("In Progress")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(status.color)
                }
            }
            
            Spacer()
        }
    }
}

struct NoteCardView: View {
    let note: CallOutNote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(note.author)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundColor(.blue)
                
                Spacer()
                
                Text(note.createdAt, style: .time)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            Text(note.content)
                .font(.system(.body, design: .rounded))
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.quaternary.opacity(0.3))
        )
    }
}

// MARK: - Location Manager

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    var onLocationUpdate: ((CLLocation) -> Void)?
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startLocationUpdates() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            return
        }
        locationManager.startUpdatingLocation()
    }
    
    func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location
        onLocationUpdate?(location)
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
    }
}

#Preview {
    let sampleLocation = CallOutLocation(
        name: "PrimeLife Care Home - Central",
        address: "123 Main Street, London, SW1A 1AA",
        latitude: 51.5074,
        longitude: -0.1278,
        careHomeId: "central-001"
    )
    
    let sampleRequest = CallOutRequest(
        title: "Emergency Plumbing Issue",
        description: "Water leak in room 205",
        careHome: "PrimeLife Central",
        room: "205",
        issue: "Water leak",
        priority: .urgent,
        requestedBy: "Manager",
        headOfficeUsers: ["headoffice@primelife.com"],
        location: sampleLocation
    )
    
    return CallOutTrackingView(callOutRequest: sampleRequest)
        .modelContainer(for: [CallOutRequest.self], inMemory: true)
}
