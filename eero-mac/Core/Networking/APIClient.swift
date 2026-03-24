import Foundation

actor APIClient {
    private let session: URLSession
    private let cookieStorage: HTTPCookieStorage
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private var isRefreshing = false

    init() {
        let config = URLSessionConfiguration.default
        let storage = HTTPCookieStorage.shared
        config.httpCookieStorage = storage
        config.httpAdditionalHeaders = [
            "User-Agent": "eero/3.0 (iPhone; iOS 17.0)"
        ]
        self.session = URLSession(configuration: config)
        self.cookieStorage = storage

        let enc = JSONEncoder()
        enc.keyEncodingStrategy = .convertToSnakeCase
        self.encoder = enc

        let dec = JSONDecoder()
        dec.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = dec
    }

    func request<T: Decodable>(_ endpoint: APIEndpoint, body: (any Encodable)? = nil) async throws -> T {
        let data = try await performRequest(endpoint, body: body)
        do {
            let response = try decoder.decode(APIResponse<T>.self, from: data)
            return response.data
        } catch {
            let preview = String(data: data, encoding: .utf8)?.prefix(300) ?? "?"
            debugLog("Decode error for \(endpoint.path): \(error)\nResponse: \(preview)")
            throw APIError.decodingError(error)
        }
    }

    func requestRaw(_ endpoint: APIEndpoint, body: (any Encodable)? = nil) async throws -> Data {
        return try await performRequest(endpoint, body: body)
    }

    func requestURL(_ urlString: String) async throws -> Data {
        var urlRequest = URLRequest(url: URL(string: urlString)!)
        urlRequest.httpMethod = "GET"
        let (data, response) = try await session.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.unknown("Invalid response")
        }
        if httpResponse.statusCode >= 400 {
            let bodyStr = String(data: data, encoding: .utf8) ?? ""
            debugLog("HTTP \(httpResponse.statusCode) for \(urlString): \(bodyStr)")
            throw APIError.serverError(httpResponse.statusCode, bodyStr)
        }
        return data
    }

    func setCookie(name: String, value: String) {
        let properties: [HTTPCookiePropertyKey: Any] = [
            .name: name,
            .value: value,
            .domain: "api-user.e2ro.com",
            .path: "/",
        ]
        if let cookie = HTTPCookie(properties: properties) {
            cookieStorage.setCookie(cookie)
        }
    }

    func getCookieValue(name: String) -> String? {
        let url = URL(string: "https://api-user.e2ro.com")!
        return cookieStorage.cookies(for: url)?.first(where: { $0.name == name })?.value
    }

    func clearCookies() {
        let url = URL(string: "https://api-user.e2ro.com")!
        cookieStorage.cookies(for: url)?.forEach { cookieStorage.deleteCookie($0) }
    }

    private var authEndpoints: Set<String> { ["/login", "/login/verify", "/login/refresh"] }

    private func isAuthEndpoint(_ endpoint: APIEndpoint) -> Bool {
        authEndpoints.contains(endpoint.path)
    }

    private func performRequest(_ endpoint: APIEndpoint, body: (any Encodable)? = nil, isRetry: Bool = false) async throws -> Data {
        var urlRequest = URLRequest(url: endpoint.url)
        urlRequest.httpMethod = endpoint.method

        if let body = body {
            urlRequest.httpBody = try encoder.encode(AnyEncodable(body))
            urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.unknown("Invalid response")
        }

        // Don't auto-refresh on auth endpoints
        if httpResponse.statusCode == 401 && !isRetry && !isAuthEndpoint(endpoint) {
            try await refreshSession()
            return try await performRequest(endpoint, body: body, isRetry: true)
        }

        if httpResponse.statusCode >= 400 {
            let bodyStr = String(data: data, encoding: .utf8) ?? "empty"
            debugLog("HTTP \(httpResponse.statusCode) for \(endpoint.path): \(bodyStr)")
            let meta = try? decoder.decode(APIResponse<EmptyData>.self, from: data).meta
            if httpResponse.statusCode == 401 {
                throw APIError.unauthorized
            }
            throw APIError.serverError(httpResponse.statusCode, meta?.message ?? meta?.error ?? bodyStr)
        }

        return data
    }

    private func refreshSession() async throws {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        var urlRequest = URLRequest(url: APIEndpoint.refresh.url)
        urlRequest.httpMethod = "POST"

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.sessionExpired
        }

        // The refresh endpoint returns a new user_token in the response
        if let refreshResponse = try? decoder.decode(APIResponse<LoginResponse>.self, from: data) {
            setCookie(name: "s", value: refreshResponse.data.userToken)
        }
    }
}

private struct EmptyData: Decodable {}

struct LoginResponse: Decodable {
    let userToken: String
}

private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init(_ value: any Encodable) {
        self._encode = { encoder in
            try value.encode(to: encoder)
        }
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
