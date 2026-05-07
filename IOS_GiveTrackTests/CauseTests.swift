import XCTest
@testable import IOS_GiveTrack

final class CauseTests: XCTestCase {
    
    func testCauseModel() {
        let cause = Cause.samples.first!
        
        XCTAssertNotNil(cause.id)
        XCTAssertNotNil(cause.title)
        XCTAssertTrue(cause.goalAmount > 0)
        XCTAssertTrue(cause.raisedAmount >= 0)
        XCTAssertTrue(cause.progress >= 0 && cause.progress <= 1)
    }
    
    func testProgressCalculation() {
        var cause = Cause.samples.first!
        
        cause.raisedAmount = 0
        XCTAssertEqual(cause.progress, 0.0)
        
        cause.raisedAmount = cause.goalAmount / 2
        XCTAssertEqual(cause.progress, 0.5)
        
        cause.raisedAmount = cause.goalAmount
        XCTAssertEqual(cause.progress, 1.0)
    }
    
    func testProgressPercent() {
        var cause = Cause.samples.first!
        
        cause.raisedAmount = 0
        XCTAssertTrue(cause.progressPercent.contains("0%"))
        
        cause.raisedAmount = cause.goalAmount
        XCTAssertTrue(cause.progressPercent.contains("100%"))
    }
}
