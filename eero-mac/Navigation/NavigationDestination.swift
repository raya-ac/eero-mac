import SwiftUI

enum SidebarItem: String, CaseIterable, Identifiable {
    case home
    case topology
    case devices
    case activity
    case eeros
    case speedTest
    case guestNetwork
    case profiles
    case settings
    case insights

    var id: String { rawValue }

    var label: String {
        switch self {
        case .home: return "Home"
        case .topology: return "Topology"
        case .devices: return "Devices"
        case .activity: return "Activity"
        case .eeros: return "Eero Nodes"
        case .speedTest: return "Speed Test"
        case .guestNetwork: return "Guest Network"
        case .profiles: return "Profiles"
        case .settings: return "Settings"
        case .insights: return "Insights"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house"
        case .topology: return "point.3.connected.trianglepath.dotted"
        case .devices: return "laptopcomputer"
        case .activity: return "clock.arrow.circlepath"
        case .eeros: return "wifi.router"
        case .speedTest: return "speedometer"
        case .guestNetwork: return "person.2"
        case .profiles: return "person.crop.circle"
        case .settings: return "gear"
        case .insights: return "chart.bar"
        }
    }

    var shortcutKey: String {
        switch self {
        case .home: return "1"
        case .devices: return "2"
        case .eeros: return "3"
        case .speedTest: return "4"
        case .guestNetwork: return "5"
        case .profiles: return "6"
        case .settings: return "7"
        case .insights: return "8"
        case .topology: return "9"
        case .activity: return "0"
        }
    }
}
