import SwiftUI
import Combine
import FirebaseFirestore

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var selectedCategory: CauseCategory = .all
    @Published var allCauses: [Cause] = []
    @Published var isLoading = false
    
    private let db = Firestore.firestore()
    private var listenerRegistration: ListenerRegistration?
    
    var filteredCauses: [Cause] {
        var result = allCauses

        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.category.localizedCaseInsensitiveContains(searchText)
            }
        }

        if selectedCategory != .all {
            result = result.filter {
                $0.category.localizedCaseInsensitiveContains(selectedCategory.rawValue) ||
                $0.status.rawValue == selectedCategory.rawValue
            }
        }

        return result
    }
    
    // MARK: - Get Emoji for Category
    private func getEmojiForCategory(_ category: String) -> String {
        switch category.lowercased() {
        case "people": return "👥"
        case "planet": return "🌿"
        case "community": return "🏘️"
        case "education": return "📚"
        case "clean water", "water": return "🌊"
        case "environment": return "🌳"
        default: return "🎯"
        }
    }
    
    // MARK: - Parse Single Cause
    private func parseCause(from data: [String: Any], docId: String) -> Cause? {
        let id = data["id"] as? String ?? docId
        let title = data["title"] as? String ?? "Untitled Cause"
        let description = data["description"] as? String ?? ""
        let longDescription = data["longDescription"] as? String ?? description
        let category = data["category"] as? String ?? "Community"
        let categoryEmoji = data["categoryEmoji"] as? String ?? getEmojiForCategory(category)
        let bannerColor = data["bannerColor"] as? String ?? "#E8F5E9"
        let goalAmount = data["goalAmount"] as? Double ?? 10000
        let raisedAmount = data["raisedAmount"] as? Double ?? 0
        let donorCount = data["donorCount"] as? Int ?? 0
        let location = data["location"] as? String ?? ""
        let organisation = data["organisation"] as? String ?? "GiveTrack"
        let statusRaw = data["status"] as? String ?? "active"
        let hoursLeft = data["hoursLeft"] as? Int ?? 720
        
        // Parse donation impacts
        var donationImpacts: [DonationImpact] = []
        if let impactsData = data["donationImpacts"] as? [[String: Any]] {
            for impactData in impactsData {
                let impactId = impactData["id"] as? String ?? UUID().uuidString
                let amount = impactData["amount"] as? Double ?? 0
                let impactDescription = impactData["description"] as? String ?? ""
                donationImpacts.append(DonationImpact(id: impactId, amount: amount, description: impactDescription))
            }
        }
        
        if donationImpacts.isEmpty {
            donationImpacts = Cause.samples.first?.donationImpacts ?? []
        }
        
        let causeStatus: CauseStatus
        switch statusRaw.lowercased() {
        case "urgent": causeStatus = .urgent
        case "active": causeStatus = .active
        case "completed": causeStatus = .completed
        default: causeStatus = .active
        }
        
        return Cause(
            id: id,
            title: title,
            description: description,
            longDescription: longDescription,
            category: category,
            categoryEmoji: categoryEmoji,
            bannerColor: bannerColor,
            goalAmount: goalAmount,
            raisedAmount: raisedAmount,
            status: causeStatus,
            organisation: organisation,
            location: location,
            hoursLeft: hoursLeft,
            donorCount: donorCount,
            donationImpacts: donationImpacts
        )
    }
    
    // MARK: - Fetch Causes from Firebase
    func startListening() {
        isLoading = true
        
        listenerRegistration = db.collection("causes")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error fetching causes: \(error)")
                    Task { @MainActor in
                        self.isLoading = false
                    }
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No causes found")
                    Task { @MainActor in
                        self.isLoading = false
                    }
                    return
                }
                
                print("✅ Fetched \(documents.count) causes from Firebase")
                
                var fetchedCauses: [Cause] = []
                
                for doc in documents {
                    if let cause = self.parseCause(from: doc.data(), docId: doc.documentID) {
                        fetchedCauses.append(cause)
                        print("✅ Loaded cause: \(cause.title)")
                    } else {
                        print("❌ Failed to parse cause: \(doc.documentID)")
                    }
                }
                
                if fetchedCauses.isEmpty {
                    print("📱 No causes in Firebase, showing sample data")
                    fetchedCauses = Cause.samples
                }
                
                Task { @MainActor in
                    self.allCauses = fetchedCauses
                    self.isLoading = false
                }
            }
    }
    
    func stopListening() {
        listenerRegistration?.remove()
    }
    
    deinit {
        listenerRegistration?.remove()
    }
}
