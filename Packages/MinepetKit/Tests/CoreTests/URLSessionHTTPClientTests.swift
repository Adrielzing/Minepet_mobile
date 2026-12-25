import Foundation
import Testing
@testable import Core

struct URLSessionHTTPClientTests {
    private struct Item: Decodable, Equatable, Sendable {
        let name: String
    }

    private func send(status: Int, body: String, accessToken: String? = nil) async throws -> Item {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [EchoURLProtocol.self]
        let client = URLSessionHTTPClient(
            baseURL: try #require(URL(string: "https://example.com")),
            session: URLSession(configuration: configuration),
            accessToken: { accessToken }
        )
        let endpoint = Endpoint(
            path: "items",
            headers: [EchoURLProtocol.statusHeader: "\(status)", EchoURLProtocol.bodyHeader: body]
        )
        return try await client.send(endpoint, as: Item.self)
    }

    @Test func returnsBodyDirectlyOnSuccess() async throws {
        let item = try await send(status: 200, body: #"{"name":"Rocky"}"#)
        #expect(item == Item(name: "Rocky"))
    }

    @Test func sendsAccessTokenAsBearer() async throws {
        let body = #"{"name":"\#(EchoURLProtocol.authorizationPlaceholder)"}"#
        let item = try await send(status: 200, body: body, accessToken: "abc")
        #expect(item == Item(name: "Bearer abc"))
    }

    @Test func omitsAuthorizationWithoutAccessToken() async throws {
        let body = #"{"name":"\#(EchoURLProtocol.authorizationPlaceholder)"}"#
        let item = try await send(status: 200, body: body)
        #expect(item == Item(name: "none"))
    }

    @Test func throwsErrorCodesSentByTheAPI() async {
        let problem = ProblemDetails(
            title: "Invalid data",
            code: "validation_failed",
            detail: nil,
            errors: ["name": ["required"]]
        )
        await #expect(throws: HTTPError.api(status: 400, problem: problem)) {
            try await send(
                status: 400,
                body: #"{"title":"Invalid data","status":400,"code":"validation_failed","errors":{"name":["required"]}}"#
            )
        }
    }

    @Test func throwsProblemWithoutCodes() async {
        let problem = ProblemDetails(title: "Not Found", code: nil, detail: "Pet does not exist", errors: nil)
        await #expect(throws: HTTPError.api(status: 404, problem: problem)) {
            try await send(status: 404, body: #"{"title":"Not Found","status":404,"detail":"Pet does not exist"}"#)
        }
    }

    @Test func throwsStatusWhenErrorBodyIsNotAProblem() async {
        await #expect(throws: HTTPError.unexpectedStatus(502)) {
            try await send(status: 502, body: "<html>Bad Gateway</html>")
        }
    }
}

/// Answers each request with the status and body carried in its own headers,
/// replacing the placeholder with the `Authorization` header it received.
private final class EchoURLProtocol: URLProtocol {
    static let statusHeader = "X-Stub-Status"
    static let bodyHeader = "X-Stub-Body"
    static let authorizationPlaceholder = "<authorization>"

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard
            let url = request.url,
            let status = request.value(forHTTPHeaderField: Self.statusHeader).flatMap(Int.init),
            let body = request.value(forHTTPHeaderField: Self.bodyHeader),
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)
        else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        let authorization = request.value(forHTTPHeaderField: "Authorization") ?? "none"
        let reply = body.replacingOccurrences(of: Self.authorizationPlaceholder, with: authorization)
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(reply.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
