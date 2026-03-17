import SwiftUI

struct AnonymousView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var rewardsManager: RewardsManager

    @State private var isRegistering = false
    @State private var username = ""
    @State private var fullName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var errorMessage = ""
    @State private var showError = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer().frame(height: 40)

                // Logo
                Image(systemName: "creditcard.and.123")
                    .font(.system(size: 80))
                    .foregroundColor(.brandPurple)

                VStack(spacing: 8) {
                    Text("Signal Club One")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primaryText)

                    Text("Premium Loyalty Rewards")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }

                if isRegistering {
                    registrationForm
                } else {
                    signInForm
                }

                // Toggle mode
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isRegistering.toggle()
                        errorMessage = ""
                    }
                }) {
                    Text(isRegistering ? "Already have an account? Sign In" : "New user? Create Account")
                        .font(.subheadline)
                        .foregroundColor(.brandPurple)
                }

                if !isRegistering {
                    Text("Enter \"Demo\" or \"Test\" for a demo account")
                        .font(.caption)
                        .foregroundColor(.tertiaryText)
                        .multilineTextAlignment(.center)
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .dismissKeyboardOnTap()
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Sign In Form

    private var signInForm: some View {
        VStack(spacing: 16) {
            TextField("Username", text: $username)
                .textFieldStyle(CustomTextFieldStyle())
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            Button(action: signIn) {
                Text("Sign In")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.brandPurple)
                    .cornerRadius(12)
                    .shadow(color: .brandPurple.opacity(0.25), radius: 8, x: 0, y: 4)
            }
        }
    }

    // MARK: - Registration Form

    private var registrationForm: some View {
        VStack(spacing: 16) {
            HStack(spacing: 4) {
                TextField("Full Name", text: $fullName)
                    .textFieldStyle(CustomTextFieldStyle())
                Text("*")
                    .foregroundColor(.errorRed)
                    .font(.headline)
            }

            TextField("Email (optional)", text: $email)
                .textFieldStyle(CustomTextFieldStyle())
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)

            TextField("Phone (optional)", text: $phone)
                .textFieldStyle(CustomTextFieldStyle())
                .keyboardType(.phonePad)

            Button(action: register) {
                Text("Create Account")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.brandPurple)
                    .cornerRadius(12)
                    .shadow(color: .brandPurple.opacity(0.25), radius: 8, x: 0, y: 4)
            }
        }
    }

    // MARK: - Actions

    private func signIn() {
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Please enter a username"
            showError = true
            return
        }

        if authManager.login(username: trimmed) {
            rewardsManager.loadPoints(for: authManager.currentUser)
        } else {
            errorMessage = "Account not found. Try \"Demo\" or register a new account."
            showError = true
        }
    }

    private func register() {
        let result = authManager.register(name: fullName, email: email, phone: phone)
        guard result.success, let uuid = result.uuid else {
            errorMessage = "Registration failed. Name may already exist or is empty."
            showError = true
            return
        }

        // Add channels
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedEmail.isEmpty {
            OneSignalService.shared.addEmail(trimmedEmail)
            DemoEventLogger.shared.logChannel(type: "Email Added", value: trimmedEmail)
        }

        let trimmedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedPhone.isEmpty {
            let e164 = formatPhoneToE164(trimmedPhone)
            OneSignalService.shared.addSms(e164)
            DemoEventLogger.shared.logChannel(type: "SMS Added", value: e164)
        }

        // Login with the new account
        OneSignalService.shared.login(uuid)
        DemoEventLogger.shared.logIdentity(action: "Login", detail: "externalId: \(uuid)")

        _ = authManager.login(username: fullName)
        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
    }

    private func formatPhoneToE164(_ phone: String) -> String {
        let digits = phone.filter { $0.isNumber }
        if phone.hasPrefix("+") { return "+\(digits)" }
        if digits.count == 10 { return "+1\(digits)" }
        return "+\(digits)"
    }
}

// MARK: - Custom Text Field Style

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white)
            .foregroundColor(.primaryText)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardBorder, lineWidth: 1)
            )
    }
}
