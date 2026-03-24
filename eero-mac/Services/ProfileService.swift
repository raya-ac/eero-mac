import Foundation

class ProfileService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func getProfiles(networkId: Int) async throws -> [Profile] {
        try await client.request(.getProfiles(networkId: networkId))
    }

    func updateProfile(networkId: Int, profileId: Int, paused: Bool) async throws {
        let body = ProfilePauseUpdate(paused: paused)
        _ = try await client.requestRaw(.updateProfile(networkId: networkId, profileId: profileId), body: body)
    }

    func deleteProfile(networkId: Int, profileId: Int) async throws {
        _ = try await client.requestRaw(.deleteProfile(networkId: networkId, profileId: profileId))
    }

    func setProfileDNSPolicy(networkId: Int, profileId: Int, policy: DNSPolicyUpdate) async throws {
        _ = try await client.requestRaw(.setProfileDNSPolicy(networkId: networkId, profileId: profileId), body: policy)
    }

    func setBlockedApps(networkId: Int, profileId: Int, apps: [String]) async throws {
        _ = try await client.requestRaw(.setProfileBlockedApps(networkId: networkId, profileId: profileId), body: apps)
    }
}

private struct ProfilePauseUpdate: Encodable {
    let paused: Bool
}

struct DNSPolicyUpdate: Encodable {
    var safeSearchEnabled: Bool?
    var youtubeRestricted: Bool?
    var blockGamingContent: Bool?
    var blockIllegalContent: Bool?
    var blockMessagingContent: Bool?
    var blockPornographicContent: Bool?
    var blockShoppingContent: Bool?
    var blockSocialContent: Bool?
    var blockStreamingContent: Bool?
    var blockViolentContent: Bool?
}
