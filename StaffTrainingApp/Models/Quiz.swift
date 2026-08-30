import Foundation

enum QuestionType: String, Codable, Hashable {
    case mcq
    case trueFalse
}

struct Question: Identifiable, Codable, Hashable {
    let id: UUID
    var text: String
    var type: QuestionType
    var options: [String]
    var correctAnswer: String
}

struct Quiz: Identifiable, Codable, Hashable {
    let id: UUID
    var passThreshold: Int // percentage, e.g. 80
    var questions: [Question]
}

struct Attempt: Identifiable, Codable, Hashable {
    let id: UUID
    var userId: UUID
    var quizId: UUID
    var courseId: UUID
    var moduleId: UUID
    var score: Int
    var passed: Bool
    var submittedAt: Date
}
