import SwiftUI
import WebKit

struct AmazonLoginView: View {
    let onSessionToken: (String) -> Void
    let onWebSession: (([HTTPCookie]) -> Void)?

    init(onSessionToken: @escaping (String) -> Void, onWebSession: (([HTTPCookie]) -> Void)? = nil) {
        self.onSessionToken = onSessionToken
        self.onWebSession = onWebSession
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "wifi.router")
                    .font(.title2)
                    .foregroundStyle(.blue)
                Text("Sign in with your Amazon account")
                    .font(.headline)
                Spacer()
            }
            .padding()

            EeroWebView(onSessionToken: onSessionToken, onWebSession: onWebSession)
        }
        .frame(minWidth: 500, minHeight: 600)
    }
}

struct EeroWebView: NSViewRepresentable {
    let onSessionToken: (String) -> Void
    let onWebSession: (([HTTPCookie]) -> Void)?

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()

        // Add script message handler to receive token from JS
        let contentController = config.userContentController
        contentController.add(context.coordinator, name: "eeroToken")

        // Inject script to capture tokens
        let script = WKUserScript(source: """
            // Intercept fetch requests
            const originalFetch = window.fetch;
            window.fetch = function(...args) {
                return originalFetch.apply(this, args).then(response => {
                    const url = typeof args[0] === 'string' ? args[0] : args[0]?.url || '';
                    if (url.includes('e2ro.com') || url.includes('/api/')) {
                        // Clone and read the response
                        response.clone().text().then(body => {
                            window.webkit.messageHandlers.eeroToken.postMessage({
                                type: 'fetch',
                                url: url,
                                headers: Object.fromEntries((args[1]?.headers || new Headers()).entries?.() || []),
                                body: body.substring(0, 500)
                            });
                        });
                    }
                    return response;
                });
            };

            // Intercept XMLHttpRequest
            const originalOpen = XMLHttpRequest.prototype.open;
            const originalSetHeader = XMLHttpRequest.prototype.setRequestHeader;
            const originalSend = XMLHttpRequest.prototype.send;
            XMLHttpRequest.prototype.open = function(method, url) {
                this._url = url;
                this._headers = {};
                return originalOpen.apply(this, arguments);
            };
            XMLHttpRequest.prototype.setRequestHeader = function(name, value) {
                this._headers[name] = value;
                return originalSetHeader.apply(this, arguments);
            };
            XMLHttpRequest.prototype.send = function() {
                this.addEventListener('load', function() {
                    if (this._url && (this._url.includes('e2ro.com') || this._url.includes('/api/'))) {
                        window.webkit.messageHandlers.eeroToken.postMessage({
                            type: 'xhr',
                            url: this._url,
                            headers: this._headers,
                            body: this.responseText.substring(0, 500)
                        });
                    }
                });
                return originalSend.apply(this, arguments);
            };

            // Also check localStorage and sessionStorage
            setTimeout(() => {
                const storageData = {};
                for (let i = 0; i < localStorage.length; i++) {
                    const key = localStorage.key(i);
                    storageData[key] = localStorage.getItem(key)?.substring(0, 100);
                }
                for (let i = 0; i < sessionStorage.length; i++) {
                    const key = sessionStorage.key(i);
                    storageData['session_' + key] = sessionStorage.getItem(key)?.substring(0, 100);
                }
                window.webkit.messageHandlers.eeroToken.postMessage({
                    type: 'storage',
                    data: storageData
                });
            }, 2000);
            """, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        contentController.addUserScript(script)

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator

        // Use account.eero.com login (which does Amazon OpenID)
        // After login, we'll try eero's SSO service to get an API token
        let url = URL(string: "https://account.eero.com/login")!
        debugLog("Loading eero login page")
        webView.load(URLRequest(url: url))

        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onSessionToken: onSessionToken, onWebSession: onWebSession)
    }

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        let onSessionToken: (String) -> Void
        let onWebSession: (([HTTPCookie]) -> Void)?
        private var hasExtractedToken = false
        private var hasProbed = false
        private var capturedClientId: String?
        var deviceSerial: String = ""

        init(onSessionToken: @escaping (String) -> Void, onWebSession: (([HTTPCookie]) -> Void)?) {
            self.onSessionToken = onSessionToken
            self.onWebSession = onWebSession
        }

        // Handle messages from injected JavaScript
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any] else { return }
            let type = body["type"] as? String ?? ""
            debugLog("JS message [\(type)]: \(body)")

            // Look for eero API token in intercepted requests
            if let headers = body["headers"] as? [String: String] {
                // Check for cookie header containing s=
                if let cookie = headers["Cookie"] ?? headers["cookie"],
                   cookie.contains("s=") {
                    let token = cookie.components(separatedBy: "s=").last?.components(separatedBy: ";").first ?? ""
                    if !token.isEmpty && !hasExtractedToken {
                        hasExtractedToken = true
                        debugLog("Found API token from intercepted request: \(String(token.prefix(20)))...")
                        DispatchQueue.main.async { self.onSessionToken(token) }
                    }
                }
            }

            // Check response bodies for user_token
            if let responseBody = body["body"] as? String, responseBody.contains("user_token") {
                debugLog("Found user_token in response body")
                if let data = responseBody.data(using: .utf8),
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let token = json["user_token"] as? String, !hasExtractedToken {
                    hasExtractedToken = true
                    debugLog("Extracted user_token: \(String(token.prefix(20)))...")
                    DispatchQueue.main.async { self.onSessionToken(token) }
                }
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            let url = webView.url?.absoluteString ?? ""
            debugLog("didFinish: \(url)")

            // If we're on account.eero.com (not login page), the user is authenticated
            if url.hasPrefix("https://account.eero.com") && !url.contains("/login") && !hasProbed {
                hasProbed = true
                debugLog("User is logged in, trying to get API token...")
                webView.configuration.websiteDataStore.httpCookieStore.getAllCookies { [weak self] cookies in
                    guard let self = self, !self.hasExtractedToken else { return }
                    // Collect all cookies for server-side requests
                    let eeroCookies = cookies.filter { $0.domain.contains("eero") }
                    let amazonCookies = cookies.filter { $0.domain.contains("amazon") }
                    debugLog("Have \(eeroCookies.count) eero cookies, \(amazonCookies.count) amazon cookies")
                    Task { await self.tryAllAuthMethods(eeroCookies: eeroCookies, amazonCookies: amazonCookies) }
                }
            }
            checkForSessionCookie(webView: webView)
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            let url = navigationAction.request.url?.absoluteString ?? ""
            debugLog("Navigation: \(url)")

            // Capture DCP access token from maplanding redirect
            if url.contains("maplanding") || url.contains("access_token") {
                debugLog("Potential token redirect: \(url)")

                // Check URL fragment (after #)
                if let fragment = navigationAction.request.url?.fragment {
                    debugLog("URL fragment: \(fragment)")
                    let params = fragment.components(separatedBy: "&").reduce(into: [String: String]()) { dict, param in
                        let parts = param.components(separatedBy: "=")
                        if parts.count == 2 { dict[parts[0]] = parts[1].removingPercentEncoding ?? parts[1] }
                    }
                    if let token = params["openid.oa2.access_token"] ?? params["access_token"] {
                        debugLog("Got DCP access token from fragment!")
                        if !self.hasExtractedToken {
                            self.hasExtractedToken = true
                            Task { await self.exchangeDCPToken(token) }
                        }
                        decisionHandler(.cancel)
                        return
                    }
                }

                // Check query params
                if let queryItems = URLComponents(string: url)?.queryItems {
                    for item in queryItems {
                        if (item.name == "openid.oa2.access_token" || item.name == "access_token"),
                           let value = item.value, !value.isEmpty {
                            debugLog("Got DCP access token from query: \(String(value.prefix(30)))...")
                            if !self.hasExtractedToken {
                                self.hasExtractedToken = true
                                Task { await self.exchangeDCPToken(value) }
                            }
                            decisionHandler(.cancel)
                            return
                        }
                    }
                    // Log all maplanding params for debugging
                    let paramStr = queryItems.map { "\($0.name)=\(String(($0.value ?? "").prefix(40)))" }.joined(separator: "\n")
                    debugLog("Maplanding params:\n\(paramStr)")
                }
            }

            // Capture Amazon account ID from OpenID redirect
            if url.contains("amzn1.account.") {
                if let match = url.range(of: "amzn1\\.account\\.[A-Z0-9]+", options: .regularExpression) {
                    let amazonId = String(url[match])
                    debugLog("Captured Amazon account ID: \(amazonId)")
                    self.capturedAmazonId = amazonId
                }
            }

            decisionHandler(.allow)

            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
                self?.checkForSessionCookie(webView: webView)
            }
        }

        private var capturedAmazonId: String?

        private func tryAllAuthMethods(eeroCookies: [HTTPCookie], amazonCookies: [HTTPCookie]) async {
            guard !hasExtractedToken else { return }

            // Method 1: Try eero SSO service with account.eero.com session cookies
            let ssoClientId = "28971b56-0016-4416-bef8-689caac23011"
            let eeroCookieHeader = eeroCookies.map { "\($0.name)=\($0.value)" }.joined(separator: "; ")

            let ssoEndpoints = [
                ("sso token", "https://sso.eero.com/v1/token", "POST", "{\"client_id\":\"\(ssoClientId)\"}"),
                ("sso session", "https://sso.eero.com/v1/session", "GET", nil as String?),
                ("sso authorize", "https://sso.eero.com/v1/authorize", "POST", "{\"client_id\":\"\(ssoClientId)\",\"response_type\":\"token\"}"),
                ("sso account", "https://sso.eero.com/v1/account", "GET", nil),
            ]

            for (label, urlStr, method, body) in ssoEndpoints {
                guard !hasExtractedToken else { return }
                var request = URLRequest(url: URL(string: urlStr)!)
                request.httpMethod = method
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                request.setValue(eeroCookieHeader, forHTTPHeaderField: "Cookie")
                if let body = body { request.httpBody = body.data(using: .utf8) }

                do {
                    let (data, response) = try await URLSession.shared.data(for: request)
                    let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                    let bodyStr = String(data: data, encoding: .utf8) ?? ""
                    debugLog("SSO [\(label)] -> \(status): \(String(bodyStr.prefix(300)))")
                    if let token = extractToken(from: data) {
                        debugLog("Got token from SSO!")
                        await MainActor.run { self.onSessionToken(token) }
                        hasExtractedToken = true
                        return
                    }
                } catch {
                    debugLog("SSO [\(label)] error: \(error)")
                }
            }

            // Method 2: Try account.eero.com backend endpoints that might return/set API token
            let accountEndpoints = [
                ("validate session", "https://account.eero.com/validate"),
                ("account api", "https://account.eero.com/api"),
                ("account token", "https://account.eero.com/token"),
                ("account session", "https://account.eero.com/session"),
            ]

            for (label, urlStr) in accountEndpoints {
                guard !hasExtractedToken else { return }
                var request = URLRequest(url: URL(string: urlStr)!)
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                request.setValue(eeroCookieHeader, forHTTPHeaderField: "Cookie")

                do {
                    let (data, response) = try await URLSession.shared.data(for: request)
                    let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                    let bodyStr = String(data: data, encoding: .utf8) ?? ""
                    debugLog("Account [\(label)] -> \(status): \(String(bodyStr.prefix(200)))")

                    // Check if any Set-Cookie header contains an eero API token
                    if let httpResp = response as? HTTPURLResponse,
                       let setCookie = httpResp.value(forHTTPHeaderField: "Set-Cookie"),
                       setCookie.contains("s=") {
                        let token = setCookie.components(separatedBy: "s=")[1].components(separatedBy: ";")[0]
                        debugLog("Got API token from Set-Cookie!")
                        await MainActor.run { self.onSessionToken(token) }
                        hasExtractedToken = true
                        return
                    }
                } catch {
                    debugLog("Account [\(label)] error: \(error)")
                }
            }

            debugLog("All auth methods failed")
        }

        private func extractToken(from data: Data) -> String? {
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
            if let token = json["user_token"] as? String { return token }
            if let token = json["token"] as? String { return token }
            if let token = json["access_token"] as? String { return token }
            if let data = json["data"] as? [String: Any] {
                if let token = data["user_token"] as? String { return token }
                if let token = data["token"] as? String { return token }
            }
            return nil
        }

        private func exchangeDCPToken(_ dcpToken: String) async {
            debugLog("Exchanging DCP token with eero API...")
            let url = URL(string: "https://api-user.e2ro.com/2.2/login/amazon")!
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("eero/3.0 (iPhone; iOS 17.0)", forHTTPHeaderField: "User-Agent")
            request.httpBody = "{\"auth_token\":\"\(dcpToken)\"}".data(using: .utf8)

            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                let httpResp = response as? HTTPURLResponse
                let bodyStr = String(data: data, encoding: .utf8) ?? ""
                debugLog("DCP exchange -> \(httpResp?.statusCode ?? 0): \(String(bodyStr.prefix(500)))")

                if httpResp?.statusCode == 200 {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let userToken = json["user_token"] as? String {
                        debugLog("SUCCESS! Got eero session token!")
                        await MainActor.run { self.onSessionToken(userToken) }
                        return
                    }
                    // Check if it's in the data envelope
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let dataObj = json["data"] as? [String: Any],
                       let userToken = dataObj["user_token"] as? String {
                        debugLog("SUCCESS! Got eero session token (from data)!")
                        await MainActor.run { self.onSessionToken(userToken) }
                        return
                    }
                }
                debugLog("DCP exchange failed")
            } catch {
                debugLog("DCP exchange error: \(error)")
            }
        }

        private func tryAmazonTokenExchange(amazonToken: String) async {
            guard !hasExtractedToken else { return }
            let baseURL = "https://api-user.e2ro.com/2.2"
            let session = URLSession.shared

            let amazonId = capturedAmazonId ?? ""

            let attempts: [(String, String, String?, [String: String])] = [
                ("auth_token only", "\(baseURL)/login/amazon", "{\"auth_token\":\"\(amazonToken)\"}", [:]),
                ("auth_token + amazon_id", "\(baseURL)/login/amazon", "{\"auth_token\":\"\(amazonToken)\",\"amazon_id\":\"\(amazonId)\"}", [:]),
                ("auth_token + customer_id", "\(baseURL)/login/amazon", "{\"auth_token\":\"\(amazonToken)\",\"customer_id\":\"\(amazonId)\"}", [:]),
                ("auth_token + amazon_account_id", "\(baseURL)/login/amazon", "{\"auth_token\":\"\(amazonToken)\",\"amazon_account_id\":\"\(amazonId)\"}", [:]),
                ("just amazon_id", "\(baseURL)/login/amazon", "{\"amazon_id\":\"\(amazonId)\"}", [:]),
            ]

            for (label, urlStr, body, extraHeaders) in attempts {
                guard !hasExtractedToken else { return }
                var request = URLRequest(url: URL(string: urlStr)!)
                request.httpMethod = body != nil ? "POST" : "GET"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("eero/3.0 (iPhone; iOS 17.0)", forHTTPHeaderField: "User-Agent")
                for (k, v) in extraHeaders {
                    request.setValue(v, forHTTPHeaderField: k)
                }
                if let body = body {
                    request.httpBody = body.data(using: .utf8)
                }

                do {
                    let (data, response) = try await session.data(for: request)
                    let httpResp = response as? HTTPURLResponse
                    let bodyStr = String(data: data, encoding: .utf8) ?? ""
                    debugLog("Amazon exchange [\(label)] -> \(httpResp?.statusCode ?? 0): \(String(bodyStr.prefix(300)))")

                    if let status = httpResp?.statusCode, status == 200 {
                        // Check for user_token in response
                        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                            if let userToken = json["user_token"] as? String {
                                debugLog("Got eero session from Amazon token!")
                                hasExtractedToken = true
                                await MainActor.run { self.onSessionToken(userToken) }
                                return
                            }
                            // Check nested in data
                            if let dataObj = json["data"] as? [String: Any],
                               let userToken = dataObj["user_token"] as? String {
                                debugLog("Got eero session from Amazon token (nested)!")
                                hasExtractedToken = true
                                await MainActor.run { self.onSessionToken(userToken) }
                                return
                            }
                        }
                        // Check for session cookie set by response
                        if let headerFields = httpResp?.allHeaderFields as? [String: String],
                           let setCookie = headerFields["Set-Cookie"],
                           setCookie.contains("s=") {
                            let token = setCookie.components(separatedBy: "s=")[1].components(separatedBy: ";")[0]
                            debugLog("Got eero session cookie from response!")
                            hasExtractedToken = true
                            await MainActor.run { self.onSessionToken(token) }
                            return
                        }
                    }
                } catch {
                    debugLog("Amazon exchange [\(label)] error: \(error)")
                }
            }
            debugLog("All Amazon token exchange attempts failed")
        }

        private func tryExtractTokenViaAPI(webView: WKWebView) {
            guard !hasExtractedToken else { return }

            // Simple probe: check page content and try common API endpoints one at a time
            let js = """
            (async function() {
                // 1. Check page HTML for embedded data
                var html = document.documentElement.innerHTML;
                var tokenMatch = html.match(/user_token['":\\s]+(\\w+)/);
                if (tokenMatch) {
                    window.webkit.messageHandlers.eeroToken.postMessage({type:'found_token', body: tokenMatch[1]});
                    return;
                }

                // 2. Check for __NEXT_DATA__ or embedded JSON
                var nd = document.getElementById('__NEXT_DATA__');
                if (nd) {
                    window.webkit.messageHandlers.eeroToken.postMessage({type:'next_data', body: nd.textContent.substring(0, 2000)});
                }

                // 3. Check script tags
                var scripts = document.querySelectorAll('script');
                for (var s of scripts) {
                    var t = s.textContent || '';
                    if (t.length > 10 && (t.includes('user_token') || t.includes('sessionToken') || t.includes('e2ro'))) {
                        window.webkit.messageHandlers.eeroToken.postMessage({type:'script_match', body: t.substring(0, 1000)});
                    }
                }

                // 4. Probe endpoints
                var endpoints = ['/api/account', '/api/session', '/api/networks', '/api/v1/account', '/api/auth/token'];
                for (var ep of endpoints) {
                    try {
                        var r = await fetch(ep, {credentials:'same-origin', headers:{'Accept':'application/json'}});
                        var txt = await r.text();
                        window.webkit.messageHandlers.eeroToken.postMessage({type:'probe', url:ep, status:r.status, body:txt.substring(0,1000)});
                    } catch(e) {}
                }

                // 5. Check the document.cookie string directly
                window.webkit.messageHandlers.eeroToken.postMessage({type:'doc_cookies', body: document.cookie});

                // 6. Try to hit the eero API directly from the browser (CORS may block)
                try {
                    var r2 = await fetch('https://api-user.e2ro.com/2.2/account', {credentials:'include', headers:{'Accept':'application/json'}});
                    var txt2 = await r2.text();
                    window.webkit.messageHandlers.eeroToken.postMessage({type:'direct_api', status:r2.status, body:txt2.substring(0,1000)});
                } catch(e) {
                    window.webkit.messageHandlers.eeroToken.postMessage({type:'direct_api_error', body:e.toString()});
                }
            })();
            """
            webView.evaluateJavaScript(js) { result, error in
                if let error = error {
                    debugLog("JS eval error: \(error)")
                }
            }
        }

        private func checkForSessionCookie(webView: WKWebView) {
            guard !hasExtractedToken else { return }

            webView.configuration.websiteDataStore.httpCookieStore.getAllCookies { [weak self] cookies in
                guard let self = self, !self.hasExtractedToken else { return }

                for cookie in cookies {
                    // Check for the eero API session cookie
                    if cookie.name == "s" && (cookie.domain.contains("e2ro.com") || cookie.domain.contains("eero.com")) {
                        self.hasExtractedToken = true
                        debugLog("Found eero session cookie on \(cookie.domain)")
                        DispatchQueue.main.async { self.onSessionToken(cookie.value) }
                        return
                    }
                }

                // Don't use account.eero.com session cookie - it doesn't work with e2ro.com API
            }
        }
    }
}
