import Observation

@MainActor
@Observable
public final class PetsViewModel {
    public enum State: Equatable {
        case loading
        case loaded([Pet])
        case failed
    }

    public private(set) var state: State = .loading
    public var isShowingAddError = false

    private let fetchPets: FetchPetsUseCase
    private let addPet: AddPetUseCase

    public init(fetchPets: FetchPetsUseCase, addPet: AddPetUseCase) {
        self.fetchPets = fetchPets
        self.addPet = addPet
    }

    public func load() async {
        do {
            state = .loaded(try await fetchPets.execute())
        } catch {
            state = .failed
        }
    }

    public func add(name: String) async {
        do {
            try await addPet.execute(name: name)
        } catch {
            isShowingAddError = true
            return
        }
        await load()
    }
}
