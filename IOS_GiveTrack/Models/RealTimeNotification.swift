import Foundation
import FirebaseFirestore
import FirebaseAuth
import SwiftUI
import Combine
import UserNotifications

// MARK: - Real-Time Notification Model
struct RealTimeNotification: Identifiable, Codable {
    @DocumentID var id: String?
    var userId: String
    var title: String
    var message: String
    var type: String
    var isRead: Bool
    var createdAt: Date
    var relatedId: String?
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: createdAt, relativeTo: Date())
    }
    
    var icon: String {
        switch type {
        case "donation_scheduled": return "📅"
        case "donation_reminder": return "🔔"
        case "donation_completed": return "✅"
        case "campaign_update": return "📢"
        case "impact_update": return "🌟"
        default: return "🔔"
        }
    }
    
    var colorHex: String {
        switch type {
        case "donation_scheduled": return "#2196F3"
        case "donation_reminder": return "#FF9800"
        case "donation_completed": return "#4CAF50"
        case "campaign_update": return "#9C27B0"
        case "impact_update": return "#E91E63"
        default: return "#4CAF50"
        }
    }
}

// MARK: - Real-Time Notification Manager
class RealTimeNotificationManager: ObservableObject {
    static let shared = RealTimeNotificationManager()
    private init() {}
    
    @Published var notifications: [RealTimeNotification] = []
    @Published var unreadCount = 0
    @Published var showBanner = false
    @Published var currentBanner: RealTimeNotification?
    
    private let db = Firestore.firestore()
    private var listenerRegistration: ListenerRegistration?
    
    private func showPopup(for notification: RealTimeNotification) {
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.message
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "popup_\(UUID().uuidString)", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
        print("🔔 Popup: \(notification.title)")
    }
    
    func startListening() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        listenerRegistration = db.collection("notifications")
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error = error {
                    print("❌ Error: \(error)")
                    return
                }
                
                guard let changes = snapshot?.documentChanges else { return }
                
                for change in changes where change.type == .added {
                    if let notification = self?.parseNotification(from: change.document.data(), id: change.document.documentID) {
                        DispatchQueue.main.async {
                            self?.showPopup(for: notification)
                            self?.currentBanner = notification
                            self?.showBanner = true
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                self?.showBanner = false
                            }
                        }
                    }
                }
                
                self?.notifications = snapshot?.documents.compactMap { doc in
                    self?.parseNotification(from: doc.data(), id: doc.documentID)
                } ?? []
                
                self?.unreadCount = self?.notifications.filter { !$0.isRead }.count ?? 0
            }
    }
    
    private func parseNotification(from data: [String: Any], id: String) -> RealTimeNotification? {
        guard let userId = data["userId"] as? String,
              let title = data["title"] as? String,
              let message = data["message"] as? String,
              let type = data["type"] as? String,
              let isRead = data["isRead"] as? Bool,
              let timestamp = data["createdAt"] as? Timestamp else {
            return nil
        }
        
        return RealTimeNotification(
            id: id,
            userId: userId,
            title: title,
            message: message,
            type: type,
            isRead: isRead,
            createdAt: timestamp.dateValue(),
            relatedId: data["relatedId"] as? String
        )
    }
    
    func createNotification(title: String, message: String, type: String, relatedId: String? = nil) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let data: [String: Any] = [
            "userId": userId,
            "title": title,
            "message": message,
            "type": type,
            "isRead": false,
            "createdAt": Timestamp(date: Date()),
            "relatedId": relatedId ?? ""
        ]
        
        do {
            try await db.collection("notifications").addDocument(data: data)
            print("✅ Notification saved: \(title)")
        } catch {
            print("❌ Error: \(error)")
        }
    }
    
    func markAsRead(_ notification: RealTimeNotification) async {
        guard let id = notification.id, !notification.isRead else { return }
        try? await db.collection("notifications").document(id).updateData(["isRead": true])
    }
    
    func markAllAsRead() async {
        for notification in notifications where !notification.isRead {
            guard let id = notification.id else { continue }
            try? await db.collection("notifications").document(id).updateData(["isRead": true])
        }
        await MainActor.run {
            for i in notifications.indices {
                notifications[i].isRead = true
            }
            unreadCount = 0
        }
    }
    
    func deleteNotification(_ notification: RealTimeNotification) async {
        guard let id = notification.id else { return }
        try? await db.collection("notifications").document(id).delete()
    }
    
    func stopListening() {
        listenerRegistration?.remove()
    }
}
