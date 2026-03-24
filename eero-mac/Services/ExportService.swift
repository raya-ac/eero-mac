import AppKit
import Foundation

enum ExportService {

    @MainActor
    static func exportDevices(_ devices: [Device]) async {
        var csv = "Name,MAC,IP,Connected,Manufacturer,Type,Source\n"
        for d in devices {
            let name = escapeCSV(d.displayName)
            let mac = escapeCSV(d.mac)
            let ip = escapeCSV(d.ip ?? "")
            let connected = d.isConnected ? "Yes" : "No"
            let manufacturer = escapeCSV(d.manufacturer ?? "")
            let type = escapeCSV(d.deviceType ?? "")
            let source = escapeCSV(d.source?.location ?? "")
            csv += "\(name),\(mac),\(ip),\(connected),\(manufacturer),\(type),\(source)\n"
        }

        await saveCSV(csv, defaultName: "devices.csv")
    }

    @MainActor
    static func exportSpeedTests(_ tests: [SpeedTest]) async {
        var csv = "Date,Download Mbps,Upload Mbps\n"
        for t in tests {
            let date = escapeCSV(t.date ?? "")
            let down: String
            if let d = t.downMbps {
                down = String(format: "%.1f", d)
            } else if let d = t.down?.value {
                down = String(format: "%.1f", d)
            } else {
                down = ""
            }
            let up: String
            if let u = t.upMbps {
                up = String(format: "%.1f", u)
            } else if let u = t.up?.value {
                up = String(format: "%.1f", u)
            } else {
                up = ""
            }
            csv += "\(date),\(down),\(up)\n"
        }

        await saveCSV(csv, defaultName: "speed_tests.csv")
    }

    // MARK: - Helpers

    @MainActor
    private static func saveCSV(_ csv: String, defaultName: String) async {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.nameFieldStringValue = defaultName
        panel.canCreateDirectories = true

        let response = await panel.begin()
        guard response == .OK, let url = panel.url else { return }

        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            print("ExportService: failed to write CSV – \(error)")
        }
    }

    private static func escapeCSV(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }
}
