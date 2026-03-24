import Foundation

struct InsightsResponse: Decodable {
    let networkId: Int?
    let start: String?
    let end: String?
    let series: [InsightsSeries]?

    struct InsightsSeries: Decodable, Identifiable {
        let insightType: String?
        let sum: Int?
        let values: [InsightsValue]?

        var id: String { insightType ?? UUID().uuidString }
    }

    struct InsightsValue: Decodable {
        let time: String?
        let value: Int?
    }

    var blockedCount: Int {
        series?.first(where: { $0.insightType == "blocked" })?.sum ?? 0
    }

    var malwareCount: Int {
        series?.first(where: { $0.insightType == "malware" })?.sum ?? 0
    }
}

struct DataUsageResponse: Decodable {
    let upload: Double?
    let download: Double?
    let timeSeries: [DataPoint]?

    struct DataPoint: Decodable, Identifiable {
        let date: String?
        let upload: Double?
        let download: Double?

        var id: String { date ?? UUID().uuidString }
    }
}
