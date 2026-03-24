import SwiftUI

struct EeroNodesCard: View {
    let eeros: [Eero]

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Label("Eero Nodes", systemImage: "wifi.router")
                    .font(.headline)

                if eeros.isEmpty {
                    Text("No nodes found")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(eeros) { eero in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(statusColor(for: eero.status))
                                    .frame(width: 8, height: 8)

                                Text(eero.displayName)
                                    .font(.callout)
                                    .lineLimit(1)

                                if let model = eero.model {
                                    Text(model)
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                }

                                Spacer()

                                if eero.gateway == true {
                                    Text("Gateway")
                                        .font(.caption2)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(.blue.opacity(0.15))
                                        .foregroundStyle(.blue)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func statusColor(for status: String?) -> Color {
        switch status?.lowercased() {
        case "green", "connected", "online": return .green
        case "yellow", "warning": return .yellow
        case "red", "offline", "error": return .red
        default: return .gray
        }
    }
}
