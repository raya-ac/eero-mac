import Foundation

struct DeviceEvent: Codable, Identifiable {
    let id: UUID
    let mac: String
    let displayName: String
    let eventType: EventType
    let timestamp: Date

    enum EventType: String, Codable {
        case connected
        case disconnected
    }
}
