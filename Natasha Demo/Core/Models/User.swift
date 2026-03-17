import Foundation

struct User: Codable, Identifiable {
    let id: String           // UUID for registered, username for demo
    let username: String
    let memberSince: Date
    let fullName: String?
    let email: String?
    let phone: String?
    let userUUID: String?    // 8-char alphanumeric, nil for demo users

    var isRegistered: Bool { userUUID != nil }
    var isDemoAccount: Bool { userUUID == nil }
}
