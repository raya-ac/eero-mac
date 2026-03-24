import Foundation

@Observable
@MainActor
class DashboardViewModel {
    var network: Network?
    var account: Account?
    var isLoading = false
    var error: String?
    var showPassword = false

    private let networkService: NetworkService
    var networkId: Int?

    init(networkService: NetworkService) {
        self.networkService = networkService
    }

    func load() async {
        debugLog("Dashboard load() called")
        isLoading = true
        error = nil
        do {
            let acct = try await networkService.getAccount()
            debugLog("Account loaded: \(acct.networks.count) networks")
            account = acct
            if let firstNetwork = acct.networks.data.first {
                let nid = firstNetwork.id
                debugLog("Loading network ID: \(nid)")
                networkId = nid
                let net = try await networkService.getNetwork(id: nid)
                debugLog("Network loaded: \(net.name ?? "unnamed")")
                network = net
            } else {
                debugLog("No networks found in account")
            }
        } catch {
            debugLog("Dashboard load error: \(error)")
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func refresh() async {
        guard let id = networkId else { return }
        do {
            network = try await networkService.getNetwork(id: id)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func reboot() async {
        guard let id = networkId else { return }
        do {
            try await networkService.rebootNetwork(id: id)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
