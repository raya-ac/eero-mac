import Foundation

struct Account: Decodable {
    let name: String?
    let email: EmailInfo?
    let phone: PhoneInfo?
    let networks: Networks
    let premiumStatus: String?
    let role: String?
    let logId: String?

    struct EmailInfo: Decodable {
        let value: String?
        let verified: Bool?
    }

    struct PhoneInfo: Decodable {
        let value: String?
        let verified: Bool?
        let countryCode: String?
        let nationalNumber: String?
    }

    struct Networks: Decodable {
        let count: Int
        let data: [NetworkRef]
    }

    struct NetworkRef: Decodable {
        let url: String
        let name: String?

        var id: Int {
            extractID(from: url)
        }
    }
}

func extractID(from url: String) -> Int {
    let components = url.split(separator: "/")
    return Int(components.last ?? "") ?? 0
}
