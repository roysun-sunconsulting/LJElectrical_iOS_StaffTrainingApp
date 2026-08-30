import Foundation

enum AuthError: LocalizedError {
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Incorrect email or password. Please try again."
        }
    }
}

/// Mirrors POST /auth/login from the Backend API design (Section 7.2 of the Technical Design
/// Document). Swap `MockAuthService` for a URLSession-backed implementation of this protocol
/// once the real backend exists — no other code needs to change.
protocol AuthServicing {
    func login(email: String, password: String) async throws -> User
}

struct MockAuthService: AuthServicing {
    /// Demo accounts. Password is the same for all three, kept simple for a client walkthrough.
    static let demoPassword = "password123"

    func login(email: String, password: String) async throws -> User {
        try await Task.sleep(nanoseconds: 500_000_000) // simulate network latency
        guard password == Self.demoPassword,
              let user = MockData.allUsers.first(where: { $0.email.lowercased() == email.lowercased() }) else {
            throw AuthError.invalidCredentials
        }
        return user
    }
}
