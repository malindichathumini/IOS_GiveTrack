import SwiftUI
import Combine
import FirebaseAuth

@MainActor
final class DonateViewModel: ObservableObject {

    @Published var selectedAmount: Double  = 25
    @Published var customAmount:   String  = ""
    @Published var isCustom:       Bool    = false
    @Published var dedication:     String  = ""
    @Published var isRecurring:    Bool    = true
    @Published var isLoading:      Bool    = false
    @Published var donationSuccess: Bool   = false
    @Published var errorMessage:   String? = nil
    @Published var completedDonation: Donation? = nil

    var selectedCause: Cause?

    var finalAmount: Double {
        isCustom ? (Double(customAmount) ?? 0) : selectedAmount
    }

    var impactMessage: String {
        guard let cause = selectedCause, finalAmount > 0 else { return "" }
        let impact = cause.donationImpacts
            .filter { $0.amount <= finalAmount }
            .max(by: { $0.amount < $1.amount })
        if let impact {
            return "Your $\(Int(finalAmount)) will \(impact.description.lowercased())!"
        }
        return "Your donation makes a real difference!"
    }

    let options: [DonationOption] = [
        DonationOption(amount: 5,   label: "1 meal"),
        DonationOption(amount: 10,  label: "5 meals"),
        DonationOption(amount: 25,  label: "Clean water ✓"),
        DonationOption(amount: 50,  label: "Family kit"),
        DonationOption(amount: 100, label: "School month"),
        DonationOption(amount: 0,   label: "Custom", isCustom: true)
    ]

    private let service = DonationService.shared

    func confirmDonation() {
        guard finalAmount >= 1 else {
            errorMessage = "Minimum donation is $1."; return
        }
        guard let cause = selectedCause else {
            errorMessage = "No cause selected."; return
        }
        isLoading = true; errorMessage = nil

        Task {
            do {
                let donation = try await service.makeDonation(
                    causeId:     cause.id,
                    causeTitle:  cause.title,
                    causeEmoji:  cause.categoryEmoji,
                    amount:      finalAmount,
                    isRecurring: isRecurring,
                    dedication:  dedication.isEmpty ? nil : dedication
                )
                self.completedDonation = donation
                self.donationSuccess   = true

                print("✅ Donation confirmed: $\(finalAmount) → \(cause.title)")
            } catch {
                self.errorMessage = error.localizedDescription
                print("❌ Donation failed: \(error.localizedDescription)")
            }
            self.isLoading = false
        }
    }
}
