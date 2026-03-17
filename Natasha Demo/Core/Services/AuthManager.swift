import Foundation
import Combine
import SwiftUI

final class AuthManager: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: User?

    private let persistence = PersistenceService.shared
    private let oneSignal = OneSignalService.shared

    // MARK: - Login

    func login(username: String) -> Bool {
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        // Demo/Test user
        if trimmed.lowercased() == "demo" || trimmed.lowercased() == "test" {
            let user = User(
                id: trimmed,
                username: trimmed,
                memberSince: Date(),
                fullName: trimmed,
                email: nil,
                phone: nil,
                userUUID: nil
            )
            currentUser = user
            isLoggedIn = true

            persistence.set(trimmed, for: .username)
            persistence.set(trimmed, for: .userFullName)

            DemoEventLogger.shared.logIdentity(action: "Login (Demo)", detail: "username: \(trimmed)")
            return true
        }

        // Registered user lookup
        let accounts = persistence.registeredAccounts()
        for (uuid, info) in accounts {
            if info["name"]?.lowercased() == trimmed.lowercased() {
                let user = User(
                    id: uuid,
                    username: info["name"] ?? trimmed,
                    memberSince: Date(),
                    fullName: info["name"],
                    email: info["email"],
                    phone: info["phone"],
                    userUUID: uuid
                )
                currentUser = user
                isLoggedIn = true

                persistence.set(user.username, for: .username)
                persistence.set(user.fullName, for: .userFullName)
                persistence.set(user.email, for: .userEmail)
                persistence.set(user.phone, for: .userPhone)
                persistence.set(uuid, for: .userUUID)

                oneSignal.login(uuid)
                DemoEventLogger.shared.logIdentity(action: "Login", detail: "externalId: \(uuid)")
                return true
            }
        }

        return false
    }

    // MARK: - Register

    func register(name: String, email: String, phone: String) -> (success: Bool, uuid: String?) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return (false, nil) }

        // Check for duplicate
        let accounts = persistence.registeredAccounts()
        for (_, info) in accounts {
            if info["name"]?.lowercased() == trimmedName.lowercased() {
                return (false, nil)
            }
        }

        // Generate 8-char alphanumeric UUID
        let chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let uuid = String((0..<8).map { _ in chars.randomElement()! })

        // Store account
        var updatedAccounts = accounts
        updatedAccounts[uuid] = [
            "name": trimmedName,
            "email": email.trimmingCharacters(in: .whitespacesAndNewlines),
            "phone": phone.trimmingCharacters(in: .whitespacesAndNewlines)
        ]
        persistence.setRegisteredAccounts(updatedAccounts)
        persistence.setLoyaltyPoints(0, for: uuid)

        DemoEventLogger.shared.logIdentity(action: "Register", detail: "uuid: \(uuid), name: \(trimmedName)")
        return (true, uuid)
    }

    // MARK: - Logout

    func logout() {
        oneSignal.logout()
        oneSignal.resetTagCache()
        DemoEventLogger.shared.logIdentity(action: "Logout", detail: currentUser?.username ?? "unknown")

        currentUser = nil
        isLoggedIn = false
        persistence.clearSession()
    }

    // MARK: - Delete Account

    func deleteAccount() -> Bool {
        guard let user = currentUser, user.isRegistered, let uuid = user.userUUID else {
            return false
        }

        // Remove email channel
        if let email = user.email, !email.isEmpty {
            oneSignal.removeEmail(email)
            DemoEventLogger.shared.logChannel(type: "Remove Email", value: email)
        }

        // Remove SMS channel
        if let phone = user.phone, !phone.isEmpty {
            oneSignal.removeSms(phone)
            DemoEventLogger.shared.logChannel(type: "Remove SMS", value: phone)
        }

        // Logout from OneSignal after brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.oneSignal.logout()
        }

        // Remove from registered accounts
        var accounts = persistence.registeredAccounts()
        accounts.removeValue(forKey: uuid)
        persistence.setRegisteredAccounts(accounts)
        persistence.removeLoyaltyPoints(for: uuid)

        DemoEventLogger.shared.logIdentity(action: "Delete Account", detail: "uuid: \(uuid)")

        currentUser = nil
        isLoggedIn = false
        persistence.clearSession()

        return true
    }

    // MARK: - Update Profile

    func updateUserProfile(email: String?, phone: String?) -> Bool {
        guard let user = currentUser, user.isRegistered, let uuid = user.userUUID else {
            return false
        }

        var accounts = persistence.registeredAccounts()
        var info = accounts[uuid] ?? [:]

        if let email = email {
            info["email"] = email
            persistence.set(email, for: .userEmail)
        }
        if let phone = phone {
            info["phone"] = phone
            persistence.set(phone, for: .userPhone)
        }

        accounts[uuid] = info
        persistence.setRegisteredAccounts(accounts)

        // Update current user
        currentUser = User(
            id: uuid,
            username: user.username,
            memberSince: user.memberSince,
            fullName: user.fullName,
            email: email ?? user.email,
            phone: phone ?? user.phone,
            userUUID: uuid
        )

        return true
    }
}
