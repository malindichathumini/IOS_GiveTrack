import SwiftUI
import Combine
import FirebaseFirestore
import FirebaseAuth
import WidgetKit

// MARK: - App ViewModel
@MainActor
final class AppViewModel: ObservableObject {

    static let shared = AppViewModel()

    // MARK: - Published state
    @Published var causes:            [Cause]    = []
    @Published var donations:         [Donation] = []
    @Published var isLoadingCauses    = false
    @Published var isLoadingDonations = false
    @Published var errorMessage: String? = nil

    // MARK: - Impact stats (computed from donations)
    @Published var totalDonated:    Double = 0
    @Published var causesSupported: Int    = 0
    @Published var livesImpacted:   Int    = 0
    @Published var treesPlanted:    Int    = 0

    // MARK: - Services
    private let causeService    = CauseService.shared
    private let donationService = DonationService.shared
    private var causeListener:    ListenerRegistration?
    private var donationListener: ListenerRegistration?

    private init() {}

    // MARK: - Boot (call from HomeDashboardView.onAppear)
    func boot(userId: String) {
        startCauseListener()
        startDonationListener(userId: userId)
    }

    func tearDown() {
        causeListener?.remove()
        donationListener?.remove()
    }

    // MARK: - CAUSES
    private func startCauseListener() {
        isLoadingCauses = true
        causeListener = causeService.listenToCauses { [weak self] fresh in
            guard let self else { return }
            self.causes = fresh
            self.isLoadingCauses = false
        }
    }

    var urgentCauses: [Cause] { causes.filter { $0.status == .urgent } }

    func filteredCauses(search: String, category: CauseCategory) -> [Cause] {
        causes.filter { cause in
            let matchesSearch = search.isEmpty ||
                cause.title.localizedCaseInsensitiveContains(search) ||
                cause.description.localizedCaseInsensitiveContains(search)
            let matchesCategory = category == .all ||
                cause.category.localizedCaseInsensitiveContains(category.rawValue)
            return matchesSearch && matchesCategory
        }
    }

    // MARK: - DONATIONS
    private func startDonationListener(userId: String) {
        isLoadingDonations = true
        donationListener = donationService.listenToDonations(userId: userId) { [weak self] fresh in
            guard let self else { return }
            self.donations = fresh
            self.isLoadingDonations = false
            self.recalcImpact()
        }
    }

    private func recalcImpact() {
        totalDonated    = donations.reduce(0) { $0 + $1.amount }
        causesSupported = Set(donations.map { $0.causeId }).count
        livesImpacted   = Int(totalDonated / 5)
        treesPlanted    = Int(totalDonated / 70)
        
        // Save data for widget
        saveWidgetData()
    }
    
    // MARK: - Save data for Widget
    private func saveWidgetData() {
        let sharedDefaults = UserDefaults(suiteName: "group.com.nibm.IOS-GiveTrack")
        sharedDefaults?.set(totalDonated, forKey: "totalDonated")
        sharedDefaults?.set(Int(totalDonated / 2), forKey: "meals")
        sharedDefaults?.set(treesPlanted, forKey: "trees")
        sharedDefaults?.set(livesImpacted, forKey: "lives")
        sharedDefaults?.set(causesSupported, forKey: "causes")
        sharedDefaults?.synchronize()
        
        // Refresh widget
        WidgetCenter.shared.reloadAllTimelines()
        print("📱 Widget data saved: totalDonated = $\(totalDonated)")
    }

    // MARK: - Chart data for Donation History
    var monthlyChartData: [(month: String, amount: Double)] {
        let calendar  = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        var grouped: [String: Double] = [:]
        donations.forEach { d in
            let key = formatter.string(from: d.date)
            grouped[key, default: 0] += d.amount
        }
        let months = (0..<7).reversed().compactMap {
            calendar.date(byAdding: .month, value: -$0, to: Date())
        }
        return months.map { date in
            let key = formatter.string(from: date)
            return (month: key, amount: grouped[key] ?? 0)
        }
    }

    // MARK: - Admin: Update cause impact
    func updateCauseImpact(causeId: String, metrics: [String: Any]) async {
        do {
            try await causeService.updateImpactMetrics(causeId: causeId, metrics: metrics)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Admin: Create campaign
    func createCause(_ cause: Cause) async {
        do {
            try await causeService.createCause(cause)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
