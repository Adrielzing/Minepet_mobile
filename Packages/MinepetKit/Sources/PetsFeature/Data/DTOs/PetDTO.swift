import Foundation

public struct PetDTO: Codable, Sendable {
    let id: UUID
    let name: String

    init(_ pet: Pet) {
        id = pet.id
        name = pet.name
    }

    var domain: Pet {
        Pet(id: id, name: name)
    }
}
