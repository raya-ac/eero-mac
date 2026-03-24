import Foundation

class NetworkService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func getAccount() async throws -> Account {
        try await client.request(.getAccount)
    }

    func getNetwork(id: Int) async throws -> Network {
        try await client.request(.getNetwork(id: id))
    }

    func rebootNetwork(id: Int) async throws {
        _ = try await client.requestRaw(.rebootNetwork(id: id))
    }

    func updateSettings(id: Int, settings: NetworkSettingsUpdate) async throws {
        _ = try await client.requestRaw(.updateSettings(id: id), body: settings)
    }

    func updateGuestNetwork(id: Int, enabled: Bool, name: String? = nil, password: String? = nil) async throws {
        let body = GuestNetworkUpdate(enabled: enabled, name: name, password: password)
        _ = try await client.requestRaw(.updateGuestNetwork(id: id), body: body)
    }

    func updateDNS(id: Int, caching: Bool) async throws {
        _ = try await client.requestRaw(.updateDNS(id: id), body: ["caching": caching])
    }

    func enableDDNS(id: Int) async throws {
        _ = try await client.requestRaw(.enableDDNS(id: id))
    }

    func disableDDNS(id: Int) async throws {
        _ = try await client.requestRaw(.disableDDNS(id: id))
    }

    func triggerFirmwareUpdate(id: Int) async throws {
        _ = try await client.requestRaw(.triggerFirmwareUpdate(id: id))
    }

    func setPreferredUpdateHour(id: Int, hour: Int) async throws {
        _ = try await client.requestRaw(.setUpdateHour(id: id), body: ["preferred_update_hour": hour])
    }
}

struct NetworkSettingsUpdate: Encodable {
    var bandSteering: Bool?
    var sqm: Bool?
    var upnp: Bool?
    var ipv6Upstream: Bool?
    var wpa3: Bool?
}

struct GuestNetworkUpdate: Encodable {
    let enabled: Bool
    let name: String?
    let password: String?
}
