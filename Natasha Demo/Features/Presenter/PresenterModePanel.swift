import SwiftUI

struct PresenterModePanel: View {
    @ObservedObject var logger = DemoEventLogger.shared

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 10) {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .foregroundColor(.successGreen)
                    .font(.subheadline)

                Text("Live Events")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)

                // Count badge
                if !logger.events.isEmpty {
                    Text("\(logger.events.count)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.brandPurple)
                        .cornerRadius(10)
                }

                Spacer()

                // Clear
                Button(action: { logger.clearEvents() }) {
                    Text("Clear")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }

                // Collapse/Expand
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        logger.isExpanded.toggle()
                    }
                }) {
                    Image(systemName: logger.isExpanded ? "chevron.down" : "chevron.up")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            if logger.isExpanded {
                Divider()
                    .background(Color.cardBorder)

                if logger.events.isEmpty {
                    Text("No events recorded yet. Interact with the app to see live SDK events.")
                        .font(.caption)
                        .foregroundColor(.tertiaryText)
                        .multilineTextAlignment(.center)
                        .padding(16)
                } else {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(logger.events) { event in
                                    EventRowView(event: event)
                                    if event.id != logger.events.last?.id {
                                        Divider()
                                            .background(Color.borderSubtle)
                                            .padding(.leading, 44)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 220)
                        .onChange(of: logger.events.count) { _ in
                            if let first = logger.events.first {
                                withAnimation {
                                    proxy.scrollTo(first.id, anchor: .top)
                                }
                            }
                        }
                    }
                }
            }
        }
        .background(
            Color.white.opacity(0.97)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: -4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
    }
}

// MARK: - Event Row

struct EventRowView: View {
    let event: DemoEventLogger.DemoEvent

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: event.category.icon)
                .font(.caption)
                .foregroundColor(event.category.color)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(event.category.rawValue.uppercased())
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(event.category.color)

                    Text(event.title)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.primaryText)
                        .lineLimit(1)
                }

                if !event.detail.isEmpty {
                    Text(event.detail)
                        .font(.system(size: 10))
                        .foregroundColor(.secondaryText)
                        .lineLimit(2)
                }
            }

            Spacer()

            Text(event.relativeTime)
                .font(.system(size: 9))
                .foregroundColor(.tertiaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: - Presenter Mode Modifier

struct PresenterModeModifier: ViewModifier {
    @ObservedObject var logger = DemoEventLogger.shared

    func body(content: Content) -> some View {
        ZStack(alignment: .bottom) {
            content

            if logger.isPanelVisible {
                PresenterModePanel()
                    .padding(.horizontal, 12)
                    .padding(.bottom, 90) // Above tab bar
                    .zIndex(999)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: logger.isPanelVisible)
    }
}

extension View {
    func presenterMode() -> some View {
        modifier(PresenterModeModifier())
    }
}
