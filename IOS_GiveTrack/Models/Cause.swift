import Foundation

enum CauseStatus: String, Codable {
    case urgent    = "Urgent"
    case active    = "Active"
    case completed = "Completed"
    case people    = "People"
    case planet    = "Planet"
    case community = "Community"
}

enum CauseCategory: String, CaseIterable {
    case all       = "All"
    case people    = "People"
    case planet    = "Planet"
    case community = "Community"

    var emoji: String {
        switch self {
        case .all:       return "🌍"
        case .people:    return "👥"
        case .planet:    return "🌿"
        case .community: return "🏘️"
        }
    }
}

struct DonationImpact: Identifiable, Codable {
    var id: String
    var amount: Double
    var description: String
}

struct Cause: Identifiable, Codable {
    var id: String
    var title: String
    var description: String
    var longDescription: String
    var category: String
    var categoryEmoji: String
    var bannerColor: String
    var goalAmount: Double
    var raisedAmount: Double
    var status: CauseStatus
    var organisation: String
    var location: String
    var hoursLeft: Int
    var donorCount: Int
    var donationImpacts: [DonationImpact]

    var progress: Double {
        guard goalAmount > 0 else { return 0 }
        return min(raisedAmount / goalAmount, 1.0)
    }

    var progressPercent: String {
        "\(Int(progress * 100))%"
    }

    var progressLabel: String {
        "\(Int(progress * 100))% of $\(Int(goalAmount).formatted())"
    }

    // MARK: - Sample Data
    static let samples: [Cause] = [
        Cause(
            id: "1",
            title: "Clean Water Initiative",
            description: "Safe drinking water for 500 families in East Africa",
            longDescription: "Access to clean water is a basic human right. This initiative builds water purification systems in 5 villages, providing safe drinking water to over 500 families who currently walk 3+ hours daily.",
            category: "Clean Water",
            categoryEmoji: "🌊",
            bannerColor: "#BBDEFB",
            goalAmount: 20000,
            raisedAmount: 14600,
            status: .urgent,
            organisation: "WaterAid Foundation",
            location: "Kenya, East Africa",
            hoursLeft: 48,
            donorCount: 234,
            donationImpacts: [
                DonationImpact(id: "1a", amount: 5,   description: "3 meals for a child"),
                DonationImpact(id: "1b", amount: 25,  description: "1 family clean water/month"),
                DonationImpact(id: "1c", amount: 50,  description: "5 trees planted"),
                DonationImpact(id: "1d", amount: 100, description: "Village water system")
            ]
        ),
        Cause(
            id: "2",
            title: "Education for All",
            description: "School supplies for 500 children",
            longDescription: "Every child deserves access to quality education. This campaign provides school supplies, books, and learning materials to children in underserved communities across sub-Saharan Africa.",
            category: "Education",
            categoryEmoji: "📚",
            bannerColor: "#E3F2FD",
            goalAmount: 10000,
            raisedAmount: 8800,
            status: .active,
            organisation: "EduReach Global",
            location: "Ghana, West Africa",
            hoursLeft: 120,
            donorCount: 412,
            donationImpacts: [
                DonationImpact(id: "2a", amount: 10,  description: "1 school kit"),
                DonationImpact(id: "2b", amount: 25,  description: "Books for a month"),
                DonationImpact(id: "2c", amount: 50,  description: "Full term supplies"),
                DonationImpact(id: "2d", amount: 100, description: "Sponsor a student")
            ]
        ),
        Cause(
            id: "3",
            title: "Reforestation Drive",
            description: "Plant 10,000 trees across deforested regions",
            longDescription: "Deforestation threatens ecosystems worldwide. Our reforestation drive plants native trees across degraded land, restoring habitats and fighting climate change one tree at a time.",
            category: "Environment",
            categoryEmoji: "🌳",
            bannerColor: "#FFF9C4",
            goalAmount: 10000,
            raisedAmount: 4500,
            status: .active,
            organisation: "GreenEarth Initiative",
            location: "Amazon Basin, Brazil",
            hoursLeft: 240,
            donorCount: 189,
            donationImpacts: [
                DonationImpact(id: "3a", amount: 5,   description: "1 tree planted"),
                DonationImpact(id: "3b", amount: 25,  description: "5 trees + care"),
                DonationImpact(id: "3c", amount: 50,  description: "10 trees planted"),
                DonationImpact(id: "3d", amount: 100, description: "Mini forest patch")
            ]
        ),
        Cause(
            id: "4",
            title: "Hunger Relief 2025",
            description: "Emergency food for displaced families",
            longDescription: "Millions of displaced families face food insecurity daily. This campaign delivers emergency food packages to families in crisis zones, ensuring no one goes to bed hungry.",
            category: "Hunger Relief",
            categoryEmoji: "🍱",
            bannerColor: "#FFCDD2",
            goalAmount: 10000,
            raisedAmount: 3100,
            status: .urgent,
            organisation: "FoodFirst Alliance",
            location: "Somalia, East Africa",
            hoursLeft: 72,
            donorCount: 98,
            donationImpacts: [
                DonationImpact(id: "4a", amount: 5,   description: "3 meals for a child"),
                DonationImpact(id: "4b", amount: 20,  description: "Family food pack"),
                DonationImpact(id: "4c", amount: 50,  description: "Week of meals"),
                DonationImpact(id: "4d", amount: 100, description: "Month supply for family")
            ]
        )
    ]
}

// MARK: - Donation Amount Option
struct DonationOption: Identifiable {
    let id = UUID()
    let amount: Double
    let label: String
    var isCustom: Bool = false
}
