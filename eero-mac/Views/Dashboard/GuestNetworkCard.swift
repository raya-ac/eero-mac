import SwiftUI

struct GuestNetworkCard: View {
    let guestNetwork: Network.GuestNetworkConfig?

    @State private var copiedPassword = false

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Label("Guest Network", systemImage: "person.2")
                    .font(.headline)

                if let guest = guestNetwork {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(guest.enabled == true ? .green : .red)
                            .frame(width: 8, height: 8)
                        Text(guest.enabled == true ? "Enabled" : "Disabled")
                            .font(.caption)
                            .foregroundStyle(guest.enabled == true ? .green : .secondary)
                    }

                    if guest.enabled == true {
                        if let name = guest.name {
                            LabeledContent("Network", value: name)
                                .font(.caption)
                        }

                        if let password = guest.password {
                            HStack(spacing: 4) {
                                Text("Password")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(password)
                                    .font(.caption.monospaced())
                                Button {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(password, forType: .string)
                                    copiedPassword = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                        copiedPassword = false
                                    }
                                } label: {
                                    Image(systemName: copiedPassword ? "checkmark" : "doc.on.doc")
                                        .font(.caption2)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(copiedPassword ? .green : .secondary)
                            }
                        }
                    }
                } else {
                    Text("Not configured")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
