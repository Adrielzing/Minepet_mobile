import Core
import Foundation
import PetsFeature

@MainActor
public struct AppContainer {
    private let petRepository: any PetRepository

    public init(petRepository: any PetRepository) {
        self.petRepository = petRepository
    }

    public static func live() -> AppContainer {
        let fileURL = URL.applicationSupportDirectory.appending(path: "Minepet/pets.json")
        return AppContainer(
            petRepository: LocalPetRepository(store: JSONFileStore(fileURL: fileURL))
        )
    }

    func makePetsViewModel() -> PetsViewModel {
        PetsViewModel(
            fetchPets: FetchPetsUseCase(repository: petRepository),
            addPet: AddPetUseCase(repository: petRepository)
        )
    }
}
