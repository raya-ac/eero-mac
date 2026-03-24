import SwiftUI

struct MainContentView: View {
    @Bindable var router: AppRouter
    @Bindable var dashboardVM: DashboardViewModel
    @Bindable var deviceListVM: DeviceListViewModel
    @Bindable var eeroListVM: EeroListViewModel
    @Bindable var speedTestVM: SpeedTestViewModel
    @Bindable var guestNetworkVM: GuestNetworkViewModel
    @Bindable var profilesVM: ProfilesViewModel
    @Bindable var settingsVM: NetworkSettingsViewModel
    @Bindable var insightsVM: InsightsViewModel
    @Bindable var topologyVM: TopologyViewModel

    let deviceService: DeviceService
    let eeroService: EeroService
    let profileService: ProfileService
    let activityTracker: DeviceActivityTracker
    var onLogout: (() -> Void)? = nil

    @State private var selected: SidebarItem = .home

    var body: some View {
        HStack(spacing: 0) {
            // Sidebar
            VStack(alignment: .leading, spacing: 0) {
                ForEach(SidebarItem.allCases) { item in
                    Button(action: { selected = item }) {
                        HStack {
                            Label(item.label, systemImage: item.icon)
                            Spacer()
                            Text("\u{2318}\(item.shortcutKey)")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(selected == item ? Color.accentColor.opacity(0.2) : Color.clear)
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 8)
                    .keyboardShortcut(KeyEquivalent(Character(item.shortcutKey)), modifiers: .command)
                }
                Spacer()
                if let onLogout {
                    Divider()
                    Button(action: onLogout) {
                        Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                }
            }
            .frame(width: 200)
            .padding(.top, 12)
            .background(.background)

            Divider()

            // Detail
            Group {
                switch selected {
                case .home:
                    DashboardView(viewModel: dashboardVM)
                case .topology:
                    TopologyMapView(viewModel: topologyVM, networkId: router.networkId ?? 0)
                case .devices:
                    DeviceListView(viewModel: deviceListVM, networkId: router.networkId)
                case .activity:
                    DeviceActivityTimelineView(tracker: activityTracker)
                case .eeros:
                    EeroListView(viewModel: eeroListVM, networkId: router.networkId)
                case .speedTest:
                    SpeedTestView(viewModel: speedTestVM, networkId: router.networkId)
                case .guestNetwork:
                    GuestNetworkView(viewModel: guestNetworkVM, networkId: router.networkId, network: dashboardVM.network)
                case .profiles:
                    ProfilesListView(viewModel: profilesVM, networkId: router.networkId, profileService: profileService)
                case .settings:
                    NetworkSettingsView(viewModel: settingsVM, networkId: router.networkId, network: dashboardVM.network)
                case .insights:
                    InsightsView(viewModel: insightsVM, networkId: router.networkId, network: dashboardVM.network)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onChange(of: dashboardVM.networkId) { _, newValue in
            router.networkId = newValue
        }
    }
}
