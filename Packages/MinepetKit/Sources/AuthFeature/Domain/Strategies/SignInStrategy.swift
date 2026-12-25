/// One way of signing in. Each provider has its own implementation.
public protocol SignInStrategy: Sendable {
    var provider: AuthProvider { get }

    /// Presents the provider's sign-in and returns the ID token it issues.
    @MainActor func idToken() async throws -> String
}
