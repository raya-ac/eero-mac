import SwiftUI

struct DashboardView: View {
    @Bindable var viewModel: DashboardViewModel

    @State private var lastUpdated: Date?
    @State private var timerTick = 0

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        contentView
            .task {
                debugLog("DashboardView .task fired")
                await viewModel.load()
                lastUpdated = Date()
                // Start auto-refresh loop
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(30))
                    guard !Task.isCancelled else { break }
                    await viewModel.refresh()
                    lastUpdated = Date()
                    timerTick += 1
                }
            }
    }

    @ViewBuilder
    var contentView: some View {
        if let network = viewModel.network {
            ScrollView {
                VStack(spacing: 16) {
                    headerSection(network: network)
                    passwordRow(network: network)
                    cardsGrid(network: network)
                }
                .padding(.vertical)
            }
        } else if let error = viewModel.error {
            ErrorView(message: error, onRetry: { Task { await viewModel.load() } })
        } else {
            LoadingView(message: "Loading network...")
        }
    }

    // MARK: - Header

    @ViewBuilder
    private func headerSection(network: Network) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    Text(network.name ?? "My Network")
                        .font(.title.bold())

                    StatusBadge(
                        status: network.health?.internet?.status ?? "unknown",
                        label: network.health?.internet?.status?.capitalized ?? "Unknown"
                    )
                }

                if let lastUpdated {
                    TimelineView(.periodic(from: .now, by: 15)) { _ in
                        Text("Last updated \(lastUpdated, format: .relative(presentation: .named))")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Spacer()

            Button {
                Task {
                    await viewModel.refresh()
                    lastUpdated = Date()
                }
            } label: {
                Image(systemName: "arrow.clockwise")
            }
            .help("Refresh")
        }
        .padding(.horizontal)
    }

    // MARK: - Password Row

    @ViewBuilder
    private func passwordRow(network: Network) -> some View {
        if let password = network.password {
            HStack(spacing: 8) {
                Image(systemName: "key.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("WiFi Password")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if viewModel.showPassword {
                    Text(password)
                        .font(.caption.monospaced())
                        .textSelection(.enabled)
                } else {
                    Text(String(repeating: "\u{2022}", count: 12))
                        .font(.caption)
                }

                Button {
                    viewModel.showPassword.toggle()
                } label: {
                    Image(systemName: viewModel.showPassword ? "eye.slash" : "eye")
                        .font(.caption)
                }
                .buttonStyle(.plain)
                .help(viewModel.showPassword ? "Hide password" : "Show password")

                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(password, forType: .string)
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                }
                .buttonStyle(.plain)
                .help("Copy password")

                Spacer()
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Cards Grid

    @ViewBuilder
    private func cardsGrid(network: Network) -> some View {
        LazyVGrid(columns: columns, spacing: 12) {
            NetworkHealthCard(health: network.health)
            SpeedSummaryCard(speed: network.speed)
            ISPInfoCard(geoIp: network.geoIp, ipSettings: network.ipSettings)

            DeviceCountCard(
                connectedCount: network.clients?.count ?? 0,
                wirelessCount: max(0, (network.clients?.count ?? 0) - wiredEstimate(network)),
                wiredCount: wiredEstimate(network)
            )

            EeroNodesCard(eeros: eeroNodes(from: network))
            GuestNetworkCard(guestNetwork: network.guestNetwork)
        }
        .padding(.horizontal)
    }

    // MARK: - Helpers

    private func wiredEstimate(_ network: Network) -> Int {
        // Without per-device data on the dashboard, approximate from eero list
        // If full device list is unavailable, show 0 wired
        0
    }

    private func eeroNodes(from network: Network) -> [Eero] {
        // Convert EeroSummary to Eero-like objects for the card
        // The card accepts [Eero] but we can build from summaries
        guard let summaries = network.eeros?.data else { return [] }
        return summaries.map { summary in
            Eero(
                url: summary.url,
                serial: summary.serial,
                model: summary.model,
                modelNumber: nil,
                status: summary.status,
                osVersion: nil,
                macAddress: nil,
                ipAddress: nil,
                meshQualityBars: summary.meshQualityBars,
                gateway: summary.gateway,
                location: summary.location,
                ledOn: nil,
                nightlight: nil
            )
        }
    }
}
