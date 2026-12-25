import Core

public struct RemoteAuthRepository: AuthRepository {
    private let client: any HTTPClient

    public init(client: any HTTPClient) {
        self.client = client
    }

    public func createSession(provider: AuthProvider, idToken: String) async throws -> AuthSession {
        let request = CreateSessionRequest(provider: provider.rawValue, idToken: idToken)
        let endpoint = try Endpoint(path: "auth/sessions", method: .post, json: request)
        return try await client.send(endpoint, as: SessionDTO.self).domain
    }
}
