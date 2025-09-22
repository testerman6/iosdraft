import SwiftUI

// MARK: - Reports Views

struct ReportDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Report Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed report information, data, and export options.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewReportView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.doc")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Generate New Report")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create new reports with custom parameters and scheduling options.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - KPI Management Views

struct KPIDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("KPI Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed KPI information, historical data, and performance trends.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewKPIView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.chart")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Add New KPI")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create new key performance indicators with targets and measurement criteria.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Benchmarks Views

struct BenchmarkDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Benchmark Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed benchmark information and comparison data.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewBenchmarkView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.target")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Add New Benchmark")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create new benchmarks for performance comparison and analysis.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Alerts Views

struct AlertDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.bell")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Alert Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View detailed alert information and resolution actions.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewAlertView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.bell")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Create New Alert")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create new alerts with custom triggers and notification settings.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Dashboard Views

struct DashboardManagementView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "rectangle.3.group")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Dashboard Management")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create and customize dashboards with widgets and real-time data.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct DashboardDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Dashboard Details")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("View and customize dashboard layout and widget configuration.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct NewDashboardView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "plus.rectangle.on.rectangle")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Create New Dashboard")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create new custom dashboards with personalized widgets and layouts.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - CQC Compliance Views

struct CQCComplianceView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.shield")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("CQC Compliance")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Monitor CQC compliance across all five key questions and domains.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct CQCReportView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("CQC Report")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Generate comprehensive CQC compliance reports and readiness assessments.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - Performance Analytics Views

struct PerformanceAnalyticsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Performance Analytics")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Analyze performance trends, patterns, and predictive insights.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct PredictiveAnalyticsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "crystal.ball")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Predictive Analytics")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Leverage machine learning for predictive insights and forecasting.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}
