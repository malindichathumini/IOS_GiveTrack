import Foundation
import UserNotifications
import FirebaseFirestore
import FirebaseAuth

class NotificationService: NSObject {
    static let shared = NotificationService()
    private override init() { super.init() }
    
    private let db = Firestore.firestore()
    
    // MARK: - Request Permission
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("✅ Notification permission granted")
            } else {
                print("❌ Notification permission denied: \(error?.localizedDescription ?? "unknown")")
            }
        }
    }
    
    // MARK: - Show Popup Notification (BANNER on screen)
    func showPopup(title: String, body: String, identifier: String = UUID().uuidString) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Popup failed: \(error)")
            } else {
                print("🔔 POPUP BANNER: \(title)")
            }
        }
    }
    
    // MARK: - Save to Firebase (for Notification Center)
    func saveToFirebase(title: String, body: String, type: String, relatedId: String? = nil) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let data: [String: Any] = [
            "userId": userId,
            "title": title,
            "message": body,
            "type": type,
            "isRead": false,
            "createdAt": Timestamp(date: Date()),
            "relatedId": relatedId ?? ""
        ]
        
        do {
            try await db.collection("notifications").addDocument(data: data)
            print("✅ Saved to Notification Center: \(title)")
        } catch {
            print("❌ Error saving: \(error)")
        }
    }
    
    // MARK: - Donation Scheduled (POPUP + NOTIFICATION CENTER)
    func donationScheduled(amount: Double, causeTitle: String, dateLabel: String, donationId: String) async {
        let title = "📅 Donation Scheduled"
        let body = "💰 $\(Int(amount)) to \(causeTitle) on \(dateLabel)"
        
        showPopup(title: title, body: body, identifier: "scheduled_\(donationId)")
        await saveToFirebase(title: title, body: body, type: "donation_scheduled", relatedId: donationId)
    }
    
    // MARK: - Donation Successful (POPUP + NOTIFICATION CENTER)
    func donationSuccessful(amount: Double, causeTitle: String, donationId: String) async {
        let title = "🎉 Donation Successful!"
        let body = "Thank you for donating $\(Int(amount)) to \(causeTitle)"
        
        showPopup(title: title, body: body, identifier: "success_\(donationId)")
        await saveToFirebase(title: title, body: body, type: "donation_completed", relatedId: donationId)
    }
    
    // MARK: - Donation Reminder (POPUP + NOTIFICATION CENTER)
    func donationReminder(amount: Double, causeTitle: String, dateLabel: String, donationId: String) async {
        let title = "⏰ Donation Reminder"
        let body = "Your donation of $\(Int(amount)) to \(causeTitle) is due \(dateLabel)"
        
        showPopup(title: title, body: body, identifier: "reminder_\(donationId)")
        await saveToFirebase(title: title, body: body, type: "donation_reminder", relatedId: donationId)
    }
}
