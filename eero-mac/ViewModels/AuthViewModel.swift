import Foundation

@Observable
@MainActor
class AuthViewModel {
    var identifier = ""
    var verificationCode = ""
    var isLoading = false
    var error: String?

    private let sessionManager: SessionManager

    init(sessionManager: SessionManager) {
        self.sessionManager = sessionManager
    }

    func login() async {
        guard !identifier.isEmpty else { return }
        isLoading = true
        error = nil
        do {
            try await sessionManager.startLogin(identifier: identifier)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func verify() async {
        guard !verificationCode.isEmpty else { return }
        isLoading = true
        error = nil
        do {
            try await sessionManager.verifyCode(verificationCode)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}
