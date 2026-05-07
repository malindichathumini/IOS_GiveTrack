import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var faceIDEnabled = true
    @State private var navigateToSettings = false
    @State private var navigateToHistory = false
    @State private var navigateToCert = false
    @State private var navigateToImpact = false
    @State private var navigateToSchedule = false
    @State private var navigateToNotificationPrefs = false
    @State private var navigateToEditProfile = false      // ← ADD THIS
    @State private var navigateToAccessibility = false    // ← ADD THIS

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Green header
                    VStack(spacing: 12) {
                        // Avatar
                        Circle()
                            .fill(Color(hex: "#FFF9C4"))
                            .frame(width: 80, height: 80)
                            .overlay(Text("🧑").font(.system(size: 40)))
                            .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 2))

                        Text(authVM.currentUser?.fullName ?? "Sarah Johnson")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        Text(authVM.currentUser?.email ?? "sarah@email.com")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.8))

                        // Badges
                        HStack(spacing: 10) {
                            BadgeChip(emoji: "🏆", label: "Top Donor")
                            BadgeChip(emoji: "🌿", label: "Eco Hero")
                            BadgeChip(emoji: "⭐", label: "1 Year")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .background(AppTheme.primary)

                    // Menu sections
                    VStack(spacing: 20) {
                        ProfileSection(title: "ACCOUNT") {
                            ProfileRow(emoji: "👤", label: "Edit Profile") { navigateToEditProfile = true }  // ← UPDATED
                            Divider().padding(.leading, 50)
                            ProfileToggleRow(emoji: "🔒", label: "Face ID Login", isOn: $faceIDEnabled)
                            Divider().padding(.leading, 50)
                            ProfileRow(emoji: "🔔", label: "Notification Preferences") { navigateToNotificationPrefs = true }
                        }

                        ProfileSection(title: "MY ACTIVITY") {
                            ProfileRow(emoji: "📊", label: "My Impact") { navigateToImpact = true }
                            Divider().padding(.leading, 50)
                            ProfileRow(emoji: "📜", label: "Donation History") { navigateToHistory = true }
                            Divider().padding(.leading, 50)
                            ProfileRow(emoji: "📅", label: "Scheduled Donations") { navigateToSchedule = true }
                            Divider().padding(.leading, 50)
                            ProfileRow(emoji: "🎖️", label: "My Certificates") { navigateToCert = true }
                        }

                        ProfileSection(title: "PREFERENCES") {
                            ProfileRow(emoji: "⚙️", label: "Settings") { navigateToSettings = true }
                            Divider().padding(.leading, 50)
                            ProfileRow(emoji: "♿", label: "Accessibility") { navigateToAccessibility = true }  // ← UPDATED
                            Divider().padding(.leading, 50)
                            ProfileRow(emoji: "🌐", label: "Language", action: {})
                        }

                        // Sign out
                        Button {
                            authVM.signOut()
                        } label: {
                            HStack(spacing: 12) {
                                Text("🚪").font(.system(size: 20))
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
                    .padding(.top, 20)
                    .background(AppTheme.background)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(AppTheme.background)
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToSettings) { SettingsView() }
            .navigationDestination(isPresented: $navigateToHistory) { DonationHistoryView() }
            .navigationDestination(isPresented: $navigateToCert) { CertificateView() }
            .navigationDestination(isPresented: $navigateToImpact) { ImpactVisualizerView() }
            .navigationDestination(isPresented: $navigateToSchedule) { ScheduleView() }
            .navigationDestination(isPresented: $navigateToNotificationPrefs) { NotificationPreferencesView() }
            .navigationDestination(isPresented: $navigateToEditProfile) { EditProfileView() }      // ← ADD THIS
            .navigationDestination(isPresented: $navigateToAccessibility) { AccessibilitySettingsView() }  // ← ADD THIS
        }
    }
}

// MARK: - Badge Chip
private struct BadgeChip: View {
    let emoji: String
    let label: String
    var body: some View {
        HStack(spacing: 4) {
            Text(emoji).font(.system(size: 13))
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundColor(.white)
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(Color.white.opacity(0.2))
        .cornerRadius(20)
    }
}

// MARK: - Profile Section
private struct ProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .tracking(1)
                .foregroundColor(AppTheme.textSecondary)
                .padding(.bottom, 8)
            VStack(spacing: 0) { content }
                .background(Color.white)
                .cornerRadius(14)
        }
    }
}

// MARK: - Profile Row
private struct ProfileRow: View {
    let emoji: String
    let label: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(emoji).font(.system(size: 20)).frame(width: 30)
                Text(label).font(.system(size: 15)).foregroundColor(AppTheme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13)).foregroundColor(Color(.systemGray3))
            }
            .padding(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toggle Row
private struct ProfileToggleRow: View {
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

#Preview { ProfileView().environmentObject(AuthViewModel()) }
