import Foundation

@Observable
@MainActor
class ProfilesViewModel {
    var profiles: [Profile] = []
    var isLoading = false
    var error: String?

    private let profileService: ProfileService

    init(profileService: ProfileService) {
        self.profileService = profileService
    }

    func load(networkId: Int) async {
        isLoading = true
        error = nil
        do {
            profiles = try await profileService.getProfiles(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func togglePause(profile: Profile, networkId: Int) async {
        do {
            try await profileService.updateProfile(
                networkId: networkId,
                profileId: profile.id,
                paused: !profile.isPaused
            )
            await load(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func delete(profile: Profile, networkId: Int) async {
        do {
            try await profileService.deleteProfile(networkId: networkId, profileId: profile.id)
            await load(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
