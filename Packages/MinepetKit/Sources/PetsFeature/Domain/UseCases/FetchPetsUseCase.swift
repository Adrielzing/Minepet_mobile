public struct FetchPetsUseCase: Sendable {
    private let repository: any PetRepository

    public init(repository: any PetRepository) {
        self.repository = repository
    }

    public func execute() async throws -> [Pet] {
        try await repository.fetchAll()
    }
}
