import Foundation

/// Mirrors POST /quizzes/{id}/attempts (Section 7.2 / Sequence Diagram 2 in the Technical
/// Design Document): scores the submitted answers server-side and returns the Attempt record.
protocol QuizServicing {
    func submitAttempt(quiz: Quiz, answers: [UUID: String], userId: UUID, courseId: UUID, moduleId: UUID) async throws -> Attempt
}

struct MockQuizService: QuizServicing {
    func submitAttempt(quiz: Quiz, answers: [UUID: String], userId: UUID, courseId: UUID, moduleId: UUID) async throws -> Attempt {
        try await Task.sleep(nanoseconds: 400_000_000)
        let correct = quiz.questions.filter { answers[$0.id] == $0.correctAnswer }.count
        let scorePercent = quiz.questions.isEmpty ? 0 : Int((Double(correct) / Double(quiz.questions.count) * 100).rounded())
        return Attempt(
            id: UUID(),
            userId: userId,
            quizId: quiz.id,
            courseId: courseId,
            moduleId: moduleId,
            score: scorePercent,
            passed: scorePercent >= quiz.passThreshold,
            submittedAt: Date()
        )
    }
}
