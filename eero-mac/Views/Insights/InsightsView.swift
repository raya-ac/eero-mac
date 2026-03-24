import SwiftUI
import Charts

struct InsightsView: View {
    @Bindable var viewModel: InsightsViewModel
    let networkId: Int?
    let network: Network?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Security toggles
                GroupBox("eero Secure") {
                    VStack(spacing: 8) {
                        Toggle("Ad Blocking", isOn: Binding(
                            get: { viewModel.dnsPoliciesEnabled },
                            set: { _ in
                                if let id = networkId {
                                    Task { await viewModel.toggleAdBlock(networkId: id) }
                                }
                            }
                        ))
                        Toggle("Malware & Threat Blocking", isOn: Binding(
                            get: { viewModel.blockMalware },
                            set: { _ in
                                if let id = networkId {
                                    Task { await viewModel.toggleMalwareBlock(networkId: id) }
                                }
                            }
                        ))
                    }
                    .padding(.vertical, 4)
                }

                // Stats
                if let insights = viewModel.insights {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        statCard("Threats Blocked", count: insights.blockedCount, color: .red)
                        statCard("Malware Blocked", count: insights.malwareCount, color: .orange)
                    }
                }

                // Data usage chart
                if let usage = viewModel.dataUsage, let series = usage.timeSeries, !series.isEmpty {
                    GroupBox("Data Usage") {
                        Chart(series) { point in
                            BarMark(
                                x: .value("Date", point.date ?? ""),
                                y: .value("Download", point.download ?? 0)
                            )
                            .foregroundStyle(.blue)
                            BarMark(
                                x: .value("Date", point.date ?? ""),
                                y: .value("Upload", point.upload ?? 0)
                            )
                            .foregroundStyle(.green)
                        }
                        .frame(height: 200)
                    }
                }

                if let error = viewModel.error {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Insights")
        .task {
            if let network { viewModel.loadFromNetwork(network) }
            if let id = networkId { await viewModel.load(networkId: id) }
        }
    }

    private func statCard(_ title: String, count: Int, color: Color) -> some View {
        GroupBox {
            VStack(spacing: 4) {
                Text("\(count)")
                    .font(.title.bold())
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
