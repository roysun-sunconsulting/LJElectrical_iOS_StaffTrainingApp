import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView {
            NavigationStack { DashboardView() }
                .tabItem { Label("Home", systemImage: "house.fill") }

            NavigationStack { CourseCatalogueView() }
                .tabItem { Label("Courses", systemImage: "square.stack.3d.up.fill") }

            if appState.currentUser?.role == .manager || appState.currentUser?.role == .admin {
                NavigationStack { ManagerDashboardView() }
                    .tabItem { Label("Team", systemImage: "person.3.fill") }
            }

            NavigationStack { ProfileView() }
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
        }
        .tint(Theme.brandBlue)
    }
}
