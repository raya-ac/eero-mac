import SwiftUI

struct SpeedTestView: View {
    @Bindable var viewModel: SpeedTestViewModel
    let networkId: Int?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Gauge + Results
                HStack(spacing: 32) {
                    SpeedGaugeView(
                        value: viewModel.latestResult?.downMbps ?? 0,
                        maxValue: 1000,
                        label: "Download",
                        isRunning: viewModel.isRunning,
                        color: .blue
                    )
                    .frame(width: 200, height: 200)

                    SpeedGaugeView(
                        value: viewModel.latestResult?.upMbps ?? 0,
                        maxValue: 200,
                        label: "Upload",
                        isRunning: viewModel.isRunning,
                        color: .green
                    )
                    .frame(width: 200, height: 200)
                }
                .padding(.top, 16)

                if let result = viewModel.latestResult, !viewModel.isRunning {
                    if let date = result.date {
                        Text(date)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                // Run button
                Button(action: {
                    if let id = networkId {
                        Task { await viewModel.runTest(networkId: id) }
                    }
                }) {
                    if viewModel.isRunning {
                        HStack(spacing: 8) {
                            ProgressView()
                                .controlSize(.small)
                            Text("Running...")
                        }
                    } else {
                        Label("Run Speed Test", systemImage: "speedometer")
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(viewModel.isRunning || networkId == nil)
                .keyboardShortcut("s", modifiers: .command)

                if let error = viewModel.error {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                // History chart
                if !viewModel.allTests.isEmpty {
                    Divider()
                        .padding(.horizontal)

                    SpeedTestHistoryChart(tests: viewModel.allTests)
                        .frame(height: 250)
                        .padding(.horizontal)
                }
            }
            .padding()
        }
        .task {
            if let id = networkId {
                await viewModel.loadLatest(networkId: id)
                await viewModel.loadHistory(networkId: id)
            }
        }
    }
}
