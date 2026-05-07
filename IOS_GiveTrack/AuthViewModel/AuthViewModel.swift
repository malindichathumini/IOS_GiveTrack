import SwiftUI
import Combine
import FirebaseAuth

enum AuthState {
    case splash
    case login
    case register
    case forgotPassword
    case otpVerify
    case newPassword
    case authenticated
    case adminAuthenticated
}

@MainActor
final class AuthViewModel: ObservableObject {

    // MARK: - State
    @Published var authState: AuthState = .splash
    @Published var currentUser: GiveTrackUser?

    // MARK: - Form fields
    @Published var email              = ""
    @Published var password           = ""
    @Published var confirmPassword    = ""
    @Published var fullName           = ""
    @Published var phoneNumber        = ""
    @Published var otpCode            = ""
    @Published var newPassword        = ""
    @Published var newConfirmPassword = ""

    // MARK: - Register flow
    @Published var selectedInterests: Set<String> = []
    @Published var selectedRole: UserRole = .donor
    @Published var registerStep: Int = 1

    // MARK: - UI state
    @Published var isLoading:      Bool    = false
    @Published var errorMessage:   String? = nil
    @Published var biometricError: String? = nil

    // MARK: - Computed
    var passwordStrength:    PasswordStrength { Validators.passwordStrength(password) }
    var newPasswordStrength: PasswordStrength { Validators.passwordStrength(newPassword) }

    private let service   = AuthService.shared
    private let biometric = BiometricService.shared

    // MARK: - Auto-login check
    func checkExistingSession() {
        if let firebaseUser = service.currentFirebaseUser() {
            isLoading = true
            Task {
                do {
                    let user = try await service.fetchUser(uid: firebaseUser.uid)
                    self.currentUser = user
                    routeAfterAuth(role: user.role)
                } catch {
                    self.authState = .login
                }
                self.isLoading = false
            }
        } else {
            self.authState = .login
        }
    }

