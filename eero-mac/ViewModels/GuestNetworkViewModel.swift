import Foundation

@Observable
@MainActor
class GuestNetworkViewModel {
    var isEnabled = false
    var name = ""
    var password = ""
    var showPassword = false
    var isLoading = false
    var error: String?

    private let networkService: NetworkService

    init(networkService: NetworkService) {
        self.networkService = networkService
    }

    func load(from network: Network) {
        isEnabled = network.guestNetwork?.enabled ?? false
        name = network.guestNetwork?.name ?? ""
        password = network.guestNetwork?.password ?? ""
    }

    func toggle(networkId: Int) async {
        isEnabled.toggle()
        await save(networkId: networkId)
    }

    func save(networkId: Int) async {
        isLoading = true
        error = nil
        do {
            try await networkService.updateGuestNetwork(
                id: networkId,
                enabled: isEnabled,
                name: name.isEmpty ? nil : name,
                password: password.isEmpty ? nil : password
            )
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}
