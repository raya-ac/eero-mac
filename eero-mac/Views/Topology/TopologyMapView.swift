import SwiftUI

struct TopologyMapView: View {
    let viewModel: TopologyViewModel
    let networkId: Int

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                Spacer()
                ProgressView("Loading topology...")
                Spacer()
            } else if let error = viewModel.error {
                Spacer()
                Text(error).foregroundStyle(.red)
                Spacer()
            } else if viewModel.eeros.isEmpty {
                Spacer()
                Text("No eero nodes found").foregroundStyle(.secondary)
                Spacer()
            } else {
                ScrollView {
                    topologyContent
                        .padding(32)
                }
            }
        }
        .task {
            await viewModel.load(networkId: networkId)
        }
    }

    @ViewBuilder
    var topologyContent: some View {
        VStack(spacing: 32) {
            // For each eero, show it with its connected devices
            ForEach(viewModel.eeros) { eero in
                eeroSection(eero: eero)
            }
        }
    }

    @ViewBuilder
    func eeroSection(eero: Eero) -> some View {
        let devices = viewModel.devicesByEero[eero.displayName] ?? []
        let connectedDevices = devices.filter { $0.isConnected }
        let disconnectedDevices = devices.filter { !$0.isConnected }

        VStack(spacing: 16) {
            // Eero node header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(eero.gateway == true ? Color.blue : Color.teal)
                        .frame(width: 56, height: 56)
                    Circle()
                        .strokeBorder(.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 56, height: 56)
                    Image(systemName: "wifi.router")
                        .font(.title2)
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(eero.displayName)
                            .font(.title2.bold())
                        if eero.gateway == true {
                            Text("Gateway")
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(.blue.opacity(0.2))
                                .clipShape(Capsule())
                        }
                        Circle()
                            .fill(statusColor(eero.status))
                            .frame(width: 10, height: 10)
                    }
                    HStack(spacing: 12) {
                        if let model = eero.model {
                            Text(model).font(.caption).foregroundStyle(.secondary)
                        }
                        Text("\(connectedDevices.count) connected")
                            .font(.caption).foregroundStyle(.secondary)
                        if let bars = eero.meshQualityBars {
                            HStack(spacing: 1) {
                                ForEach(0..<5) { i in
                                    Rectangle()
                                        .fill(i < bars ? Color.green : Color.gray.opacity(0.3))
                                        .frame(width: 4, height: CGFloat(4 + i * 2))
                                }
                            }
                        }
                    }
                }
                Spacer()
            }

            // Connected devices grid
            if !connectedDevices.isEmpty {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ], spacing: 8) {
                    ForEach(connectedDevices) { device in
                        deviceNode(device: device)
                    }
                }
            }

            // Disconnected (collapsed)
            if !disconnectedDevices.isEmpty {
                DisclosureGroup {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8)
                    ], spacing: 8) {
                        ForEach(disconnectedDevices) { device in
                            deviceNode(device: device)
                        }
                    }
                } label: {
                    Text("\(disconnectedDevices.count) disconnected")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(20)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
    }

    func deviceNode(device: Device) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(device.isPaused ? .orange : (device.isConnected ? .green : .gray))
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 1) {
                Text(device.displayName)
                    .font(.caption2)
                    .lineLimit(1)
                    .truncationMode(.middle)
                HStack(spacing: 4) {
                    Image(systemName: device.isWireless ? "wifi" : "cable.connector")
                        .font(.system(size: 8))
                    if let ip = device.ip {
                        Text(ip)
                            .font(.system(size: 9))
                    }
                }
                .foregroundStyle(.tertiary)
            }
            Spacer()
        }
        .padding(6)
        .background(.quaternary.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    func statusColor(_ status: String?) -> Color {
        switch status?.lowercased() {
        case "green": return .green
        case "yellow": return .yellow
        case "red": return .red
        default: return .gray
        }
    }
}
