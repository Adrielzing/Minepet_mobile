import Core

public struct LocalPetRepository: PetRepository {
    private let store: JSONFileStore<[PetDTO]>

    public init(store: JSONFileStore<[PetDTO]>) {
        self.store = store
    }

    public func fetchAll() async throws -> [Pet] {
        try await store.load()?.map(\.domain) ?? []
    }

    public func add(_ pet: Pet) async throws {
        try await store.update(default: []) { $0.append(PetDTO(pet)) }
    }
}
