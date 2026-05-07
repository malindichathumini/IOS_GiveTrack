import LocalAuthentication
import SwiftUI

// MARK: - Biometric Service
// Handles Face ID / Touch ID authentication using LocalAuthentication framework.
// Add NSFaceIDUsageDescription to Info.plist:
// Key: NSFaceIDUsageDescription
// Value: "GiveTrack uses Face ID to securely sign you in."

final class BiometricService {

    static let shared = BiometricService()
    private init() {}

    private let context = LAContext()

    // MARK: - Biometric type available
    var biometricType: BiometricType {
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                        error: &error) else { return .none }
        switch context.biometryType {
        case .faceID:  return .faceID
        case .touchID: return .touchID
        default:       return .none
        }
    }

    var biometricIcon: String {
        switch biometricType {
        case .faceID:  return "faceid"
        case .touchID: return "touchid"
        case .none:    return "lock.fill"
        }
    }

    var biometricLabel: String {
        switch biometricType {
        case .faceID:  return "Sign in with Face ID"
        case .touchID: return "Sign in with Touch ID"
        case .none:    return "Biometrics unavailable"
        }
    }

    // MARK: - Authenticate
    func authenticate() async -> BiometricResult {
        let freshContext = LAContext()
        var error: NSError?

        guard freshContext.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        ) else {
            return .failure(error?.localizedDescription ?? "Biometrics not available.")
        }

        do {
            let success = try await freshContext.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Sign in to GiveTrack"
            )
            return success ? .success : .failure("Authentication failed.")
        } catch let laError as LAError {
            return .failure(friendlyError(laError))
        } catch {
            return .failure(error.localizedDescription)
        }
    }

    // MARK: - Save / Load credentials in Keychain
    func saveCredentials(email: String, password: String) {
        KeychainHelper.save(key: "gt_email",    value: email)
        KeychainHelper.save(key: "gt_password", value: password)
        UserDefaults.standard.set(true, forKey: "biometricEnabled")
    }

    func loadCredentials() -> (email: String, password: String)? {
        guard
            let email    = KeychainHelper.load(key: "gt_email"),
            let password = KeychainHelper.load(key: "gt_password")
        else { return nil }
        return (email, password)
    }

    func clearCredentials() {
        KeychainHelper.delete(key: "gt_email")
        KeychainHelper.delete(key: "gt_password")
        UserDefaults.standard.set(false, forKey: "biometricEnabled")
    }

    var isBiometricEnabled: Bool {
        UserDefaults.standard.bool(forKey: "biometricEnabled")
    }

    // MARK: - Error messages
    private func friendlyError(_ error: LAError) -> String {
        switch error.code {
        case .authenticationFailed:       return "Authentication failed. Try again."
        case .userCancel:                 return "Authentication cancelled."
        case .userFallback:               return "Please enter your password."
        case .biometryNotAvailable:       return "Face ID / Touch ID not available."
        case .biometryNotEnrolled:        return "No Face ID / Touch ID enrolled. Go to Settings."
        case .biometryLockout:            return "Face ID locked. Enter your passcode."
        default:                          return "Authentication error."
        }
    }
}

// MARK: - Types
enum BiometricType { case faceID, touchID, none }

enum BiometricResult {
    case success
    case failure(String)
}

// MARK: - Keychain Helper
struct KeychainHelper {
    static func save(key: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String:   data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String:  true,
            kSecMatchLimit as String:  kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else { return nil }
        return string
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
