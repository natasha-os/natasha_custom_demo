import Combine
import SwiftUI

final class DemoEventLogger: ObservableObject {
    static let shared = DemoEventLogger()

    enum EventCategory: String, CaseIterable {
        case identity, tags, channel, language, event, trigger, push, iamAction

        var icon: String {
            switch self {
            case .identity: return "person.circle.fill"
            case .tags: return "tag.fill"
            case .channel: return "envelope.fill"
            case .language: return "globe"
            case .event: return "star.fill"
            case .trigger: return "bolt.fill"
            case .push: return "bell.fill"
            case .iamAction: return "sparkles"
            }
        }

        var color: Color {
            switch self {
            case .identity: return .blue
            case .tags: return .brandPurple
            case .channel: return .successGreen
            case .language: return .orange
            case .event: return .yellow
            case .trigger: return .pink
            case .push: return .errorRed
            case .iamAction: return .cyan
            }
        }
    }

    struct DemoEvent: Identifiable {
        let id = UUID()
        let timestamp: Date
        let category: EventCategory
        let title: String
        let detail: String

        var relativeTime: String {
            let interval = Date().timeIntervalSince(timestamp)
            if interval < 60 { return "\(Int(interval))s ago" }
            if interval < 3600 { return "\(Int(interval / 60))m ago" }
            return "\(Int(interval / 3600))h ago"
        }
    }

    @Published var events: [DemoEvent] = []
    @Published var isPanelVisible: Bool = false {
        didSet { PersistenceService.shared.set(isPanelVisible, for: .presenterModeEnabled) }
    }
    @Published var isExpanded: Bool = true

    private let maxEvents = 50

    private init() {
        isPanelVisible = PersistenceService.shared.bool(for: .presenterModeEnabled)
    }

    private func addEvent(category: EventCategory, title: String, detail: String) {
        let event = DemoEvent(timestamp: Date(), category: category, title: title, detail: detail)
        DispatchQueue.main.async {
            self.events.insert(event, at: 0)
            if self.events.count > self.maxEvents {
                self.events = Array(self.events.prefix(self.maxEvents))
            }
        }
    }

    func clearEvents() {
        DispatchQueue.main.async {
            self.events.removeAll()
        }
    }

    // MARK: - Logging Methods

    func logIdentity(action: String, detail: String) {
        addEvent(category: .identity, title: action, detail: detail)
    }

    func logTag(key: String, value: String) {
        addEvent(category: .tags, title: "Tag: \(key)", detail: value)
    }

    func logTagSummary(tags: [String: String]) {
        let summary = tags.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: ", ")
        addEvent(category: .tags, title: "Tags Updated (\(tags.count))", detail: summary)
    }

    func logChannel(type: String, value: String) {
        addEvent(category: .channel, title: "\(type) Channel", detail: value)
    }

    func logLanguage(code: String) {
        addEvent(category: .language, title: "Language Set", detail: code)
    }

    func logEvent(name: String, properties: [String: Any]? = nil) {
        let detail = properties?.map { "\($0.key): \($0.value)" }.joined(separator: ", ") ?? ""
        addEvent(category: .event, title: name, detail: detail)
    }

    func logTrigger(name: String, value: String) {
        addEvent(category: .trigger, title: "Trigger: \(name)", detail: value)
    }

    func logPush(title: String, additionalData: [AnyHashable: Any]?) {
        let detail = additionalData?.map { "\($0.key): \($0.value)" }.joined(separator: ", ") ?? "No data"
        addEvent(category: .push, title: "Push: \(title)", detail: detail)
    }

    func logIAMAction(actionId: String, messageId: String?) {
        addEvent(category: .iamAction, title: "IAM: \(actionId)", detail: "Message: \(messageId ?? "unknown")")
    }
}
