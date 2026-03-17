import Foundation
import Combine
import SwiftUI

enum CardType: String, CaseIterable, Identifiable {
    case visa, mastercard, amex

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .visa: return "Visa"
        case .mastercard: return "Mastercard"
        case .amex: return "American Express"
        }
    }

    var brandColorHex: String {
        switch self {
        case .visa: return "1434CB"
        case .mastercard: return "EB001B"
        case .amex: return "006FCF"
        }
    }

    var brandColor: Color {
        Color(hex: brandColorHex)
    }

    var iconName: String { "creditcard.fill" }
}

final class RewardsManager: ObservableObject {
    @Published var loyaltyPoints: Int = 0
    @Published var isCardConnected: Bool = false
    @Published var connectedCardType: CardType?
    @Published var discountRewardEnabled: Bool = true
    @Published var coffeePointsRewardEnabled: Bool = true
    @Published var iceTeaRewardEnabled: Bool = false
    @Published var iceTeaRewardAvailable: Bool = false

    private let persistence = PersistenceService.shared

    init() {
        // Restore state from persistence
        isCardConnected = persistence.bool(for: .isCardConnected)
        if let cardTypeStr = persistence.string(for: .connectedCardType),
           let cardType = CardType(rawValue: cardTypeStr) {
            connectedCardType = cardType
        }
        discountRewardEnabled = persistence.bool(for: .discountRewardEnabled)
        coffeePointsRewardEnabled = persistence.bool(for: .coffeePointsRewardEnabled)
        iceTeaRewardEnabled = persistence.bool(for: .iceTeaRewardEnabled)
        iceTeaRewardAvailable = persistence.bool(for: .iceTeaRewardAvailable)

        // Default reward states if not previously set
        if UserDefaults.standard.object(forKey: PersistenceService.Key.discountRewardEnabled.rawValue) == nil {
            discountRewardEnabled = true
            persistence.set(true, for: .discountRewardEnabled)
        }
        if UserDefaults.standard.object(forKey: PersistenceService.Key.coffeePointsRewardEnabled.rawValue) == nil {
            coffeePointsRewardEnabled = true
            persistence.set(true, for: .coffeePointsRewardEnabled)
        }
    }

    // MARK: - Points

    func loadPoints(for user: User?) {
        if let uuid = user?.userUUID {
            loyaltyPoints = persistence.loyaltyPoints(for: uuid)
        } else {
            loyaltyPoints = persistence.integer(for: .loyaltyPoints)
        }

        if loyaltyPoints == 0 {
            loyaltyPoints = Int.random(in: 250...2500)
            savePoints(for: user)
        }
    }

    func addPoints(_ amount: Int, for user: User?) {
        loyaltyPoints += amount
        savePoints(for: user)
    }

    func deductPoints(_ amount: Int, for user: User?) {
        loyaltyPoints = max(0, loyaltyPoints - amount)
        savePoints(for: user)
    }

    private func savePoints(for user: User?) {
        if let uuid = user?.userUUID {
            persistence.setLoyaltyPoints(loyaltyPoints, for: uuid)
        } else {
            persistence.set(loyaltyPoints, for: .loyaltyPoints)
        }
    }

    // MARK: - Card

    func connectCard(cardType: CardType) {
        isCardConnected = true
        connectedCardType = cardType
        persistence.set(true, for: .isCardConnected)
        persistence.set(cardType.rawValue, for: .connectedCardType)
        DemoEventLogger.shared.logEvent(name: "card_connected", properties: ["type": cardType.displayName])
    }

    // MARK: - Rewards

    func updateRewardState(discountEnabled: Bool, coffeePointsEnabled: Bool) {
        discountRewardEnabled = discountEnabled
        coffeePointsRewardEnabled = coffeePointsEnabled
        persistence.set(discountEnabled, for: .discountRewardEnabled)
        persistence.set(coffeePointsEnabled, for: .coffeePointsRewardEnabled)
    }

    func updateRewardState(discountEnabled: Bool, coffeePointsEnabled: Bool, iceTeaEnabled: Bool) {
        discountRewardEnabled = discountEnabled
        coffeePointsRewardEnabled = coffeePointsEnabled
        iceTeaRewardEnabled = iceTeaEnabled
        persistence.set(discountEnabled, for: .discountRewardEnabled)
        persistence.set(coffeePointsEnabled, for: .coffeePointsRewardEnabled)
        persistence.set(iceTeaEnabled, for: .iceTeaRewardEnabled)
    }

    func addIceTeaReward() {
        iceTeaRewardAvailable = true
        iceTeaRewardEnabled = true
        persistence.set(true, for: .iceTeaRewardAvailable)
        persistence.set(true, for: .iceTeaRewardEnabled)
        DemoEventLogger.shared.logEvent(name: "ice_tea_reward_added")
    }

    func deactivateAllRewards() {
        discountRewardEnabled = false
        coffeePointsRewardEnabled = false
        iceTeaRewardEnabled = false
        persistence.set(false, for: .discountRewardEnabled)
        persistence.set(false, for: .coffeePointsRewardEnabled)
        persistence.set(false, for: .iceTeaRewardEnabled)
    }

    func resetState() {
        loyaltyPoints = Int.random(in: 250...2500)
        isCardConnected = false
        connectedCardType = nil
        discountRewardEnabled = true
        coffeePointsRewardEnabled = true
        iceTeaRewardEnabled = false
        iceTeaRewardAvailable = false

        persistence.set(loyaltyPoints, for: .loyaltyPoints)
        persistence.set(false, for: .isCardConnected)
        persistence.remove(key: .connectedCardType)
        persistence.set(true, for: .discountRewardEnabled)
        persistence.set(true, for: .coffeePointsRewardEnabled)
        persistence.set(false, for: .iceTeaRewardEnabled)
        persistence.set(false, for: .iceTeaRewardAvailable)
    }

    // MARK: - Tag Dictionary

    func buildTagDictionary(for user: User?) -> [String: String] {
        return [
            "username": user?.username ?? "",
            "loyalty_points": "\(loyaltyPoints)",
            "discount_reward_enabled": "\(discountRewardEnabled)",
            "coffee_points_reward_enabled": "\(coffeePointsRewardEnabled)",
            "ice_tea_reward_enabled": "\(iceTeaRewardEnabled)",
            "ice_tea_reward_available": "\(iceTeaRewardAvailable)",
            "is_card_connected": "\(isCardConnected)",
            "connected_card_type": connectedCardType?.rawValue ?? "none",
            "promotion_notifications": "\(PersistenceService.shared.bool(for: .promotionNotifications))",
            "news_notifications": "\(PersistenceService.shared.bool(for: .newsNotifications))",
            "offers_notifications": "\(PersistenceService.shared.bool(for: .offersNotifications))"
        ]
    }
}
