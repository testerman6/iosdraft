//
//  FirebaseDemoView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI

struct FirebaseDemoView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var maintenanceRequests: [MaintenanceRequest] = []
    @State private var showingAddRequest = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "cloud.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("Firebase Integration")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Data is automatically saved to Firebase and synced across devices")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                // Status
                if dataManager.isLoading {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Syncing with Firebase...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let errorMessage = dataManager.errorMessage {
                    Text("Error: \(errorMessage)")
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
                
                // Data Count
                VStack(spacing: 4) {
                    Text("Maintenance Requests")
                        .font(.headline)
                    Text("\(maintenanceRequests.count) items")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                
                // Actions
                VStack(spacing: 12) {
                    Button("Add New Request") {
                        showingAddRequest = true
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Refresh from Firebase") {
                        Task {
                            maintenanceRequests = await dataManager.loadMaintenanceRequests()
                        }
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Sync All Data") {
                        Task {
                            await dataManager.syncAllData()
                            maintenanceRequests = await dataManager.loadMaintenanceRequests()
                        }
                    }
                    .buttonStyle(.bordered)
                }
                
                // Recent Requests
                if !maintenanceRequests.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recent Requests")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(maintenanceRequests.prefix(5), id: \.id) { request in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(request.title)
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                            Text(request.location)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text(request.status.rawValue)
                                                .font(.caption)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 2)
                                                .background(request.status.color.opacity(0.2))
                                                .foregroundColor(request.status.color)
                                                .cornerRadius(4)
                                            
                                            Text(request.createdAt, style: .relative)
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                }
                            }
                            .padding(.horizontal)
                        }
                        .frame(maxHeight: 200)
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Firebase Demo")
            .onAppear {
                Task {
                    maintenanceRequests = await dataManager.loadMaintenanceRequests()
                }
            }
            .sheet(isPresented: $showingAddRequest) {
                NewMaintenanceRequestView()
            }
        }
    }
}

#Preview {
    FirebaseDemoView()
}
