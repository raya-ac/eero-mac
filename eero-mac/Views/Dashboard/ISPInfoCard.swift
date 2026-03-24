import SwiftUI

struct ISPInfoCard: View {
    let geoIp: Network.GeoIP?
    let ipSettings: Network.IPSettings?

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Label("Connection", systemImage: "globe")
                    .font(.headline)

                if let geo = geoIp {
                    VStack(alignment: .leading, spacing: 4) {
                        if let isp = geo.isp {
                            LabeledContent("ISP", value: isp)
                                .font(.caption)
                        }
                        if let ip = ipSettings?.publicIp {
                            LabeledContent("Public IP", value: ip)
                                .font(.caption)
                        }
                        if let city = geo.city, let region = geo.region {
                            LabeledContent("Location", value: "\(city), \(region)")
                                .font(.caption)
                        }
                        if ipSettings?.doubleNat == true {
                            Label("Double NAT detected", systemImage: "exclamationmark.triangle")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                } else {
                    Text("Unavailable")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
