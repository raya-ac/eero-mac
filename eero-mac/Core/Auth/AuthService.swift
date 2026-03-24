import Foundation

class AuthService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func login(identifier: String) async throws -> String {
        let body = LoginRequest(login: identifier)
        let data = try await client.requestRaw(.login, body: body)
        let responseStr = String(data: data, encoding: .utf8) ?? "empty"
        debugLog("login response: \(responseStr)")

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        // Token can be at top level OR inside "data" envelope
        if let userToken = json?["user_token"] as? String {
            return userToken
        }
        if let dataObj = json?["data"] as? [String: Any],
           let userToken = dataObj["user_token"] as? String {
            return userToken
        }
        throw APIError.unknown("No user_token in login response: \(responseStr)")
    }

    func verify(userToken: String, code: String) async throws {
        await client.setCookie(name: "s", value: userToken)
        let body = VerifyRequest(code: code)
        let data = try await client.requestRaw(.verify, body: body)
        // Check for updated token in response (top level or nested)
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let newToken = json["user_token"] as? String {
                await client.setCookie(name: "s", value: newToken)
            } else if let dataObj = json["data"] as? [String: Any],
                      let newToken = dataObj["user_token"] as? String {
                await client.setCookie(name: "s", value: newToken)
            }
        }
    }

    func refresh() async throws {
        _ = try await client.requestRaw(.refresh)
    }

    func logout() async {
        await client.clearCookies()
        KeychainHelper.delete()
    }
}

private struct LoginRequest: Encodable {
    let login: String
}

private struct VerifyRequest: Encodable {
    let code: String
}
