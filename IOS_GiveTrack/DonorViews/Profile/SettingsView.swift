import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authVM: AuthViewModel

    @State private var pushNotifs      = true
    @State private var emailNotifs     = true
    @State private var donationRemind  = true
    @State private var impactUpdates   = true
    @State private var urgentAlerts    = true
    @State private var faceID          = true
    @State private var dataEncrypt     = true
    @State private var calendarSync    = true
    @State private var liveActivities  = true
    @State private var voiceOver       = false
    @State private var dynamicType     = true
    @State private var highContrast    = false
    @State private var reducedMotion   = false
    @State private var hapticFeedback  = true

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("Settings")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 14)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    // NOTIFICATIONS
                    SettingsSection(title: "NOTIFICATIONS") {
                        SToggle(emoji: "🔔", label: "Push Notifications",   isOn: $pushNotifs)
                        SDivider()
                        SToggle(emoji: "📧", label: "Email Notifications",  isOn: $emailNotifs)
                        SDivider()
                        SToggle(emoji: "⏰", label: "Donation Reminders",   isOn: $donationRemind)
                        SDivider()
                        SToggle(emoji: "🌿", label: "Impact Updates",       isOn: $impactUpdates)
                        SDivider()
                        SToggle(emoji: "🚨", label: "Urgent Cause Alerts",  isOn: $urgentAlerts)
                    }

                    // PRIVACY & SECURITY
                    SettingsSection(title: "PRIVACY & SECURITY") {
                        SToggle(emoji: "🔒", label: "Face ID",              isOn: $faceID)
                        SDivider()
                        SToggle(emoji: "🔵", label: "Data Encryption",      isOn: $dataEncrypt)
                        SDivider()
                        SNavRow(emoji: "🔑", label: "Change Password",      action: {})
                    }

                    // INTEGRATIONS
                    SettingsSection(title: "INTEGRATIONS") {
                        SToggle(emoji: "📅", label: "Calendar Sync (EventKit)", isOn: $calendarSync)
                        SDivider()
                        SToggle(emoji: "🔔", label: "Live Activities",          isOn: $liveActivities)
                        SDivider()
                        SNavRow(emoji: "📱", label: "Home Screen Widget",        action: {})
                    }

                    // ACCESSIBILITY
                    SettingsSection(title: "ACCESSIBILITY") {
                        SToggle(emoji: "👁️", label: "VoiceOver",           isOn: $voiceOver)
                        SDivider()
                        SToggle(emoji: "🔤", label: "Dynamic Type",         isOn: $dynamicType)
                        SDivider()
                        SToggle(emoji: "🎨", label: "High Contrast",        isOn: $highContrast)
                        SDivider()
                        SToggle(emoji: "🎞️", label: "Reduced Motion",      isOn: $reducedMotion)
                        SDivider()
                        SToggle(emoji: "📳", label: "Haptic Feedback",      isOn: $hapticFeedback)
                    }

                    // Sign out
                    Button { authVM.signOut() } label: {
                        HStack(spacing: 12) {
                            Text("🚪").font(.system(size: 20)).frame(width: 30)
                            Text("Sign Out")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.red)
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(14)
                    }

                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, 20)
            }
            .background(AppTheme.background)
        }
        .background(AppTheme.background)
        .navigationBarHidden(true)
    }
}

// MARK: - Settings Section wrapper
private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .tracking(1)
                .foregroundColor(AppTheme.textSecondary)
                .padding(.bottom, 8)
            VStack(spacing: 0) {
                content
            }
            .background(Color.white)
            .cornerRadius(14)
        }
    }
}

// MARK: - Toggle Row
private struct SToggle: View {
    let emoji: String
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(emoji).font(.system(size: 20)).frame(width: 30)
            Text(label).font(.system(size: 15)).foregroundColor(AppTheme.textPrimary)
            Spacer()
            Toggle("", isOn: $isOn).labelsHidden().tint(AppTheme.primary)
        }
        .padding(16)
    }
}

// MARK: - Nav Row
private struct SNavRow: View {
    let emoji: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(emoji).font(.system(size: 20)).frame(width: 30)
                Text(label).font(.system(size: 15)).foregroundColor(AppTheme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13))
                    .foregroundColor(Color(.systemGray3))
            }
            .padding(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Divider helper
private struct SDivider: View {
    var body: some View {
        Divider().padding(.leading, 50)
    }
}

#Preview { SettingsView().environmentObject(AuthViewModel()) }
