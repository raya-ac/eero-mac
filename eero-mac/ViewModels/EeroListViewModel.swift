import Foundation

@Observable
@MainActor
class EeroListViewModel {
    var eeros: [Eero] = []
    var isLoading = false
    var error: String?

    private let eeroService: EeroService

    init(eeroService: EeroService) {
        self.eeroService = eeroService
    }

    func load(networkId: Int) async {
        isLoading = true
        error = nil
        do {
            eeros = try await eeroService.getEeros(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func reboot(eero: Eero) async {
        do {
            try await eeroService.rebootEero(id: eero.eeroId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func toggleLED(eero: Eero) async {
        do {
            try await eeroService.setLED(id: eero.eeroId, on: !(eero.ledOn ?? true))
        } catch {
            self.error = error.localizedDescription
        }
    }
}
