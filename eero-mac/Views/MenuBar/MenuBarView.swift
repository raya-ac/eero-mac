import SwiftUI

struct MenuBarView: View {
    var viewModel: MenuBarViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                Text(viewModel.networkName)
                    .font(.headline)
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            Text(viewModel.isOnline ? "Online" : "Offline")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)

            Divider()
                .padding(.vertical, 2)

            Label("\(viewModel.deviceCount) devices connected", systemImage: "laptopcomputer")
                .font(.subheadline)
                .padding(.horizontal, 12)

            Label("↓ \(viewModel.lastDownload)  ↑ \(viewModel.lastUpload)", systemImage: "speedometer")
                .font(.subheadline)
                .padding(.horizontal, 12)

            Divider()
                .padding(.vertical, 2)

            Button {
                NSApp.activate(ignoringOtherApps: true)
            } label: {
                Label("Open eero", systemImage: "macwindow")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)

            Button {
                NSApp.terminate(nil)
            } label: {
                Label("Quit", systemImage: "power")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .padding(.bottom, 8)
        }
        .frame(width: 240)
    }

    private var statusColor: Color {
        switch viewModel.healthStatus {
        case "green": .green
        case "yellow": .yellow
        case "red": .red
        default: .gray
        }
    }
}
