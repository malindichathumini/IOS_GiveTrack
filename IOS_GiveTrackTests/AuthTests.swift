import XCTest
@testable import IOS_GiveTrack

final class AuthTests: XCTestCase {
    
    func testEmailValidation() {
        func isValidEmail(_ email: String) -> Bool {
            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
            let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
            return emailPredicate.evaluate(with: email)
        }
        
        XCTAssertTrue(isValidEmail("user@example.com"))
        XCTAssertTrue(isValidEmail("name@gmail.com"))
        XCTAssertFalse(isValidEmail("invalid"))
        XCTAssertFalse(isValidEmail("missing@"))
    }
    
    func testPasswordValidation() {
        func isValidPassword(_ password: String) -> Bool {
            return password.count >= 6
        }
        
        XCTAssertTrue(isValidPassword("Password123"))
        XCTAssertFalse(isValidPassword("123"))
        XCTAssertFalse(isValidPassword(""))
    }
    
    func testUserModel() {
        let user = GiveTrackUser(
            fullName: "John Doe",
            email: "john@example.com",
            role: .donor,
            interests: ["Clean Water", "Education"]
        )
        
        XCTAssertEqual(user.fullName, "John Doe")
        XCTAssertEqual(user.email, "john@example.com")
        XCTAssertEqual(user.role, .donor)
    }
}
