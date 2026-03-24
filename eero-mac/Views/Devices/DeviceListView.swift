import SwiftUI

struct DeviceListView: View {
    @Bindable var viewModel: DeviceListViewModel
    let networkId: Int?

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.devices.isEmpty {
                LoadingView()
            } else if let error = viewModel.error, viewModel.devices.isEmpty {
                ErrorView(message: error, onRetry: {
                    if let id = networkId { Task { await viewModel.load(networkId: id) } }
                })
            } else {
                List {
                    Section("Connected (\(viewModel.connectedDevices.count))") {
                        ForEach(viewModel.connectedDevices) { device in
                            DeviceRowView(device: device) {
                                if let id = networkId {
                                    Task { await viewModel.togglePause(device: device, networkId: id) }
                                }
                            }
                        }
                    }
                    if !viewModel.disconnectedDevices.isEmpty {
                        Section("Disconnected (\(viewModel.disconnectedDevices.count))") {
                            ForEach(viewModel.disconnectedDevices) { device in
                                DeviceRowView(device: device) {
                                    if let id = networkId {
                                        Task { await viewModel.togglePause(device: device, networkId: id) }
                                    }
                                }
                            }
                        }
                    }
                }
                .searchable(text: $viewModel.searchText, prompt: "Search devices")
            }
        }
        .navigationTitle("Devices")
        .task {
            if let id = networkId { await viewModel.load(networkId: id) }
        }
    }
}
