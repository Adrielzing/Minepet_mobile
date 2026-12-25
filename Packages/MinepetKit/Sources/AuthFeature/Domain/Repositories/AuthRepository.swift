public protocol AuthRepository: Sendable {
    func createSession(provider: AuthProvider, idToken: String) async throws -> AuthSession
}
