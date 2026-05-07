import Foundation
import WidgetKit

final class WidgetDataWriter {

    static let shared = WidgetDataWriter()
    private init() {}

    private let appGroup = "group.com.givetrack.app"

    func write(
        totalDonated: Double,
        meals: Int,
        trees: Int,
        lives: Int,
        causes: Int,
        nextDonationDays: Int? = nil,
        progress: Double = 0
    ) {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            print("⚠️ App Group not found. Make sure group.com.givetrack.app is added to both targets.")
            return
        }

        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"

        defaults.set(totalDonated,       forKey: "totalDonated")
        defaults.set(meals,              forKey: "meals")
        defaults.set(trees,              forKey: "trees")
        defaults.set(lives,              forKey: "lives")
        defaults.set(causes,             forKey: "causes")
        defaults.set(progress,           forKey: "progress")
        defaults.set(f.string(from: Date()), forKey: "monthLabel")

        if let days = nextDonationDays {
            defaults.set(days, forKey: "nextDonationDays")
        }

        WidgetCenter.shared.reloadAllTimelines()
        print("✅ Widget data written — totalDonated: \(totalDonated)")
    }
}
