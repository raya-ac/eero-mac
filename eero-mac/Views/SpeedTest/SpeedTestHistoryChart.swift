import SwiftUI
import Charts

struct SpeedTestHistoryChart: View {
    let tests: [SpeedTest]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Speed Test History")
                .font(.headline)

            if chartData.isEmpty {
                ContentUnavailableView("No Data", systemImage: "chart.xyaxis.line", description: Text("Run a speed test to see history."))
                    .frame(height: 220)
            } else {
                Chart {
                    ForEach(chartData) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Mbps", point.speed)
                        )
                        .foregroundStyle(by: .value("Series", point.series))
                        .interpolationMethod(.catmullRom)
                        .symbol(by: .value("Series", point.series))
                        .lineStyle(StrokeStyle(lineWidth: 2.5))

                        AreaMark(
                            x: .value("Date", point.date),
                            y: .value("Mbps", point.speed)
                        )
                        .foregroundStyle(by: .value("Series", point.series))
                        .opacity(0.08)
                    }
                }
                .chartForegroundStyleScale([
                    "Download": Color.blue,
                    "Upload": Color.green
                ])
                .chartLegend(position: .top, alignment: .trailing)
                .chartYAxisLabel("Mbps")
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 6)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        AxisValueLabel()
                    }
                }
                .frame(height: 220)
            }
        }
        .padding()
    }

    // MARK: - Data transform

    private var chartData: [SpeedDataPoint] {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let fallbackFormatter = ISO8601DateFormatter()
        fallbackFormatter.formatOptions = [.withInternetDateTime]

        func parse(_ string: String?) -> Date? {
            guard let s = string else { return nil }
            return formatter.date(from: s) ?? fallbackFormatter.date(from: s)
        }

        var points: [SpeedDataPoint] = []

        for test in tests {
            guard let date = parse(test.date) else { continue }

            if let down = test.downMbps {
                points.append(SpeedDataPoint(date: date, speed: down, series: "Download"))
            }
            if let up = test.upMbps {
                points.append(SpeedDataPoint(date: date, speed: up, series: "Upload"))
            }
        }

        return points.sorted { $0.date < $1.date }
    }
}

// MARK: - Supporting types

private struct SpeedDataPoint: Identifiable {
    let date: Date
    let speed: Double
    let series: String

    var id: String { "\(series)-\(date.timeIntervalSince1970)" }
}

extension SpeedTest: @retroactive Identifiable {
    public var id: String { date ?? UUID().uuidString }
}
