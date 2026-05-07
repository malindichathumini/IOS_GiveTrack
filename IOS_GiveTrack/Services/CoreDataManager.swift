import Foundation
import Combine

final class CoreDataManager: ObservableObject {

    static let shared = CoreDataManager()
    private init() {}

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let causes        = "gt_cached_causes"
        static let donations     = "gt_cached_donations"
        static let notifications = "gt_cached_notifications"
        static let user          = "gt_cached_user"
    }

    // MARK: - CAUSES

    func saveCauses(_ causes: [Cause]) {
        if let data = try? JSONEncoder().encode(causes) {
            defaults.set(data, forKey: Keys.causes)
        }
    }

    func loadCachedCauses() -> [Cause] {
        guard let data = defaults.data(forKey: Keys.causes),
              let causes = try? JSONDecoder().decode([Cause].self, from: data)
        else { return [] }
        return causes
    }

    // MARK: - DONATIONS

    func saveDonations(_ donations: [Donation]) {
        if let data = try? JSONEncoder().encode(donations) {
            defaults.set(data, forKey: Keys.donations)
        }
    }

    func loadCachedDonations() -> [Donation] {
        guard let data = defaults.data(forKey: Keys.donations),
              let donations = try? JSONDecoder().decode([Donation].self, from: data)
        else { return [] }
        return donations
    }

    // MARK: - USER

    func saveUser(_ user: GiveTrackUser) {
        if let data = try? JSONEncoder().encode(user) {
            defaults.set(data, forKey: Keys.user)
        }
    }

    func loadCachedUser() -> GiveTrackUser? {
        guard let data = defaults.data(forKey: Keys.user),
              let user = try? JSONDecoder().decode(GiveTrackUser.self, from: data)
        else { return nil }
        return user
    }

    // MARK: - NOTIFICATIONS

    func saveNotifications(_ notifications: [GTNotification]) {
        let encodable = notifications.map { CodableNotification(from: $0) }
        if let data = try? JSONEncoder().encode(encodable) {
            defaults.set(data, forKey: Keys.notifications)
        }
    }

    func loadCachedNotifications() -> [GTNotification] {
        guard let data = defaults.data(forKey: Keys.notifications),
              let items = try? JSONDecoder().decode([CodableNotification].self, from: data)
        else { return [] }
        return items.map { $0.toGTNotification() }
    }

    func markNotificationRead(id: String) {
        var cached = loadCachedNotifications()
        if let idx = cached.firstIndex(where: { $0.id == id }) {
            cached[idx].isRead = true
            saveNotifications(cached)
        }
    }

    // MARK: - Clear all cache

    func clearAll() {
        defaults.removeObject(forKey: Keys.causes)
        defaults.removeObject(forKey: Keys.donations)
        defaults.removeObject(forKey: Keys.notifications)
        defaults.removeObject(forKey: Keys.user)
    }
}

// MARK: - Codable wrapper for GTNotification

private struct CodableNotification: Codable {
    var id: String
    var emoji: String
    var emojiBackground: String
    var title: String
    var body: String
    var timeLabel: String
    var isRead: Bool
    var group: String

    init(from n: GTNotification) {
        id              = n.id
        emoji           = n.emoji
        emojiBackground = n.emojiBackground
        title           = n.title
        body            = n.body
        timeLabel       = n.timeLabel
        isRead          = n.isRead
        group           = n.group.rawValue
    }

    func toGTNotification() -> GTNotification {
        GTNotification(
            id:              id,
            emoji:           emoji,
            emojiBackground: emojiBackground,
            title:           title,
            body:            body,
            timeLabel:       timeLabel,
            isRead:          isRead,
            group:           NotificationGroup(rawValue: group) ?? .earlier
        )
    }
}
