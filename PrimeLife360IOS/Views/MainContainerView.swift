import SwiftUI
import SwiftData

struct MainContainerView: View {
    @State private var isMenuOpen = false
    @State private var selectedModule: ModuleType = .maintenance
    @State private var showingNotifications = false
    @State private var showingProfile = false
    @StateObject private var authService = AuthenticationService.shared
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Main content
                VStack(spacing: 0) {
                    // Top navigation bar
                    TopNavigationBar(
                        isMenuOpen: $isMenuOpen,
                        selectedModule: validSelectedModule,
                        showingNotifications: $showingNotifications,
                        showingProfile: $showingProfile
                    )
                    
                    // Content area with proper safe area handling and bounds checking
                    validSelectedModule.view
                        .safeFrame(
                            maxWidth: max(geometry.size.width, 320), // Ensure minimum width
                            maxHeight: max(geometry.size.height - 100, 400) // Ensure minimum height
                        )
                        .clipped() // Prevent content from overflowing
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                }
                .safeFrame(
                    width: max(geometry.size.width, 320), // Ensure minimum width
                    height: max(geometry.size.height, 400) // Ensure minimum height
                )
                .animation(.easeInOut(duration: 0.3), value: selectedModule)
                
                // Side navigation overlay with responsive width
                SideNavigationView(
                    isMenuOpen: $isMenuOpen, 
                    selectedModule: $selectedModule,
                    screenWidth: geometry.size.width
                )
                .onChange(of: isMenuOpen) { _, newValue in
                    // Handle menu state changes if needed
                }
            }
        }
        .background(
            // Premium iOS 26 gradient background with sophisticated colors
            ZStack {
                // Primary gradient with premium colors
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.98),
                        Color(.secondarySystemBackground).opacity(0.4)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Premium accent gradient overlay
                RadialGradient(
                    colors: [
                        Color.blue.opacity(0.08),
                        Color.indigo.opacity(0.05),
                        Color.purple.opacity(0.03),
                        Color.clear
                    ],
                    center: .topTrailing,
                    startRadius: 80,
                    endRadius: 350
                )
                
                // Secondary accent for depth
                RadialGradient(
                    colors: [
                        Color.clear,
                        Color.cyan.opacity(0.04),
                        Color.teal.opacity(0.02),
                        Color.clear
                    ],
                    center: .bottomLeading,
                    startRadius: 120,
                    endRadius: 300
                )
                
                // Subtle texture overlay for premium feel
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.02),
                        Color.clear,
                        Color.black.opacity(0.01)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
        .sheet(isPresented: $showingNotifications) {
            NotificationsView()
        }
        .sheet(isPresented: $showingProfile) {
            ProfileView()
        }
    }
    
    // Ensure selected module is valid for current user
    private var validSelectedModule: ModuleType {
        let availableModules = ModuleType.allCases.filter { module in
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
                return authService.hasPermission(for: "forms")
            case .accountVerification:
                return authService.isAdmin
            case .testData:
                return true // Test data is always available for development
            }
        }
        
        // If current selected module is not available, select the first available one
        if availableModules.contains(selectedModule) {
            return selectedModule
        } else {
            return availableModules.first ?? .maintenance
        }
    }
}

