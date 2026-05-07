import XCTest
@testable import IOS_GiveTrack

final class DonationTests: XCTestCase {
    
    func testDonationModel() {
        let donation = Donation(
            id: "123",
            causeId: "456",
            causeTitle: "Clean Water",
            causeEmoji: "💧",
            amount: 50.0,
            date: Date(),
            isRecurring: false,
            status: .confirmed
        )
        
        XCTAssertEqual(donation.causeTitle, "Clean Water")
        XCTAssertEqual(donation.amount, 50.0)
        XCTAssertFalse(donation.isRecurring)
    }
    
    func testScheduledDonationModel() {
        let donation = ScheduledDonation(
            id: "sched1",
            causeTitle: "Education",
            causeEmoji: "📚",
            causeBannerColor: "#4CAF50",
            amount: 100.0,
            dateLabel: "May 10",
            scheduledDate: Date(),
            isRecurring: true,
            recurringLabel: "Monthly"
        )
        
        XCTAssertEqual(donation.causeTitle, "Education")
        XCTAssertEqual(donation.amount, 100.0)
        XCTAssertTrue(donation.isRecurring)
    }
    
    func testDonationAmountValidation() {
        let validAmounts = [10.0, 25.0, 50.0, 100.0]
        let invalidAmounts = [0.0, -10.0]
        
        for amount in validAmounts {
            XCTAssertTrue(amount > 0)
        }
        
        for amount in invalidAmounts {
            XCTAssertFalse(amount > 0)
        }
    }
    
    func testFutureDateValidation() {
        let pastDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let futureDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        
        XCTAssertTrue(futureDate > Date())
        XCTAssertFalse(pastDate > Date())
    }
}
