//
//  CareHomeSelectionView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI

struct CareHomeSelectionView: View {
    @Binding var selectedCareHome: CareHome?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(PrimeLifeCareHomes.allCareHomes.filter { $0.isActive }) { careHome in
                    Button(action: {
                        selectedCareHome = careHome
                        dismiss()
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(careHome.name)
                                    .font(.system(.body, design: .rounded, weight: .medium))
                                    .foregroundColor(.primary)
                                
                                Text(careHome.fullAddress)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if selectedCareHome?.id == careHome.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                                    .font(.system(.body, weight: .semibold))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Select Care Home")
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
    CareHomeSelectionView(selectedCareHome: .constant(nil))
}
