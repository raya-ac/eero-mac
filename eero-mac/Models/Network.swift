import Foundation

struct Network: Decodable, Identifiable {
    let url: String
    let name: String?
    let displayName: String?
    let password: String?
    let status: String?
    let health: NetworkHealth?
    let speed: SpeedResult?
    let geoIp: GeoIP?
    let ipSettings: IPSettings?
    let lease: LeaseInfo?
    let guestNetwork: GuestNetworkConfig?
    let premiumDns: PremiumDNS?
    let thread: BoolOrInfo?
    let updates: UpdateInfo?
    let bandSteering: Bool?
    let sqm: Bool?
    let upnp: Bool?
    let ipv6Upstream: Bool?
    let wpa3: Bool?
    let ddns: DDNSInfo?
    let eeros: EeroList?
    let clients: ClientsList?
    let owner: String?
    let premiumStatus: String?
    let wanIp: String?
    let gatewayIp: String?
    let dns: DNSConfig?
    let backupInternetEnabled: Bool?

    var id: Int { extractID(from: url) }

    // thread can be a bool or an object in different contexts
    enum BoolOrInfo: Decodable {
        case bool(Bool)
        case info(ThreadInfo)

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let b = try? container.decode(Bool.self) {
                self = .bool(b)
            } else if let info = try? container.decode(ThreadInfo.self) {
                self = .info(info)
            } else {
                self = .bool(false)
            }
        }

        var enabled: Bool {
            switch self {
            case .bool(let b): return b
            case .info(let i): return i.enabled ?? false
            }
        }
    }

    struct NetworkHealth: Decodable {
        let internet: HealthStatus?
        let eeroNetwork: HealthStatus?
    }

    struct HealthStatus: Decodable {
        let status: String?
        let ispUp: Bool?
    }

    struct SpeedResult: Decodable {
        let status: String?
        let date: String?
        let up: SpeedValue?
        let down: SpeedValue?
    }

    struct SpeedValue: Decodable {
        let value: Double?
        let units: String?

        var display: String {
            guard let v = value, let u = units else { return "—" }
            return String(format: "%.0f %@", v, u)
        }
    }

    struct GeoIP: Decodable {
        let city: String?
        let region: String?
        let countryCode: String?
        let countryName: String?
        let isp: String?
        let postalCode: String?
        let timezone: String?
    }

    struct IPSettings: Decodable {
        let publicIp: String?
        let doubleNat: Bool?
    }

    struct LeaseInfo: Decodable {
        let mode: String?
    }

    struct GuestNetworkConfig: Decodable {
        let url: String?
        let name: String?
        let enabled: Bool?
        let password: String?
    }

    struct PremiumDNS: Decodable {
        let dnsPoliciesEnabled: Bool?
        let anyPoliciesEnabledForNetwork: Bool?
        let dnsProvider: String?
    }

    struct ThreadInfo: Decodable {
        let enabled: Bool?
        let channel: Int?
    }

    struct UpdateInfo: Decodable {
        let targetFirmware: String?
        let updateToFirmware: String?
        let preferredUpdateHour: Int?
        let updateRequired: Bool?
    }

    struct DDNSInfo: Decodable {
        let enabled: Bool?
        let subdomain: String?
    }

    struct EeroList: Decodable {
        let count: Int?
        let data: [EeroSummary]?
    }

    struct EeroSummary: Decodable, Identifiable {
        let url: String?
        let serial: String?
        let model: String?
        let location: String?
        let status: String?
        let meshQualityBars: Int?
        let gateway: Bool?

        var id: String { serial ?? url ?? UUID().uuidString }
        var displayName: String { location ?? model ?? "eero" }
    }

    struct ClientsList: Decodable {
        let count: Int?
        let url: String?
    }

    struct DNSConfig: Decodable {
        let mode: String?
        let caching: Bool?
    }
}
