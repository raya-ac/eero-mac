import Foundation

@Observable
@MainActor
class InsightsViewModel {
    var insights: InsightsResponse?
    var dataUsage: DataUsageResponse?
    var dnsPoliciesEnabled = false
    var blockMalware = false
    var isLoading = false
    var error: String?

    private let insightsService: InsightsService
    private let securityService: SecurityService

    init(insightsService: InsightsService, securityService: SecurityService) {
        self.insightsService = insightsService
        self.securityService = securityService
    }

    func load(networkId: Int) async {
        isLoading = true
        error = nil
        do {
            insights = try await insightsService.getInsights(networkId: networkId)
        } catch {
            debugLog("Insights fetch error: \(error)")
        }
        do {
            dataUsage = try await insightsService.getDataUsage(networkId: networkId)
        } catch {
            debugLog("Data usage fetch error (may not be available): \(error)")
        }
        if insights == nil && dataUsage == nil {
            self.error = "Insights data not available"
        }
        isLoading = false
    }

    func loadFromNetwork(_ network: Network) {
        dnsPoliciesEnabled = network.premiumDns?.dnsPoliciesEnabled ?? false
        blockMalware = network.premiumDns?.anyPoliciesEnabledForNetwork ?? false
    }

    func toggleAdBlock(networkId: Int) async {
        dnsPoliciesEnabled.toggle()
        do {
            try await securityService.setAdBlock(networkId: networkId, enabled: dnsPoliciesEnabled)
        } catch {
            dnsPoliciesEnabled.toggle()
            self.error = error.localizedDescription
        }
    }

    func toggleMalwareBlock(networkId: Int) async {
        blockMalware.toggle()
        do {
            try await securityService.setNetworkDNSPolicy(networkId: networkId, blockMalware: blockMalware)
        } catch {
            blockMalware.toggle()
            self.error = error.localizedDescription
        }
    }
}
