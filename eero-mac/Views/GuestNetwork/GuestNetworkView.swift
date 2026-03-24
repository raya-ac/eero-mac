import SwiftUI

struct GuestNetworkView: View {
    @Bindable var viewModel: GuestNetworkViewModel
    let networkId: Int?
    let network: Network?

    var body: some View {
        Form {
            Section {
                Toggle("Guest Network", isOn: Binding(
                    get: { viewModel.isEnabled },
                    set: { _ in
                        if let id = networkId {
                            Task { await viewModel.toggle(networkId: id) }
                        }
                    }
                ))
            }

            if viewModel.isEnabled {
                Section("Network") {
                    TextField("Network Name", text: $viewModel.name)
                    HStack {
                        if viewModel.showPassword {
                            TextField("Password", text: $viewModel.password)
                        } else {
                            SecureField("Password", text: $viewModel.password)
                        }
                        Button(action: { viewModel.showPassword.toggle() }) {
                            Image(systemName: viewModel.showPassword ? "eye.slash" : "eye")
                        }
                        .buttonStyle(.borderless)
                        Button(action: {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(viewModel.password, forType: .string)
                        }) {
                            Image(systemName: "doc.on.doc")
                        }
                        .buttonStyle(.borderless)
                    }
                }

                Section {
                    Button("Save Changes") {
                        if let id = networkId {
                            Task { await viewModel.save(networkId: id) }
                        }
                    }
                    .disabled(viewModel.isLoading)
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
        .navigationTitle("Guest Network")
        .onAppear {
            if let network { viewModel.load(from: network) }
        }
    }
}
