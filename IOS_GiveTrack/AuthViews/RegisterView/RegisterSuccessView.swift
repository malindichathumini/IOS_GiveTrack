import SwiftUI

struct RegisterSuccessView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer().frame(height: 40)

                // Green checkmark
                ZStack {
                    Circle().fill(AppTheme.primary).frame(width: 90, height: 90)
                    Image(systemName: "checkmark")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                }

                Spacer().frame(height: 24)

                Text("Welcome, \(firstName)! 🌱")
                    .font(.system(size: 28, weight: .bold))
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 8)

                Text("Your account is ready.\nStart making a difference today.")
                    .font(.system(size: 15))
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Spacer().frame(height: 24)

                // Account summary card
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your account summary")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.primary)

                    HStack(spacing: 10) {
                        Text("👤")
                        Text(authVM.currentUser?.fullName ?? "")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    HStack(spacing: 10) {
                        Text("💝")
                        Text("Role: \(roleName)")
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    HStack(alignment: .top, spacing: 10) {
                        Text("💡")
                        Text("Interests: \(interestsList)")
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(AppTheme.primaryLight)
                .cornerRadius(14)

                Spacer().frame(height: 16)

                // What's next card
                VStack(alignment: .leading, spacing: 10) {
                    Text("What's next?")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.textSecondary)

                    ForEach(nextSteps, id: \.self) { step in
                        HStack(spacing: 8) {
                            Text("→").foregroundColor(AppTheme.textSecondary)
                            Text(step)
                                .font(.system(size: 13))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(.systemGray6))
                .cornerRadius(14)

                Spacer().frame(height: 32)

                GTButton(title: "Start Exploring Causes →") {
                    authVM.finishRegistration()
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.white)
    }

    private var firstName: String {
        authVM.currentUser?.fullName.components(separatedBy: " ").first ?? "there"
    }

    private var roleName: String {
        switch authVM.currentUser?.role {
        case .donor:        return "Donor"
        case .organisation: return "Organisation"
        case .admin:        return "Admin"
        case .none:         return ""
        }
    }

    private var interestsList: String {
        authVM.currentUser?.interests.joined(separator: ", ") ?? ""
    }

    private let nextSteps = [
        "Browse causes that match your interests",
        "Make your first donation",
        "Track your real-world impact"
    ]
}

#Preview { RegisterSuccessView().environmentObject(AuthViewModel()) }
