import SwiftUI

struct SideNavigationView: View {
    @Binding var isMenuOpen: Bool
    @Binding var selectedModule: ModuleType
    let screenWidth: CGFloat
    @StateObject private var authService = AuthenticationService.shared
    
    // Responsive menu width calculation with bounds checking
    private var menuWidth: CGFloat {
        let maxWidth: CGFloat = 320
        let minWidth: CGFloat = 280
        let safeScreenWidth = max(screenWidth, 320) // Ensure minimum width
        
        // Prevent division by zero and ensure valid calculations
        guard safeScreenWidth > 0 else { return minWidth }
        
        let screenRatio = safeScreenWidth / 430 // iPhone 14 Pro Max width as reference
        let calculatedWidth = minWidth + (maxWidth - minWidth) * max(0, min(1, screenRatio))
        
        // Ensure menu doesn't take more than 85% of screen width and has valid bounds
        let finalWidth = max(minWidth, min(calculatedWidth, safeScreenWidth * 0.85))
        
        // Ensure the result is a valid number (not NaN or infinite)
        return finalWidth.isFinite ? finalWidth : minWidth
    }
    
    // Filter modules based on user permissions
    private var availableModules: [ModuleType] {
        return ModuleType.allCases.filter { module in
            switch module {
            case .maintenance:
                return authService.hasPermission(for: "maintenance")
            case .careQuality:
                return authService.hasPermission(for: "careQuality")
            case .familyEngagement:
                return authService.hasPermission(for: "familyEngagement")
            case .staffing:
                return authService.hasPermission(for: "staffing")
            case .preventiveMaintenance:
                return authService.hasPermission(for: "preventiveMaintenance")
            case .analytics:
                return authService.hasPermission(for: "analytics")
            case .forms:
                return authService.hasPermission(for: "maintenance") // Forms are part of maintenance
            case .accountVerification:
                return authService.isAdmin
            case .testData:
                return true // Test data is always available for development
            }
        }
    }
    
    var body: some View {
        ZStack {
            // Background overlay
            if isMenuOpen {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isMenuOpen = false
                        }
                    }
            }
            
            // Side menu
            HStack(spacing: 0) {
                // Menu content
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    SideMenuHeader()
                    
                    // Navigation items
                    ScrollView {
                        LazyVStack(spacing: 6) {
                            ForEach(availableModules, id: \.self) { module in
                                SideMenuNavigationItem(
                                    module: module,
                                    isSelected: selectedModule == module,
                                    action: {
                                        selectedModule = module
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            isMenuOpen = false
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 16)
                    }
                    
                    Spacer()
                    
                    // Footer
                    SideMenuFooter()
                }
                .safeAreaInset(edge: .top) {
                    Color.clear.frame(height: 0)
                }
                .frame(width: menuWidth)
                .background(
                    ZStack {
                        // Premium side navigation background
                        RoundedRectangle(cornerRadius: 0)
                            .fill(Material.regularMaterial)
                            .overlay(
                                ZStack {
                                    // Primary premium gradient
                                    LinearGradient(
                                        colors: [
                                            Color.indigo.opacity(0.08),
                                            Color.blue.opacity(0.06),
                                            Color.clear,
                                            Color.purple.opacity(0.03)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    
                                    // Secondary accent gradient
                                    LinearGradient(
                                        colors: [
                                            Color.clear,
                                            Color.cyan.opacity(0.04),
                                            Color.teal.opacity(0.02),
                                            Color.clear
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                    
                                    // Subtle texture overlay
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(0.06),
                                            Color.clear,
                                            Color.black.opacity(0.01)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                }
                            )
                            .shadow(color: .black.opacity(0.15), radius: 20, x: 8, y: 0)
                    }
                )
                .offset(x: isMenuOpen ? 0 : -menuWidth)
                
                Spacer()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isMenuOpen)
    }
}

// MARK: - Side Menu Header
struct SideMenuHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                // Enhanced app icon with gradient background
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.blue.opacity(0.2),
                                    Color.blue.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: "heart.fill")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("PrimeCare360")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Care Management")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            
            // Enhanced separator with gradient
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.primary.opacity(0.1),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 0.5)
                .padding(.horizontal, 20)
        }
        .background(Color.clear)
    }
}

