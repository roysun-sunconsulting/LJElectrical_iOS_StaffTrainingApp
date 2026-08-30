import Foundation

enum Role: String, Codable, CaseIterable {
    case staff
    case manager
    case admin

    var displayName: String {
        switch self {
        case .staff: return "Staff"
        case .manager: return "Manager"
        case .admin: return "Administrator"
        }
    }
}

struct User: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var email: String
    var role: Role
    var avatarInitials: String
    var team: String
    var createdAt: Date

    static func == (lhs: User, rhs: User) -> Bool {
        lhs.id == rhs.id
    }
}
