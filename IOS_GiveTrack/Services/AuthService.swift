import Foundation
import FirebaseAuth
import FirebaseFirestore

// MARK: - Auth Service
final class AuthService {

    static let shared = AuthService()
    private init() {}

    private let db = Firestore.firestore()
    private let usersCollection = "users"

    // MARK: - Sign In
    func signIn(email: String, password: String) async throws -> GiveTrackUser {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        return try await fetchUser(uid: result.user.uid)
    }

    // MARK: - Register
    func register(
        fullName: String,
        email: String,
        password: String,
        phoneNumber: String?,
        role: UserRole,
        interests: [String]
    ) async throws -> GiveTrackUser {

        // 1. Validate email is not empty before hitting Firebase
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty else {
            throw AuthError.emptyEmail
        }

        // 2. Create Firebase Auth user
        let result = try await Auth.auth().createUser(withEmail: trimmedEmail, password: password)
        let uid = result.user.uid

        // 3. Build user model
        let user = GiveTrackUser(
            id:          uid,
            fullName:    fullName,
            email:       trimmedEmail,
            phoneNumber: phoneNumber,
            role:        role,
            interests:   interests,
            createdAt:   Date()
        )

        // 4. Save to Firestore
        try await saveUser(user)

        print("✅ User registered and saved to Firestore: \(uid)")
        return user
    }

    // MARK: - Sign Out
    func signOut() throws {
        try Auth.auth().signOut()
    }

    // MARK: - Forgot Password
    func sendPasswordReset(email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }

    // MARK: - Update Password
    func updatePassword(newPassword: String) async throws {
        guard let user = Auth.auth().currentUser else {
            throw AuthError.noCurrentUser
        }
        try await user.updatePassword(to: newPassword)
    }

    // MARK: - Fetch user from Firestore
    func fetchUser(uid: String) async throws -> GiveTrackUser {
        let doc = try await db.collection(usersCollection).document(uid).getDocument()
        guard let data = doc.data() else { throw AuthError.userNotFound }
        return try decodeUser(from: data, uid: uid)
    }

    // MARK: - Current Firebase user
    func currentFirebaseUser() -> FirebaseAuth.User? {
        Auth.auth().currentUser
    }

    // MARK: - Auth state listener
    func addAuthStateListener(onChange: @escaping (FirebaseAuth.User?) -> Void) {
        Auth.auth().addStateDidChangeListener { _, user in
            onChange(user)
        }
    }

    // MARK: - Save FCM token
    func saveFCMToken(_ token: String, uid: String) async {
        do {
            try await db.collection(usersCollection).document(uid).updateData([
                "fcmToken":  token,
                "updatedAt": Timestamp(date: Date())
            ])
        } catch {
            print("⚠️ Failed to save FCM token: \(error.localizedDescription)")
        }
    }

    // MARK: - Private: Save user to Firestore
    private func saveUser(_ user: GiveTrackUser) async throws {
        var data: [String: Any] = [
            "id":        user.id,
            "fullName":  user.fullName,
            "email":     user.email,
            "role":      user.role.rawValue,
            "interests": user.interests,
            "createdAt": Timestamp(date: user.createdAt)
        ]
        // Only store phoneNumber if provided
        if let phone = user.phoneNumber, !phone.isEmpty {
            data["phoneNumber"] = phone
        }

        try await db.collection(usersCollection).document(user.id).setData(data)
        print("✅ Firestore write success — users/\(user.id)")
    }

    // MARK: - Private: Decode Firestore user document
    private func decodeUser(from data: [String: Any], uid: String) throws -> GiveTrackUser {
        guard
            let fullName = data["fullName"] as? String,
            let email    = data["email"]    as? String,
            let roleRaw  = data["role"]     as? String,
            let role     = UserRole(rawValue: roleRaw)
        else {
            print("❌ Firestore decoding failed for uid: \(uid), data: \(data)")
            throw AuthError.decodingFailed
        }

        return GiveTrackUser(
            id:          uid,
            fullName:    fullName,
            email:       email,
            phoneNumber: data["phoneNumber"] as? String,
            role:        role,
            interests:   data["interests"]  as? [String] ?? [],
            createdAt:   (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
        )
    }
}

// MARK: - Auth Errors
enum AuthError: LocalizedError {
    case noCurrentUser
    case userNotFound
    case decodingFailed
    case emptyEmail

    var errorDescription: String? {
        switch self {
        case .noCurrentUser:  return "No user is currently signed in."
        case .userNotFound:   return "User data not found. Please try again."
        case .decodingFailed: return "Failed to load user data. Please contact support."
        case .emptyEmail:     return "Email address is required."
        }
    }
}
