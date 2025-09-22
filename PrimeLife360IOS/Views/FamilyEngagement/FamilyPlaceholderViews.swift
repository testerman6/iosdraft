//
//  PlaceholderViews.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI

// MARK: - Placeholder Views for Family Engagement Module

struct NewVirtualVisitView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "video.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                Text("Schedule Virtual Visit")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("New Virtual Visit")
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

struct NewFamilyEventView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "calendar.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.purple)
                Text("Create Family Event")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("New Family Event")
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

struct FamilyFeedbackView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "star.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                Text("Family Feedback")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Leave Feedback")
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

struct CareActivitiesListView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "heart.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)
                Text("Care Activities")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Care Activities")
        }
    }
}

struct FamilyMessagesListView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "message.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                Text("Family Messages")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Messages")
        }
    }
}

struct VirtualVisitsListView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "video.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                Text("Virtual Visits")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Virtual Visits")
        }
    }
}

struct FamilyEventsListView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "calendar.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.purple)
                Text("Family Events")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Coming Soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Family Events")
        }
    }
}
