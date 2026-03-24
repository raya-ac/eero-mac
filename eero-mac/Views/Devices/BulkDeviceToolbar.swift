import SwiftUI

struct BulkDeviceToolbar: View {
    @Binding var isSelectionMode: Bool
    @Binding var selectedMACs: Set<String>
    let totalCount: Int
    let onPauseSelected: () -> Void
    let onUnpauseSelected: () -> Void
    let onSelectAll: () -> Void
    let onDeselectAll: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Toggle(isOn: $isSelectionMode) {
                Label("Select", systemImage: "checkmark.circle")
            }
            .toggleStyle(.button)

            if isSelectionMode {
                Divider()
                    .frame(height: 20)

                Button(action: onSelectAll) {
                    Label("All", systemImage: "checkmark.circle.fill")
                }

                Button(action: onDeselectAll) {
                    Label("None", systemImage: "circle")
                }

                Divider()
                    .frame(height: 20)

                Text("\(selectedMACs.count) selected")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()

                Spacer()

                Button(action: onPauseSelected) {
                    Label("Pause", systemImage: "pause.circle")
                }
                .disabled(selectedMACs.isEmpty)

                Button(action: onUnpauseSelected) {
                    Label("Unpause", systemImage: "play.circle")
                }
                .disabled(selectedMACs.isEmpty)
            } else {
                Spacer()
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .onChange(of: isSelectionMode) {
            if !isSelectionMode {
                selectedMACs.removeAll()
            }
        }
    }
}

