import SwiftUI

@main
struct StaffTrainingAppApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(appState.progressStore)
        }
    }
}
