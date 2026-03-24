import SwiftUI

struct DeviceCountCard: View {
    let connectedCount: Int
    let wirelessCount: Int
    let wiredCount: Int

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Label("Connected Devices", systemImage: "laptopcomputer")
                    .font(.headline)

                Text("\(connectedCount)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                Text("\(wirelessCount) wireless, \(wiredCount) wired")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
