import Foundation

/// Mirrors GET /courses and GET /courses/{id} (Section 7.2). A future networked implementation
/// would fetch from the Backend API and decode the same `Course` model.
protocol CourseServicing {
    func fetchCourses() async throws -> [Course]
}

struct MockCourseService: CourseServicing {
    func fetchCourses() async throws -> [Course] {
        try await Task.sleep(nanoseconds: 300_000_000)
        return MockData.courses
    }
}
