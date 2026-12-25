struct CreateSessionRequest: Encodable {
    let provider: String
    let idToken: String
}

struct SessionDTO: Decodable, Sendable {
    let accessToken: String

    var domain: AuthSession {
        AuthSession(accessToken: accessToken)
    }
}
