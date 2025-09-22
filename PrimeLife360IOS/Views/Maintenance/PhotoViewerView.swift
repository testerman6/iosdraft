//
//  PhotoViewerView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI

struct PhotoViewerView: View {
    let photos: [MaintenancePhoto]
    @Binding var selectedIndex: Int
    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex: Int
    
    init(photos: [MaintenancePhoto], selectedIndex: Binding<Int>) {
        self.photos = photos
        self._selectedIndex = selectedIndex
        self._currentIndex = State(initialValue: selectedIndex.wrappedValue)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color.black.ignoresSafeArea()
                
                if photos.isEmpty {
                    VStack(spacing: 24) {
                        Image(systemName: "photo")
                            .font(.system(size: 64, weight: .light))
                            .foregroundColor(.white.opacity(0.6))
                        
                        VStack(spacing: 8) {
                            Text("No Photos")
                                .font(.system(.title, design: .rounded, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text("No photos have been added to this maintenance request yet")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                        }
                    }
                } else {
                    TabView(selection: $currentIndex) {
                        ForEach(Array(photos.enumerated()), id: \.offset) { index, photo in
                            if let image = UIImage(data: photo.imageData) {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .tag(index)
                            }
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .ignoresSafeArea()
                    
                    // Photo Info Overlay
                    VStack {
                        Spacer()
                        
                        if currentIndex < photos.count {
                            let photo = photos[currentIndex]
                            
                            VStack(spacing: 12) {
                                if let caption = photo.caption, !caption.isEmpty {
                                    Text(caption)
                                        .font(.system(.headline, design: .rounded, weight: .semibold))
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 16)
                                }
                                
                                HStack(spacing: 16) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "person.circle.fill")
                                            .font(.system(.caption, weight: .medium))
                                            .foregroundColor(.white.opacity(0.8))
                                        
                                        Text("Taken by \(photo.takenBy)")
                                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                                            .foregroundColor(.white.opacity(0.9))
                                    }
                                    
                                    Spacer()
                                    
                                    HStack(spacing: 8) {
                                        Image(systemName: "clock.fill")
                                            .font(.system(.caption, weight: .medium))
                                            .foregroundColor(.white.opacity(0.8))
                                        
                                        Text(photo.takenAt.formatted(date: .abbreviated, time: .shortened))
                                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                                            .foregroundColor(.white.opacity(0.9))
                                    }
                                }
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.black.opacity(0.7))
                                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
                            )
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                    }
                    
                    // Page Indicator
                    VStack {
                        HStack {
                            HStack(spacing: 8) {
                                Image(systemName: "photo.fill")
                                    .font(.system(.caption, weight: .medium))
                                    .foregroundColor(.white)
                                
                                Text("\(currentIndex + 1) of \(photos.count)")
                                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(.black.opacity(0.7))
                                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
                            )
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        Spacer()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        selectedIndex = currentIndex
                        dismiss()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(.body, weight: .semibold))
                            Text("Done")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(.black.opacity(0.7))
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !photos.isEmpty && currentIndex < photos.count {
                        ShareLink(
                            item: Image(uiImage: UIImage(data: photos[currentIndex].imageData) ?? UIImage()),
                            preview: SharePreview(
                                photos[currentIndex].caption ?? "Maintenance Photo",
                                image: Image(uiImage: UIImage(data: photos[currentIndex].imageData) ?? UIImage())
                            )
                        ) {
                            HStack(spacing: 6) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(.body, weight: .semibold))
                                Text("Share")
                                    .font(.system(.body, design: .rounded, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(.black.opacity(0.7))
                                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
                            )
                        }
                    }
                }
            }
            .onChange(of: currentIndex) { _, newValue in
                selectedIndex = newValue
            }
        }
    }
}

#Preview {
    PhotoViewerView(
        photos: [],
        selectedIndex: .constant(0)
    )
}
