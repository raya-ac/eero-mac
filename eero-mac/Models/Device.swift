import Foundation

struct Device: Decodable, Identifiable {
    let url: String?
    let mac: String
    let ip: String?
    let hostname: String?
    let nickname: String?
    let connected: Bool?
    let wireless: Bool?
    let connectionType: String?
    let deviceType: String?
    let manufacturer: String?
    let channel: ChannelValue?

    enum ChannelValue: Decodable {
        case string(String)
        case number(Int)

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let s = try? container.decode(String.self) { self = .string(s) }
            else if let n = try? container.decode(Int.self) { self = .number(n) }
            else { self = .string("") }
        }

        var display: String {
            switch self {
            case .string(let s): return s
            case .number(let n): return "\(n)"
            }
        }
    }
    let isGuest: Bool?
    let paused: Bool?
    let lastActive: String?
    let firstActive: String?
    let usage: DeviceUsage?
    let profile: ProfileRef?
    let source: EeroRef?

    var id: String { mac }

    var displayName: String {
        nickname ?? hostname ?? mac
    }

    var isConnected: Bool { connected ?? false }
    var isPaused: Bool { paused ?? false }
    var isWireless: Bool { wireless ?? true }

    struct DeviceUsage: Decodable {
        let upMbps: Double?
        let downMbps: Double?
    }

    struct ProfileRef: Decodable {
        let url: String?
    }

    struct EeroRef: Decodable {
        let url: String?
        let location: String?
    }
}
