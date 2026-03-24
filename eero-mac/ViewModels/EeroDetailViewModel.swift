import Foundation

@Observable
@MainActor
class EeroDetailViewModel {
    var eero: Eero
    var isLoading = false
    var error: String?
    var showRebootConfirmation = false

    private let eeroService: EeroService

    init(eero: Eero, eeroService: EeroService) {
        self.eero = eero
        self.eeroService = eeroService
    }

    func reboot() async {
        isLoading = true
        do {
            try await eeroService.rebootEero(id: eero.eeroId)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func toggleLED() async {
        do {
            try await eeroService.setLED(id: eero.eeroId, on: !(eero.ledOn ?? true))
        } catch {
            self.error = error.localizedDescription
        }
    }

    func updateNightlight(enabled: Bool, brightness: Int?) async {
        do {
            try await eeroService.setNightlight(id: eero.eeroId, enabled: enabled, brightness: brightness)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
