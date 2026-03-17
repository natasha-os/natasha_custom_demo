import SwiftUI

struct NotificationPreferencesView: View {
    @Environment(\.dismiss) var dismiss

    @State private var promotionNotifications: Bool
    @State private var newsNotifications: Bool
    @State private var offersNotifications: Bool
    @State private var showSaveAlert = false

    init() {
        let persistence = PersistenceService.shared
        _promotionNotifications = State(initialValue: persistence.bool(for: .promotionNotifications))
        _newsNotifications = State(initialValue: persistence.bool(for: .newsNotifications))
        _offersNotifications = State(initialValue: persistence.bool(for: .offersNotifications))
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    notificationRow(
                        icon: "megaphone.fill",
                        title: "Promotions",
                        subtitle: "Sales, discounts, and special offers",
                        isOn: $promotionNotifications
                    )

                    notificationRow(
                        icon: "newspaper.fill",
                        title: "News",
                        subtitle: "Company updates and announcements",
                        isOn: $newsNotifications
                    )

                    notificationRow(
                        icon: "tag.fill",
                        title: "Offers",
                        subtitle: "Personalized deals just for you",
                        isOn: $offersNotifications
                    )
                }
                .padding(.horizontal, 20)

                Button(action: updatePreferences) {
                    Text("Update Preferences")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.brandPurple)
                        .cornerRadius(12)
                        .shadow(color: .brandPurple.opacity(0.25), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 20)

                Spacer()
            }
            .padding(.top, 24)
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.brandPurple)
                }
            }
            .alert("Preferences Updated", isPresented: $showSaveAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your notification preferences have been saved.")
            }
        }
        .navigationViewStyle(.stack)
    }

    private func notificationRow(icon: String, title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.brandPurple)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }

            Spacer()

            Toggle("", isOn: isOn)
                .toggleStyle(SwitchToggleStyle(tint: .brandPurple))
                .scaleEffect(0.8)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    private func updatePreferences() {
        let persistence = PersistenceService.shared
        persistence.set(promotionNotifications, for: .promotionNotifications)
        persistence.set(newsNotifications, for: .newsNotifications)
        persistence.set(offersNotifications, for: .offersNotifications)

        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
        showSaveAlert = true
    }
}
