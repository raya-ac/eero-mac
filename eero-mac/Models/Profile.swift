import Foundation

struct Profile: Decodable, Identifiable {
    let url: String?
    let name: String?
    let paused: Bool?
    let devices: [DeviceRef]?
    let dnsPolicy: DNSPolicy?
    let schedule: ScheduleOrArray?

    enum ScheduleOrArray: Decodable {
        case object(ProfileSchedule)
        case array([ScheduleEntry])

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let obj = try? container.decode(ProfileSchedule.self) { self = .object(obj) }
            else if let arr = try? container.decode([ScheduleEntry].self) { self = .array(arr) }
            else { self = .array([]) }
        }
    }
    let blockedApplications: [String]?

    var id: Int { extractID(from: url ?? "") }
    var isPaused: Bool { paused ?? false }

    struct DeviceRef: Decodable {
        let url: String?
        let mac: String?
        let hostname: String?
        let nickname: String?
    }

    struct DNSPolicy: Decodable {
        let safeSearchEnabled: Bool?
        let youtubeRestricted: Bool?
        let blockGamingContent: Bool?
        let blockIllegalContent: Bool?
        let blockMessagingContent: Bool?
        let blockPornographicContent: Bool?
        let blockShoppingContent: Bool?
        let blockSocialContent: Bool?
        let blockStreamingContent: Bool?
        let blockViolentContent: Bool?
    }

    struct ProfileSchedule: Codable {
        let enabled: Bool?
        let entries: [ScheduleEntry]?
    }

    struct ScheduleEntry: Codable {
        let dayOfWeek: String?
        let startTime: String?
        let endTime: String?
    }
}
