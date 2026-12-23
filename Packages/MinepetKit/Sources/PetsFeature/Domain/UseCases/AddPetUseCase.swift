import Foundation

public enum AddPetError: Error, Equatable {
    case emptyName
}

public struct AddPetUseCase: Sendable {
    private let repository: any PetRepository

    public init(repository: any PetRepository) {
        self.repository = repository
    }

    public func execute(name: String) async throws {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw AddPetError.emptyName
        }
        try await repository.add(Pet(name: trimmedName))
    }
}
