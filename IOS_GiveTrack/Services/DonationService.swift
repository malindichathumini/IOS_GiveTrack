import Foundation
import FirebaseFirestore
import FirebaseAuth

final class DonationService {

    static let shared = DonationService()
    private init() {}

    private let db = Firestore.firestore()
    private let donationsCollection = "donations"
    private let causesCollection    = "causes"

    // MARK: - Make a donation
    func makeDonation(
        causeId: String,
        causeTitle: String,
        causeEmoji: String,
        amount: Double,
        isRecurring: Bool,
        dedication: String?
    ) async throws -> Donation {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw DonationError.notAuthenticated
        }

        let donationId = UUID().uuidString
        let donation = Donation(
            id:          donationId,
            causeId:     causeId,
            causeTitle:  causeTitle,
            causeEmoji:  causeEmoji,
            amount:      amount,
            date:        Date(),
            isRecurring: isRecurring,
            status:      .confirmed
        )

        let batch = db.batch()

        // 1. Write donation document
        let donationRef = db.collection(donationsCollection).document(donationId)
        batch.setData([
            "id":          donationId,
            "userId":      uid,
            "causeId":     causeId,
            "causeTitle":  causeTitle,
            "causeEmoji":  causeEmoji,
            "amount":      amount,
            "isRecurring": isRecurring,
            "dedication":  dedication ?? "",
            "status":      "confirmed",
            "date":        Timestamp(date: Date())
        ], forDocument: donationRef)

        // 2. Use merge:true so it works even if cause doc doesn't exist yet
        let causeRef = db.collection(causesCollection).document(causeId)
        batch.setData([
            "raisedAmount": FieldValue.increment(amount),
            "donorCount":   FieldValue.increment(Int64(1))
        ], forDocument: causeRef, merge: true)

        try await batch.commit()

