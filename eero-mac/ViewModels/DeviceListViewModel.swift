import Foundation

@Observable
@MainActor
class DeviceListViewModel {
    var devices: [Device] = []
    var searchText = ""
    var isLoading = false
    var error: String?

    private let deviceService: DeviceService

    init(deviceService: DeviceService) {
        self.deviceService = deviceService
    }

    var filteredDevices: [Device] {
        if searchText.isEmpty { return devices }
        return devices.filter { $0.displayName.localizedCaseInsensitiveContains(searchText) }
    }

    var connectedDevices: [Device] {
        filteredDevices.filter { $0.isConnected }
    }

    var disconnectedDevices: [Device] {
        filteredDevices.filter { !$0.isConnected }
    }

    func load(networkId: Int) async {
        isLoading = true
        error = nil
        do {
            devices = try await deviceService.getDevices(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func togglePause(device: Device, networkId: Int) async {
        do {
            try await deviceService.pauseDevice(networkId: networkId, mac: device.mac, paused: !device.isPaused)
            await load(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
