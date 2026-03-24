import Foundation

struct Eero: Decodable, Identifiable {
    let url: String?
    let serial: String?
    let model: String?
    let modelNumber: String?
    let status: String?
    let osVersion: String?
    let macAddress: String?
    let ipAddress: String?
    let meshQualityBars: Int?
    let gateway: Bool?
    let location: String?
    let ledOn: Bool?
    let nightlight: NightlightSettings?

    var id: String { serial ?? url ?? UUID().uuidString }
    var eeroId: Int { extractID(from: url ?? "") }

    var displayName: String {
        location ?? model ?? "eero"
    }

    var isOnline: Bool {
        status == "green" || status == "yellow"
    }

    struct NightlightSettings: Decodable {
        let enabled: Bool?
        let brightness: Int?
        let schedule: NightlightSchedule?
    }

    struct NightlightSchedule: Codable {
        let on: String?
        let off: String?
    }
}
