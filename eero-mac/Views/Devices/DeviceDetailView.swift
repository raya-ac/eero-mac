import SwiftUI

struct DeviceDetailView: View {
    let device: Device
    let networkId: Int?
    let deviceService: DeviceService

    var body: some View {
        Form {
            Section("Device Info") {
                LabeledContent("Name", value: device.displayName)
                LabeledContent("MAC Address", value: device.mac)
                if let ip = device.ip {
                    LabeledContent("IP Address", value: ip)
                }
                if let manufacturer = device.manufacturer {
                    LabeledContent("Manufacturer", value: manufacturer)
                }
                if let type = device.deviceType {
                    LabeledContent("Type", value: type)
                }
                LabeledContent("Connection", value: device.isWireless ? "Wireless" : "Wired")
                if let channel = device.channel {
                    LabeledContent("Channel", value: channel.display)
                }
            }

            Section("Status") {
                LabeledContent("Connected") {
                    StatusBadge(status: device.isConnected ? "green" : "red",
                              label: device.isConnected ? "Yes" : "No")
                }
                if let lastActive = device.lastActive {
                    LabeledContent("Last Active", value: lastActive)
                }
                if let usage = device.usage {
                    if let down = usage.downMbps {
                        LabeledContent("Download", value: String(format: "%.1f Mbps", down))
                    }
                    if let up = usage.upMbps {
                        LabeledContent("Upload", value: String(format: "%.1f Mbps", up))
                    }
                }
            }

            if let source = device.source?.location {
                Section("Connected To") {
                    LabeledContent("Eero", value: source)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle(device.displayName)
    }
}