        print("✅ Donation saved: \(donationId) for cause: \(causeId)")
        return donation
    }

    // MARK: - Fetch user donation history
    func fetchDonations(for userId: String) async throws -> [Donation] {
        let snapshot = try await db.collection(donationsCollection)
            .whereField("userId", isEqualTo: userId)
            .order(by: "date", descending: true)
            .getDocuments()

        return snapshot.documents.compactMap { decodeDonation(from: $0) }
    }

    // MARK: - Listen to user donations (real time)
    func listenToDonations(
        userId: String,
        onChange: @escaping ([Donation]) -> Void
    ) -> ListenerRegistration {
        db.collection(donationsCollection)
            .whereField("userId", isEqualTo: userId)
            .order(by: "date", descending: true)
            .addSnapshotListener { snapshot, _ in
                guard let snapshot else { return }
                let donations = snapshot.documents.compactMap { self.decodeDonation(from: $0) }
                onChange(donations)
            }
    }
    
    // MARK: - Scheduled Donations Methods
    
    func fetchScheduledDonations(userId: String) async throws -> [ScheduledDonation] {
        let snapshot = try await db.collection("scheduledDonations")
            .whereField("userId", isEqualTo: userId)
            .whereField("isActive", isEqualTo: true)
            .order(by: "scheduledDate", descending: false)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc in
            let data = doc.data()
            guard
                let causeTitle = data["causeTitle"] as? String,
                let causeEmoji = data["causeEmoji"] as? String,
                let causeBannerColor = data["causeBannerColor"] as? String,
                let amount = data["amount"] as? Double,
                let dateLabel = data["dateLabel"] as? String,
                let timestamp = data["scheduledDate"] as? Timestamp,
                let isRecurring = data["isRecurring"] as? Bool,
                let recurringLabel = data["recurringLabel"] as? String
            else { return nil }
            
            return ScheduledDonation(
                id: doc.documentID,
                causeTitle: causeTitle,
                causeEmoji: causeEmoji,
                causeBannerColor: causeBannerColor,
                amount: amount,
                dateLabel: dateLabel,
                scheduledDate: timestamp.dateValue(),
                isRecurring: isRecurring,
                recurringLabel: recurringLabel,
                calendarEventID: data["calendarEventID"] as? String
            )
        }
    }
    
    func saveScheduledDonation(
        userId: String,
        causeId: String,
        causeTitle: String,
        causeEmoji: String,
        causeBannerColor: String,
        amount: Double,
        date: Date,
        isRecurring: Bool
    ) async throws -> String {
        let id = UUID().uuidString
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let dateLabel = formatter.string(from: date)
        
        let data: [String: Any] = [
            "id": id,
            "userId": userId,
            "causeId": causeId,
            "causeTitle": causeTitle,
            "causeEmoji": causeEmoji,
            "causeBannerColor": causeBannerColor,
            "amount": amount,
            "scheduledDate": Timestamp(date: date),
            "dateLabel": dateLabel,
            "isRecurring": isRecurring,
            "recurringLabel": isRecurring ? "Monthly recurring" : "One-time",
            "isActive": true,
            "createdAt": Timestamp(date: Date())
        ]
        
        try await db.collection("scheduledDonations").document(id).setData(data)
        print("✅ Scheduled donation saved to Firebase: \(causeTitle) - $\(amount)")
        return id
    }
    
    func updateCalendarEventId(donationId: String, eventId: String) async throws {
        try await db.collection("scheduledDonations")
            .document(donationId)
            .updateData(["calendarEventID": eventId])
        print("✅ Calendar event ID updated: \(eventId)")
    }
    
    // MARK: - Delete Scheduled Donation (ADD THIS METHOD)
    func deleteScheduledDonation(donationId: String, userId: String) async throws {
        // First verify the donation belongs to this user
        let docRef = db.collection("scheduledDonations").document(donationId)
        let document = try await docRef.getDocument()
        
        guard let data = document.data(),
              let docUserId = data["userId"] as? String,
              docUserId == userId else {
            throw DonationError.unauthorized
        }
        
        try await docRef.delete()
        print("✅ Deleted scheduled donation: \(donationId)")
    }
    
    // MARK: - Real-time listener for scheduled donations
    func listenToScheduledDonations(
        userId: String,
        onChange: @escaping ([ScheduledDonation]) -> Void
    ) -> ListenerRegistration {
        db.collection("scheduledDonations")
            .whereField("userId", isEqualTo: userId)
            .whereField("isActive", isEqualTo: true)
            .order(by: "scheduledDate", descending: false)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("Error listening to scheduled donations: \(error)")
                    return
                }
                guard let snapshot = snapshot else { return }
                let donations = snapshot.documents.compactMap { doc -> ScheduledDonation? in
                    let data = doc.data()
                    guard
                        let causeTitle = data["causeTitle"] as? String,
                        let causeEmoji = data["causeEmoji"] as? String,
                        let causeBannerColor = data["causeBannerColor"] as? String,
                        let amount = data["amount"] as? Double,
                        let dateLabel = data["dateLabel"] as? String,
                        let timestamp = data["scheduledDate"] as? Timestamp,
                        let isRecurring = data["isRecurring"] as? Bool,
                        let recurringLabel = data["recurringLabel"] as? String
                    else { return nil }
                    
                    return ScheduledDonation(
                        id: doc.documentID,
                        causeTitle: causeTitle,
                        causeEmoji: causeEmoji,
                        causeBannerColor: causeBannerColor,
                        amount: amount,
                        dateLabel: dateLabel,
                        scheduledDate: timestamp.dateValue(),
                        isRecurring: isRecurring,
                        recurringLabel: recurringLabel,
                        calendarEventID: data["calendarEventID"] as? String
                    )
                }
                onChange(donations)
            }
    }

    // MARK: - Decode
    private func decodeDonation(from doc: QueryDocumentSnapshot) -> Donation? {
        let d = doc.data()
        guard
            let causeId    = d["causeId"]    as? String,
            let causeTitle = d["causeTitle"] as? String,
            let causeEmoji = d["causeEmoji"] as? String,
            let amount     = d["amount"]     as? Double,
            let timestamp  = d["date"]       as? Timestamp
        else { return nil }

        return Donation(
            id:          doc.documentID,
            causeId:     causeId,
            causeTitle:  causeTitle,
            causeEmoji:  causeEmoji,
            amount:      amount,
            date:        timestamp.dateValue(),
            isRecurring: d["isRecurring"] as? Bool ?? false,
            status:      .confirmed
        )
    }
}

// MARK: - Errors
enum DonationError: LocalizedError {
    case notAuthenticated
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be signed in to make a donation."
        case .unauthorized:
            return "You don't have permission to perform this action."
        }
    }
}
