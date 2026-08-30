import Foundation

enum NotificationKind: String, Codable {
    case reminder
    case newContent
    case deadline
    case certificate

    var iconName: String {
        switch self {
        case .reminder: return "bell.fill"
        case .newContent: return "sparkles"
        case .deadline: return "clock.badge.exclamationmark.fill"
        case .certificate: return "rosette"
        }
    }
}

struct AppNotification: Identifiable, Codable {
    let id: UUID
    var userId: UUID
    var kind: NotificationKind
    var title: String
    var message: String
    var sentAt: Date
    var readAt: Date?

    var isRead: Bool { readAt != nil }
}
