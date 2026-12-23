import DesignSystem
import SwiftUI

public struct PetsView: View {
    @State private var viewModel: PetsViewModel
    @State private var isAddingPet = false
    @State private var newPetName = ""

    public init(viewModel: PetsViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        content
            .navigationTitle("Pets")
            .safeAreaInset(edge: .bottom) {
                PrimaryButton("Add pet") { isAddingPet = true }
                    .padding(Spacing.medium)
            }
            .alert("New pet", isPresented: $isAddingPet) {
                TextField("Name", text: $newPetName)
                Button("Cancel", role: .cancel) { newPetName = "" }
                Button("Add", action: submit)
            }
            .alert("The pet could not be added", isPresented: $viewModel.isShowingAddError) {
                Button("OK", role: .cancel) {}
            }
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let pets) where pets.isEmpty:
            ContentUnavailableView("No pets yet", systemImage: "pawprint")
        case .loaded(let pets):
            List(pets) { pet in
                Text(pet.name)
            }
        case .failed:
            ContentUnavailableView("Something went wrong", systemImage: "exclamationmark.triangle")
        }
    }

    private func submit() {
        let name = newPetName
        newPetName = ""
        Task { await viewModel.add(name: name) }
    }
}
