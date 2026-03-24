import SwiftUI

struct StatusBadge: View {
    let status: String
    var label: String? = nil

    var color: Color {
        switch status.lowercased() {
        case "green", "connected", "online": return .green
        case "yellow", "warning": return .yellow
        case "red", "offline", "error": return .red
        default: return .gray
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            if let label {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
