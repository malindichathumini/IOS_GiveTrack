import Foundation

struct Donation: Identifiable, Codable {
    var id: String
    var causeId: String
    var causeTitle: String
    var causeEmoji: String
    var amount: Double
    var date: Date
    var isRecurring: Bool
    var status: DonationStatus

    enum DonationStatus: String, Codable {
        case confirmed = "Confirmed"
        case pending   = "Pending"
        case failed    = "Failed"
    }

    // Sample data used when Firestore has no donations yet
    static let samples: [Donation] = [
        Donation(id: "d1", causeId: "cause1",
                 causeTitle: "Clean Water Initiative", causeEmoji: "🌊",
                 amount: 25,
                 date: Calendar.current.date(from: DateComponents(year: 2025, month: 3, day: 13))!,
                 isRecurring: false, status: .confirmed),
        Donation(id: "d2", causeId: "cause3",
                 causeTitle: "Reforestation Drive", causeEmoji: "🌳",
                 amount: 50,
                 date: Calendar.current.date(from: DateComponents(year: 2025, month: 3, day: 4))!,
                 isRecurring: false, status: .confirmed),
        Donation(id: "d3", causeId: "cause2",
                 causeTitle: "Education for All", causeEmoji: "📚",
                 amount: 20,
                 date: Calendar.current.date(from: DateComponents(year: 2025, month: 2, day: 28))!,
                 isRecurring: false, status: .confirmed),
        Donation(id: "d4", causeId: "cause4",
                 causeTitle: "Hunger Relief 2025", causeEmoji: "🍱",
                 amount: 100,
                 date: Calendar.current.date(from: DateComponents(year: 2025, month: 2, day: 15))!,
                 isRecurring: false, status: .confirmed),
        Donation(id: "d5", causeId: "cause1",
                 causeTitle: "Clean Water Initiative", causeEmoji: "💧",
                 amount: 25,
                 date: Calendar.current.date(from: DateComponents(year: 2025, month: 1, day: 15))!,
                 isRecurring: true, status: .confirmed)
    ]
}
