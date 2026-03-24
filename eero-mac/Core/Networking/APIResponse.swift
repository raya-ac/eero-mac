import Foundation

struct APIResponse<T: Decodable>: Decodable {
    let meta: APIMeta
    let data: T
}

struct APIMeta: Decodable {
    let code: Int
    let serverTime: String?
    let error: String?
    let message: String?
}

struct EmptyBody: Encodable {}
