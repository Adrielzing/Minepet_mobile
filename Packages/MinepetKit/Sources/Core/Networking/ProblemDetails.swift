/// Error body the API returns: RFC 9457 plus a `code` member.
/// Successful responses return their data directly, without a wrapper.
public struct ProblemDetails: Decodable, Equatable, Sendable {
    /// Summary for developers and logs, never shown to the user.
    public let title: String
    /// Stable identifier the app translates into a localized message.
    public let code: String?
    /// Explanation for developers and logs, never shown to the user.
    public let detail: String?
    /// Validation error codes keyed by field name.
    public let errors: [String: [String]]?
}
