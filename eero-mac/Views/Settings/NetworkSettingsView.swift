import SwiftUI

struct NetworkSettingsView: View {
    @Bindable var viewModel: NetworkSettingsViewModel
    let networkId: Int?
    let network: Network?

    var body: some View {
        Form {
            Section("Wireless") {
                settingToggle("Band Steering", key: "bandSteering", value: $viewModel.bandSteering)
                settingToggle("WPA3", key: "wpa3", value: $viewModel.wpa3)
            }

            Section("Network") {
                settingToggle("UPnP", key: "upnp", value: $viewModel.upnp)
                settingToggle("IPv6", key: "ipv6", value: $viewModel.ipv6)
                settingToggle("SQM (Smart Queue Management)", key: "sqm", value: $viewModel.sqm)
            }

            Section("DNS") {
                settingToggle("DDNS", key: "ddns", value: $viewModel.ddnsEnabled)
            }

            Section("Thread") {
                settingToggle("Thread Border Router", key: "thread", value: $viewModel.threadEnabled)
            }

            Section("Firmware") {
                if let firmware = viewModel.targetFirmware {
                    LabeledContent("Target Version", value: firmware)
                }
                LabeledContent("Preferred Update Hour", value: "\(viewModel.preferredUpdateHour):00")
                if viewModel.updateRequired {
                    Button("Update Now") {
                        if let id = networkId {
                            Task { await viewModel.triggerUpdate(networkId: id) }
                        }
                    }
                }
            }

            if let error = viewModel.error {
                Section {
                    Text(error).foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
        .onAppear {
            if let network { viewModel.load(from: network) }
        }
    }

    private func settingToggle(_ label: String, key: String, value: Binding<Bool>) -> some View {
        Toggle(label, isOn: Binding(
            get: { value.wrappedValue },
            set: { newValue in
                value.wrappedValue = newValue
                if let id = networkId {
                    Task { await viewModel.saveSetting(networkId: id, key: key, value: newValue) }
                }
            }
        ))
    }
}
