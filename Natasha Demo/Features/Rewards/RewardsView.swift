import SwiftUI

struct RewardsView: View {
    @EnvironmentObject var rewardsManager: RewardsManager

    private var expirationDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date())
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Rewards")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.primaryText)
                            HStack(spacing: 4) {
                                Text("\(rewardsManager.loyaltyPoints)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.brandPurple)
                                Text("points available")
                                    .font(.subheadline)
                                    .foregroundColor(.secondaryText)
                            }
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 20)

                    // Reward Cards
                    VStack(spacing: 12) {
                        RewardToggleCard(
                            icon: "dollarsign.circle.fill",
                            title: "$5 off $100+ purchase",
                            subtitle: "Expires \(expirationDate)",
                            isEnabled: Binding(
                                get: { rewardsManager.discountRewardEnabled },
                                set: { newValue in
                                    rewardsManager.updateRewardState(
                                        discountEnabled: newValue,
                                        coffeePointsEnabled: rewardsManager.coffeePointsRewardEnabled,
                                        iceTeaEnabled: rewardsManager.iceTeaRewardEnabled
                                    )
                                    NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
                                }
                            )
                        )

                        RewardToggleCard(
                            icon: "cup.and.saucer.fill",
                            title: "100 bonus coffee points",
                            subtitle: "Expires \(expirationDate)",
                            isEnabled: Binding(
                                get: { rewardsManager.coffeePointsRewardEnabled },
                                set: { newValue in
                                    rewardsManager.updateRewardState(
                                        discountEnabled: rewardsManager.discountRewardEnabled,
                                        coffeePointsEnabled: newValue,
                                        iceTeaEnabled: rewardsManager.iceTeaRewardEnabled
                                    )
                                    NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
                                }
                            )
                        )

                        if rewardsManager.iceTeaRewardAvailable {
                            RewardToggleCard(
                                icon: "drop.fill",
                                title: "Free Ice Tea",
                                subtitle: "Expires \(expirationDate)",
                                isEnabled: Binding(
                                    get: { rewardsManager.iceTeaRewardEnabled },
                                    set: { newValue in
                                        rewardsManager.updateRewardState(
                                            discountEnabled: rewardsManager.discountRewardEnabled,
                                            coffeePointsEnabled: rewardsManager.coffeePointsRewardEnabled,
                                            iceTeaEnabled: newValue
                                        )
                                        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
                                    }
                                )
                            )
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 20)
                }
                .padding(.top, 16)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
    }
}
