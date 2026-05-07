// Services/NotificationManager.swift
import Foundation
import UserNotifications
import FirebaseFirestore
import FirebaseAuth

class NotificationManager: NSObject {
    static let shared = NotificationManager()
    private override init() { super.init() }
    
    private let db = Firestore.firestore()
    private var userPreferences: UserNotificationPreferences?
    
    // MARK: - Request Permission
    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            if granted {
                print("✅ Notification permission granted")
                return true
            } else {
                print("❌ Notification permission denied")
                return false
            }
        } catch {
            print("❌ Error requesting permission: \(error)")
            return false
        }
    }
    
    // MARK: - Load User Preferences from Firestore
    func loadUserPreferences() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        do {
            let doc = try await db.collection("users").document(userId).collection("preferences").document("notifications").getDocument()
            if let data = doc.data() {
                userPreferences = UserNotificationPreferences(
                    donationReminders: data["donationReminders"] as? Bool ?? true,
                    campaignUpdates: data["campaignUpdates"] as? Bool ?? true,
                    impactUpdates: data["impactUpdates"] as? Bool ?? true,
                    scheduledDonations: data["scheduledDonations"] as? Bool ?? true,
                    weeklyDigest: data["weeklyDigest"] as? Bool ?? false
                )
            } else {
                userPreferences = UserNotificationPreferences()
                await saveUserPreferences()
            }
            print("✅ Loaded notification preferences")
        } catch {
            print("❌ Error loading preferences: \(error)")
            userPreferences = UserNotificationPreferences()
        }
    }
    
    // MARK: - Save User Preferences to Firestore
    func saveUserPreferences() async {
        guard let userId = Auth.auth().currentUser?.uid,
              let preferences = userPreferences else { return }
        
        let data: [String: Any] = [
            "donationReminders": preferences.donationReminders,
            "campaignUpdates": preferences.campaignUpdates,
            "impactUpdates": preferences.impactUpdates,
            "scheduledDonations": preferences.scheduledDonations,
            "weeklyDigest": preferences.weeklyDigest,
            "updatedAt": Timestamp(date: Date())
        ]
        
        do {
            try await db.collection("users").document(userId)
                .collection("preferences").document("notifications")
                .setData(data, merge: true)
            print("✅ Saved notification preferences")
        } catch {
            print("❌ Error saving preferences: \(error)")
        }
    }
    
    // MARK: - Update Preferences
    func updatePreference(key: String, value: Bool) {
        switch key {
        case "donationReminders":
            userPreferences?.donationReminders = value
        case "campaignUpdates":
            userPreferences?.campaignUpdates = value
        case "impactUpdates":
            userPreferences?.impactUpdates = value
        case "scheduledDonations":
            userPreferences?.scheduledDonations = value
        case "weeklyDigest":
            userPreferences?.weeklyDigest = value
        default:
            break
        }
        
        Task {
            await saveUserPreferences()
        }
    }
    
    func getPreference(_ key: String) -> Bool {
        switch key {
        case "donationReminders":
            return userPreferences?.donationReminders ?? true
        case "campaignUpdates":
            return userPreferences?.campaignUpdates ?? true
        case "impactUpdates":
            return userPreferences?.impactUpdates ?? true
        case "scheduledDonations":
            return userPreferences?.scheduledDonations ?? true
        case "weeklyDigest":
            return userPreferences?.weeklyDigest ?? false
        default:
            return true
        }
    }
    
    // MARK: - Send Local Notification
    func sendNotification(
        title: String,
        body: String,
        type: NotificationType,
        identifier: String = UUID().uuidString,
        delay: TimeInterval = 1
    ) {
        let isEnabled: Bool
        switch type {
        case .donationReminder:
            isEnabled = userPreferences?.donationReminders ?? true
        case .donationScheduled:
            isEnabled = userPreferences?.scheduledDonations ?? true
        case .donationCompleted:
            isEnabled = userPreferences?.donationReminders ?? true
        case .campaignUpdate:
            isEnabled = userPreferences?.campaignUpdates ?? true
        case .impactUpdate:
            isEnabled = userPreferences?.impactUpdates ?? true
        }
        
        guard isEnabled else {
            print("⚠️ Notification type \(type) is disabled by user")
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = ["type": type.rawValue]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Failed to send notification: \(error)")
            } else {
                print("✅ Notification sent: \(title)")
                self.saveNotificationToHistory(title: title, body: body, type: type)
            }
        }
    }
    
    // MARK: - Save to Notification History
    private func saveNotificationToHistory(title: String, body: String, type: NotificationType) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let notificationData: [String: Any] = [
            "userId": userId,
            "title": title,
            "body": body,
            "type": type.rawValue,
            "isRead": false,
            "createdAt": Timestamp(date: Date())
        ]
        
        db.collection("notifications").addDocument(data: notificationData) { error in
            if let error = error {
                print("❌ Error saving to history: \(error)")
            } else {
                print("✅ Notification saved to history")
            }
        }
    }
    
    // MARK: - Notify Donation Scheduled
    func notifyDonationScheduled(donation: ScheduledDonation) {
        let title = "✅ Donation Scheduled"
        let body = "Your donation of $\(Int(donation.amount)) to \(donation.causeTitle) is set for \(donation.dateLabel)"
        sendNotification(title: title, body: body, type: .donationScheduled, identifier: "scheduled_\(donation.id)")
    }
}

// MARK: - Models
struct UserNotificationPreferences: Codable {
    var donationReminders: Bool = true
    var campaignUpdates: Bool = true
    var impactUpdates: Bool = true
    var scheduledDonations: Bool = true
    var weeklyDigest: Bool = false
}

enum NotificationType: String {
    case donationReminder = "donation_reminder"
    case donationScheduled = "donation_scheduled"
    case donationCompleted = "donation_completed"
    case campaignUpdate = "campaign_update"
    case impactUpdate = "impact_update"
}
