import Foundation

@Observable
@MainActor
class ProfileDetailViewModel {
    var profile: Profile
    var isLoading = false
    var error: String?

    // DNS Policy toggles
    var safeSearch = false
    var youtubeRestricted = false
    var blockGaming = false
    var blockPornographic = false
    var blockSocial = false
    var blockStreaming = false
    var blockMessaging = false
    var blockShopping = false
    var blockViolent = false
    var blockIllegal = false

    private let profileService: ProfileService

    init(profile: Profile, profileService: ProfileService) {
        self.profile = profile
        self.profileService = profileService
        loadDNSPolicy()
    }

    private func loadDNSPolicy() {
        guard let dns = profile.dnsPolicy else { return }
        safeSearch = dns.safeSearchEnabled ?? false
        youtubeRestricted = dns.youtubeRestricted ?? false
        blockGaming = dns.blockGamingContent ?? false
        blockPornographic = dns.blockPornographicContent ?? false
        blockSocial = dns.blockSocialContent ?? false
        blockStreaming = dns.blockStreamingContent ?? false
        blockMessaging = dns.blockMessagingContent ?? false
        blockShopping = dns.blockShoppingContent ?? false
        blockViolent = dns.blockViolentContent ?? false
        blockIllegal = dns.blockIllegalContent ?? false
    }

    func saveDNSPolicy(networkId: Int) async {
        isLoading = true
        do {
            let policy = DNSPolicyUpdate(
                safeSearchEnabled: safeSearch,
                youtubeRestricted: youtubeRestricted,
                blockGamingContent: blockGaming,
                blockIllegalContent: blockIllegal,
                blockMessagingContent: blockMessaging,
                blockPornographicContent: blockPornographic,
                blockShoppingContent: blockShopping,
                blockSocialContent: blockSocial,
                blockStreamingContent: blockStreaming,
                blockViolentContent: blockViolent
            )
            try await profileService.setProfileDNSPolicy(
                networkId: networkId,
                profileId: profile.id,
                policy: policy
            )
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func togglePause(networkId: Int) async {
        do {
            try await profileService.updateProfile(
                networkId: networkId,
                profileId: profile.id,
                paused: !profile.isPaused
            )
        } catch {
            self.error = error.localizedDescription
        }
    }
}
