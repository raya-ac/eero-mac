import Foundation

@Observable
@MainActor
class TopologyViewModel {
    var eeros: [Eero] = []
    var devices: [Device] = []
    var isLoading = false
    var error: String?

    private let eeroService: EeroService
    private let deviceService: DeviceService

    init(eeroService: EeroService, deviceService: DeviceService) {
        self.eeroService = eeroService
        self.deviceService = deviceService
    }

    func load(networkId: Int) async {
        isLoading = true
        error = nil
        do {
            async let fetchedEeros = eeroService.getEeros(networkId: networkId)
            async let fetchedDevices = deviceService.getDevices(networkId: networkId)
            eeros = try await fetchedEeros
            devices = try await fetchedDevices
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    /// Devices grouped by the location name of their source eero.
    var devicesByEero: [String: [Device]] {
        Dictionary(grouping: devices) { device in
            device.source?.location ?? "Unknown"
        }
    }

    /// The gateway eero node, if present.
    var gatewayEero: Eero? {
        eeros.first { $0.gateway == true }
    }

    /// All eero nodes that are not the gateway.
    var nonGatewayEeros: [Eero] {
        eeros.filter { $0.gateway != true }
    }
}
