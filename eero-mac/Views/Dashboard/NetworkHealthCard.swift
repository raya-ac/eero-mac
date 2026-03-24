import SwiftUI

struct NetworkHealthCard: View {
    let health: Network.NetworkHealth?

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Label("Network Health", systemImage: "heart.fill")
                    .font(.headline)

                if let health {
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Internet")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            StatusBadge(
                                status: health.internet?.status ?? "unknown",
                                label: health.internet?.status?.capitalized ?? "Unknown"
                            )
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Mesh")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            StatusBadge(
                                status: health.eeroNetwork?.status ?? "unknown",
                                label: health.eeroNetwork?.status?.capitalized ?? "Unknown"
                            )
                        }
                    }
                } else {
                    Text("Unavailable")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
