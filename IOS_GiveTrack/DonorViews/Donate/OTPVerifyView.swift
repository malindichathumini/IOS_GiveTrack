import SwiftUI
import Combine

struct OTPVerifyView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var secondsLeft: Int = 272   // 4:32

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var countdownDisplay: String {
        let m = secondsLeft / 60
        let s = secondsLeft % 60
        return String(format: "%d:%02d", m, s)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Nav bar
            HStack(spacing: 12) {
                Button { authVM.authState = .forgotPassword } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("Verify Email")
                    .font(.system(size: 20, weight: .bold))
            }
            .padding(.top, 16)

            Spacer().frame(height: 32)

            // Mailbox icon
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "#FFFDE7"))
                .frame(width: 80, height: 80)
                .overlay(Text("📬").font(.system(size: 38)))
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer().frame(height: 20)

            VStack(spacing: 6) {
                Text("Check your email")
                    .font(.system(size: 22, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .center)
                Text("We sent a 4-digit code to")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                Text(authVM.email.isEmpty ? "your email" : authVM.email)
                    .font(.system(size: 14, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .center)
            }

            Spacer().frame(height: 32)

            // OTP Input with bordered boxes
            HStack(spacing: 12) {
                ForEach(0..<4, id: \.self) { index in
                    TextField("", text: Binding(
                        get: {
                            if index < authVM.otpCode.count {
                                let stringIndex = authVM.otpCode.index(authVM.otpCode.startIndex, offsetBy: index)
                                return String(authVM.otpCode[stringIndex])
                            }
                            return ""
                        },
                        set: { newValue in
                            var code = authVM.otpCode
                            if newValue.count == 1 && index < 4 {
                                if index < code.count {
                                    let stringIndex = code.index(code.startIndex, offsetBy: index)
                                    code.replaceSubrange(stringIndex...stringIndex, with: newValue)
                                } else {
                                    code.append(newValue)
                                }
                                authVM.otpCode = code
                            } else if newValue.isEmpty && index < code.count {
                                let stringIndex = code.index(code.startIndex, offsetBy: index)
                                code.remove(at: stringIndex)
                                authVM.otpCode = code
                            }
                        }
                    ))
                    .font(.system(size: 24, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .keyboardType(.numberPad)
                    .frame(width: 55, height: 65)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .onTapGesture {
                UIApplication.shared.sendAction(#selector(UIResponder.becomeFirstResponder), to: nil, from: nil, for: nil)
            }

            if let error = authVM.errorMessage {
                Text(error).font(.system(size: 13)).foregroundColor(.red)
                    .padding(.top, 8).frame(maxWidth: .infinity, alignment: .center)
            }

            Spacer().frame(height: 24)

            // Verify Code button - Green background, White text, Black border
            Button(action: {
                authVM.verifyOTP()
            }) {
                HStack {
                    if authVM.isLoading {
                        ProgressView()
                            .tint(.white)
                    }
                    Text("Verify Code")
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

            Spacer().frame(height: 14)

            // Resend
            HStack(spacing: 4) {
                Spacer()
                Text("Didn't receive it?")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
                Button {
                    secondsLeft = 272
                    authVM.otpCode = ""
                    authVM.sendResetLink()
                } label: {
                    Text("Resend code")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                }
                Spacer()
            }

            Spacer().frame(height: 12)

            // Countdown
            HStack {
                Spacer()

                HStack(spacing: 0) {
                    Text("Code expires in ")
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)

                    Text(countdownDisplay)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }

                Spacer()
            }
            .padding(.vertical, 10)
            .background(Color(.systemGray6))
            .cornerRadius(10)

            Spacer()
        }
        .padding(.horizontal, 24)
        .background(Color.white)
        .onReceive(timer) { _ in
            if secondsLeft > 0 { secondsLeft -= 1 }
        }
    }
}

#Preview {
    OTPVerifyView().environmentObject(AuthViewModel())
}
