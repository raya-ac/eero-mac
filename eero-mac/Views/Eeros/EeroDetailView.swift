import SwiftUI

struct EeroDetailView: View {
    let eero: Eero
    let eeroService: EeroService
    @State private var showRebootConfirmation = false

    var body: some View {
        Form {
            Section("Device Info") {
                LabeledContent("Name", value: eero.displayName)
                if let model = eero.model {
                    LabeledContent("Model", value: model)
                }
                if let serial = eero.serial {
                    LabeledContent("Serial", value: serial)
                }
                if let version = eero.osVersion {
                    LabeledContent("Firmware", value: version)
                }
                if let ip = eero.ipAddress {
                    LabeledContent("IP Address", value: ip)
                }
                if let mac = eero.macAddress {
                    LabeledContent("MAC Address", value: mac)
                }
            }

            Section("Status") {
                LabeledContent("Status") {
                    StatusBadge(status: eero.status ?? "unknown",
                              label: eero.status?.capitalized ?? "Unknown")
                }
                if eero.gateway == true {
                    LabeledContent("Role", value: "Gateway")
                }
                if let bars = eero.meshQualityBars {
                    LabeledContent("Mesh Quality", value: "\(bars)/5")
                }
            }

            if let nightlight = eero.nightlight {
                Section("Nightlight") {
                    LabeledContent("Enabled", value: nightlight.enabled == true ? "Yes" : "No")
                    if let brightness = nightlight.brightness {
                        LabeledContent("Brightness", value: "\(brightness)%")
                    }
                }
            }

            Section {
                Button("Reboot", role: .destructive) {
                    showRebootConfirmation = true
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle(eero.displayName)
        .alert("Reboot \(eero.displayName)?", isPresented: $showRebootConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reboot", role: .destructive) {
                Task { try? await eeroService.rebootEero(id: eero.eeroId) }
            }
        } message: {
            Text("This will temporarily disconnect devices connected to this node.")
        }
    }
}
