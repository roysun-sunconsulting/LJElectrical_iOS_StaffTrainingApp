import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var currentUser: User?
    @Published private(set) var courses: [Course] = []
    @Published private(set) var isLoadingCourses = false
    @Published var loginError: String?

    let progressStore = ProgressStore()

    private let authService: AuthServicing = MockAuthService()
    private let courseService: CourseServicing = MockCourseService()
    let quizService: QuizServicing = MockQuizService()

    var isAuthenticated: Bool { currentUser != nil }

    func login(email: String, password: String) async {
        loginError = nil
        do {
            let user = try await authService.login(email: email, password: password)
            progressStore.load(for: user)
            if courses.isEmpty {
                await loadCourses()
            }
            currentUser = user
        } catch {
            loginError = error.localizedDescription
        }
    }

    func logout() {
        currentUser = nil
    }

    func loadCourses() async {
        isLoadingCourses = true
        defer { isLoadingCourses = false }
        courses = (try? await courseService.fetchCourses()) ?? []
    }

    func teamProgress() -> [(user: User, completed: Int, total: Int)] {
        MockData.teammates.map { teammate in
            // Demo-only: derive a believable, stable completion count per teammate.
            let seed = abs(teammate.id.hashValue) % (courses.count + 1)
            return (teammate, seed, courses.count)
        }
    }
}
