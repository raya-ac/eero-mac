import SwiftUI

struct ProfileDetailView: View {
    @Bindable var viewModel: ProfileDetailViewModel
    let networkId: Int?

    var body: some View {
        Form {
            Section("Profile") {
                LabeledContent("Name", value: viewModel.profile.name ?? "Unnamed")
                Toggle("Paused", isOn: Binding(
                    get: { viewModel.profile.isPaused },
                    set: { _ in
                        if let id = networkId {
                            Task { await viewModel.togglePause(networkId: id) }
                        }
                    }
                ))
            }

            Section("Content Filtering") {
                Toggle("Safe Search", isOn: $viewModel.safeSearch)
                Toggle("YouTube Restricted", isOn: $viewModel.youtubeRestricted)
                Toggle("Block Gaming", isOn: $viewModel.blockGaming)
                Toggle("Block Social Media", isOn: $viewModel.blockSocial)
                Toggle("Block Streaming", isOn: $viewModel.blockStreaming)
                Toggle("Block Messaging", isOn: $viewModel.blockMessaging)
                Toggle("Block Shopping", isOn: $viewModel.blockShopping)
                Toggle("Block Pornographic Content", isOn: $viewModel.blockPornographic)
                Toggle("Block Violent Content", isOn: $viewModel.blockViolent)
                Toggle("Block Illegal Content", isOn: $viewModel.blockIllegal)
            }

            Section {
                Button("Save Content Filters") {
                    if let id = networkId {
                        Task { await viewModel.saveDNSPolicy(networkId: id) }
                    }
                }
                .disabled(viewModel.isLoading)
            }

            if let devices = viewModel.profile.devices, !devices.isEmpty {
                Section("Devices") {
                    ForEach(devices, id: \.mac) { device in
                        Text(device.nickname ?? device.hostname ?? device.mac ?? "Unknown")
                    }
                }
            }

            if let error = viewModel.error {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle(viewModel.profile.name ?? "Profile")
    }
}
