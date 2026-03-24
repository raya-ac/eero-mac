import Foundation

class DeviceService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func getDevices(networkId: Int) async throws -> [Device] {
        try await client.request(.getDevices(networkId: networkId))
    }

    func pauseDevice(networkId: Int, mac: String, paused: Bool) async throws {
        let body = DevicePauseUpdate(paused: paused)
        _ = try await client.requestRaw(.pauseDevice(networkId: networkId, mac: mac), body: body)
    }

    func updateDevice(networkId: Int, mac: String, nickname: String?) async throws {
        let body = DeviceNicknameUpdate(nickname: nickname)
        _ = try await client.requestRaw(.updateDevice(networkId: networkId, mac: mac), body: body)
    }
}

private struct DevicePauseUpdate: Encodable {
    let paused: Bool
}

private struct DeviceNicknameUpdate: Encodable {
    let nickname: String?
}
