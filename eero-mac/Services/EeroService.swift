import Foundation

class EeroService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func getEeros(networkId: Int) async throws -> [Eero] {
        try await client.request(.getEeros(networkId: networkId))
    }

    func rebootEero(id: Int) async throws {
        _ = try await client.requestRaw(.rebootEero(id: id))
    }

    func setLED(id: Int, on: Bool, brightness: Int? = nil) async throws {
        var body: [String: Any] = ["led_on": on]
        if let brightness { body["led_brightness"] = brightness }
        let data = try JSONSerialization.data(withJSONObject: body)
        _ = try await client.requestRaw(.setLED(id: id), body: JSONBody(data: data))
    }

    func setNightlight(id: Int, enabled: Bool, brightness: Int? = nil, schedule: Eero.NightlightSchedule? = nil) async throws {
        let body = NightlightUpdate(enabled: enabled, brightness: brightness, schedule: schedule)
        _ = try await client.requestRaw(.setNightlight(id: id), body: body)
    }
}

struct JSONBody: Encodable {
    let data: Data

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(String(data: data, encoding: .utf8) ?? "")
    }
}

private struct NightlightUpdate: Encodable {
    let enabled: Bool
    let brightness: Int?
    let schedule: Eero.NightlightSchedule?
}
