//
//  ContentView.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        MainTabView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Item.self, MaintenanceRequest.self, Equipment.self, MaintenancePhoto.self, MaintenanceComment.self, MaintenanceHistory.self], inMemory: true)
}
