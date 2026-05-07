import Foundation

// MARK: - Notification Group
enum NotificationGroup: String, CaseIterable, Codable {
    case today     = "TODAY"
    case yesterday = "YESTERDAY"
    case earlier   = "EARLIER"

    // ← This is what NotificationsView needs
    var groupTitle: String {
        switch self {
        case .today:     return "Today"
        case .yesterday: return "Yesterday"
        case .earlier:   return "Earlier"
        }
    }
}

// MARK: - Donor Notification
struct GTNotification: Identifiable {
    var id:              String
    var emoji:           String
    var emojiBackground: String
    var title:           String
    var body:            String
    var timeLabel:       String
    var isRead:          Bool
    var group:           NotificationGroup
}

extension GTNotification {
    static let samples: [GTNotification] = [
        GTNotification(
            id: "n1", emoji: "💧", emojiBackground: "#E3F2FD",
            title: "Impact Update!",
            body: "Your $25 donation just provided clean water to a family in Nairobi.",
            timeLabel: "2 hours ago", isRead: false, group: .today
        ),
        GTNotification(
            id: "n2", emoji: "🚨", emojiBackground: "#FFCDD2",
            title: "Urgent: 48h Remaining",
            body: "Hunger Relief 2025 needs $900 more to reach its goal.",
            timeLabel: "5 hours ago", isRead: false, group: .today
        ),
        GTNotification(
            id: "n3", emoji: "🌳", emojiBackground: "#E8F5E9",
            title: "Milestone Reached!",
            body: "You've helped plant 18 trees this year. Amazing work!",
            timeLabel: "Yesterday, 3:20 PM", isRead: true, group: .yesterday
        ),
        GTNotification(
            id: "n4", emoji: "📅", emojiBackground: "#EDE7F6",
            title: "Upcoming Donation",
            body: "Your scheduled $25 donation to Clean Water is in 2 days.",
            timeLabel: "Yesterday, 9:00 AM", isRead: true, group: .yesterday
        ),
        GTNotification(
            id: "n5", emoji: "🏆", emojiBackground: "#FFF9C4",
            title: "You hit $1,000 donated!",
            body: "Congratulations! You're now a GiveTrack Champion donor.",
            timeLabel: "Yesterday, 8:30 AM", isRead: true, group: .yesterday
        ),
        GTNotification(
            id: "n6", emoji: "📄", emojiBackground: "#F5F5F5",
            title: "Certificate Generated",
            body: "Your Q1 2025 impact certificate is ready to download.",
            timeLabel: "Mar 10, 2025", isRead: true, group: .earlier
        )
    ]
}

// MARK: - Admin Notification
struct AdminNotification: Identifiable {
    var id:              String
    var emoji:           String
    var emojiBackground: String
    var title:           String
    var body:            String
    var timeLabel:       String
    var isRead:          Bool
    var group:           NotificationGroup
}

extension AdminNotification {
    static let samples: [AdminNotification] = [
        AdminNotification(
            id: "a1", emoji: "💰", emojiBackground: "#FFF9C4",
            title: "New Donation Received",
            body: "Sarah J. donated $25 to Clean Water Initiative.",
            timeLabel: "10 mins ago", isRead: false, group: .today
        ),
        AdminNotification(
            id: "a2", emoji: "⚠️", emojiBackground: "#FFCDD2",
            title: "Campaign Ending Soon",
            body: "Hunger Relief 2025 is at 31% with 48h remaining.",
            timeLabel: "2 hours ago", isRead: false, group: .today
        ),
        AdminNotification(
            id: "a3", emoji: "🎯", emojiBackground: "#E8F5E9",
            title: "Milestone: 1,000 Donors",
            body: "GiveTrack has reached 1,000 registered donors!",
            timeLabel: "Yesterday, 6:00 PM", isRead: true, group: .yesterday
        ),
        AdminNotification(
            id: "a4", emoji: "📊", emojiBackground: "#E3F2FD",
            title: "Monthly Report Ready",
            body: "February 2025 fund utilisation report is available.",
            timeLabel: "Yesterday, 9:00 AM", isRead: true, group: .yesterday
        ),
        AdminNotification(
            id: "a5", emoji: "🆕", emojiBackground: "#EDE7F6",
            title: "New Campaign Proposal",
            body: "NGO \"WaterAid\" submitted a new campaign for review.",
            timeLabel: "Yesterday, 8:30 AM", isRead: true, group: .yesterday
        )
    ]
}
