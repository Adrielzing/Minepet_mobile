import Core
import Foundation
import Testing
@testable import PetsFeature

@MainActor
struct PetsFeatureTests {
    private let fileURL = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString)/pets.json")

    private func makeRepository() -> LocalPetRepository {
        LocalPetRepository(store: JSONFileStore(fileURL: fileURL))
    }

    private func makeViewModel() -> PetsViewModel {
        let repository = makeRepository()
        return PetsViewModel(
            fetchPets: FetchPetsUseCase(repository: repository),
            addPet: AddPetUseCase(repository: repository)
        )
    }

    @Test func startsEmpty() async {
        let viewModel = makeViewModel()
        await viewModel.load()
        #expect(viewModel.state == .loaded([]))
    }

    @Test func persistsAddedPetWithTrimmedName() async throws {
        await makeViewModel().add(name: "  Rocky ")
        let pets = try await makeRepository().fetchAll()
        #expect(pets.map(\.name) == ["Rocky"])
    }

    @Test func rejectsEmptyName() async throws {
        let viewModel = makeViewModel()
        await viewModel.add(name: "   ")
        #expect(viewModel.isShowingAddError)
        #expect(try await makeRepository().fetchAll().isEmpty)
    }
}
