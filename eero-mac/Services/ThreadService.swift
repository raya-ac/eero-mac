import Foundation

class ThreadService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func getThread(networkId: Int) async throws -> Network.ThreadInfo {
        try await client.request(.getThread(networkId: networkId))
    }

    func setThread(networkId: Int, enabled: Bool) async throws {
        let body = ThreadUpdate(enabled: enabled)
        _ = try await client.requestRaw(.setThread(networkId: networkId), body: body)
    }
}

private struct ThreadUpdate: Encodable {
    let enabled: Bool
}
