import SwiftUI

/// Mirrors `GET /admin/reports/completion` (Section 7.2): a team-wide completion view for
/// Manager/Administrator roles, matching the Admin Web Portal's Reporting UI in the component
/// diagram of the Technical Design Document.
struct ManagerDashboardView: View {
    @EnvironmentObject private var appState: AppState

    private var rows: [(user: User, completed: Int, total: Int)] {
        appState.teamProgress()
    }

    private var teamAverage: Double {
        guard !rows.isEmpty else { return 0 }
        let totals = rows.map { $0.total == 0 ? 0 : Double($0.completed) / Double($0.total) }
        return totals.reduce(0, +) / Double(rows.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Team Completion").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                    Text("\(Int(teamAverage * 100))%").font(.system(size: 40, weight: .bold, design: .rounded))
                    ProgressBarView(value: teamAverage, color: Theme.brandBlue)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeaderView(title: "Field Services", subtitle: "\(rows.count) team members")
                    ForEach(rows, id: \.user.id) { row in
                        TeamMemberRow(user: row.user, completed: row.completed, total: row.total)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Label("Reporting Note", systemImage: "info.circle")
                        .font(.caption.weight(.semibold)).foregroundStyle(Theme.brandBlue)
                    Text("This view demonstrates the Admin Portal's reporting surface with sample team data. A production build reads this from the Reporting Service (Section 7.2 of the Technical Design Document).")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                .padding(12)
                .background(Theme.brandBlue.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(16)
        }
        .background(Theme.brandBackground)
        .navigationTitle("Team")
        .task { if appState.courses.isEmpty { await appState.loadCourses() } }
    }
}

private struct TeamMemberRow: View {
    let user: User
    let completed: Int
    let total: Int

    private var percent: Double { total == 0 ? 0 : Double(completed) / Double(total) }

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(initials: user.avatarInitials, color: user.role.color, diameter: 40)
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name).font(.subheadline.weight(.medium))
                ProgressBarView(value: percent, color: percent >= 1 ? .green : Theme.brandBlue, height: 6)
            }
            Text("\(completed)/\(total)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
