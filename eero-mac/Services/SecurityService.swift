import Foundation

class SecurityService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func setAdBlock(networkId: Int, enabled: Bool) async throws {
        let body = AdBlockUpdate(enable: enabled)
        _ = try await client.requestRaw(.setAdBlock(id: networkId), body: body)
    }

    func setNetworkDNSPolicy(networkId: Int, blockMalware: Bool) async throws {
        let body = MalwareBlockUpdate(blockMalware: blockMalware)
        _ = try await client.requestRaw(.setNetworkDNSPolicy(id: networkId), body: body)
    }
}

private struct AdBlockUpdate: Encodable {
    let enable: Bool
}

private struct MalwareBlockUpdate: Encodable {
    let blockMalware: Bool
}
