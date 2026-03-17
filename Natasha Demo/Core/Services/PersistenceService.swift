import Foundation

final class PersistenceService {
    static let shared = PersistenceService()
    private let defaults = UserDefaults.standard

    enum Key: String {
        case username, userFullName, userEmail, userPhone, userUUID
        case loyaltyPoints
        case registeredAccounts
        case isCardConnected, connectedCardType
        case discountRewardEnabled, coffeePointsRewardEnabled
        case iceTeaRewardEnabled, iceTeaRewardAvailable
        case promotionNotifications, newsNotifications, offersNotifications
        case preferredLanguage
        case presenterModeEnabled
    }

    func string(for key: Key) -> String? { defaults.string(forKey: key.rawValue) }
    func set(_ value: String?, for key: Key) { defaults.set(value, forKey: key.rawValue) }
    func bool(for key: Key) -> Bool { defaults.bool(forKey: key.rawValue) }
    func set(_ value: Bool, for key: Key) { defaults.set(value, forKey: key.rawValue) }
    func integer(for key: Key) -> Int { defaults.integer(forKey: key.rawValue) }
    func set(_ value: Int, for key: Key) { defaults.set(value, forKey: key.rawValue) }
    func remove(key: Key) { defaults.removeObject(forKey: key.rawValue) }

    // Per-user loyalty points: "loyaltyPoints_UUID"
    func loyaltyPoints(for uuid: String) -> Int {
        defaults.integer(forKey: "loyaltyPoints_\(uuid)")
    }

    func setLoyaltyPoints(_ value: Int, for uuid: String) {
        defaults.set(value, forKey: "loyaltyPoints_\(uuid)")
    }

    func removeLoyaltyPoints(for uuid: String) {
        defaults.removeObject(forKey: "loyaltyPoints_\(uuid)")
    }

    // registeredAccounts: [UUID: ["name": ..., "email": ..., "phone": ...]]
    func registeredAccounts() -> [String: [String: String]] {
        defaults.dictionary(forKey: Key.registeredAccounts.rawValue) as? [String: [String: String]] ?? [:]
    }

    func setRegisteredAccounts(_ accounts: [String: [String: String]]) {
        defaults.set(accounts, forKey: Key.registeredAccounts.rawValue)
    }

    func clearSession() {
        [Key.username, .userFullName, .userEmail, .userPhone, .userUUID,
         .loyaltyPoints, .isCardConnected, .connectedCardType,
         .discountRewardEnabled, .coffeePointsRewardEnabled,
         .iceTeaRewardEnabled, .iceTeaRewardAvailable].forEach { remove(key: $0) }
    }
}
