import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var rewardsManager: RewardsManager
    @State private var showProductCatalog = false
    @State private var showScratchcard = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Welcome back,")
                                .font(.subheadline)
                                .foregroundColor(.secondaryText)
                            Text(authManager.currentUser?.username ?? "Member")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primaryText)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 20)

                    // Loyalty Points Card
                    loyaltyPointsCard

                    // Spend Points Button
                    Button(action: { showProductCatalog = true }) {
                        HStack {
                            Image(systemName: "bag.fill")
                            Text("Spend your points")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.brandPurple)
                        .cornerRadius(12)
                        .shadow(color: .brandPurple.opacity(0.25), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal, 20)

                    // Scratchcard Game
                    scratchcardCard

                    // Pay at Pump
                    if !rewardsManager.isCardConnected {
                        payAtPumpCard
                    }

                    Spacer().frame(height: 20)
                }
                .padding(.top, 16)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $showProductCatalog) {
                ProductCatalogView()
                    .environmentObject(rewardsManager)
                    .environmentObject(authManager)
            }
            .sheet(isPresented: $showScratchcard) {
                ScratchcardView()
                    .environmentObject(rewardsManager)
                    .environmentObject(authManager)
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Loyalty Points Card

    private var loyaltyPointsCard: some View {
        VStack(spacing: 16) {
            Text("\(rewardsManager.loyaltyPoints)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(.brandPurple)

            Text("Loyalty Points")
                .font(.headline)
                .foregroundColor(.primaryText)

            VStack(spacing: 8) {
                HStack {
                    Text("Progress to Gold Tier")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                    Spacer()
                    Text("\(rewardsManager.loyaltyPoints) / 2,500")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }

                ProgressView(value: min(Double(rewardsManager.loyaltyPoints) / 2500.0, 1.0))
                    .tint(.brandPurple)
            }
        }
        .padding(24)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 20)
    }

    // MARK: - Scratchcard Card

    private var scratchcardCard: some View {
        Button(action: { showScratchcard = true }) {
            HStack(spacing: 16) {
                Image(systemName: "sparkles")
                    .font(.title)
                    .foregroundColor(.brandPurple)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Scratchcard")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    Text("Try your luck and win bonus points!")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.tertiaryText)
            }
            .padding(20)
            .background(Color.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Pay at Pump

    private var payAtPumpCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "fuelpump.fill")
                .font(.title)
                .foregroundColor(.brandPurple)

            Text("Pay at Pump")
                .font(.headline)
                .foregroundColor(.primaryText)

            Text("Connect a payment card to earn points at the pump")
                .font(.caption)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.sectionBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }
}
