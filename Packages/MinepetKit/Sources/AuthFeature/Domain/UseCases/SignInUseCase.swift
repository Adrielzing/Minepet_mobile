public struct SignInUseCase: Sendable {
    private let repository: any AuthRepository

    public init(repository: any AuthRepository) {
        self.repository = repository
    }

    public func execute(using strategy: any SignInStrategy) async throws -> AuthSession {
        let idToken = try await strategy.idToken()
        return try await repository.createSession(provider: strategy.provider, idToken: idToken)
    }
}