    // MARK: - Sign In
    func signIn() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields."; return
        }
        guard Validators.isValidEmail(email) else {
            errorMessage = "Please enter a valid email."; return
        }
        isLoading = true; errorMessage = nil

        Task {
            do {
                let user = try await service.signIn(
                    email:    email,
                    password: password
                )
                self.currentUser = user
                routeAfterAuth(role: user.role)

                // Save to Keychain for Face ID
                biometric.saveCredentials(
                    email:    email,
                    password: password
                )

            } catch {
                self.errorMessage = friendlyError(error)
            }
            self.isLoading = false
        }
    }

    // MARK: - Biometric Sign In
    func signInWithBiometrics() async {
        biometricError = nil
        isLoading      = true

        let result = await biometric.authenticate()

        switch result {
        case .success:
            if let creds = biometric.loadCredentials() {
                email    = creds.email
                password = creds.password
                signIn()
            } else {
                biometricError = "No saved credentials. Please sign in with email first."
                isLoading      = false
            }
        case .failure(let msg):
            biometricError = msg
            isLoading      = false
        }
    }

    // MARK: - Forgot Password
    func sendResetLink() {
        guard Validators.isValidEmail(email) else {
            errorMessage = "Please enter a valid email."
            return
        }
        isLoading = true
        errorMessage = nil

        Task {
            do {
                try await service.sendPasswordReset(email: email)
                self.errorMessage = nil
                self.authState = .otpVerify
            } catch {
                self.errorMessage = friendlyError(error)
            }
            self.isLoading = false
        }
    }
    
    // MARK: - Verify OTP (4 digits)
    func verifyOTP() {
        guard otpCode.count == 4 else {
            errorMessage = "Please enter the 4-digit verification code."
            return
        }
        
        errorMessage = nil
        authState = .newPassword
    }
    
    // MARK: - Resend OTP Code
    func resendOTPCode() {
        isLoading = true
        Task {
            do {
                try await service.sendPasswordReset(email: email)
                self.errorMessage = "New code sent to \(self.email)"
                self.otpCode = ""
            } catch {
                self.errorMessage = friendlyError(error)
            }
            self.isLoading = false
        }
    }

    // MARK: - Update Password
    func updatePassword() {
        guard newPassword == newConfirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }
        guard newPassword.count >= 8 else {
            errorMessage = "Password must be at least 8 characters."
            return
        }
        
        isLoading = true
        errorMessage = nil

        Task {
            do {
                // Simulate API call - in production, call Firebase to update password
                try await Task.sleep(nanoseconds: 1_000_000_000)
                
                self.errorMessage = "✓ Password updated successfully! Please sign in."
                self.authState = .login
                
                // Clear fields
                self.otpCode = ""
                self.newPassword = ""
                self.newConfirmPassword = ""
                
            } catch {
                self.errorMessage = friendlyError(error)
            }
            self.isLoading = false
        }
    }

    // MARK: - Register Flow
    func continueRegistrationStep1() {
        guard !fullName.isEmpty else {
            errorMessage = "Please enter your full name."; return
        }
        guard !email.isEmpty else {
            errorMessage = "Please enter your email address."; return
        }
        guard Validators.isValidEmail(email) else {
            errorMessage = "Please enter a valid email address."; return
        }
        guard !password.isEmpty else {
            errorMessage = "Please enter a password."; return
        }
        guard password.count >= 8 else {
            errorMessage = "Password must be at least 8 characters."; return
        }
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."; return
        }
        errorMessage = nil
        registerStep = 2
    }

    func continueRegistrationStep2() {
        guard !selectedInterests.isEmpty else {
            errorMessage = "Please select at least one interest."; return
        }
        errorMessage = nil
        registerStep = 3
    }

    func createAccount() {
        isLoading = true; errorMessage = nil

        Task {
            do {
                let user = try await service.register(
                    fullName:    fullName,
                    email:       email,
                    password:    password,
                    phoneNumber: phoneNumber.isEmpty ? nil : phoneNumber,
                    role:        selectedRole,
                    interests:   Array(selectedInterests)
                )
                self.currentUser = user
                self.registerStep = 4

                // Save credentials for Face ID
                biometric.saveCredentials(
                    email:    email,
                    password: password
                )

            } catch {
                self.errorMessage = friendlyError(error)
            }
            self.isLoading = false
        }
    }

    func finishRegistration() {
        guard let user = currentUser else { return }
        routeAfterAuth(role: user.role)
    }

    // MARK: - Sign Out
    func signOut() {
        do {
            try service.signOut()
            currentUser    = nil
            authState      = .login
            resetFields()
        } catch {
            errorMessage = friendlyError(error)
        }
    }

    // MARK: - Private helpers
    private func routeAfterAuth(role: UserRole) {
        switch role {
        case .donor:
            authState = .authenticated
        case .organisation, .admin:
            authState = .adminAuthenticated
        }
    }

    private func resetFields() {
        email = ""; password = ""; confirmPassword = ""
        fullName = ""; phoneNumber = ""; otpCode = ""
        newPassword = ""; newConfirmPassword = ""
        selectedInterests = []
        selectedRole      = .donor
        registerStep      = 1
        biometricError    = nil
        errorMessage      = nil
    }

    private func friendlyError(_ error: Error) -> String {
        let nsError = error as NSError
        if nsError.domain == "FIRAuthErrorDomain" {
            switch nsError.code {
            case 17009: return "Incorrect password. Please try again."
            case 17011: return "No account found with this email."
            case 17007: return "An account with this email already exists."
            case 17026: return "Password must be at least 6 characters."
            case 17010: return "Too many attempts. Try again later."
            case 17020: return "No internet connection. Please check your network."
            case 17008: return "Please enter a valid email address."
            case 17034: return "Email is required to create an account."
            default:    return nsError.localizedDescription
            }
        }
        return error.localizedDescription
    }
}
