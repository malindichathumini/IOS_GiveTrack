import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Nav bar
            HStack(spacing: 12) {
                Button { authVM.authState = .login } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("Forgot Password")
                    .font(.system(size: 20, weight: .bold))
            }
            .padding(.top, 16)

            Spacer().frame(height: 28)

            // Lock icon
            RoundedRectangle(cornerRadius: 20)
                .fill(AppTheme.primaryLight)
                .frame(width: 72, height: 72)
                .overlay(Text("🔒").font(.system(size: 34)))
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer().frame(height: 20)

            Text("Reset your password")
                .font(.system(size: 22, weight: .bold))
            Spacer().frame(height: 6)
            Text("Enter your email and we'll send you a link to reset your password.")
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(3)

            Spacer().frame(height: 24)

            // Email TextField with border
            VStack(alignment: .leading, spacing: 8) {
                Text("Email Address")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                
                TextField("Enter your email address", text: $authVM.email)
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
            }

            if let error = authVM.errorMessage {
                Text(error).font(.system(size: 13)).foregroundColor(.red).padding(.top, 6)
            }

            Spacer().frame(height: 16)

            VStack(spacing: 12) {
                // Send Reset Link button - Green background, White text, Black border
                Button(action: {
                    authVM.sendResetLink()
                }) {
                    HStack {
                        if authVM.isLoading {
                            ProgressView()
                                .tint(.white)
                        }
                        Text("Send Reset Link")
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
                
                // Back to Sign In button - White background, Green text, Green border
                Button(action: {
                    authVM.authState = .login
                }) {
                    Text("Back to Sign In")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.white)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(AppTheme.primary, lineWidth: 1)
                        )
                }
            }

            Spacer().frame(height: 16)

            // Hint banner
            HStack(alignment: .top, spacing: 10) {
                Text("💡")
                Text("Check your spam folder if you don't receive the email within a few minutes.")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "#7A5800"))
                    .lineSpacing(3)
            }
            .padding(14)
            .background(Color(hex: "#FFF8E1"))
            .cornerRadius(12)

            Spacer()
        }
        .padding(.horizontal, 24)
        .background(Color.white)
    }
}

#Preview {
    ForgotPasswordView().environmentObject(AuthViewModel())
}
