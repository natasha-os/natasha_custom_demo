import UIKit
import OneSignalFramework
import OneSignalInAppMessages

// MARK: - Notification Names

extension Notification.Name {
    static let addClubPointsFromInApp = Notification.Name("addClubPointsFromInApp")
    static let showConfettiCelebration = Notification.Name("showConfettiCelebration")
    static let feelingLuckyInAppClicked = Notification.Name("feelingLuckyInAppClicked")
    static let specialOfferInAppClicked = Notification.Name("specialOfferInAppClicked")
    static let addProductFromInApp = Notification.Name("addProductFromInApp")
    static let syncOneSignalTags = Notification.Name("syncOneSignalTags")
}

// MARK: - AppDelegate

class AppDelegate: NSObject, UIApplicationDelegate, OSNotificationClickListener {

    let inAppMessageListener = MyInAppMessageClickListener()

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        #if DEBUG
        OneSignal.Debug.setLogLevel(.LL_VERBOSE)
        #endif

        OneSignal.initialize("899bdad4-298d-4cb9-964c-2337c0bf6294", withLaunchOptions: launchOptions)
        OneSignal.Notifications.addClickListener(self)
        OneSignal.InAppMessages.addClickListener(inAppMessageListener)

        return true
    }

    // MARK: - Push Click Handler

    func onClick(event: OSNotificationClickEvent) {
        let notification = event.notification
        let title = notification.title ?? "Notification"
        let customData = notification.additionalData ?? [:]

        DemoEventLogger.shared.logPush(title: title, additionalData: customData)

        // Handle add_product — support both String and Bool
        if let value = customData["add_product"] {
            if (value as? String == "true") || (value as? Bool == true) {
                OneSignalService.shared.addTrigger("push_campaign", value: "true")
                DemoEventLogger.shared.logTrigger(name: "push_campaign", value: "true")
            }
        }
    }
}

// MARK: - In-App Message Click Listener

class MyInAppMessageClickListener: NSObject, OSInAppMessageClickListener {
    func onClick(event: OSInAppMessageClickEvent) {
        let clickResult = event.result
        let actionId = clickResult.actionId ?? ""
        let messageId = event.message.messageId

        DemoEventLogger.shared.logIAMAction(actionId: actionId, messageId: messageId)

        // add_club_points_X
        if actionId.hasPrefix("add_club_points_") {
            let pointsStr = actionId.replacingOccurrences(of: "add_club_points_", with: "")
            if let points = Int(pointsStr) {
                NotificationCenter.default.post(name: .addClubPointsFromInApp,
                                                object: nil,
                                                userInfo: ["points": points])
                OneSignalService.shared.updateTags(["last_points_awarded": "\(points)"])
                DemoEventLogger.shared.logTag(key: "last_points_awarded", value: "\(points)")
            }
        }

        // addProduct:X
        if actionId.hasPrefix("addProduct:") {
            let productName = actionId.replacingOccurrences(of: "addProduct:", with: "")
            NotificationCenter.default.post(name: .addProductFromInApp,
                                            object: nil,
                                            userInfo: ["product": productName])
        }

        // feeling_lucky_action
        if actionId == "feeling_lucky_action" {
            NotificationCenter.default.post(name: .feelingLuckyInAppClicked, object: nil)
        }

        // special_offer_action
        if actionId == "special_offer_action" {
            NotificationCenter.default.post(name: .specialOfferInAppClicked, object: nil)
        }
    }
}