// MARK: - Top Navigation Bar
struct TopNavigationBar: View {
    @Binding var isMenuOpen: Bool
    let selectedModule: ModuleType
    @Binding var showingNotifications: Bool
    @Binding var showingProfile: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Main navigation content
            HStack {
                // Hamburger menu button with premium styling
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isMenuOpen.toggle()
                    }
                }) {
                    ZStack {
                        // Enhanced background with subtle gradient
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Material.regularMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.2), Color.clear],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 0.5
                                    )
                            )
                            .frame(width: 48, height: 48)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                        
                        // Animated hamburger icon
                        VStack(spacing: 4) {
                            Rectangle()
                                .fill(.primary)
                                .frame(width: 20, height: 2.5)
                                .rotationEffect(.degrees(isMenuOpen ? 45 : 0))
                                .offset(y: isMenuOpen ? 0 : -5)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isMenuOpen)
                            
                            Rectangle()
                                .fill(.primary)
                                .frame(width: 20, height: 2.5)
                                .opacity(isMenuOpen ? 0 : 1)
                                .animation(.easeInOut(duration: 0.2), value: isMenuOpen)
                            
                            Rectangle()
                                .fill(.primary)
                                .frame(width: 20, height: 2.5)
                                .rotationEffect(.degrees(isMenuOpen ? -45 : 0))
                                .offset(y: isMenuOpen ? 0 : 5)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isMenuOpen)
                        }
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                
                Spacer()
                
                // Enhanced module title and icon with premium styling
                HStack(spacing: 16) {
                    // Icon with gradient background
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        selectedModule.color.opacity(0.2),
                                        selectedModule.color.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: selectedModule.icon)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(selectedModule.color)
                    }
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text(selectedModule.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text(selectedModule.subtitle)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Enhanced right side actions
                HStack(spacing: 16) {
                    // Notifications button with premium styling
                    Button(action: { 
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showingNotifications = true 
                        }
                    }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Material.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            LinearGradient(
                                                colors: [Color.white.opacity(0.2), Color.clear],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 0.5
                                        )
                                )
                                .frame(width: 48, height: 48)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                            
                            Image(systemName: "bell.fill")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                            
                            // Enhanced notification badge
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.red, Color.red.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 10, height: 10)
                                .offset(x: 14, y: -14)
                                .shadow(color: .red.opacity(0.3), radius: 4, x: 0, y: 2)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())
                    
                    // Profile button with premium styling
                    Button(action: { 
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showingProfile = true 
                        }
                    }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Material.regularMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            LinearGradient(
                                                colors: [Color.white.opacity(0.2), Color.clear],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 0.5
                                        )
                                )
                                .frame(width: 48, height: 48)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                            
                            Image(systemName: "person.circle.fill")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            
            // Subtle separator line with gradient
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
                .padding(.horizontal, 24)
        }
        .background(
            // Premium navigation background with sophisticated colors
            ZStack {
                // Base material background
                Rectangle()
                    .fill(Material.regularMaterial)
                
                // Premium gradient overlay
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.06),
                        Color.indigo.opacity(0.04),
                        Color.clear,
                        Color.purple.opacity(0.02)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Subtle texture overlay
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.08),
                        Color.clear,
                        Color.black.opacity(0.01)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
        .safeAreaInset(edge: .top) {
            Color.clear.frame(height: 0)
        }
    }
}

// MARK: - Custom Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    MainContainerView()
        .modelContainer(for: [
            MaintenanceRequest.self,
            MaintenanceHistory.self,
            MaintenancePhoto.self,
            MaintenanceComment.self,
            CarePlan.self,
            RiskAssessment.self,
            MedicationRequirement.self,
            IncidentReport.self,
            IncidentPhoto.self,
            IncidentComment.self,
            ComplianceAudit.self,
            AuditChecklistItem.self,
            AuditFinding.self,
            AuditEvidence.self,
            FamilyMember.self,
            FamilyMessage.self,
            MessageAttachment.self,
            FamilyNotification.self,
            CareActivity.self,
            CareActivityPhoto.self,
            VirtualVisit.self,
            FamilyEvent.self,
            EventPhoto.self,
            FamilyFeedback.self,
            Staff.self,
            Shift.self,
            Schedule.self,
            StaffQualification.self,
            StaffSkill.self,
            TrainingRecord.self,
            StaffPerformance.self,
            PerformanceGoal.self,
            StaffCommunication.self,
            CommunicationAttachment.self,
            StaffAvailability.self,
            PreventiveEquipment.self,
            ServiceSchedule.self,
            MaintenanceRecord.self,
            PreventiveMaintenancePhoto.self,
            EnergyUsage.self,
            SafetyIncident.self,
            SafetyIncidentPhoto.self,
            SafetyIncidentComment.self,
            KPI.self,
            Report.self,
            Benchmark.self,
            Alert.self,
            Dashboard.self,
            DashboardWidget.self
        ])
}
