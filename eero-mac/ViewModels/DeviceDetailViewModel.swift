import Foundation

@Observable
@MainActor
class DeviceDetailViewModel {
    var device: Device
    var nickname: String
    var isLoading = false
    var error: String?

    private let deviceService: DeviceService

    init(device: Device, deviceService: DeviceService) {
        self.device = device
        self.nickname = device.nickname ?? ""
        self.deviceService = deviceService
    }

    func saveNickname(networkId: Int) async {
        isLoading = true
        do {
            try await deviceService.updateDevice(
                networkId: networkId,
                mac: device.mac,
                nickname: nickname.isEmpty ? nil : nickname
            )
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func togglePause(networkId: Int) async {
        do {
            try await deviceService.pauseDevice(
                networkId: networkId,
                mac: device.mac,
                paused: !device.isPaused
            )
        } catch {
            self.error = error.localizedDescription
        }
    }
}
