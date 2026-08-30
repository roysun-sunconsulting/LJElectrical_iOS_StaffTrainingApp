import Foundation

enum ModuleType: String, Codable, Hashable {
    case video
    case pdf
    case text

    var iconName: String {
        switch self {
        case .video: return "play.rectangle.fill"
        case .pdf: return "doc.richtext.fill"
        case .text: return "text.book.closed.fill"
        }
    }

    var label: String {
        switch self {
        case .video: return "Video"
        case .pdf: return "Document"
        case .text: return "Reading"
        }
    }
}

struct ContentAsset: Identifiable, Codable, Hashable {
    let id: UUID
    var body: String
    var durationSeconds: Int?
}

struct CourseModule: Identifiable, Codable, Hashable {
    let id: UUID
    var courseId: UUID
    var title: String
    var order: Int
    var type: ModuleType
    var content: ContentAsset
    var quiz: Quiz?
}

enum CourseCategory: String, Codable, CaseIterable, Hashable {
    case safety = "Safety"
    case compliance = "Compliance"
    case roleSpecific = "Role-Specific"

    var tint: String {
        switch self {
        case .safety: return "orange"
        case .compliance: return "blue"
        case .roleSpecific: return "purple"
        }
    }
}

struct Course: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var summary: String
    var category: CourseCategory
    var isPublished: Bool
    var estimatedMinutes: Int
    var modules: [CourseModule]

    var moduleCount: Int { modules.count }
}
