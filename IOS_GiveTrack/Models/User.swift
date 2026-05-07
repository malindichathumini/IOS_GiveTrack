import Foundation

// MARK: - User Role
enum UserRole: String, Codable, CaseIterable {
    case donor        = "donor"
    case organisation = "organisation"
    case admin        = "admin"
}

// MARK: - GiveTrack User
// Codable so it can be cached in UserDefaults via CoreDataManager
struct GiveTrackUser: Codable, Identifiable {
    var id: String
    var fullName: String
    var email: String
    var phoneNumber: String?
    var role: UserRole
    var interests: [String]
    var createdAt: Date

    init(
        id: String           = UUID().uuidString,
        fullName: String,
        email: String,
        phoneNumber: String? = nil,
        role: UserRole       = .donor,
        interests: [String]  = [],
        createdAt: Date      = Date()
    ) {
        self.id          = id
        self.fullName    = fullName
        self.email       = email
        self.phoneNumber = phoneNumber
        self.role        = role
        self.interests   = interests
        self.createdAt   = createdAt
    }
}
