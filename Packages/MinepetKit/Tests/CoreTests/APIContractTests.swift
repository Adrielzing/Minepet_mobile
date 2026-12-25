import Foundation
import Testing
@testable import Core

struct APIContractTests {
    private let date = Date(timeIntervalSince1970: 1_798_212_600)

    @Test func sendsDatesAsISO8601InUTC() throws {
        let endpoint = try Endpoint(path: "visits", method: .post, json: ["date": date])
        let body = try #require(endpoint.body)
        #expect(try JSONDecoder().decode([String: String].self, from: body) == ["date": "2026-12-25T15:30:00Z"])
    }

    @Test func readsPagesWithISO8601Dates() throws {
        let json = Data(#"{"items":["2026-12-25T15:30:00Z"],"total":120}"#.utf8)
        let page = try JSONDecoder.api.decode(Page<Date>.self, from: json)
        #expect(page == Page(items: [date], total: 120))
    }
}
