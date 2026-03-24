import Foundation
import Observation

@Observable @MainActor
final class DeviceActivityTracker {

    var events: [DeviceEvent] = []

    private var previousConnectedMACs: Set<String> = []
    private var knownDevices: [String: String] = [:]  // mac -> displayName

    private static let maxEvents = 500

    // MARK: - Snapshot diffing

    func recordSnapshot(devices: [Device]) {
        // Update the display-name lookup
        for device in devices {
            knownDevices[device.mac] = device.displayName
        }

        let currentConnectedMACs = Set(devices.filter(\.isConnected).map(\.mac))

        // Skip diffing on the very first snapshot
        guard !previousConnectedMACs.isEmpty || !events.isEmpty else {
            previousConnectedMACs = currentConnectedMACs
            return
        }

        let now = Date()

        let newlyConnected = currentConnectedMACs.subtracting(previousConnectedMACs)
        let newlyDisconnected = previousConnectedMACs.subtracting(currentConnectedMACs)

        for mac in newlyConnected {
            let event = DeviceEvent(
                id: UUID(),
                mac: mac,
                displayName: knownDevices[mac] ?? mac,
                eventType: .connected,
                timestamp: now
            )
            events.append(event)
        }

        for mac in newlyDisconnected {
            let event = DeviceEvent(
                id: UUID(),
                mac: mac,
                displayName: knownDevices[mac] ?? mac,
                eventType: .disconnected,
                timestamp: now
            )
            events.append(event)
        }

        // Trim to the most recent events
        if events.count > Self.maxEvents {
            events = Array(events.suffix(Self.maxEvents))
        }

        previousConnectedMACs = currentConnectedMACs
        persistEvents()
    }

    // MARK: - Persistence

    private static var storageURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("eero-mac", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("events.json")
    }

    func loadPersistedEvents() {
        let url = Self.storageURL
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            events = try decoder.decode([DeviceEvent].self, from: data)
        } catch {
            print("DeviceActivityTracker: failed to load events – \(error)")
        }
    }

    func persistEvents() {
        let url = Self.storageURL
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(events)
            try data.write(to: url, options: .atomic)
        } catch {
            print("DeviceActivityTracker: failed to persist events – \(error)")
        }
    }
}
