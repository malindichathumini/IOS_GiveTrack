import SwiftUI
import Combine

struct NotificationPreferencesView: View {
    @StateObject private var viewModel = NotificationPreferencesViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showingTestAlert = false
    @State private var testResultMessage = ""
    
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundColor(AppTheme.primary)
                        Text("Stay Updated")
                            .font(.headline)
                    }
                    Text("Choose which notifications you want to receive")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
            
            Section("Donation Reminders") {
                Toggle("Donation Reminders", isOn: $viewModel.donationReminders)
                    .onChange(of: viewModel.donationReminders) { _, newValue in
                        viewModel.updatePreference(key: "donationReminders", value: newValue)
                    }
                
                Text("Get reminders before your scheduled donations")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Section("Scheduled Donations") {
                Toggle("Scheduled Donation Alerts", isOn: $viewModel.scheduledDonations)
                    .onChange(of: viewModel.scheduledDonations) { _, newValue in
                        viewModel.updatePreference(key: "scheduledDonations", value: newValue)
                    }
                
                Text("Get notified when you schedule a new donation")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Section("Campaign Updates") {
                Toggle("Campaign Updates", isOn: $viewModel.campaignUpdates)
                    .onChange(of: viewModel.campaignUpdates) { _, newValue in
                        viewModel.updatePreference(key: "campaignUpdates", value: newValue)
                    }
                
                Text("Receive updates about causes you support")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Section("Impact Updates") {
                Toggle("Impact Updates", isOn: $viewModel.impactUpdates)
                    .onChange(of: viewModel.impactUpdates) { _, newValue in
                        viewModel.updatePreference(key: "impactUpdates", value: newValue)
                    }
                
                Text("See the real-world impact of your donations")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // TEST BUTTON SECTION
            Section {
                Button(action: {
                    // Send test notification
                    let content = UNMutableNotificationContent()
                    content.title = "🔔 Test Notification"
                    content.body = "This is a test notification from GiveTrack! Your notification preferences are working correctly."
                    content.sound = .default
                    
                    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
                    let request = UNNotificationRequest(identifier: "test_notification", content: content, trigger: trigger)
                    
                    UNUserNotificationCenter.current().add(request) { error in
                        DispatchQueue.main.async {
                            if let error = error {
                                testResultMessage = "❌ Failed: \(error.localizedDescription)"
                            } else {
                                testResultMessage = "✅ Test notification sent! Check your notification center."
                            }
                            showingTestAlert = true
                        }
                    }
                    
                    // Also try with NotificationManager
                    NotificationManager.shared.sendNotification(
                        title: "🔔 Test Notification",
                        body: "This is a test notification from GiveTrack!",
                        type: .donationReminder
                    )
                }) {
                    HStack {
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 18))
                        Text("🔔 Send Test Notification")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(AppTheme.primary)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                
                Text("Tap to test if notifications are working")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") {
                    dismiss()
                }
            }
        }
        .onAppear {
            viewModel.loadPreferences()
        }
        .alert("Test Notification", isPresented: $showingTestAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(testResultMessage)
        }
    }
}

class NotificationPreferencesViewModel: ObservableObject {
    @Published var donationReminders = true
    @Published var campaignUpdates = true
    @Published var impactUpdates = true
    @Published var scheduledDonations = true
    @Published var weeklyDigest = false
    
    private let notificationManager = NotificationManager.shared
    
    func loadPreferences() {
        Task {
            await notificationManager.loadUserPreferences()
            await MainActor.run {
                donationReminders = notificationManager.getPreference("donationReminders")
                campaignUpdates = notificationManager.getPreference("campaignUpdates")
                impactUpdates = notificationManager.getPreference("impactUpdates")
                scheduledDonations = notificationManager.getPreference("scheduledDonations")
                weeklyDigest = notificationManager.getPreference("weeklyDigest")
            }
        }
    }
    
    func updatePreference(key: String, value: Bool) {
        notificationManager.updatePreference(key: key, value: value)
    }
}
