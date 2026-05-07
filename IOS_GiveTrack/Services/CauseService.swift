import Foundation
import FirebaseFirestore

// MARK: - Cause Service
// Reads and writes causes to Firestore collection: "causes"

final class CauseService {

    static let shared = CauseService()
    private init() {}

    private let db = Firestore.firestore()
    private let collection = "causes"

    // MARK: - Fetch all causes
    func fetchCauses() async throws -> [Cause] {
        let snapshot = try await db.collection(collection)
            .order(by: "createdAt", descending: true)
            .getDocuments()

        return snapshot.documents.compactMap { decodeCause(from: $0) }
    }

    // MARK: - Fetch causes by category
    func fetchCauses(category: String) async throws -> [Cause] {
        let snapshot = try await db.collection(collection)
            .whereField("category", isEqualTo: category)
            .getDocuments()
        return snapshot.documents.compactMap { decodeCause(from: $0) }
    }

    // MARK: - Fetch urgent causes
    func fetchUrgentCauses() async throws -> [Cause] {
        let snapshot = try await db.collection(collection)
            .whereField("status", isEqualTo: "Urgent")
            .getDocuments()
        return snapshot.documents.compactMap { decodeCause(from: $0) }
    }

    // MARK: - Listen to causes in real time
    func listenToCauses(onChange: @escaping ([Cause]) -> Void) -> ListenerRegistration {
        db.collection(collection)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let snapshot else { return }
                let causes = snapshot.documents.compactMap { self.decodeCause(from: $0) }
                onChange(causes)
            }
    }

    // MARK: - Create cause (Admin/NGO)
    func createCause(_ cause: Cause) async throws {
        let data = encodeCause(cause)
        try await db.collection(collection).document(cause.id).setData(data)
    }

    // MARK: - Update raised amount
    func updateRaisedAmount(causeId: String, newAmount: Double) async throws {
        try await db.collection(collection).document(causeId).updateData([
            "raisedAmount": newAmount,
            "updatedAt": Timestamp(date: Date())
        ])
    }

    // MARK: - Update impact metrics (Admin)
    func updateImpactMetrics(causeId: String, metrics: [String: Any]) async throws {
        var data = metrics
        data["updatedAt"] = Timestamp(date: Date())
        try await db.collection(collection).document(causeId).updateData(data)
    }

    // MARK: - Encode / Decode
    private func encodeCause(_ cause: Cause) -> [String: Any] {
        [
            "id":               cause.id,
            "title":            cause.title,
            "description":      cause.description,
            "longDescription":  cause.longDescription,
            "category":         cause.category,
            "categoryEmoji":    cause.categoryEmoji,
            "bannerColor":      cause.bannerColor,
            "goalAmount":       cause.goalAmount,
            "raisedAmount":     cause.raisedAmount,
            "status":           cause.status.rawValue,
            "organisation":     cause.organisation,
            "location":         cause.location,
            "hoursLeft":        cause.hoursLeft,
            "donorCount":       cause.donorCount,
            "createdAt":        Timestamp(date: Date()),
            "donationImpacts":  cause.donationImpacts.map { impact -> [String: Any] in
                ["id": impact.id, "amount": impact.amount, "description": impact.description]
            }
        ]
    }

    private func decodeCause(from doc: QueryDocumentSnapshot) -> Cause? {
        let d = doc.data()
        guard
            let title       = d["title"] as? String,
            let description = d["description"] as? String,
            let statusRaw   = d["status"] as? String,
            let status      = CauseStatus(rawValue: statusRaw),
            let goalAmount  = d["goalAmount"] as? Double,
            let raisedAmount = d["raisedAmount"] as? Double
        else { return nil }

        let impactsRaw = d["donationImpacts"] as? [[String: Any]] ?? []
        let impacts = impactsRaw.compactMap { imp -> DonationImpact? in
            guard let id  = imp["id"] as? String,
                  let amt = imp["amount"] as? Double,
                  let desc = imp["description"] as? String
            else { return nil }
            return DonationImpact(id: id, amount: amt, description: desc)
        }

        return Cause(
            id:               doc.documentID,
            title:            title,
            description:      description,
            longDescription:  d["longDescription"] as? String ?? "",
            category:         d["category"] as? String ?? "",
            categoryEmoji:    d["categoryEmoji"] as? String ?? "🌍",
            bannerColor:      d["bannerColor"] as? String ?? "#E8F5E9",
            goalAmount:       goalAmount,
            raisedAmount:     raisedAmount,
            status:           status,
            organisation:     d["organisation"] as? String ?? "",
            location:         d["location"] as? String ?? "",
            hoursLeft:        d["hoursLeft"] as? Int ?? 0,
            donorCount:       d["donorCount"] as? Int ?? 0,
            donationImpacts:  impacts
        )
    }
}
