import SwiftUI
import AVFoundation

// MARK: - Accessibility Modifiers
extension View {
    
    func accessibleButton(name: String, hint: String = "") -> some View {
        self
            .accessibilityLabel(name)
            .accessibilityHint(hint)
            .accessibilityAddTraits(.isButton)
    }
    
    func accessibleHeader(name: String) -> some View {
        self
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isHeader)
    }
    
    func withDynamicType() -> some View {
        self.dynamicTypeSize(.small ... .accessibility3)
    }
    
    func accessibleTapArea(minSize: CGFloat = 44) -> some View {
        self.frame(minWidth: minSize, minHeight: minSize)
    }
}

// MARK: - VoiceOver Announcement
class AccessibilityAnnouncer {
    static func announce(_ message: String) {
        UIAccessibility.post(notification: .announcement, argument: message)
    }
    
    static func announceSuccess(_ message: String) {
        UIAccessibility.post(notification: .announcement, argument: "✅ \(message)")
    }
    
    static func announceError(_ message: String) {
        UIAccessibility.post(notification: .announcement, argument: "❌ Error: \(message)")
    }
    
    static func screenChanged() {
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }
}

// MARK: - Simple Speech (Works without VoiceOver)
class SimpleSpeech {
    static func say(_ message: String) {
        let utterance = AVSpeechUtterance(string: message)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        AVSpeechSynthesizer().speak(utterance)
    }
}
