import SwiftUI

struct AccessibilitySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("voiceOverEnabled") private var voiceOverEnabled = false
    @AppStorage("dynamicTypeEnabled") private var dynamicTypeEnabled = true
    @AppStorage("highContrastEnabled") private var highContrastEnabled = false
    @AppStorage("reduceMotionEnabled") private var reduceMotionEnabled = false
    @AppStorage("hapticEnabled") private var hapticEnabled = true
    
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
                        .accessibilityLabel("Back")
                }
                Text("Accessibility")
                    .font(.system(size: 20, weight: .bold))
                    .accessibleHeader(name: "Accessibility Settings")
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 14)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Display Settings
                    SettingsSection(title: "DISPLAY") {
                        SToggle(emoji: "🔤", label: "Dynamic Type", isOn: $dynamicTypeEnabled)
                        SDivider()
                        SToggle(emoji: "🎨", label: "High Contrast", isOn: $highContrastEnabled)
                        SDivider()
                        SToggle(emoji: "🎞️", label: "Reduce Motion", isOn: $reduceMotionEnabled)
                    }
                    
                    // Interaction
                    SettingsSection(title: "INTERACTION") {
                        SToggle(emoji: "👁️", label: "VoiceOver Support", isOn: $voiceOverEnabled)
                        SDivider()
                        SToggle(emoji: "📳", label: "Haptic Feedback", isOn: $hapticEnabled)
                    }
                    
                    // VoiceOver Tutorial
                    SettingsSection(title: "VOICEOVER GUIDE") {
                        SNavRow(emoji: "📖", label: "VoiceOver Tutorial", action: {})
                        SDivider()
                        SNavRow(emoji: "🎯", label: "Gesture Practice", action: {})
                    }
                    
                    // Help
                    SettingsSection(title: "HELP & SUPPORT") {
                        SNavRow(emoji: "❓", label: "Accessibility Guide", action: {})
                        SDivider()
                        SNavRow(emoji: "📧", label: "Contact Support", action: {})
                    }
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
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label), toggle")
        .accessibilityValue(isOn ? "On" : "Off")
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
        .accessibleButton(name: label, hint: "Tap to open")
    }
}

// MARK: - Divider helper
private struct SDivider: View {
    var body: some View {
        Divider().padding(.leading, 50)
    }
}

// MARK: - VoiceOver Tutorial View
struct VoiceOverTutorialView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("VoiceOver Tutorial")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                
                Text("What is VoiceOver?")
                    .font(.title2.bold())
                Text("VoiceOver is a gesture-based screen reader that describes everything happening on your screen.")
                    .accessibilityLabel("VoiceOver is a gesture based screen reader")
                
                Text("Basic Gestures")
                    .font(.title2.bold())
                
                VStack(alignment: .leading, spacing: 12) {
                    GestureCard(gesture: "Swipe Right", description: "Move to the next item", icon: "arrow.right")
                    GestureCard(gesture: "Swipe Left", description: "Move to the previous item", icon: "arrow.left")
                    GestureCard(gesture: "Double Tap", description: "Activate the selected item", icon: "hand.tap.fill")
                    GestureCard(gesture: "Three-finger Swipe", description: "Scroll up or down", icon: "arrow.up.arrow.down")
                    GestureCard(gesture: "Two-finger Double Tap", description: "Play/Pause speech", icon: "playpause.fill")
                }
                
                Text("Enable VoiceOver")
                    .font(.title2.bold())
                Text("Go to Settings → Accessibility → VoiceOver → Turn ON")
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
            }
            .padding()
        }
        .navigationTitle("VoiceOver Tutorial")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityLabel("VoiceOver tutorial screen")
    }
}

struct GestureCard: View {
    let gesture: String
    let description: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 30)
                .foregroundColor(AppTheme.primary)
            VStack(alignment: .leading) {
                Text(gesture)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(gesture): \(description)")
    }
}

#Preview {
    AccessibilitySettingsView()
}
