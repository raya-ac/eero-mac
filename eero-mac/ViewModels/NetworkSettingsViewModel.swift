import Foundation

@Observable
@MainActor
class NetworkSettingsViewModel {
    var bandSteering = false
    var sqm = false
    var upnp = false
    var ipv6 = false
    var wpa3 = false
    var dnsCaching = false
    var ddnsEnabled = false
    var threadEnabled = false
    var preferredUpdateHour = 0
    var updateRequired = false
    var targetFirmware: String?
    var isLoading = false
    var error: String?

    private let networkService: NetworkService
    private let threadService: ThreadService

    init(networkService: NetworkService, threadService: ThreadService) {
        self.networkService = networkService
        self.threadService = threadService
    }

    func load(from network: Network) {
        bandSteering = network.bandSteering ?? false
        sqm = network.sqm ?? false
        upnp = network.upnp ?? false
        ipv6 = network.ipv6Upstream ?? false
        wpa3 = network.wpa3 ?? false
        ddnsEnabled = network.ddns?.enabled ?? false
        threadEnabled = network.thread?.enabled ?? false
        preferredUpdateHour = network.updates?.preferredUpdateHour ?? 0
        updateRequired = network.updates?.updateRequired ?? false
        targetFirmware = network.updates?.targetFirmware
    }

    func saveSetting(networkId: Int, key: String, value: Bool) async {
        isLoading = true
        error = nil
        do {
            switch key {
            case "bandSteering":
                try await networkService.updateSettings(id: networkId, settings: NetworkSettingsUpdate(bandSteering: value))
            case "sqm":
                try await networkService.updateSettings(id: networkId, settings: NetworkSettingsUpdate(sqm: value))
            case "upnp":
                try await networkService.updateSettings(id: networkId, settings: NetworkSettingsUpdate(upnp: value))
            case "ipv6":
                try await networkService.updateSettings(id: networkId, settings: NetworkSettingsUpdate(ipv6Upstream: value))
            case "wpa3":
                try await networkService.updateSettings(id: networkId, settings: NetworkSettingsUpdate(wpa3: value))
            case "ddns":
                if value {
                    try await networkService.enableDDNS(id: networkId)
                } else {
                    try await networkService.disableDDNS(id: networkId)
                }
            case "thread":
                try await threadService.setThread(networkId: networkId, enabled: value)
            default:
                break
            }
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func triggerUpdate(networkId: Int) async {
        isLoading = true
        do {
            try await networkService.triggerFirmwareUpdate(id: networkId)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}
