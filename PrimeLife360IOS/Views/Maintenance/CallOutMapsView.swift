//
//  CallOutMapsView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import MapKit
import CoreLocation

struct CallOutMapsView: View {
    let callOutRequest: CallOutRequest
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager = LocationManager()
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @State private var showingDirections = false
    @State private var route: MKRoute?
    @State private var estimatedTravelTime: TimeInterval?
    @State private var estimatedDistance: CLLocationDistance?
    
    var body: some View {
        ZStack {
            // Map View
            Map(coordinateRegion: $region, annotationItems: [callOutRequest.location]) { location in
                MapAnnotation(coordinate: CLLocationCoordinate2D(latitude: location.latitude, longitude: location.longitude)) {
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(.red)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(.white, lineWidth: 3)
                                )
                            
                            Image(systemName: "location.fill")
                                .font(.system(.caption, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        
                        Text(location.name)
                            .font(.system(.caption2, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(.ultraThinMaterial)
                                    .shadow(radius: 2)
                            )
                    }
                }
            }
            .onAppear {
                setupMap()
                calculateRoute()
            }
            
            // Overlay Controls
            VStack {
                Spacer()
                
                // Bottom Control Panel
                VStack(spacing: 16) {
                    // Location Info Card
                    locationInfoCard
                    
                    // Action Buttons
                    actionButtons
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("Navigation")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Close") {
                    dismiss()
                }
                .font(.system(.body, design: .rounded, weight: .medium))
                .foregroundColor(.primary)
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: centerOnLocation) {
                    Image(systemName: "location.fill")
                        .font(.system(.body, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
        }
    }
    
    // MARK: - View Components
    
    private var locationInfoCard: some View {
        VStack(alignment: .leading, spacing: 16) {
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
                        .lineLimit(2)
                    
                    Text(callOutRequest.location.address)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
            }
            
            // Route Information
            if let travelTime = estimatedTravelTime, let distance = estimatedDistance {
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Distance")
                            .font(.system(.caption, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(formatDistance(distance))
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                    
                    Divider()
                        .frame(height: 30)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Travel Time")
                            .font(.system(.caption, design: .rounded, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(formatTravelTime(travelTime))
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                .padding(.top, 8)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
        )
    }
    
    private var actionButtons: some View {
        HStack(spacing: 12) {
            // Open in Apple Maps Button
            Button(action: openInAppleMaps) {
                HStack(spacing: 10) {
                    Image(systemName: "map.fill")
                        .font(.system(.body, weight: .semibold))
                    
                    Text("Apple Maps")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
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
            
            // Get Directions Button
            Button(action: getDirections) {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                        .font(.system(.body, weight: .semibold))
                    
                    Text("Directions")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [.green, .green.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .green.opacity(0.3), radius: 4, x: 0, y: 2)
                )
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Helper Functions
    
    private func setupMap() {
        let destination = CLLocationCoordinate2D(
            latitude: callOutRequest.location.latitude,
            longitude: callOutRequest.location.longitude
        )
        
        region = MKCoordinateRegion(
            center: destination,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
    }
    
    private func centerOnLocation() {
        let destination = CLLocationCoordinate2D(
            latitude: callOutRequest.location.latitude,
            longitude: callOutRequest.location.longitude
        )
        
        withAnimation(.easeInOut(duration: 1.0)) {
            region.center = destination
        }
    }
    
    private func calculateRoute() {
        guard let currentLocation = locationManager.currentLocation else {
            // If no current location, use a default location for demonstration
            let defaultLocation = CLLocation(latitude: 51.5074, longitude: -0.1278)
            calculateRoute(from: defaultLocation)
            return
        }
        
        calculateRoute(from: currentLocation)
    }
    
    private func calculateRoute(from source: CLLocation) {
        let destination = CLLocation(
            latitude: callOutRequest.location.latitude,
            longitude: callOutRequest.location.longitude
        )
        
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: source.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destination.coordinate))
        request.transportType = .automobile
        request.requestsAlternateRoutes = false
        
        let directions = MKDirections(request: request)
        
        directions.calculate { response, error in
            DispatchQueue.main.async {
                if let route = response?.routes.first {
                    self.route = route
                    self.estimatedTravelTime = route.expectedTravelTime
                    self.estimatedDistance = route.distance
                }
            }
        }
    }
    
    private func openInAppleMaps() {
        let destination = CLLocationCoordinate2D(
            latitude: callOutRequest.location.latitude,
            longitude: callOutRequest.location.longitude
        )
        
        let placemark = MKPlacemark(coordinate: destination)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = callOutRequest.location.name
        
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsMapTypeKey: MKMapType.standard.rawValue,
            MKLaunchOptionsShowsTrafficKey: true
        ])
    }
    
    private func getDirections() {
        let destination = CLLocationCoordinate2D(
            latitude: callOutRequest.location.latitude,
            longitude: callOutRequest.location.longitude
        )
        
        let placemark = MKPlacemark(coordinate: destination)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = callOutRequest.location.name
        
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
    }
    
    private func formatDistance(_ distance: CLLocationDistance) -> String {
        if distance < 1000 {
            return String(format: "%.0f m", distance)
        } else {
            return String(format: "%.1f km", distance / 1000)
        }
    }
    
    private func formatTravelTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = Int(time) % 3600 / 60
        
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else {
            return String(format: "%dm", minutes)
        }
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
    
    return CallOutMapsView(callOutRequest: sampleRequest)
}
