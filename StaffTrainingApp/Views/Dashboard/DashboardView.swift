import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var progressStore: ProgressStore
    @State private var showingNotifications = false

    private var user: User { appState.currentUser ?? MockData.staffUser }

    private var inProgressCourses: [Course] {
        appState.courses.filter { progressStore.status(for: $0) == .inProgress }
    }

    private var completedCount: Int {
        appState.courses.filter { progressStore.status(for: $0) == .completed }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                statsRow

                if !inProgressCourses.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderView(title: "Continue Training")
                        ForEach(inProgressCourses) { course in
                            NavigationLink(value: course) {
                                CourseCardView(course: course, status: progressStore.status(for: course),
                                               percent: progressStore.progress(for: course.id)?.percentComplete(totalModules: course.moduleCount) ?? 0)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeaderView(title: "Assigned Training", subtitle: "\(appState.courses.count) courses")
                    ForEach(appState.courses.filter { progressStore.status(for: $0) == .notStarted }) { course in
                        NavigationLink(value: course) {
                            CourseCardView(course: course, status: .notStarted, percent: 0)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.brandBackground)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Course.self) { CourseDetailView(course: $0) }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingNotifications = true
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell").font(.title3)
                        if progressStore.unreadNotificationCount > 0 {
                            Circle().fill(.red).frame(width: 8, height: 8).offset(x: 2, y: -2)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingNotifications) { NotificationsView() }
        .task {
            if appState.courses.isEmpty { await appState.loadCourses() }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            AvatarView(initials: user.avatarInitials, color: user.role.color, diameter: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting).font(.subheadline).foregroundStyle(.secondary)
                Text(user.name).font(.title3.bold())
            }
            Spacer()
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case ..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatTile(value: "\(completedCount)", label: "Completed", color: .green)
            StatTile(value: "\(inProgressCourses.count)", label: "In Progress", color: .orange)
            StatTile(value: "\(progressStore.certificates.count)", label: "Certificates", color: Theme.brandBlue)
        }
    }
}

private struct StatTile: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title2.bold()).foregroundStyle(color)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