// MARK: - Side Menu Navigation Item
struct SideMenuNavigationItem: View {
    let module: ModuleType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Enhanced icon with background
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(.white.opacity(0.2))
                            .frame(width: 32, height: 32)
                    } else {
                        Circle()
                            .fill(module.color.opacity(0.1))
                            .frame(width: 32, height: 32)
                    }
                    
                    Image(systemName: module.icon)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(isSelected ? .white : module.color)
                        .frame(width: 20, height: 20)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(module.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(isSelected ? .white : .primary)
                    
                    Text(module.subtitle)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isSelected ? 
                        LinearGradient(
                            colors: [module.color, module.color.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) : 
                        LinearGradient(
                            colors: [Color.clear, Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isSelected ? 
                                LinearGradient(
                                    colors: [Color.white.opacity(0.2), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ) :
                                LinearGradient(
                                    colors: [Color.clear, Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: isSelected ? 0.5 : 0
                            )
                    )
                    .shadow(
                        color: isSelected ? module.color.opacity(0.3) : .clear, 
                        radius: 8, 
                        x: 0, 
                        y: 4
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Side Menu Footer
struct SideMenuFooter: View {
    var body: some View {
        VStack(spacing: 20) {
            // Enhanced separator with gradient
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.primary.opacity(0.1),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 0.5)
                .padding(.horizontal, 20)
            
            VStack(spacing: 8) {
                SideMenuFooterItem(
                    icon: "gear",
                    title: "Settings",
                    action: {}
                )
                
                SideMenuFooterItem(
                    icon: "questionmark.circle",
                    title: "Help & Support",
                    action: {}
                )
                
                SideMenuFooterItem(
                    icon: "info.circle",
                    title: "About",
                    action: {}
                )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, max(24, 38)) // Account for bottom safe area
        }
        .background(Color.clear)
    }
}

struct SideMenuFooterItem: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Enhanced icon with subtle background
                ZStack {
                    Circle()
                        .fill(Color.secondary.opacity(0.1))
                        .frame(width: 28, height: 28)
                    
                    Image(systemName: icon)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .frame(width: 16, height: 16)
                }
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Module Type Enum
enum ModuleType: CaseIterable {
    case maintenance
    case careQuality
    case familyEngagement
    case staffing
    case preventiveMaintenance
    case analytics
    case forms
    case accountVerification
    case testData
    
    var title: String {
        switch self {
        case .maintenance:
            return "Maintenance"
        case .careQuality:
            return "Care Quality"
        case .familyEngagement:
            return "Family Engagement"
        case .staffing:
            return "Staffing"
        case .preventiveMaintenance:
            return "Preventive Maintenance"
        case .analytics:
            return "Analytics"
        case .forms:
            return "Forms"
        case .accountVerification:
            return "Account Verification"
        case .testData:
            return "Test Data"
        }
    }
    
    var subtitle: String {
        switch self {
        case .maintenance:
            return "Request tracking & management"
        case .careQuality:
            return "Compliance & incident reports"
        case .familyEngagement:
            return "Communication & transparency"
        case .staffing:
            return "Scheduling & workforce"
        case .preventiveMaintenance:
            return "Equipment & safety"
        case .analytics:
            return "Reports & insights"
        case .forms:
            return "Maintenance forms & logs"
        case .accountVerification:
            return "User approval & management"
        case .testData:
            return "Sample residents & families"
        }
    }
    
    var icon: String {
        switch self {
        case .maintenance:
            return "wrench.and.screwdriver.fill"
        case .careQuality:
            return "heart.text.square.fill"
        case .familyEngagement:
            return "person.2.fill"
        case .staffing:
            return "person.3.fill"
        case .preventiveMaintenance:
            return "shield.fill"
        case .analytics:
            return "chart.bar.fill"
        case .forms:
            return "doc.text.fill"
        case .accountVerification:
            return "person.badge.shield.checkmark.fill"
        case .testData:
            return "person.crop.circle.badge.checkmark.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .maintenance:
            return .blue
        case .careQuality:
            return .green
        case .familyEngagement:
            return .purple
        case .staffing:
            return .orange
        case .preventiveMaintenance:
            return .red
        case .analytics:
            return .indigo
        case .forms:
            return .mint
        case .accountVerification:
            return .red
        case .testData:
            return .teal
        }
    }
    
    @ViewBuilder
    var view: some View {
        switch self {
        case .maintenance:
            NavigationView {
                MaintenanceDashboardView()
            }
        case .careQuality:
            NavigationView {
                CareQualityDashboardView()
            }
        case .familyEngagement:
            NavigationView {
                FamilyEngagementDashboardView()
            }
        case .staffing:
            NavigationView {
                StaffingDashboardView()
            }
        case .preventiveMaintenance:
            NavigationView {
                PreventiveMaintenanceDashboardView()
            }
        case .analytics:
            NavigationView {
                AnalyticsDashboardView()
            }
        case .forms:
            NavigationView {
                FormsDashboardView()
            }
        case .accountVerification:
            AccountVerificationView()
        case .testData:
            TestDataView()
        }
    }
}

#Preview {
    SideNavigationView(isMenuOpen: .constant(true), selectedModule: .constant(.maintenance), screenWidth: 393)
}
