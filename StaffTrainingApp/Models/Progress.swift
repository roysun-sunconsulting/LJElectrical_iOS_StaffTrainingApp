import Foundation

enum ProgressStatus: String, Codable {
    case notStarted
    case inProgress
    case completed

    var label: String {
        switch self {
        case .notStarted: return "Not Started"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        }
    }
}

struct CourseProgress: Identifiable, Codable {
    let id: UUID
    var userId: UUID
    var courseId: UUID
    var status: ProgressStatus
    var completedModuleIds: Set<UUID>
    var updatedAt: Date

    func percentComplete(totalModules: Int) -> Double {
        guard totalModules > 0 else { return 0 }
        return Double(completedModuleIds.count) / Double(totalModules)
    }
}

struct Certificate: Identifiable, Codable, Hashable {
    let id: UUID
    var userId: UUID
    var courseId: UUID
    var courseTitle: String
    var issuedAt: Date
}
