import SwiftUI

struct ProfilesListView: View {
    @Bindable var viewModel: ProfilesViewModel
    let networkId: Int?
    let profileService: ProfileService

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.profiles.isEmpty {
                LoadingView()
            } else if let error = viewModel.error, viewModel.profiles.isEmpty {
                ErrorView(message: error, onRetry: {
                    if let id = networkId { Task { await viewModel.load(networkId: id) } }
                })
            } else if viewModel.profiles.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "person.crop.circle")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("No profiles")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(viewModel.profiles) { profile in
                    NavigationLink(value: profile.id) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(profile.name ?? "Unnamed Profile")
                                    .font(.body)
                                Text("\(profile.devices?.count ?? 0) device(s)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if profile.isPaused {
                                Text("Paused")
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(.orange.opacity(0.2))
                                    .clipShape(Capsule())
                            }
                            Button(action: {
                                if let id = networkId {
                                    Task { await viewModel.togglePause(profile: profile, networkId: id) }
                                }
                            }) {
                                Image(systemName: profile.isPaused ? "play.fill" : "pause.fill")
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }
            }
        }
        .navigationTitle("Profiles")
        .task {
            if let id = networkId { await viewModel.load(networkId: id) }
        }
    }
}
