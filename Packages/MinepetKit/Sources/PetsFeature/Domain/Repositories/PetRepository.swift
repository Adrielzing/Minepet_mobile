public protocol PetRepository: Sendable {
    func fetchAll() async throws -> [Pet]
    func add(_ pet: Pet) async throws
}
