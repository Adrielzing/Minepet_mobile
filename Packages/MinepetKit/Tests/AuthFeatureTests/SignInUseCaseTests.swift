import Core
import Foundation
import Testing
@testable import AuthFeature

struct SignInUseCaseTests {
    private struct StubStrategy: SignInStrategy {
        let provider: AuthProvider
        let result: Result<String, StubError>

        func idToken() async throws -> String { try result.get() }
    }

    private enum StubError: Error {
        case cancelled
    }

    private actor StubHTTPClient: HTTPClient {
        private(set) var endpoints: [Endpoint] = []

        func send<Response: Decodable & Sendable>(
            _ endpoint: Endpoint,
            as type: Response.Type
        ) async throws -> Response {
            endpoints.append(endpoint)
            return try JSONDecoder().decode(type, from: Data(#"{"accessToken":"api-token"}"#.utf8))
        }
    }

    private let client = StubHTTPClient()

    private var signIn: SignInUseCase {
        SignInUseCase(repository: RemoteAuthRepository(client: client))
    }

    @Test(arguments: [(AuthProvider.google, "google"), (.apple, "apple")])
    func exchangesProviderTokenForSession(provider: AuthProvider, name: String) async throws {
        let session = try await signIn.execute(
            using: StubStrategy(provider: provider, result: .success("provider-token"))
        )

        #expect(session == AuthSession(accessToken: "api-token"))
        let endpoint = try #require(await client.endpoints.first)
        let body = try #require(endpoint.body)
        #expect(endpoint.path == "auth/sessions")
        #expect(endpoint.method == .post)
        #expect(try JSONDecoder().decode([String: String].self, from: body)
            == ["provider": name, "idToken": "provider-token"])
    }

    @Test func doesNotCallAPIWhenProviderFails() async {
        await #expect(throws: StubError.cancelled) {
            try await signIn.execute(using: StubStrategy(provider: .google, result: .failure(.cancelled)))
        }
        #expect(await client.endpoints.isEmpty)
    }
}
