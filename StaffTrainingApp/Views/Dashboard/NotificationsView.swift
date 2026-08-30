import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if progressStore.notifications.isEmpty {
                    EmptyStateView(systemImage: "bell.slash", title: "No notifications",
                                   message: "You're all caught up.")
                } else {
                    List {
                        ForEach(progressStore.notifications) { notification in
                            Button {
                                progressStore.markNotificationRead(notification)
                            } label: {
                                NotificationRow(notification: notification)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct NotificationRow: View {
    let notification: AppNotification

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(notification.isRead ? Color(.tertiarySystemFill) : Theme.brandBlue.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: notification.kind.iconName)
                    .foregroundStyle(notification.isRead ? .secondary : Theme.brandBlue)
                    .font(.footnote)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(notification.title).font(.subheadline.weight(notification.isRead ? .regular : .semibold))
                Text(notification.message).font(.caption).foregroundStyle(.secondary)
                Text(notification.sentAt.formatted(.relative(presentation: .named)))
                    .font(.caption2).foregroundStyle(.tertiary)
            }
            Spacer()
            if !notification.isRead {
                Circle().fill(.red).frame(width: 7, height: 7)
            }
        }
        .padding(.vertical, 4)
    }
}
