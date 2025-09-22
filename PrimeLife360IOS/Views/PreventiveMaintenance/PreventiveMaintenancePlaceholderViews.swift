import SwiftUI

// MARK: - Equipment Management Views

struct EquipmentDetailPlaceholderView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "info.circle")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Equipment Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed equipment information, maintenance history, and service schedules.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewEquipmentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.circle")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Add New Equipment")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Register new equipment with QR codes, warranty information, and maintenance schedules.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Service Schedule Views

struct ServiceScheduleDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Service Schedule Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed service schedule information and update status.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewServiceScheduleView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Schedule New Service")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create new preventive maintenance schedules for equipment.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Maintenance History Views

struct MaintenanceRecordDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Maintenance Record")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed maintenance record with photos, parts, and costs.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewMaintenanceRecordView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.doc")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Record Maintenance")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Record completed maintenance work with photos and documentation.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Safety Incident Views

struct SafetyIncidentDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Safety Incident Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed safety incident information and follow-up actions.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewSafetyIncidentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.shield")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Report Safety Incident")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Report new safety incidents with photos and immediate actions taken.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Energy Usage Views

struct EnergyUsageView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "bolt")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Energy Usage")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Track energy consumption and costs for equipment and utilities.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct EnergyUsageDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Energy Usage Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed energy usage data and cost analysis.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Activity History View
