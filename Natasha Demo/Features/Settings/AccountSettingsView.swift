import SwiftUI

struct AccountSettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var rewardsManager: RewardsManager
    @Environment(\.dismiss) var dismiss

    @State private var email = ""
    @State private var phone = ""
    @State private var selectedCountryCode = "+1"
    @State private var selectedLanguage = "en"
    @State private var showCountryPicker = false
    @State private var showLanguagePicker = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var alertIsError = false

    private var isDemo: Bool { authManager.currentUser?.isDemoAccount ?? true }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Card
                    profileCard

                    // Email Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondaryText)

                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.brandPurple)
                            TextField("email@example.com", text: $email)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .foregroundColor(.primaryText)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.cardBorder, lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 20)

                    // Phone Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Phone")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondaryText)

                        HStack(spacing: 8) {
                            Button(action: { showCountryPicker = true }) {
                                Text(selectedCountryCode)
                                    .foregroundColor(.primaryText)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 14)
                                    .background(Color.sectionBackground)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.cardBorder, lineWidth: 1)
                                    )
                            }

                            TextField("Phone number", text: $phone)
                                .keyboardType(.phonePad)
                                .foregroundColor(.primaryText)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.cardBorder, lineWidth: 1)
                                )
                        }
                    }
                    .padding(.horizontal, 20)

                    // Language
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Language")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondaryText)

                        Button(action: { showLanguagePicker = true }) {
                            HStack {
                                Image(systemName: "globe")
                                    .foregroundColor(.brandPurple)
                                Text(languageDisplayName(for: selectedLanguage))
                                    .foregroundColor(.primaryText)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.tertiaryText)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.cardBorder, lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal, 20)

                    // Update Button
                    Button(action: updateProfile) {
                        Text("Update")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(isDemo ? Color.tertiaryText : Color.brandPurple)
                            .cornerRadius(12)
                            .shadow(color: isDemo ? .clear : .brandPurple.opacity(0.25),
                                    radius: 8, x: 0, y: 4)
                    }
                    .disabled(isDemo)
                    .padding(.horizontal, 20)

                    if isDemo {
                        Text("Profile updates are disabled for demo accounts")
                            .font(.caption)
                            .foregroundColor(.tertiaryText)
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.top, 16)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Account Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.brandPurple)
                }
            }
            .sheet(isPresented: $showCountryPicker) {
                CountryCodePickerView(selectedCode: $selectedCountryCode)
            }
            .sheet(isPresented: $showLanguagePicker) {
                LanguagePickerView(selectedLanguage: $selectedLanguage)
            }
            .alert(alertIsError ? "Error" : "Success", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
            .onAppear { loadCurrentValues() }
            .dismissKeyboardOnTap()
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Profile Card

    private var profileCard: some View {
        HStack(spacing: 16) {
            // Avatar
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
                Text(authManager.currentUser?.fullName ?? authManager.currentUser?.username ?? "Member")
                    .font(.headline)
                    .foregroundColor(.primaryText)

                if let uuid = authManager.currentUser?.userUUID {
                    Button(action: {
                        UIPasteboard.general.string = uuid
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                    }) {
                        HStack(spacing: 4) {
                            Text("ID: \(uuid)")
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                            Image(systemName: "doc.on.clipboard")
                                .font(.caption2)
                                .foregroundColor(.tertiaryText)
                        }
                    }
                } else {
                    Text("Demo Account")
                        .font(.caption)
                        .foregroundColor(.tertiaryText)
                }
            }

            Spacer()
        }
        .padding(20)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        .padding(.horizontal, 20)
    }

    // MARK: - Actions

    private func loadCurrentValues() {
        email = authManager.currentUser?.email ?? ""
        phone = authManager.currentUser?.phone ?? ""
        selectedLanguage = PersistenceService.shared.string(for: .preferredLanguage) ?? "en"
    }

    private func updateProfile() {
        // Validate email
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedEmail.isEmpty {
            let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
            let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
            if !emailPredicate.evaluate(with: trimmedEmail) {
                alertMessage = "Please enter a valid email address"
                alertIsError = true
                showAlert = true
                return
            }
        }

        // Format phone
        let fullPhone = phone.isEmpty ? "" : formatPhoneToE164(selectedCountryCode + phone)

        // Update profile
        if authManager.updateUserProfile(email: trimmedEmail.isEmpty ? nil : trimmedEmail,
                                          phone: fullPhone.isEmpty ? nil : fullPhone) {
            // Update OneSignal channels
            if !trimmedEmail.isEmpty {
                OneSignalService.shared.addEmail(trimmedEmail)
                DemoEventLogger.shared.logChannel(type: "Email", value: trimmedEmail)
            }
            if !fullPhone.isEmpty {
                OneSignalService.shared.addSms(fullPhone)
                DemoEventLogger.shared.logChannel(type: "SMS", value: fullPhone)
            }

            // Update language
            OneSignalService.shared.setLanguage(selectedLanguage)
            PersistenceService.shared.set(selectedLanguage, for: .preferredLanguage)
            DemoEventLogger.shared.logLanguage(code: selectedLanguage)

            NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)

            alertMessage = "Profile updated successfully"
            alertIsError = false
            showAlert = true
        }
    }

    private func formatPhoneToE164(_ phone: String) -> String {
        let digits = phone.filter { $0.isNumber }
        if phone.hasPrefix("+") { return "+\(digits)" }
        return "+\(digits)"
    }

    private func languageDisplayName(for code: String) -> String {
        LanguagePickerView.languages.first { $0.code == code }?.name ?? code
    }
}

