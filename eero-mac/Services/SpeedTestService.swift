import Foundation

class SpeedTestService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func triggerSpeedTest(networkId: Int) async throws {
        _ = try await client.requestRaw(.runSpeedTest(id: networkId))
    }

    func getLatestSpeedTest(networkId: Int) async throws -> SpeedTest {
        let tests: [SpeedTest] = try await client.request(.getSpeedTest(id: networkId))
        guard let latest = tests.first else {
            return SpeedTest(date: nil, status: nil, upMbps: nil, downMbps: nil, up: nil, down: nil)
        }
        return latest
    }

    func getAllSpeedTests(networkId: Int) async throws -> [SpeedTest] {
        try await client.request(.getSpeedTest(id: networkId))
    }

    func runSpeedTestAndWait(networkId: Int) async throws -> SpeedTest {
        try await triggerSpeedTest(networkId: networkId)

        let timeout: TimeInterval = 60
        let start = Date()

        while Date().timeIntervalSince(start) < timeout {
            try await Task.sleep(for: .seconds(3))
            let result = try await getLatestSpeedTest(networkId: networkId)
            if result.isCompleted {
                return result
            }
        }

        return try await getLatestSpeedTest(networkId: networkId)
    }
}
