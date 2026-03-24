import SwiftUI

struct DeviceActivityTimelineView: View {
    let tracker: DeviceActivityTracker

    var body: some View {
        Group {
            if tracker.events.isEmpty {
                ContentUnavailableView(
                    "No Activity Yet",
                    systemImage: "clock",
                    description: Text("Device connect and disconnect events will appear here.")
                )
            } else {
                List {
                    ForEach(groupedByDay, id: \.date) { section in
                        Section {
                            ForEach(section.events) { event in
                                EventRow(event: event)
                            }
                        } header: {
                            Text(section.title)
                        }
                    }
                }
            }
        }
        .navigationTitle("Device Activity")
    }

    // MARK: - Grouping

    private struct DaySection {
        let date: Date
        let title: String
        let events: [DeviceEvent]
    }

    private var groupedByDay: [DaySection] {
        let calendar = Calendar.current
        let sorted = tracker.events.sorted { $0.timestamp > $1.timestamp }

        let grouped = Dictionary(grouping: sorted) { event in
            calendar.startOfDay(for: event.timestamp)
        }

        return grouped
            .sorted { $0.key > $1.key }
            .map { date, events in
                let title: String
                if calendar.isDateInToday(date) {
                    title = "Today"
                } else if calendar.isDateInYesterday(date) {
                    title = "Yesterday"
                } else {
                    title = date.formatted(date: .abbreviated, time: .omitted)
                }
                return DaySection(date: date, title: title, events: events)
            }
    }
}

// MARK: - Event Row

private struct EventRow: View {
    let event: DeviceEvent

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: event.eventType == .connected ? "arrow.up" : "arrow.down")
                .foregroundStyle(event.eventType == .connected ? .green : .red)
                .fontWeight(.semibold)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(event.displayName)
                    .fontWeight(.medium)
                Text(event.eventType == .connected ? "Connected" : "Disconnected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(event.timestamp, style: .relative)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

