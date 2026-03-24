import Foundation

enum APIEndpoint {
    // Auth
    case login
    case verify
    case refresh

    // Account
    case getAccount

    // Networks
    case getNetwork(id: Int)
    case rebootNetwork(id: Int)
    case runSpeedTest(id: Int)
    case getSpeedTest(id: Int)
    case updateSettings(id: Int)
    case updateGuestNetwork(id: Int)
    case updateDNS(id: Int)
    case enableDDNS(id: Int)
    case disableDDNS(id: Int)
    case setAdBlock(id: Int)
    case setNetworkDNSPolicy(id: Int)
    case triggerFirmwareUpdate(id: Int)
    case setUpdateHour(id: Int)
    case updateBackupInternet(id: Int)

    // Devices
    case getDevices(networkId: Int)
    case updateDevice(networkId: Int, mac: String)
    case pauseDevice(networkId: Int, mac: String)

    // Eeros
    case getEeros(networkId: Int)
    case rebootEero(id: Int)
    case setLED(id: Int)
    case setNightlight(id: Int)

    // Profiles
    case getProfiles(networkId: Int)
    case createProfile(networkId: Int)
    case updateProfile(networkId: Int, profileId: Int)
    case deleteProfile(networkId: Int, profileId: Int)
    case setProfileDNSPolicy(networkId: Int, profileId: Int)
    case setProfileBlockedApps(networkId: Int, profileId: Int)

    // Insights
    case getInsights(networkId: Int)
    case getDeviceInsights(networkId: Int)
    case getDataUsage(networkId: Int)

    // Thread
    case getThread(networkId: Int)
    case setThread(networkId: Int)

    // Backup
    case getBackupAPs(networkId: Int)
    case testBackupConnectivity(networkId: Int)

    var version: String {
        switch self {
        case .pauseDevice:
            return "2.3"
        default:
            return "2.2"
        }
    }

    var path: String {
        switch self {
        case .login: return "/login"
        case .verify: return "/login/verify"
        case .refresh: return "/login/refresh"
        case .getAccount: return "/account"
        case .getNetwork(let id): return "/networks/\(id)"
        case .rebootNetwork(let id): return "/networks/\(id)/reboot"
        case .runSpeedTest(let id): return "/networks/\(id)/speedtest"
        case .getSpeedTest(let id): return "/networks/\(id)/speedtest"
        case .updateSettings(let id): return "/networks/\(id)/settings"
        case .updateGuestNetwork(let id): return "/networks/\(id)/guestnetwork"
        case .updateDNS(let id): return "/networks/\(id)/dns"
        case .enableDDNS(let id): return "/networks/\(id)/ddns/enable"
        case .disableDDNS(let id): return "/networks/\(id)/ddns/disable"
        case .setAdBlock(let id): return "/networks/\(id)/dns_policies/adblock"
        case .setNetworkDNSPolicy(let id): return "/networks/\(id)/dns_policies/network"
        case .triggerFirmwareUpdate(let id): return "/networks/\(id)/updates"
        case .setUpdateHour(let id): return "/networks/\(id)/updates/preferred_update_hour"
        case .updateBackupInternet(let id): return "/networks/\(id)/backupinternet"
        case .getDevices(let id): return "/networks/\(id)/devices"
        case .updateDevice(let id, let mac): return "/networks/\(id)/devices/\(mac)"
        case .pauseDevice(let id, let mac): return "/networks/\(id)/devices/\(mac)"
        case .getEeros(let id): return "/networks/\(id)/eeros"
        case .rebootEero(let id): return "/eeros/\(id)/reboot"
        case .setLED(let id): return "/eeros/\(id)/led_action"
        case .setNightlight(let id): return "/eeros/\(id)/nightlight/settings"
        case .getProfiles(let id): return "/networks/\(id)/profiles"
        case .createProfile(let id): return "/networks/\(id)/profiles"
        case .updateProfile(let id, let pid): return "/networks/\(id)/profiles/\(pid)"
        case .deleteProfile(let id, let pid): return "/networks/\(id)/profiles/\(pid)"
        case .setProfileDNSPolicy(let id, let pid): return "/networks/\(id)/dns_policies/profiles/\(pid)"
        case .setProfileBlockedApps(let id, let pid): return "/networks/\(id)/dns_policies/profiles/\(pid)/applications/blocked"
        case .getInsights(let id): return "/networks/\(id)/insights"
        case .getDeviceInsights(let id): return "/networks/\(id)/insights/devices"
        case .getDataUsage(let id): return "/networks/\(id)/data_usage"
        case .getThread(let id): return "/networks/\(id)/thread"
        case .setThread(let id): return "/networks/\(id)/thread/enable"
        case .getBackupAPs(let id): return "/networks/\(id)/backup_access_points"
        case .testBackupConnectivity(let id): return "/networks/\(id)/backup_access_points/connectivity_check"
        }
    }

    var method: String {
        switch self {
        case .login, .verify, .refresh, .rebootNetwork, .runSpeedTest,
             .setAdBlock, .setNetworkDNSPolicy, .triggerFirmwareUpdate,
             .setUpdateHour, .rebootEero, .createProfile, .setProfileDNSPolicy,
             .setProfileBlockedApps, .testBackupConnectivity,
             .getDeviceInsights, .getDataUsage:
            return "POST"
        case .updateSettings, .updateGuestNetwork, .updateDNS, .enableDDNS,
             .disableDDNS, .updateDevice, .pauseDevice, .setLED, .setNightlight,
             .updateProfile, .setThread, .updateBackupInternet:
            return "PUT"
        case .deleteProfile:
            return "DELETE"
        default:
            return "GET"
        }
    }

    var url: URL {
        URL(string: "https://api-user.e2ro.com/\(version)\(path)")!
    }
}
