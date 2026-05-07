import SwiftUI
import FirebaseCore
import UserNotifications

@main
struct IOS_GiveTrackApp: App {

    @StateObject private var authVM = AuthViewModel()
    @StateObject private var appVM  = AppViewModel.shared

    init() {
        FirebaseApp.configure()
        
        // Request notification permission
        NotificationService.shared.requestPermission()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authVM)
                .environmentObject(appVM)
        }
    }
}
