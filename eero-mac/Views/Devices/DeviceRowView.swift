import SwiftUI

struct DeviceRowView: View {
    let device: Device
    var onTogglePause: (() -> Void)? = nil

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    StatusBadge(status: device.isConnected ? "green" : "red")
                    Text(device.displayName)
                        .font(.body)
                    if device.isPaused {
                        Text("Paused")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.orange.opacity(0.2))
                            .clipShape(Capsule())
                    }
                }
                HStack(spacing: 12) {
                    if let ip = device.ip {
                        Text(ip)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let manufacturer = device.manufacturer {
                        Text(manufacturer)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Image(systemName: device.isWireless ? "wifi" : "cable.connector")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let source = device.source?.location {
                Text(source)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            if let onTogglePause {
                Button(action: onTogglePause) {
                    Image(systemName: device.isPaused ? "play.fill" : "pause.fill")
                }
                .buttonStyle(.borderless)
                .help(device.isPaused ? "Resume" : "Pause")
            }
        }
        .padding(.vertical, 2)
    }
}
