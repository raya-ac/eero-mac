import Foundation

class InsightsService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func getInsights(networkId: Int) async throws -> InsightsResponse {
        // Insights requires query params: start, end, cadence, timezone, insight_type
        let end = Date()
        let start = end.addingTimeInterval(-30 * 24 * 60 * 60) // last 30 days
        let formatter = ISO8601DateFormatter()

        // We need to make this request manually with query params
        // For now, fetch "blocked" type which gives us blocked + malware data
        let urlStr = "https://api-user.e2ro.com/2.2/networks/\(networkId)/insights?start=\(formatter.string(from: start))&end=\(formatter.string(from: end))&cadence=daily&timezone=\(TimeZone.current.identifier)&insight_type=blocked"
        let data = try await client.requestURL(urlStr)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let response = try decoder.decode(APIResponse<InsightsResponse>.self, from: data)
        return response.data
    }

    func getDataUsage(networkId: Int) async throws -> DataUsageResponse {
        try await client.request(.getDataUsage(networkId: networkId))
    }
}
