import Foundation

public protocol HTTPClient: Sendable {
    func send<Response: Decodable & Sendable>(
        _ endpoint: Endpoint,
        as type: Response.Type
    ) async throws -> Response
}

public enum HTTPError: Error, Equatable {
    case invalidResponse
    case api(status: Int, problem: ProblemDetails)
    case unexpectedStatus(Int)
}
