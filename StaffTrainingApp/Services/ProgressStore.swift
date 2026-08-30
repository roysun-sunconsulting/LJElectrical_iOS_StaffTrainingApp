import Foundation
import Combine

/// Local persistence for progress, quiz attempts, certificates, and notification read-state.
///
/// This stands in for the combination of `PUT /progress`, `GET /users/{id}/progress`,
/// `GET /users/{id}/certificates`, and the Progress/Certificate/Notification tables from the
/// Technical Design Document's data model (Section 5). It persists to `UserDefaults` as JSON so
/// demo progress survives an app relaunch; a production build would replace the storage layer
/// with calls to the Backend API while keeping this same interface.
@MainActor
final class ProgressStore: ObservableObject {

    @Published private(set) var progressByCourse: [UUID: CourseProgress] = [:]
    @Published private(set) var attempts: [Attempt] = []
    @Published private(set) var certificates: [Certificate] = []
    @Published private(set) var notifications: [AppNotification] = []

    private var currentUserId: UUID?
    private let defaults = UserDefaults.standard

    private struct PersistedState: Codable {
        var progressByCourse: [UUID: CourseProgress]
        var attempts: [Attempt]
        var certificates: [Certificate]
        var notifications: [AppNotification]
    }

    /// Switch the active user (called on login) and load their persisted state, seeding
    /// notifications and a little realistic starting progress the first time a demo account is used.
    func load(for user: User) {
        currentUserId = user.id
        let key = storageKey(for: user.id)

        if let data = defaults.data(forKey: key),
           let state = try? JSONDecoder().decode(PersistedState.self, from: data) {
            progressByCourse = state.progressByCourse
            attempts = state.attempts
            certificates = state.certificates
            notifications = state.notifications
        } else {
            progressByCourse = [:]
            attempts = []
            certificates = []
            notifications = MockData.notifications(for: user.id)
            seedStartingProgress(for: user)
            persist()
        }
    }

    private func seedStartingProgress(for user: User) {
        // Give the demo staff account one course already in progress so the dashboard
        // and catalogue look realistic on first login.
        guard user.role == .staff, let heights = MockData.courses.first(where: { $0.title == "Working at Heights" }) else { return }
        let firstModuleId = heights.modules.first?.id
        progressByCourse[heights.id] = CourseProgress(
            id: UUID(),
            userId: user.id,
            courseId: heights.id,
            status: .inProgress,
            completedModuleIds: firstModuleId.map { [$0] } ?? [],
            updatedAt: Date(timeIntervalSinceNow: -60 * 60 * 20)
        )
    }

    // MARK: - Reads

    func progress(for courseId: UUID) -> CourseProgress? {
        progressByCourse[courseId]
    }

    func status(for course: Course) -> ProgressStatus {
        progressByCourse[course.id]?.status ?? .notStarted
    }

    func isModuleComplete(_ moduleId: UUID, in courseId: UUID) -> Bool {
        progressByCourse[courseId]?.completedModuleIds.contains(moduleId) ?? false
    }

    func certificate(for courseId: UUID) -> Certificate? {
        certificates.first { $0.courseId == courseId }
    }

    var unreadNotificationCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    // MARK: - Writes

    /// Mirrors `PUT /progress {moduleId, status}` from Sequence Diagram 2.
    func markModuleComplete(course: Course, module: CourseModule) {
        guard let userId = currentUserId else { return }
        var record = progressByCourse[course.id] ?? CourseProgress(
            id: UUID(), userId: userId, courseId: course.id, status: .inProgress, completedModuleIds: [], updatedAt: Date()
        )
        record.completedModuleIds.insert(module.id)
        record.status = record.completedModuleIds.count >= course.moduleCount ? .completed : .inProgress
        record.updatedAt = Date()
        progressByCourse[course.id] = record
        persist()
    }

    /// Mirrors `POST /quizzes/{id}/attempts` — records the attempt, updates progress, and
    /// (if the quiz passed and the course is now fully complete) issues a certificate, matching
    /// the "opt [quiz passed AND course complete]" fragment in Sequence Diagram 2.
    @discardableResult
    func recordAttempt(_ attempt: Attempt, course: Course, module: CourseModule) -> Certificate? {
        attempts.append(attempt)

        if attempt.passed {
            markModuleComplete(course: course, module: module)
        }

        var issued: Certificate?
        if attempt.passed,
           progressByCourse[course.id]?.status == .completed,
           certificate(for: course.id) == nil {
            let cert = Certificate(id: UUID(), userId: attempt.userId, courseId: course.id, courseTitle: course.title, issuedAt: Date())
            certificates.append(cert)
            notifications.insert(
                AppNotification(id: UUID(), userId: attempt.userId, kind: .certificate,
                                 title: "Certificate issued",
                                 message: "You earned a certificate for \"\(course.title)\".",
                                 sentAt: Date(), readAt: nil),
                at: 0
            )
            issued = cert
        }
        persist()
        return issued
    }

    func markNotificationRead(_ notification: AppNotification) {
        guard let idx = notifications.firstIndex(where: { $0.id == notification.id }), notifications[idx].readAt == nil else { return }
        notifications[idx].readAt = Date()
        persist()
    }

    // MARK: - Persistence

    private func storageKey(for userId: UUID) -> String {
        "com.ljelectrical.stafftraining.progress.\(userId.uuidString)"
    }

    private func persist() {
        guard let userId = currentUserId else { return }
        let state = PersistedState(progressByCourse: progressByCourse, attempts: attempts, certificates: certificates, notifications: notifications)
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: storageKey(for: userId))
    }
}
