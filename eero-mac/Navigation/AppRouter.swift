import Foundation

@Observable
@MainActor
class AppRouter {
    var selectedSidebar: SidebarItem? = .home
    var networkId: Int?
}
