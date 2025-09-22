//
//  NewFamilyMessageView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct NewFamilyMessageView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    
    @Query private var familyMembers: [FamilyMember]
    
    @State private var selectedFamilyMember: FamilyMember?
    @State private var messageContent: String = ""
    @State private var messageType: MessageType = .general
    @State private var isUrgent: Bool = false
    @State private var selectedPhotos: [UIImage] = []
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Recipient") {
                    if familyMembers.filter({ $0.isActive }).isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("No family members available.")
                                .foregroundColor(.secondary)
                                .font(.caption)
                            
                            Button("Load Test Data") {
                                loadTestData()
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    } else {
                        Picker("Family Member", selection: $selectedFamilyMember) {
                            Text("Select Family Member").tag(nil as FamilyMember?)
                            ForEach(familyMembers.filter { $0.isActive }) { member in
                                Text("\(member.firstName) \(member.lastName) (\(member.relationship))")
                                    .tag(member as FamilyMember?)
                            }
                        }
                        .pickerStyle(.menu)
                        .accentColor(Color("PrimaryGreen"))
                    }
                }
                
                Section("Message Details") {
                    Picker("Message Type", selection: $messageType) {
                        ForEach(MessageType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .accentColor(Color("PrimaryGreen"))
                    
                    Toggle("Urgent", isOn: $isUrgent)
                        .toggleStyle(SwitchToggleStyle(tint: Color("PrimaryGreen")))
                }
                
                Section("Message Content") {
                    TextField("Type your message...", text: $messageContent, axis: .vertical)
                        .lineLimit(5...10)
                        .textFieldStyle(.roundedBorder)
                }
                
                Section("Attachments") {
                    HStack {
                        Button("Add Photo") {
                            showingImagePicker = true
                        }
                        .foregroundColor(.accentColor)
                        
                        Spacer()
                        
                        Button("Take Photo") {
                            showingCamera = true
                        }
                        .foregroundColor(.accentColor)
                    }
                    
                    if !selectedPhotos.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(selectedPhotos.enumerated()), id: \.offset) { index, photo in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: photo)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: 80, height: 80)
                                            .cornerRadius(8)
                                        
                                        Button(action: {
                                            selectedPhotos.remove(at: index)
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.red)
                                                .background(Color.white)
                                                .clipShape(Circle())
                                        }
                                        .offset(x: 8, y: -8)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("New Message")
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Send") {
                        sendMessage()
                    }
                    .disabled(selectedFamilyMember == nil || messageContent.isEmpty || familyMembers.filter({ $0.isActive }).isEmpty)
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
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImages: $selectedPhotos, sourceType: .photoLibrary)
        }
        .sheet(isPresented: $showingCamera) {
            ImagePicker(selectedImages: $selectedPhotos, sourceType: .camera)
        }
    }
    
    private func loadTestData() {
        let testData = TestDataService.shared.loadAllTestData()
        
        // Insert residents
        for resident in testData.residents {
            modelContext.insert(resident)
        }
        
        // Insert family members
        for familyMember in testData.familyMembers {
            modelContext.insert(familyMember)
        }
        
        // Insert family messages
        for message in testData.familyMessages {
            modelContext.insert(message)
        }
        
        // Insert care plans
        for carePlan in testData.carePlans {
            modelContext.insert(carePlan)
        }
        
        // Save the context
        do {
            try modelContext.save()
            print("✅ Test data loaded successfully!")
        } catch {
            print("❌ Failed to save test data: \(error)")
        }
    }
    
    private func sendMessage() {
        guard let familyMember = selectedFamilyMember else { return }
        
        let message = FamilyMessage(
            familyMemberId: familyMember.id,
            residentId: familyMember.residentId,
            messageContent: messageContent,
            messageType: messageType,
            isFromFamily: false,
            senderName: "Care Staff",
            isUrgent: isUrgent
        )
        
        // Add photo attachments to message
        for photo in selectedPhotos {
            if let imageData = photo.jpegData(compressionQuality: 0.8) {
                let attachment = MessageAttachment(
                    messageId: message.id,
                    fileName: "photo_\(Date().timeIntervalSince1970).jpg",
                    fileType: .image,
                    fileData: imageData
                )
                message.attachments.append(attachment)
            }
        }
        
        // Create notification for family member
        let notification = FamilyNotification(
            familyMemberId: familyMember.id,
            residentId: familyMember.residentId,
            notificationType: .general,
            title: "New Message",
            message: "You have received a new message from care staff.",
            priority: isUrgent ? .urgent : .normal
        )
        // Note: Notifications are typically local-only for performance
        
        // Save to Firebase and local storage
        Task {
            await dataManager.saveFamilyMessage(message)
            
            await MainActor.run {
                dismiss()
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImages: [UIImage]
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImages.append(image)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    NewFamilyMessageView()
        .modelContainer(for: [FamilyMember.self, FamilyMessage.self, MessageAttachment.self, FamilyNotification.self], inMemory: true)
}
