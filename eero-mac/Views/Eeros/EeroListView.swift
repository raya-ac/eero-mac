import SwiftUI

struct EeroListView: View {
    @Bindable var viewModel: EeroListViewModel
    let networkId: Int?

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.eeros.isEmpty {
                LoadingView()
            } else if let error = viewModel.error, viewModel.eeros.isEmpty {
                ErrorView(message: error, onRetry: {
                    if let id = networkId { Task { await viewModel.load(networkId: id) } }
                })
            } else {
                List(viewModel.eeros) { eero in
                    EeroRowView(eero: eero) {
                        Task { await viewModel.reboot(eero: eero) }
                    } onToggleLED: {
                        Task { await viewModel.toggleLED(eero: eero) }
                    }
                }
            }
        }
        .navigationTitle("Eero Nodes")
        .task {
            if let id = networkId { await viewModel.load(networkId: id) }
        }
    }
}
