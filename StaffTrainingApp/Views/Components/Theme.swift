import SwiftUI

enum Theme {
    static let brandNavy = Color(red: 0x1B / 255, green: 0x2A / 255, blue: 0x4A / 255)
    static let brandBlue = Color(red: 0x2E / 255, green: 0x5C / 255, blue: 0x8A / 255)
    static let brandBackground = Color(.systemGroupedBackground)
}

extension CourseCategory {
    var color: Color {
        switch self {
        case .safety: return .orange
        case .compliance: return Theme.brandBlue
        case .roleSpecific: return .purple
        }
    }
}

extension ProgressStatus {
    var color: Color {
        switch self {
        case .notStarted: return .secondary
        case .inProgress: return .orange
        case .completed: return .green
        }
    }
}

extension Role {
    var color: Color {
        switch self {
        case .staff: return Theme.brandBlue
        case .manager: return .purple
        case .admin: return Theme.brandNavy
        }
    }
}
