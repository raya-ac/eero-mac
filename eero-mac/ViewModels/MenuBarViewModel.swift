import Foundation

@Observable
@MainActor
class MenuBarViewModel {
    var healthStatus: String = "unknown"
    var networkName: String = "—"
    var deviceCount: Int = 0
    var lastDownload: String = "—"
    var lastUpload: String = "—"
    var isOnline: Bool = false

    private let networkService: NetworkService
    private let deviceService: DeviceService
    private var refreshTask: Task<Void, Never>?
    private var networkId: Int?

    init(networkService: NetworkService, deviceService: DeviceService) {
        self.networkService = networkService
        self.deviceService = deviceService
    }

    func startPolling() {
        stopPolling()
        refreshTask = Task {
            while !Task.isCancelled {
                await refresh()
                try? await Task.sleep(for: .seconds(30))
            }
        }
    }

    func stopPolling() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    func refresh() async {
        do {
            let account = try await networkService.getAccount()

            guard let networkRef = account.networks.data.first else {
                healthStatus = "red"
                isOnline = false
                return
            }

            let id = networkRef.id
            networkId = id

            let network = try await networkService.getNetwork(id: id)
            let devices = try await deviceService.getDevices(networkId: id)

            networkName = network.name ?? network.displayName ?? "My Network"

            let internetStatus = network.health?.internet?.status ?? "unknown"
            healthStatus = internetStatus == "connected" ? "green"
                : internetStatus == "slow" ? "yellow"
                : internetStatus == "unknown" ? "unknown"
                : "red"

            isOnline = internetStatus == "connected" || internetStatus == "slow"

            deviceCount = devices.filter(\.isConnected).count

            lastDownload = network.speed?.down?.display ?? "—"
            lastUpload = network.speed?.up?.display ?? "—"
        } catch {
            healthStatus = "red"
            isOnline = false
        }
    }
}
