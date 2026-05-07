import SwiftUI

struct RegisterInterestsView: View {
    @EnvironmentObject var authVM: AuthViewModel

    let interests: [(name: String, emoji: String)] = [
        ("Clean Water", "💧"),
        ("Environment", "🌳"),
        ("Education", "📚"),
        ("Healthcare", "🏥"),
        ("Hunger Relief", "🍱"),
        ("Community", "🏡")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Nav
            HStack(spacing: 12) {
                Button { authVM.registerStep = 1 } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("Your Interests")
                    .font(.system(size: 20, weight: .bold))
            }
            .padding(.top, 16)

            StepIndicator(current: 2, total: 3).padding(.top, 14)

            Spacer().frame(height: 12)
            Text("Step 2 of 3 — Causes You Care About")
                .font(.system(size: 15, weight: .bold))
            Text("Select all that apply. This helps us recommend causes.")
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
                .padding(.top, 2)
                .lineSpacing(2)

            Spacer().frame(height: 20)

            let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(interests, id: \.name) { item in
                    InterestChip(
                        title: item.name,
                        emoji: item.emoji,
                        isSelected: authVM.selectedInterests.contains(item.name)
                    ) {
                        if authVM.selectedInterests.contains(item.name) {
                            authVM.selectedInterests.remove(item.name)
                        } else {
                            authVM.selectedInterests.insert(item.name)
                        }
                    }
                }
            }

            // Selection feedback
            if !authVM.selectedInterests.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppTheme.primary)
                    Text("\(authVM.selectedInterests.count) interest\(authVM.selectedInterests.count > 1 ? "s" : "") selected — great choice\(authVM.selectedInterests.count > 1 ? "s" : "")!")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppTheme.primary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.primaryLight)
                .cornerRadius(10)
                .padding(.top, 12)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            if let error = authVM.errorMessage {
                Text(error).font(.system(size: 13)).foregroundColor(.red).padding(.top, 6)
            }

            Spacer()

            GTButton(title: "Continue →") {
                authVM.continueRegistrationStep2()
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
        .background(Color.white)
        .animation(.easeInOut(duration: 0.2), value: authVM.selectedInterests.count)
    }
}

private struct InterestChip: View {
    let title: String
    let emoji: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(emoji).font(.system(size: 28))
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isSelected ? AppTheme.primary : AppTheme.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 96)
            .background(isSelected ? AppTheme.primaryLight : Color(.systemGray6))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? AppTheme.primary : Color.clear, lineWidth: 2)
            )
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}
