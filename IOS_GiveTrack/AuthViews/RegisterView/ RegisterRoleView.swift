import SwiftUI

struct RegisterRoleView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Button { authVM.registerStep = 2 } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("Almost Done!")
                    .font(.system(size: 20, weight: .bold))
            }
            .padding(.top, 16)

            StepIndicator(current: 3, total: 3).padding(.top, 14)

            Spacer().frame(height: 12)
            Text("Step 3 of 3 — Your Role")
                .font(.system(size: 15, weight: .bold))
            Text("How will you use GiveTrack?")
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
                .padding(.top, 2)

            Spacer().frame(height: 20)

            VStack(spacing: 12) {
                RoleOption(
                    emoji: "💝", title: "Donor",
                    subtitle: "Browse and donate to causes",
                    role: .donor, selected: authVM.selectedRole
                ) { authVM.selectedRole = .donor }

                RoleOption(
                    emoji: "🏢", title: "Organisation / NGO",
                    subtitle: "Create and manage campaigns",
                    role: .organisation, selected: authVM.selectedRole
                ) { authVM.selectedRole = .organisation }

                RoleOption(
                    emoji: "⚙️", title: "Admin",
                    subtitle: "Manage the platform",
                    role: .admin, selected: authVM.selectedRole
                ) { authVM.selectedRole = .admin }
            }

            // Note banner
            Text("You can change your role later in profile settings.")
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.top, 16)

            if let error = authVM.errorMessage {
                Text(error).font(.system(size: 13)).foregroundColor(.red).padding(.top, 8)
            }

            Spacer()

            GTButton(title: "Create My Account 🎉", isLoading: authVM.isLoading) {
                authVM.createAccount()
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
        .background(Color.white)
    }
}

private struct RoleOption: View {
    let emoji: String
    let title: String
    let subtitle: String
    let role: UserRole
    let selected: UserRole
    let action: () -> Void

    var isSelected: Bool { role == selected }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                // Emoji icon box
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .frame(width: 48, height: 48)
                    .overlay(Text(emoji).font(.system(size: 22)))

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()

                // Toggle indicator
                Circle()
                    .fill(isSelected ? AppTheme.primary : Color.clear)
                    .frame(width: 22, height: 22)
                    .overlay(
                        Circle()
                            .stroke(isSelected ? AppTheme.primary : Color(.systemGray4), lineWidth: 2)
                    )
            }
            .padding(14)
            .background(isSelected ? AppTheme.primaryLight : Color.white)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? AppTheme.primary : Color(.systemGray4), lineWidth: isSelected ? 2 : 1)
            )
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}
