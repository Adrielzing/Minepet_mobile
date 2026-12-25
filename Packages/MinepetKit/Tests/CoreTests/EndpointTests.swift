import Foundation
import Testing
@testable import Core

@Test func buildsRequestFromEndpoint() throws {
    let baseURL = try #require(URL(string: "https://example.com/v1"))
    let endpoint = Endpoint(
        path: "pets",
        method: .post,
        queryItems: [URLQueryItem(name: "page", value: "2")],
        headers: ["Accept": "application/json"]
    )

    let request = endpoint.urlRequest(baseURL: baseURL)

    #expect(request.url?.absoluteString == "https://example.com/v1/pets?page=2")
    #expect(request.httpMethod == "POST")
    #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
}

@Test func encodesBodyAsJSON() throws {
    let baseURL = try #require(URL(string: "https://example.com/v1"))
    let endpoint = try Endpoint(path: "pets", method: .post, json: ["name": "Rocky"])

    let request = endpoint.urlRequest(baseURL: baseURL)

    let body = try #require(request.httpBody)
    #expect(try JSONDecoder().decode([String: String].self, from: body) == ["name": "Rocky"])
    #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
}
