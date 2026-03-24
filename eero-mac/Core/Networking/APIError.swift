import Foundation

enum APIError: LocalizedError {
    case unauthorized
    case sessionExpired
    case networkError(Error)
    case serverError(Int, String?)
    case decodingError(Error)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Unauthorized. Please log in again."
        case .sessionExpired:
            return "Session expired. Please log in again."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "Server error \(code): \(message ?? "Unknown")"
        case .decodingError(let error):
            return "Failed to parse response: \(error.localizedDescription)"
        case .unknown(let message):
            return message
        }
    }
}
