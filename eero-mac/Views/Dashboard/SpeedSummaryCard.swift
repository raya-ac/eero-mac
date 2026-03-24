import SwiftUI

struct SpeedSummaryCard: View {
    let speed: Network.SpeedResult?

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Label("Speed Test", systemImage: "speedometer")
                    .font(.headline)

                if let speed {
                    HStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Download")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(speed.down?.display ?? "—")
                                .font(.title3.bold())
                                .foregroundStyle(.blue)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Upload")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(speed.up?.display ?? "—")
                                .font(.title3.bold())
                                .foregroundStyle(.green)
                        }
                    }
                    if let date = speed.date {
                        Text(date)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                } else {
                    Text("No speed test yet")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
