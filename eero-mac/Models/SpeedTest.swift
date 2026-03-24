import Foundation

struct SpeedTest: Decodable {
    let date: String?
    let status: String?
    let upMbps: Double?
    let downMbps: Double?

    // Also support the nested format from network.speed
    let up: SpeedValue?
    let down: SpeedValue?

    var isCompleted: Bool {
        status == nil || status == "completed"
    }
    var isRunning: Bool { status == "running" }

    var downloadDisplay: String {
        if let d = downMbps { return String(format: "%.0f Mbps", d) }
        return down?.display ?? "—"
    }

    var uploadDisplay: String {
        if let u = upMbps { return String(format: "%.0f Mbps", u) }
        return up?.display ?? "—"
    }

    struct SpeedValue: Decodable {
        let value: Double?
        let units: String?

        var display: String {
            guard let v = value, let u = units else { return "—" }
            return String(format: "%.0f %@", v, u)
        }
    }
}
