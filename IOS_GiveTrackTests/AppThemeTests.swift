import XCTest
import SwiftUI
@testable import IOS_GiveTrack

final class AppThemeTests: XCTestCase {
    
    func testAppThemeColors() {
        XCTAssertNotNil(AppTheme.primary)
        XCTAssertNotNil(AppTheme.background)
        XCTAssertNotNil(AppTheme.textPrimary)
        XCTAssertNotNil(AppTheme.textSecondary)
    }
    
    func testColorHexConversion() {
        let color = Color(hex: "#4CAF50")
        XCTAssertNotNil(color)
    }
}
