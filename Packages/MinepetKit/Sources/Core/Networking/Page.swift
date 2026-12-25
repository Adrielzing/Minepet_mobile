public struct Page<Item: Decodable & Sendable>: Decodable, Sendable {
    public let items: [Item]
    /// Number of items across all pages.
    public let total: Int
}

extension Page: Equatable where Item: Equatable {}
