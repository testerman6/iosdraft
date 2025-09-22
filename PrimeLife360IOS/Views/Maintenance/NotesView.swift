//
//  NotesView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct NotesView: View {
    let callOutRequest: CallOutRequest
    @Binding var newNote: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var dataManager = DataManager.shared
    
    @State private var isSubmitting = false
    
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
                    LazyVStack(spacing: 28) {
                        // Header Section
                        headerSection
                        
                        // Add Note Section
                        addNoteSection
                        
                        // Existing Notes Section
                        existingNotesSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 50)
                }
            }
            .navigationTitle("Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
                }
            }
        }
    }
    
    // MARK: - View Sections
    
    private var headerSection: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Call Out Notes")
                        .font(.system(.title, design: .rounded, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.primary, .primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("Add notes and track progress for this call out request")
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.purple.opacity(0.1), .blue.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "note.text.fill")
                        .font(.system(.title, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(.separator.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
    
    private var addNoteSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Add New Note", icon: "plus.circle.fill")
            
            VStack(spacing: 20) {
                UltraModernTextEditor(
                    title: "Note",
                    text: $newNote,
                    icon: "note.text.fill",
                    placeholder: "Add a note about the call out progress, issues encountered, or updates...",
                    isRequired: true
                )
                
                // Submit Button
                Button(action: addNote) {
                    HStack(spacing: 14) {
                        if isSubmitting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.9)
                        } else {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(.body, weight: .semibold))
                        }
                        
                        Text(isSubmitting ? "Adding..." : "Add Note")
                            .font(.system(.body, design: .rounded, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                !newNote.isEmpty && !isSubmitting ?
                                LinearGradient(
                                    colors: [.purple, .purple.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ) :
                                LinearGradient(
                                    colors: [.gray, .gray.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(
                                color: !newNote.isEmpty && !isSubmitting ? .purple.opacity(0.3) : .gray.opacity(0.3),
                                radius: 4,
                                x: 0,
                                y: 2
                            )
                    )
                }
                .disabled(newNote.isEmpty || isSubmitting)
                .scaleEffect(!newNote.isEmpty && !isSubmitting ? 1.0 : 0.98)
                .animation(.easeInOut(duration: 0.15), value: !newNote.isEmpty)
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
    
    private var existingNotesSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            EditSectionHeader(title: "Previous Notes", icon: "note.text")
            
            if callOutRequest.notes.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "note.text")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("No notes yet")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundColor(.secondary)
                    
                    Text("Add your first note to start tracking progress")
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
                                        colors: [.purple.opacity(0.2), .blue.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 1, dash: [8, 4])
                                )
                        )
                )
            } else {
                VStack(spacing: 16) {
                    ForEach(callOutRequest.notes.sorted(by: { $0.createdAt > $1.createdAt }), id: \.id) { note in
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
    
    private func addNote() {
        guard !newNote.isEmpty else { return }
        
        isSubmitting = true
        
        // Create new note
        let note = CallOutNote(content: newNote, author: "Current User") // TODO: Get from user session
        callOutRequest.notes.append(note)
        callOutRequest.updatedAt = Date()
        
        // Save to database
        Task {
            await dataManager.saveCallOutRequest(callOutRequest)
            
            await MainActor.run {
                newNote = ""
                isSubmitting = false
            }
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
    
    // Add some sample notes
    let note1 = CallOutNote(content: "Initial assessment completed. Water leak identified in bathroom.", author: "John Smith")
    let note2 = CallOutNote(content: "Parts ordered. Will return tomorrow to complete repair.", author: "John Smith")
    sampleRequest.notes.append(note1)
    sampleRequest.notes.append(note2)
    
    return NotesView(callOutRequest: sampleRequest, newNote: .constant(""))
        .modelContainer(for: [CallOutRequest.self], inMemory: true)
}
