import SwiftUI

/// Mirrors `POST /quizzes/{id}/attempts` and the resulting progress/certificate update from
/// Sequence Diagram 2 of the Technical Design Document.
struct QuizView: View {
    let course: Course
    let module: CourseModule
    let quiz: Quiz

    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var answers: [UUID: String] = [:]
    @State private var isSubmitting = false
    @State private var result: Attempt?
    @State private var issuedCertificate: Certificate?

    private var allAnswered: Bool {
        quiz.questions.allSatisfy { answers[$0.id] != nil }
    }

    var body: some View {
        ScrollView {
            if let result {
                QuizResultCard(quiz: quiz, attempt: result, certificate: issuedCertificate) {
                    dismiss()
                }
                .padding(16)
            } else {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Knowledge Check").font(.title3.bold())
                        Text("Pass mark: \(quiz.passThreshold)% · \(quiz.questions.count) question\(quiz.questions.count == 1 ? "" : "s")")
                            .font(.footnote).foregroundStyle(.secondary)
                    }

                    ForEach(Array(quiz.questions.enumerated()), id: \.element.id) { index, question in
                        QuestionCard(index: index + 1, question: question, selected: answers[question.id]) { option in
                            answers[question.id] = option
                        }
                    }

                    Button {
                        Task { await submit() }
                    } label: {
                        HStack {
                            if isSubmitting { ProgressView().tint(.white) }
                            Text(isSubmitting ? "Submitting…" : "Submit Answers").fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brandBlue)
                    .disabled(!allAnswered || isSubmitting)
                }
                .padding(16)
            }
        }
        .background(Theme.brandBackground)
        .navigationTitle(module.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(result != nil)
    }

    private func submit() async {
        guard let userId = appState.currentUser?.id else { return }
        isSubmitting = true
        defer { isSubmitting = false }
        guard let attempt = try? await appState.quizService.submitAttempt(
            quiz: quiz, answers: answers, userId: userId, courseId: course.id, moduleId: module.id
        ) else { return }
        issuedCertificate = progressStore.recordAttempt(attempt, course: course, module: module)
        result = attempt
    }
}

private struct QuestionCard: View {
    let index: Int
    let question: Question
    let selected: String?
    let onSelect: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(index). \(question.text)").font(.subheadline.weight(.medium))
            VStack(spacing: 8) {
                ForEach(question.options, id: \.self) { option in
                    Button { onSelect(option) } label: {
                        HStack {
                            Image(systemName: selected == option ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(selected == option ? Theme.brandBlue : .secondary)
                            Text(option).font(.subheadline).foregroundStyle(.primary)
                            Spacer()
                        }
                        .padding(10)
                        .background(selected == option ? Theme.brandBlue.opacity(0.1) : Color(.tertiarySystemFill))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct QuizResultCard: View {
    let quiz: Quiz
    let attempt: Attempt
    let certificate: Certificate?
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: attempt.passed ? "checkmark.seal.fill" : "xmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(attempt.passed ? .green : .red)

            Text(attempt.passed ? "Great work!" : "Not quite there")
                .font(.title2.bold())

            Text("\(attempt.score)%")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(attempt.passed ? .green : .red)

            Text(attempt.passed
                 ? "You passed this knowledge check (pass mark \(quiz.passThreshold)%)."
                 : "You needed \(quiz.passThreshold)% to pass. Review the material and try again.")
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)

            if let certificate {
                VStack(spacing: 6) {
                    Image(systemName: "rosette").font(.title)
                    Text("Certificate earned!").font(.subheadline.weight(.semibold))
                    Text(certificate.courseTitle).font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Theme.brandBlue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            Button(action: onDone) {
                Text("Done").fontWeight(.semibold).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.brandBlue)
        }
        .padding(.top, 24)
    }
}
