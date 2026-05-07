import SwiftUI

struct DonateFlowView: View {
    var cause: Cause? = Cause.samples[0]
    @StateObject private var vm = DonateViewModel()
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var appVM:  AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showCustomAmount    = false
    @State private var navigateToImpact    = false
    @State private var navigateToCertificate = false

    @State private var biometricError: String? = nil
    @State private var isAuthenticating        = false
    private let biometric = BiometricService.shared

    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if vm.donationSuccess {
                    DonationSuccessView(
                        cause:  cause,
                        amount: vm.finalAmount,
                        userName: authVM.currentUser?.fullName
                            .components(separatedBy: " ").first ?? "there",
                        onViewImpact:     { navigateToImpact = true },
                        onGetCertificate: { navigateToCertificate = true },
                        onBackHome:       { dismiss() }
                    )
                    .navigationDestination(isPresented: $navigateToImpact) {
                        ImpactVisualizerView()
                            .environmentObject(appVM)
                            .environmentObject(authVM)
                    }
                    .navigationDestination(isPresented: $navigateToCertificate) {
                        CertificateView()
                            .environmentObject(appVM)
                            .environmentObject(authVM)
                    }
                } else {
                    mainContent
                }
            }
        }
        .onAppear {
            vm.selectedCause = cause
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showCustomAmount) {
            CustomAmountView(
                customAmount: $vm.customAmount,
                cause: cause
            ) { val in
                vm.selectedAmount = val
                vm.isCustom       = true
            }
        }
    }

    private var mainContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: 40, height: 40)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }
                    .accessibleButton(name: "Back", hint: "Go back to previous screen")
                    Text("Make a Donation")
                        .font(.system(size: 20, weight: .bold))
                        .accessibleHeader(name: "Make a Donation")
                }
                .padding(.top, 16)
                .padding(.bottom, 20)

                if let cause {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: cause.bannerColor))
                            .frame(width: 52, height: 52)
                            .overlay(Text(cause.categoryEmoji).font(.system(size: 24)))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(cause.title)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            Text(cause.organisation)
                                .font(.system(size: 13))
                                .foregroundColor(AppTheme.textSecondary)
                            HStack(spacing: 6) {
                                Text(cause.status.rawValue)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(AppTheme.urgent)
                                Text("·")
                                Text("\(cause.hoursLeft)h left")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(AppTheme.urgent)
                            }
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(AppTheme.primaryLight)
                    .cornerRadius(14)
                    .padding(.bottom, 24)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(cause.title), \(cause.organisation)")
                }

                Text("Choose Amount")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .padding(.bottom, 12)
                    .accessibleHeader(name: "Choose Amount")

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(vm.options) { option in
                        if option.isCustom {
                            AmountCell(
                                option: option,
                                isSelected: vm.isCustom
                            ) { showCustomAmount = true }
                            .accessibilityLabel(option.isCustom ? "Custom amount" : "$\(Int(option.amount))")
                        } else {
                            AmountCell(
                                option: option,
                                isSelected: !vm.isCustom && vm.selectedAmount == option.amount
                            ) {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    vm.isCustom       = false
                                    vm.selectedAmount = option.amount
                                }
                                AccessibilityAnnouncer.announce("Selected $\(Int(option.amount))")
                            }
                            .accessibilityLabel("$\(Int(option.amount))")
                            .accessibilityHint(option.label)
                        }
                    }
                }

                if vm.isCustom && !vm.customAmount.isEmpty {
                    HStack {
                        Text("Custom: $\(vm.customAmount)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppTheme.primary)
                        Spacer()
                        Button("Change") { showCustomAmount = true }
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.primary)
                    }
                    .padding(12)
                    .background(AppTheme.primaryLight)
                    .cornerRadius(10)
                    .padding(.top, 10)
                }

                if vm.finalAmount > 0 {
                    HStack(alignment: .top, spacing: 10) {
                        Text("⭐")
                        Text(vm.impactMessage)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#7A5800"))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .background(Color(hex: "#FFF8E1"))
                    .cornerRadius(12)
                    .padding(.top, 16)
                }

                Spacer().frame(height: 24)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Dedication (optional)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppTheme.textPrimary)
                    TextField("In honor of someone special...", text: $vm.dedication)
                        .font(.system(size: 15))
                        .padding(14)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .accessibilityLabel("Dedication")
                        .accessibilityHint("Optional message for your donation")
                }

                HStack(spacing: 12) {
                    Button {
                        withAnimation { vm.isRecurring.toggle() }
                        AccessibilityAnnouncer.announce(vm.isRecurring ? "Monthly recurring enabled" : "One time donation")
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(vm.isRecurring ? AppTheme.primary : Color(.systemGray5))
                                .frame(width: 26, height: 26)
                            if vm.isRecurring {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .accessibilityLabel(vm.isRecurring ? "Monthly recurring enabled" : "One time donation")
                    .accessibilityHint("Double tap to change")
                    
                    Text("Set as monthly recurring donation")
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .padding(.top, 16)

                if let error = vm.errorMessage {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                        .padding(.top, 8)
                        .accessibilityLabel("Error: \(error)")
                }

                if let error = biometricError {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                        .padding(.top, 4)
                        .accessibilityLabel("Error: \(error)")
                }

                Spacer().frame(height: 24)

                Button {
                    confirmWithFaceID()
                } label: {
                    HStack(spacing: 8) {
                        if isAuthenticating || vm.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.9)
                            Text("Authenticating...")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        } else {
                            Image(systemName: biometric.biometricIcon)
                                .font(.system(size: 18))
                                .foregroundColor(.white)
                            Text("Confirm with \(biometric.biometricType == .none ? "Passcode" : biometric.biometricType == .faceID ? "Face ID" : "Touch ID") 🔒")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.black)
                    .cornerRadius(14)
                }
                .disabled(isAuthenticating || vm.isLoading)
                .accessibleButton(name: "Confirm Donation", hint: "Authenticate and complete your donation")

                Text("Your payment is secured with end-to-end encryption")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.white)
    }

    private func confirmWithFaceID() {
        guard vm.finalAmount >= 1 else {
            vm.errorMessage = "Minimum donation is $1."
            AccessibilityAnnouncer.announceError("Minimum donation is 1 dollar")
            return
        }
        biometricError   = nil
        isAuthenticating = true

        Task {
            if biometric.biometricType != .none {
                let result = await biometric.authenticate()
                await MainActor.run {
                    isAuthenticating = false
                    switch result {
                    case .success:
                        if let email = authVM.currentUser?.email,
                           let password = UserDefaults.standard.string(forKey: "lastPassword") {
                            biometric.saveCredentials(email: email, password: password)
                        }
                        vm.confirmDonation()
                        
                        // 🎙️ VOICEOVER ANNOUNCEMENT
                        AccessibilityAnnouncer.announceSuccess("Your donation of $\(Int(vm.finalAmount)) to \(cause?.title ?? "cause") was successful")
                        
                        // 🔊 SPEECH - Works without VoiceOver
                        SimpleSpeech.say("Thank you for your donation of \(Int(vm.finalAmount)) dollars. You are making a difference.")
                        
                        // 🔔 SEND DONATION SUCCESS NOTIFICATION
                        Task {
                            await NotificationService.shared.donationSuccessful(
                                amount: vm.finalAmount,
                                causeTitle: cause?.title ?? "Cause",
                                donationId: UUID().uuidString
                            )
                        }

                        if let cause {
                            LiveActivityManager.shared.startActivity(
                                causeTitle:   cause.title,
                                causeEmoji:   cause.categoryEmoji,
                                raisedAmount: cause.raisedAmount + vm.finalAmount,
                                goalAmount:   cause.goalAmount,
                                hoursLeft:    cause.hoursLeft
                            )
                        }

                    case .failure(let msg):
                        biometricError = msg
                        AccessibilityAnnouncer.announceError(msg)
                    }
                }
            } else {
                await MainActor.run {
                    isAuthenticating = false
                    vm.confirmDonation()
                    
                    // 🎙️ VOICEOVER ANNOUNCEMENT
                    AccessibilityAnnouncer.announceSuccess("Your donation of $\(Int(vm.finalAmount)) to \(cause?.title ?? "cause") was successful")
                    
                    // 🔊 SPEECH - Works without VoiceOver
                    SimpleSpeech.say("Thank you for your donation of \(Int(vm.finalAmount)) dollars. You are making a difference.")
                    
                    // 🔔 SEND DONATION SUCCESS NOTIFICATION
                    Task {
                        await NotificationService.shared.donationSuccessful(
                            amount: vm.finalAmount,
                            causeTitle: cause?.title ?? "Cause",
                            donationId: UUID().uuidString
                        )
                    }
                }
            }
        }
    }
}

private struct AmountCell: View {
    let option: DonationOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(option.isCustom ? "Other" : "$\(Int(option.amount))")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
                Text(option.label)
                    .font(.system(size: 11))
                    .foregroundColor(isSelected ? .white.opacity(0.85) : AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(isSelected ? AppTheme.primary : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? AppTheme.primary : Color.clear, lineWidth: 2)
            )
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
        .accessibleButton(name: option.isCustom ? "Custom amount" : "$\(Int(option.amount))", hint: option.label)
    }
}

#Preview {
    DonateFlowView(cause: Cause.samples[0])
        .environmentObject(AuthViewModel())
        .environmentObject(AppViewModel.shared)
}
