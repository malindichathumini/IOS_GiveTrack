import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel

    // Face ID state
    @State private var biometricError: String? = nil
    @State private var showBiometricError      = false

    private let biometric = BiometricService.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // Header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Welcome back")
                            .font(.system(size: 28, weight: .bold, design: .serif))
                            .accessibilityLabel("Welcome back")
                            .accessibilityAddTraits(.isHeader)
                        Text("Sign in to see your impact")
                            .font(.system(size: 15))
                            .foregroundColor(.secondary)
                            .accessibilityLabel("Sign in to see your impact")
                    }
                    Spacer()
                    // Hand icon
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 28))
                        .foregroundColor(AppTheme.primary)
                        .frame(width: 44, height: 44)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .accessibilityLabel("Hand icon")
                }
                .padding(.top, 20)

                Spacer().frame(height: 28)

                // ── Face ID button (BLACK background, WHITE text) ──
                Button {
                    signInWithBiometrics()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: biometric.biometricIcon)
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                        Text(biometric.biometricLabel)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.black)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .accessibleButton(name: biometric.biometricLabel, hint: "Sign in using Face ID or Touch ID")

                if showBiometricError, let err = biometricError {
                    Text(err)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                        .padding(.top, 6)
                        .accessibilityLabel("Error: \(err)")
                }

                // Divider
                HStack {
                    Rectangle().fill(Color(.systemGray4)).frame(height: 1)
                    Text("OR")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    Rectangle().fill(Color(.systemGray4)).frame(height: 1)
                }
                .padding(.vertical, 20)

                // Fields with borders
                VStack(spacing: 16) {
                    // Email TextField with border
                    VStack(alignment: .leading, spacing: 8) {
                        Text("EMAIL ADDRESS")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        TextField("your.email@example.com", text: $authVM.email)
                            .font(.system(size: 16))
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                            .accessibilityLabel("Email Address")
                            .accessibilityHint("Enter your email address to sign in")
                    }
                    
                    // Password TextField with border
                    VStack(alignment: .leading, spacing: 8) {
                        Text("PASSWORD")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        SecureField("Your password", text: $authVM.password)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                            .accessibilityLabel("Password")
                            .accessibilityHint("Enter your password")
                    }
                }

                HStack {
                    Spacer()
                    Button("Forgot Password?") {
                        authVM.authState = .forgotPassword
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppTheme.primary)
                    .accessibleButton(name: "Forgot Password", hint: "Double tap to reset your password")
                }
                .padding(.top, 10)

                if let error = authVM.errorMessage {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                        .padding(.top, 8)
                        .accessibilityLabel("Error: \(error)")
                }

                Spacer().frame(height: 28)

                VStack(spacing: 12) {
                    // Sign In button - Green background, White text, Black border
                    Button(action: {
                        authVM.signIn()
                    }) {
                        HStack {
                            if authVM.isLoading {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text("Sign In")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(AppTheme.primary)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.black, lineWidth: 1)
                        )
                    }
                    .disabled(authVM.isLoading)
                    .accessibleButton(name: "Sign In", hint: "Double tap to sign in to your account")
                    
                    GTButton(title: "Create Account", style: .secondary) {
                        authVM.authState = .register
                    }
                    .accessibleButton(name: "Create Account", hint: "Double tap to create a new account")
                }

                Text("By continuing you agree to our Terms & Privacy Policy")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                    .accessibilityLabel("By continuing you agree to our Terms and Privacy Policy")
            }
            .padding(.horizontal, 28)
        }
        .background(Color.white)
        .onAppear {
            // 🎙️ VOICEOVER ANNOUNCEMENT - Login screen loaded
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                UIAccessibility.post(notification: .screenChanged, argument: "Login screen. Enter your email and password to sign in.")
            }
            // 🔊 SPEECH - Works without VoiceOver
            SimpleSpeech.say("Welcome to GiveTrack. Please enter your email and password to sign in.")
        }
    }

    // MARK: - Face ID sign in
    private func signInWithBiometrics() {
        biometricError    = nil
        showBiometricError = false

        Task {
            let result = await biometric.authenticate()
            await MainActor.run {
                switch result {
                case .success:
                    if let creds = biometric.loadCredentials() {
                        authVM.email    = creds.email
                        authVM.password = creds.password
                        authVM.signIn()
                    } else {
                        biometricError     = "No saved credentials. Please sign in with email first."
                        showBiometricError = true
                    }
                case .failure(let msg):
                    biometricError     = msg
                    showBiometricError = true
                }
            }
        }
    }
}

#Preview {
    LoginView().environmentObject(AuthViewModel())
}
