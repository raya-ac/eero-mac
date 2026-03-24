import SwiftUI

struct EeroRowView: View {
    let eero: Eero
    var onReboot: (() -> Void)? = nil
    var onToggleLED: (() -> Void)? = nil

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    StatusBadge(status: eero.status ?? "unknown")
                    Text(eero.displayName)
                        .font(.body.bold())
                    if eero.gateway == true {
                        Text("Gateway")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue.opacity(0.2))
                            .clipShape(Capsule())
                    }
                }
                HStack(spacing: 12) {
                    if let model = eero.model {
                        Text(model)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let bars = eero.meshQualityBars {
                        HStack(spacing: 2) {
                            ForEach(0..<5) { i in
                                Rectangle()
                                    .fill(i < bars ? Color.green : Color.gray.opacity(0.3))
                                    .frame(width: 4, height: CGFloat(4 + i * 2))
                            }
                        }
                    }
                    if let version = eero.osVersion {
                        Text("v\(version)")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            Spacer()
            if let onToggleLED {
                Button(action: onToggleLED) {
                    Image(systemName: eero.ledOn ?? true ? "lightbulb.fill" : "lightbulb")
                }
                .buttonStyle(.borderless)
                .help("Toggle LED")
            }
            if let onReboot {
                Button(action: onReboot) {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                .help("Reboot")
            }
        }
        .padding(.vertical, 4)
    }
}
