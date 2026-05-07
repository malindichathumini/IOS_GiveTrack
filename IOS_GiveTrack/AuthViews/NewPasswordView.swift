import SwiftUI

struct NewPasswordView: View {
    @EnvironmentObject var authVM: AuthViewModel

    private var hasMinLength: Bool { authVM.newPassword.count >= 8 }
    private var hasNumbers: Bool { authVM.newPassword.range(of: "[0-9]", options: .regularExpression) != nil }
    private var hasSpecial: Bool { authVM.newPassword.range(of: "[^A-Za-z0-9]", options: .regularExpression) != nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Nav
                HStack(spacing: 12) {
                    Button { authVM.authState = .otpVerify } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppTheme.primary)
                            .frame(width: 40, height: 40)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }
                    Text("New Password")
                        .font(.system(size: 20, weight: .bold))
                }
                .padding(.top, 16)

                Spacer().frame(height: 8)
                Text("Create a strong new password for your account.")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(3)
                    .padding(.top, 8)

                Spacer().frame(height: 24)

                // Password Fields with borders
                VStack(spacing: 16) {
                    // New Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("New Password")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        SecureField("*********", text: $authVM.newPassword)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }
                    
                    // Confirm Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirm Password")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        SecureField("*********", text: $authVM.newConfirmPassword)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }
                }

                // Strength box
                if !authVM.newPassword.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password strength — \(authVM.newPasswordStrength.label.components(separatedBy: " — ").first ?? "")")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(strengthColor(authVM.newPasswordStrength))

                        HStack(spacing: 6) {
                            ForEach(0..<4) { i in
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(i < authVM.newPasswordStrength.filledBars
                                          ? strengthColor(authVM.newPasswordStrength)
                                          : Color(.systemGray4))
                                    .frame(height: 5)
                            }
                        }

                        Text("Add symbols for stronger password")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .padding(14)
                    .background(AppTheme.primaryLight)
                    .cornerRadius(12)
                    .padding(.top, 16)
                }

                // Requirements
                Spacer().frame(height: 16)
                Text("Requirements:")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)

                VStack(alignment: .leading, spacing: 8) {
                    RequirementRow(text: "At least 8 characters", met: hasMinLength)
                    RequirementRow(text: "Contains numbers", met: hasNumbers)
                    RequirementRow(text: "Contains special characters", met: hasSpecial)
                }
                .padding(.top, 8)

                if let error = authVM.errorMessage {
                    Text(error).font(.system(size: 13)).foregroundColor(.red).padding(.top, 8)
                }

                Spacer().frame(height: 28)

                // Update Password button - Green background, White text, Black border
                Button(action: {
                    authVM.updatePassword()
                }) {
                    HStack {
                        if authVM.isLoading {
                            ProgressView()
                                .tint(.white)
                        }
                        Text("Update Password")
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
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.white)
    }

    private func strengthColor(_ s: PasswordStrength) -> Color {
        switch s {
        case .weak:   return .red
        case .fair:   return .orange
        case .good:   return AppTheme.primary
        case .strong: return AppTheme.primary
        }
    }
}

private struct RequirementRow: View {
    let text: String
    let met: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: met ? "checkmark" : "circle")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(met ? AppTheme.primary : Color(.systemGray4))
            Text(text)
                .font(.system(size: 13))
                .foregroundColor(met ? AppTheme.primary : AppTheme.textSecondary)
        }
    }
}

#Preview {
    NewPasswordView().environmentObject(AuthViewModel())
}
