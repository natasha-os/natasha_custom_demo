import Foundation
import OneSignalFramework
import OneSignalInAppMessages

final class OneSignalService {
    static let shared = OneSignalService()

    // MARK: - Identity

    func login(_ externalId: String) {
        OneSignal.login(externalId)
    }

    func logout() {
        OneSignal.logout()
    }

    // MARK: - Tags (delta-only updates)

    private var lastSentTags: [String: String] = [:]

    func updateTags(_ tags: [String: String]) {
        let changed = tags.filter { lastSentTags[$0.key] != $0.value }
        guard !changed.isEmpty else { return }
        OneSignal.User.addTags(changed)
        lastSentTags.merge(changed) { _, new in new }
    }

    func resetTagCache() {
        lastSentTags = [:]
    }

    // MARK: - Channels

    func addEmail(_ email: String) {
        OneSignal.User.addEmail(email)
    }

    func removeEmail(_ email: String) {
        OneSignal.User.removeEmail(email)
    }

    func addSms(_ phone: String) {
        OneSignal.User.addSms(phone)
    }

    func removeSms(_ phone: String) {
        OneSignal.User.removeSms(phone)
    }

    // MARK: - Events

    func trackEvent(name: String, properties: [String: Any]? = nil) {
        OneSignal.User.addTags(["last_event": name])
        if let properties = properties {
            let stringProps = properties.compactMapValues { $0 as? String }
            if !stringProps.isEmpty {
                OneSignal.User.addTags(stringProps)
            }
        }
        DemoEventLogger.shared.logEvent(name: name, properties: properties)
    }

    // MARK: - Language

    func setLanguage(_ code: String) {
        OneSignal.User.setLanguage(code)
    }

    // MARK: - Triggers

    func addTrigger(_ key: String, value: String) {
        OneSignal.InAppMessages.addTrigger(key, withValue: value)
    }
}
