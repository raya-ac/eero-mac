import Foundation

enum AuthState: Equatable {
    case loggedOut
    case awaitingVerification(userToken: String)
    case authenticated
}

@Observable
@MainActor
class SessionManager {
    var state: AuthState = .loggedOut

    private let authService: AuthService
    let client: APIClient

    init(client: APIClient) {
        self.client = client
        self.authService = AuthService(client: client)
    }

    func restoreSession() async {
        guard let token = KeychainHelper.load() else {
            debugLog("No keychain token, staying logged out")
            state = .loggedOut
            return
        }

        debugLog("Restoring session with token: \(String(token.prefix(20)))...")
        await client.setCookie(name: "s", value: token)

        do {
            // Validate the session by hitting /account
            let acct: Account = try await client.request(.getAccount)
            debugLog("Session restored, \(acct.networks.count) networks")
            state = .authenticated
        } catch {
            debugLog("Session restore failed: \(error)")
            // Try refresh
            do {
                try await authService.refresh()
                if let newToken = await client.getCookieValue(name: "s") {
                    try? KeychainHelper.save(token: newToken)
                }
                state = .authenticated
            } catch {
                state = .loggedOut
                KeychainHelper.delete()
            }
        }
    }

    func startLogin(identifier: String) async throws {
        let userToken = try await authService.login(identifier: identifier)
        state = .awaitingVerification(userToken: userToken)
    }

    func verifyCode(_ code: String) async throws {
        guard case .awaitingVerification(let userToken) = state else {
            debugLog("verifyCode: not in awaitingVerification state")
            return
        }
        debugLog("verifyCode: verifying with token \(String(userToken.prefix(20)))...")
        try await authService.verify(userToken: userToken, code: code)
        debugLog("verifyCode: verify succeeded")

        // Save the session cookie to keychain
        if let token = await client.getCookieValue(name: "s") {
            debugLog("verifyCode: saving token to keychain: \(String(token.prefix(20)))...")
            try? KeychainHelper.save(token: token)
        } else {
            debugLog("verifyCode: NO cookie found after verify!")
        }
        state = .authenticated
        debugLog("verifyCode: state set to authenticated")
    }

    func authenticateWithToken(_ token: String) async {
        await client.setCookie(name: "s", value: token)

        // Validate BEFORE saving to keychain
        do {
            let _: Account = try await client.request(.getAccount)
            try? KeychainHelper.save(token: token)
            state = .authenticated
        } catch {
            debugLog("Token validation failed: \(error)")
            KeychainHelper.delete()
            state = .loggedOut
        }
    }

    func logout() async {
        await authService.logout()
        state = .loggedOut
    }
}
