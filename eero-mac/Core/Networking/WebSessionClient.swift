import Foundation
import WebKit

/// Makes API calls through the account.eero.com web session by executing
/// JavaScript fetch() calls in the authenticated WebView.
@MainActor
class WebSessionClient {
    private var webView: WKWebView?
    private var sessionCookies: [HTTPCookie] = []

    func setWebView(_ webView: WKWebView) {
        self.webView = webView
    }

    func setSessionCookies(_ cookies: [HTTPCookie]) {
        self.sessionCookies = cookies
    }

    /// Execute a fetch request through the webview's authenticated session
    func fetch(path: String, method: String = "GET", body: String? = nil) async throws -> String {
        guard let webView = webView else {
            throw APIError.unknown("No authenticated web session")
        }

        let bodyJS: String
        if let body = body {
            bodyJS = ", body: '\(body.replacingOccurrences(of: "'", with: "\\'"))'"
        } else {
            bodyJS = ""
        }

        let js = """
        (async () => {
            try {
                const r = await fetch('\(path)', {
                    method: '\(method)',
                    credentials: 'same-origin',
                    headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' }\(bodyJS)
                });
                const text = await r.text();
                return JSON.stringify({ status: r.status, body: text });
            } catch(e) {
                return JSON.stringify({ status: 0, body: e.toString() });
            }
        })()
        """

        let result = try await webView.evaluateJavaScript(js)
        guard let resultStr = result as? String else {
            throw APIError.unknown("Invalid JS response")
        }
        return resultStr
    }

    /// Make a request to account.eero.com's backend using the session cookies directly
    func request(url: String, method: String = "GET", body: Data? = nil) async throws -> Data {
        guard !sessionCookies.isEmpty else {
            throw APIError.unknown("No session cookies")
        }

        var urlRequest = URLRequest(url: URL(string: url)!)
        urlRequest.httpMethod = method
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("eero/3.0 (iPhone; iOS 17.0)", forHTTPHeaderField: "User-Agent")

        // Build cookie header from session cookies
        let cookieHeader = sessionCookies
            .filter { url.contains($0.domain.replacingOccurrences(of: ".", with: "", options: .anchored)) || $0.domain.contains("eero") }
            .map { "\($0.name)=\($0.value)" }
            .joined(separator: "; ")
        urlRequest.setValue(cookieHeader, forHTTPHeaderField: "Cookie")

        if let body = body {
            urlRequest.httpBody = body
        }

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.unknown("Invalid response")
        }

        debugLog("WebSession \(method) \(url) -> \(httpResponse.statusCode)")

        if httpResponse.statusCode >= 400 {
            let bodyStr = String(data: data, encoding: .utf8) ?? ""
            debugLog("WebSession error: \(bodyStr)")
            throw APIError.serverError(httpResponse.statusCode, bodyStr)
        }

        return data
    }
}