// MARK: - Country Code Picker

struct CountryCodePickerView: View {
    @Binding var selectedCode: String
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""

    static let countries: [(name: String, code: String, flag: String)] = [
        ("United States", "+1", "🇺🇸"), ("United Kingdom", "+44", "🇬🇧"),
        ("Canada", "+1", "🇨🇦"), ("Australia", "+61", "🇦🇺"),
        ("Germany", "+49", "🇩🇪"), ("France", "+33", "🇫🇷"),
        ("Italy", "+39", "🇮🇹"), ("Spain", "+34", "🇪🇸"),
        ("Japan", "+81", "🇯🇵"), ("China", "+86", "🇨🇳"),
        ("India", "+91", "🇮🇳"), ("Brazil", "+55", "🇧🇷"),
        ("Mexico", "+52", "🇲🇽"), ("Netherlands", "+31", "🇳🇱"),
        ("Sweden", "+46", "🇸🇪")
    ]

    private var filtered: [(name: String, code: String, flag: String)] {
        if searchText.isEmpty { return Self.countries }
        return Self.countries.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationView {
            List(filtered, id: \.name) { country in
                Button(action: {
                    selectedCode = country.code
                    dismiss()
                }) {
                    HStack {
                        Text(country.flag)
                        Text(country.name)
                            .foregroundColor(.primaryText)
                        Spacer()
                        Text(country.code)
                            .foregroundColor(.secondaryText)
                        if country.code == selectedCode {
                            Image(systemName: "checkmark")
                                .foregroundColor(.brandPurple)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search countries")
            .navigationTitle("Country Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.brandPurple)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Language Picker

struct LanguagePickerView: View {
    @Binding var selectedLanguage: String
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""

    struct LanguageItem: Identifiable {
        let id = UUID()
        let code: String
        let name: String
        let nativeName: String
        let flag: String
    }

    static let languages: [LanguageItem] = [
        LanguageItem(code: "en", name: "English", nativeName: "English", flag: "🇺🇸"),
        LanguageItem(code: "es", name: "Spanish", nativeName: "Español", flag: "🇪🇸"),
        LanguageItem(code: "fr", name: "French", nativeName: "Français", flag: "🇫🇷"),
        LanguageItem(code: "de", name: "German", nativeName: "Deutsch", flag: "🇩🇪"),
        LanguageItem(code: "it", name: "Italian", nativeName: "Italiano", flag: "🇮🇹"),
        LanguageItem(code: "pt", name: "Portuguese", nativeName: "Português", flag: "🇧🇷"),
        LanguageItem(code: "zh", name: "Chinese", nativeName: "中文", flag: "🇨🇳"),
        LanguageItem(code: "ja", name: "Japanese", nativeName: "日本語", flag: "🇯🇵"),
        LanguageItem(code: "ko", name: "Korean", nativeName: "한국어", flag: "🇰🇷"),
        LanguageItem(code: "ar", name: "Arabic", nativeName: "العربية", flag: "🇸🇦"),
        LanguageItem(code: "ru", name: "Russian", nativeName: "Русский", flag: "🇷🇺"),
        LanguageItem(code: "nl", name: "Dutch", nativeName: "Nederlands", flag: "🇳🇱"),
        LanguageItem(code: "sv", name: "Swedish", nativeName: "Svenska", flag: "🇸🇪"),
        LanguageItem(code: "hi", name: "Hindi", nativeName: "हिन्दी", flag: "🇮🇳")
    ]

    private var filtered: [LanguageItem] {
        if searchText.isEmpty { return Self.languages }
        return Self.languages.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.nativeName.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            List(filtered) { lang in
                Button(action: {
                    selectedLanguage = lang.code
                    dismiss()
                }) {
                    HStack {
                        Text(lang.flag)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang.name)
                                .foregroundColor(.primaryText)
                            Text(lang.nativeName)
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                        }
                        Spacer()
                        if lang.code == selectedLanguage {
                            Image(systemName: "checkmark")
                                .foregroundColor(.brandPurple)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search languages")
            .navigationTitle("Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.brandPurple)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}
