import SwiftUI

struct ContentView: View {
    @StateObject private var authManager = AuthManager()
    @StateObject private var rewardsManager = RewardsManager()
    @State private var showConfetti = false
    @State private var confettiPoints = 0

    // Observer tokens
    @State private var clubPointsObserver: NSObjectProtocol?
    @State private var confettiObserver: NSObjectProtocol?
    @State private var syncTagsObserver: NSObjectProtocol?
    @State private var addProductObserver: NSObjectProtocol?

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            if authManager.isLoggedIn {
                MainTabView()
                    .environmentObject(authManager)
                    .environmentObject(rewardsManager)
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                AnonymousView()
                    .environmentObject(authManager)
                    .environmentObject(rewardsManager)
                    .transition(.opacity.combined(with: .move(edge: .leading)))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authManager.isLoggedIn)
        .presenterMode()
        .confettiCelebration(isShowing: $showConfetti, pointsAwarded: confettiPoints)
        .onChange(of: authManager.isLoggedIn) { isLoggedIn in
            if isLoggedIn {
                rewardsManager.loadPoints(for: authManager.currentUser)
                syncOneSignalTags()
            }
        }
        .onAppear {
            setupObservers()
        }
        .onDisappear {
            removeObservers()
        }
    }

    // MARK: - Tag Sync

    private func syncOneSignalTags() {
        let tags = rewardsManager.buildTagDictionary(for: authManager.currentUser)
        OneSignalService.shared.updateTags(tags)
        DemoEventLogger.shared.logTagSummary(tags: tags)
    }

    // MARK: - Observers

    private func setupObservers() {
        clubPointsObserver = NotificationCenter.default.addObserver(
            forName: .addClubPointsFromInApp,
            object: nil, queue: .main
        ) { notification in
            if let points = notification.userInfo?["points"] as? Int {
                rewardsManager.addPoints(points, for: authManager.currentUser)
                confettiPoints = points
                showConfetti = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    showConfetti = false
                }
                syncOneSignalTags()
            }
        }

        confettiObserver = NotificationCenter.default.addObserver(
            forName: .showConfettiCelebration,
            object: nil, queue: .main
        ) { notification in
            if let points = notification.userInfo?["points"] as? Int {
                confettiPoints = points
            }
            showConfetti = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                showConfetti = false
            }
        }

        syncTagsObserver = NotificationCenter.default.addObserver(
            forName: .syncOneSignalTags,
            object: nil, queue: .main
        ) { _ in
            syncOneSignalTags()
        }

        addProductObserver = NotificationCenter.default.addObserver(
            forName: .addProductFromInApp,
            object: nil, queue: .main
        ) { notification in
            if let product = notification.userInfo?["product"] as? String,
               product.lowercased() == "icetea" {
                rewardsManager.addIceTeaReward()
                syncOneSignalTags()
            }
        }
    }

    private func removeObservers() {
        [clubPointsObserver, confettiObserver, syncTagsObserver, addProductObserver]
            .compactMap { $0 }
            .forEach { NotificationCenter.default.removeObserver($0) }
    }
}
