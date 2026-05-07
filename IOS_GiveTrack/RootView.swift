import SwiftUI

struct RootView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var notifManager = RealTimeNotificationManager.shared
    
    @State private var navigateToNotificationCenter = false

    var body: some View {
        ZStack {
            switch authVM.authState {
            case .splash:
                SplashView()
            case .login:
                LoginView()
            case .register:
                registerStep
            case .forgotPassword:
                ForgotPasswordView()
            case .otpVerify:
                OTPVerifyView()
            case .newPassword:
                NewPasswordView()
            case .authenticated:
                MainTabView()
            case .adminAuthenticated:
                AdminMainTabView()
            }
            
            // Real-Time Notification Banner Overlay - HIGH ZINDEX to appear on top
            if notifManager.showBanner, let notification = notifManager.currentBanner {
                VStack {
                    InAppNotificationBanner(
                        notification: notification,
                        onTap: {
                            navigateToNotificationCenter = true
                            notifManager.showBanner = false
                        },
                        onDismiss: {
                            withAnimation {
                                notifManager.showBanner = false
                            }
                        }
                    )
                    Spacer()
                }
                .padding(.top, 50)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(999)
            }
        }
        .onAppear {
            if authVM.authState == .authenticated || authVM.authState == .adminAuthenticated {
                notifManager.startListening()
            }
            
            // Request notification permission
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
                if granted {
                    print("✅ Notification permission granted")
                } else {
                    print("❌ Notification permission denied: \(error?.localizedDescription ?? "unknown")")
                }
            }
            
            // 🎙️ VOICEOVER ANNOUNCEMENT - Screen loaded
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                UIAccessibility.post(notification: .screenChanged, argument: "GiveTrack app loaded")
            }
        }
        .fullScreenCover(isPresented: $navigateToNotificationCenter) {
            NotificationCenterView()
        }
    }

    @ViewBuilder
    private var registerStep: some View {
        switch authVM.registerStep {
        case 1:  RegisterBasicInfoView()
        case 2:  RegisterInterestsView()
        case 3:  RegisterRoleView()
        default: RegisterSuccessView()
        }
    }
}
