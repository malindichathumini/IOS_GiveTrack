import SwiftUI

struct SplashView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        ZStack {
            AppTheme.primary.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 90, height: 90)
                    .overlay(Text("💚").font(.system(size: 44)))

                Spacer().frame(height: 28)

                Text("GiveTrack")
                    .font(.system(size: 40, weight: .bold, design: .serif))
                    .foregroundColor(.white)

                Spacer().frame(height: 12)

                Text("Donate with purpose.\nSee your real-world impact.")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Spacer().frame(height: 32)

                HStack(spacing: 8) {
                    Capsule().fill(Color.white).frame(width: 24, height: 8)
                    Circle().fill(Color.white.opacity(0.4)).frame(width: 8)
                    Circle().fill(Color.white.opacity(0.4)).frame(width: 8)
                }

                Spacer()

                VStack(spacing: 14) {
                    Button {
                        authVM.authState = .register
                    } label: {
                        Text("Get Started")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.white)
                            .cornerRadius(14)
                    }

                    Button {
                        authVM.authState = .login
                    } label: {
                        HStack(spacing: 0) {
                            Text("Already have an account? ")
                                .foregroundColor(.white.opacity(0.8))
                            Text("Sign in")
                                .foregroundColor(.white)
                                .underline()
                        }
                        .font(.system(size: 14))
                    }
                }
                .padding(.bottom, 48)
            }
            .padding(.horizontal, 28)
        }
        // Auto-check if user already logged in
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                authVM.checkExistingSession()
            }
        }
    }
}

#Preview {
    SplashView().environmentObject(AuthViewModel())
}
