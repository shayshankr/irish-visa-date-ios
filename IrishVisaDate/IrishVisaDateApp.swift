import SwiftUI
import UserNotifications

@main
struct IrishVisaDateApp: App {
    @StateObject private var appState = AppState.shared

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}
