import SwiftUI

@main
struct EeroMacApp: App {
    @State private var sessionManager: SessionManager
    @State private var router = AppRouter()

    // Services
    private let networkService: NetworkService
    private let deviceService: DeviceService
    private let eeroService: EeroService
    private let speedTestService: SpeedTestService
    private let profileService: ProfileService
    private let securityService: SecurityService
    private let insightsService: InsightsService
    private let threadService: ThreadService
    private let notificationService = NotificationService()

    // ViewModels
    @State private var authVM: AuthViewModel
    @State private var dashboardVM: DashboardViewModel
    @State private var deviceListVM: DeviceListViewModel
    @State private var eeroListVM: EeroListViewModel
    @State private var speedTestVM: SpeedTestViewModel
    @State private var guestNetworkVM: GuestNetworkViewModel
    @State private var profilesVM: ProfilesViewModel
    @State private var settingsVM: NetworkSettingsViewModel
    @State private var insightsVM: InsightsViewModel
    @State private var topologyVM: TopologyViewModel
    @State private var menuBarVM: MenuBarViewModel

    // Trackers
    @State private var activityTracker = DeviceActivityTracker()

    init() {
        let client = APIClient()

        let networkSvc = NetworkService(client: client)
        let deviceSvc = DeviceService(client: client)
        let eeroSvc = EeroService(client: client)
        let speedTestSvc = SpeedTestService(client: client)
        let profileSvc = ProfileService(client: client)
        let securitySvc = SecurityService(client: client)
        let insightsSvc = InsightsService(client: client)
        let threadSvc = ThreadService(client: client)

        self.networkService = networkSvc
        self.deviceService = deviceSvc
        self.eeroService = eeroSvc
        self.speedTestService = speedTestSvc
        self.profileService = profileSvc
        self.securityService = securitySvc
        self.insightsService = insightsSvc
        self.threadService = threadSvc

        let sm = SessionManager(client: client)
        _sessionManager = State(initialValue: sm)
        _authVM = State(initialValue: AuthViewModel(sessionManager: sm))
        _dashboardVM = State(initialValue: DashboardViewModel(networkService: networkSvc))
        _deviceListVM = State(initialValue: DeviceListViewModel(deviceService: deviceSvc))
        _eeroListVM = State(initialValue: EeroListViewModel(eeroService: eeroSvc))
        _speedTestVM = State(initialValue: SpeedTestViewModel(speedTestService: speedTestSvc))
        _guestNetworkVM = State(initialValue: GuestNetworkViewModel(networkService: networkSvc))
        _profilesVM = State(initialValue: ProfilesViewModel(profileService: profileSvc))
        _settingsVM = State(initialValue: NetworkSettingsViewModel(networkService: networkSvc, threadService: threadSvc))
        _insightsVM = State(initialValue: InsightsViewModel(insightsService: insightsSvc, securityService: securitySvc))
        _topologyVM = State(initialValue: TopologyViewModel(eeroService: eeroSvc, deviceService: deviceSvc))
        _menuBarVM = State(initialValue: MenuBarViewModel(networkService: networkSvc, deviceService: deviceSvc))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch sessionManager.state {
                case .loggedOut:
                    LoginView(viewModel: authVM)
                case .awaitingVerification:
                    VerificationView(viewModel: authVM) {
                        Task { await sessionManager.logout() }
                    }
                case .authenticated:
                    MainContentView(
                        router: router,
                        dashboardVM: dashboardVM,
                        deviceListVM: deviceListVM,
                        eeroListVM: eeroListVM,
                        speedTestVM: speedTestVM,
                        guestNetworkVM: guestNetworkVM,
                        profilesVM: profilesVM,
                        settingsVM: settingsVM,
                        insightsVM: insightsVM,
                        topologyVM: topologyVM,
                        deviceService: deviceService,
                        eeroService: eeroService,
                        profileService: profileService,
                        activityTracker: activityTracker,
                        onLogout: { Task { await sessionManager.logout() } }
                    )
                    .onAppear {
                        menuBarVM.startPolling()
                        notificationService.requestPermission()
                    }
                }
            }
            .frame(minWidth: 900, minHeight: 600)
            .task {
                await sessionManager.restoreSession()
            }
        }
        .defaultSize(width: 1100, height: 750)

        // Menu Bar Extra
        MenuBarExtra {
            MenuBarView(viewModel: menuBarVM)
        } label: {
            Image(systemName: menuBarVM.isOnline ? "wifi" : "wifi.slash")
        }
    }
}
