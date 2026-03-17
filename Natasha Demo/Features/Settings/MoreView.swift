import SwiftUI

struct MoreView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var rewardsManager: RewardsManager

    @State private var showAccountSettings = false
    @State private var showNotificationPrefs = false
    @State private var showDeleteConfirmation = false
    @State private var showResetConfirmation = false
    @State private var presenterModeEnabled = DemoEventLogger.shared.isPanelVisible

    private var isRegistered: Bool { authManager.currentUser?.isRegistered ?? false }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile Card
                    profileCard

                    // Menu Options
                    VStack(spacing: 12) {
                        menuButton(icon: "person.circle.fill", title: "Account Settings",
                                   subtitle: "Email, phone, language") {
                            showAccountSettings = true
                        }

                        menuButton(icon: "bell.fill", title: "Notifications",
                                   subtitle: "Manage notification preferences") {
                            showNotificationPrefs = true
                        }

                        // Presenter Mode Toggle
                        HStack(spacing: 16) {
                            Image(systemName: "antenna.radiowaves.left.and.right")
                                .font(.title3)
                                .foregroundColor(presenterModeEnabled ? .successGreen : .brandPurple)
                                .frame(width: 30)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Presenter Mode")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primaryText)
                                Text(presenterModeEnabled ? "Live event monitor active" : "Show SDK event monitor")
                                    .font(.caption)
                                    .foregroundColor(.secondaryText)
                            }

                            Spacer()

                            Toggle("", isOn: $presenterModeEnabled)
                                .toggleStyle(SwitchToggleStyle(tint: .brandPurple))
                                .scaleEffect(0.8)
                                .onChange(of: presenterModeEnabled) { newValue in
                                    DemoEventLogger.shared.isPanelVisible = newValue
                                }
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

                        // Feeling Lucky
                        menuButton(icon: "sparkles", title: "Feeling Lucky",
                                   subtitle: "Trigger a surprise!") {
                            let generator = UIImpactFeedbackGenerator(style: .medium)
                            generator.impactOccurred()
                            OneSignalService.shared.addTrigger("feeling_lucky", value: "true")
                            DemoEventLogger.shared.logTrigger(name: "feeling_lucky", value: "true")
                        }
                    }
                    .padding(.horizontal, 20)

                    // Action Buttons
                    VStack(spacing: 12) {
                        if isRegistered {
                            Button(action: { showDeleteConfirmation = true }) {
                                HStack {
                                    Image(systemName: "trash.fill")
                                    Text("Delete Account")
                                }
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.errorRed)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.errorRed.opacity(0.08))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.errorRed.opacity(0.2), lineWidth: 1)
                                )
                            }
                        }

                        Button(action: signOut) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Sign Out")
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondaryText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.sectionBackground)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.cardBorder, lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 40)
                }
                .padding(.top, 16)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showResetConfirmation = true }) {
                        Image(systemName: "arrow.counterclockwise")
                            .foregroundColor(.brandPurple)
                    }
                }
            }
            .sheet(isPresented: $showAccountSettings) {
                AccountSettingsView()
                    .environmentObject(authManager)
                    .environmentObject(rewardsManager)
            }
            .sheet(isPresented: $showNotificationPrefs) {
                NotificationPreferencesView()
            }
            .alert("Delete Account", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) { deleteAccount() }
            } message: {
                Text("This will permanently delete your account and all data. This action cannot be undone.")
            }
            .alert("Reset Demo", isPresented: $showResetConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) { resetDemo() }
            } message: {
                Text("Reset all rewards, points, and card connections to demo defaults?")
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Profile Card

    private var profileCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.brandPurpleLight)
                    .frame(width: 56, height: 56)
                Text(String(authManager.currentUser?.username.prefix(1).uppercased() ?? "?"))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.brandPurple)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(authManager.currentUser?.username ?? "Member")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                Text("Premium Member")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(rewardsManager.loyaltyPoints)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.brandPurple)
                Text("points")
                    .font(.caption2)
                    .foregroundColor(.secondaryText)
            }
        }
        .padding(20)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 20)
    }

    // MARK: - Menu Button

    private func menuButton(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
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

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.tertiaryText)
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
    }

    // MARK: - Actions

    private func signOut() {
        authManager.logout()
    }

    private func deleteAccount() {
        _ = authManager.deleteAccount()
    }

    private func resetDemo() {
        rewardsManager.resetState()
        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
    }
}
