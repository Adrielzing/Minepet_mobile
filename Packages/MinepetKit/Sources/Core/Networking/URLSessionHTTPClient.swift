import Foundation

public struct URLSessionHTTPClient: HTTPClient {
    private let baseURL: URL
    private let session: URLSession
    private let accessToken: @Sendable () async -> String?

    public init(
        baseURL: URL,
        session: URLSession = .shared,
        accessToken: @escaping @Sendable () async -> String? = { nil }
    ) {
        self.baseURL = baseURL
        self.session = session
        self.accessToken = accessToken
    }

    public func send<Response: Decodable & Sendable>(
        _ endpoint: Endpoint,
        as type: Response.Type
    ) async throws -> Response {
        var request = endpoint.urlRequest(baseURL: baseURL)
        if let token = await accessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HTTPError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            let status = httpResponse.statusCode
            if let problem = try? JSONDecoder().decode(ProblemDetails.self, from: data) {
                throw HTTPError.api(status: status, problem: problem)
            }
            throw HTTPError.unexpectedStatus(status)
        }
        return try JSONDecoder.api.decode(type, from: data)
    }
}
