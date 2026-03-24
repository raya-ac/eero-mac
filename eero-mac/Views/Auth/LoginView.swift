import SwiftUI

struct LoginView: View {
    @Bindable var viewModel: AuthViewModel
    @State private var showInfo = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 8) {
                Image(systemName: "wifi.router")
                    .font(.system(size: 48))
                    .foregroundStyle(.blue)
                Text("eero")
                    .font(.largeTitle.bold())
                Text("Sign in to manage your network")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 16) {
                TextField("Email or phone number", text: $viewModel.identifier)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 300)
                    .onSubmit { Task { await viewModel.login() } }

                Button(action: { Task { await viewModel.login() } }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Text("Next")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.identifier.isEmpty || viewModel.isLoading)
            }

            if let error = viewModel.error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Spacer()

            Button(action: { showInfo = true }) {
                Label("Using Amazon login?", systemImage: "questionmark.circle")
                    .font(.caption)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .padding(.bottom, 16)
        }
        .padding(40)
        .frame(minWidth: 500, minHeight: 400)
        .sheet(isPresented: $showInfo) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Amazon Login")
                    .font(.title2.bold())

                Text("The eero API requires a direct email/phone login. If you use Amazon to sign in to eero, you'll need to set up a secondary admin account:")
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 8) {
                    Label("Open the eero app on your phone", systemImage: "1.circle.fill")
                    Label("Go to Settings → Invite another admin", systemImage: "2.circle.fill")
                    Label("Enter a different email address", systemImage: "3.circle.fill")
                    Label("Accept the invite from that email", systemImage: "4.circle.fill")
                    Label("Use that email to sign in here", systemImage: "5.circle.fill")
                }
                .font(.callout)

                Text("The secondary admin has full access to manage your network.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack {
                    Spacer()
                    Button("Got it") { showInfo = false }
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding(24)
            .frame(width: 400)
        }
    }
}
