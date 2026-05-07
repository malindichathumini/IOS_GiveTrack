import Foundation

struct ScheduledDonation: Identifiable, Codable {
    var id: String
    var causeTitle: String
    var causeEmoji: String
    var causeBannerColor: String
    var amount: Double
    var dateLabel: String
    var scheduledDate: Date
    var isRecurring: Bool
    var recurringLabel: String
    var calendarEventID: String? = nil
    
    enum CodingKeys: String, CodingKey {
        case id
        case causeTitle
        case causeEmoji
        case causeBannerColor
        case amount
        case dateLabel
        case scheduledDate
        case isRecurring
        case recurringLabel
        case calendarEventID
    }
}
extension ScheduledDonation {
    static let samples: [ScheduledDonation] = [
        ScheduledDonation(
            id: "s1", causeTitle: "Clean Water Initiative",
            causeEmoji: "🌊", causeBannerColor: "#BBDEFB",
            amount: 25, dateLabel: "Mar 15",
            scheduledDate: Calendar.current.date(from: DateComponents(year: 2025, month: 3, day: 15))!,
            isRecurring: true, recurringLabel: "Monthly recurring"
        ),
        ScheduledDonation(
            id: "s2", causeTitle: "Reforestation Drive",
            causeEmoji: "🌳", causeBannerColor: "#FFF9C4",
            amount: 50, dateLabel: "Mar 21",
            scheduledDate: Calendar.current.date(from: DateComponents(year: 2025, month: 3, day: 21))!,
            isRecurring: false, recurringLabel: "One-time"
        ),
        ScheduledDonation(
            id: "s3", causeTitle: "Education for All",
            causeEmoji: "📚", causeBannerColor: "#E3F2FD",
            amount: 20, dateLabel: "Mar 29",
            scheduledDate: Calendar.current.date(from: DateComponents(year: 2025, month: 3, day: 29))!,
            isRecurring: true, recurringLabel: "Monthly recurring"
        )
    ]

    /// Days until the nearest upcoming donation
    static var nextDonationDays: Int {
        let sorted = samples.sorted { $0.scheduledDate < $1.scheduledDate }
        guard let next = sorted.first else { return 0 }
        return Calendar.current.dateComponents([.day], from: Date(), to: next.scheduledDate).day ?? 0
    }

    static var nextDonation: ScheduledDonation? {
        samples.sorted { $0.scheduledDate < $1.scheduledDate }.first
    }
}
