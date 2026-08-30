import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var progressStore: ProgressStore
    @State private var showingLogoutConfirmation = false

    private var user: User { appState.currentUser ?? MockData.staffUser }

    private var completedCourses: [Course] {
        appState.courses.filter { progressStore.status(for: $0) == .completed }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 10) {
                    AvatarView(initials: user.avatarInitials, color: user.role.color, diameter: 76)
                    Text(user.name).font(.title3.bold())
                    Text(user.email).font(.footnote).foregroundStyle(.secondary)
                    PillBadge(text: user.role.displayName, color: user.role.color, filled: true)
                    Text(user.team).font(.caption).foregroundStyle(.secondary)
                }
                .padding(.top, 12)

                HStack(spacing: 12) {
                    ProfileStat(value: "\(completedCourses.count)", label: "Completed")
                    ProfileStat(value: "\(progressStore.certificates.count)", label: "Certificates")
                    ProfileStat(value: "\(appState.courses.count)", label: "Assigned")
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeaderView(title: "Certificates")
                    if progressStore.certificates.isEmpty {
                        EmptyStateView(systemImage: "rosette", title: "No certificates yet",
                                       message: "Complete a course's knowledge check to earn your first certificate.")
                    } else {
                        ForEach(progressStore.certificates) { cert in
                            NavigationLink(value: cert) {
                                HStack {
                                    Image(systemName: "rosette").foregroundStyle(Theme.brandBlue)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(cert.courseTitle).font(.subheadline.weight(.medium)).foregroundStyle(.primary)
                                        Text(cert.issuedAt.formatted(date: .abbreviated, time: .omitted))
                                            .font(.caption2).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                                }
                                .padding(12)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Button(role: .destructive) {
                    showingLogoutConfirmation = true
                } label: {
                    Text("Sign Out").fontWeight(.semibold).frame(maxWidth: .infinity).padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .padding(.top, 8)
            }
            .padding(16)
        }
        .background(Theme.brandBackground)
        .navigationTitle("Profile")
        .navigationDestination(for: Certificate.self) { CertificateView(certificate: $0) }
        .confirmationDialog("Sign out of LJ Electrical Staff Training?", isPresented: $showingLogoutConfirmation, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive) { appState.logout() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

private struct ProfileStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title3.bold())
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
