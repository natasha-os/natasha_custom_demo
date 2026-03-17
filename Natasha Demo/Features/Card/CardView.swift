import SwiftUI

struct CardView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var rewardsManager: RewardsManager

    @State private var showFullBarcode = false
    @State private var isScanned = false
    @State private var showCardSelection = false

    private var memberID: String {
        BarcodeView.generateMemberID(from: authManager.currentUser?.username ?? "member")
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Membership Card
                    membershipCard

                    // Scan Button
                    scanButton

                    // Connect Card (if not connected)
                    if !rewardsManager.isCardConnected {
                        connectCardButton
                    } else {
                        connectedCardInfo
                    }

                    // Active Rewards
                    activeRewardsSection

                    Spacer().frame(height: 20)
                }
                .padding(.top, 16)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Card")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showFullBarcode) {
                FullScreenBarcodeView(memberID: memberID)
            }
            .fullScreenCover(isPresented: $showCardSelection) {
                CardSelectionView()
                    .environmentObject(rewardsManager)
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Membership Card

    private var membershipCard: some View {
        VStack(spacing: 0) {
            // Purple gradient header
            VStack(spacing: 12) {
                HStack {
                    Text("SIGNAL CLUB ONE")
                        .font(.caption)
                        .fontWeight(.bold)
                        .tracking(2)
                        .foregroundColor(.white.opacity(0.8))
                    Spacer()
                    Image(systemName: "star.fill")
                        .foregroundColor(.white.opacity(0.6))
                }

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(authManager.currentUser?.fullName ?? authManager.currentUser?.username ?? "Member")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        Text("Premium Member")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(rewardsManager.loyaltyPoints)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("points")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            .padding(24)
            .background(Color.featuredCardGradient)
            .clipShape(RoundedCorner(radius: 16, corners: [.topLeft, .topRight]))

            // White barcode section
            VStack(spacing: 8) {
                BarcodeView(memberID: memberID)
                Text(memberID)
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundColor(.secondaryText)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedCorner(radius: 16, corners: [.bottomLeft, .bottomRight]))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 20)
        .onTapGesture {
            showFullBarcode = true
        }
    }

    // MARK: - Scan Button

    private var scanButton: some View {
        Button(action: scanCard) {
            HStack {
                Image(systemName: isScanned ? "checkmark.circle.fill" : "barcode.viewfinder")
                Text(isScanned ? "Scanned!" : "Scan Card")
                    .fontWeight(.semibold)
            }
            .foregroundColor(isScanned ? .successGreen : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isScanned ? Color.successGreen.opacity(0.1) : Color.brandPurple)
            .cornerRadius(12)
            .shadow(color: isScanned ? .clear : .brandPurple.opacity(0.25), radius: 8, x: 0, y: 4)
        }
        .padding(.horizontal, 20)
        .disabled(isScanned)
    }

    private func scanCard() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        isScanned = true
        rewardsManager.deactivateAllRewards()
        OneSignalService.shared.trackEvent(name: "club_cart_scanned")
        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isScanned = false
        }
    }

    // MARK: - Connect Card

    private var connectCardButton: some View {
        Button(action: { showCardSelection = true }) {
            HStack {
                Image(systemName: "creditcard.fill")
                    .foregroundColor(.brandPurple)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Connect Payment Card")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primaryText)
                    Text("Link your card for faster checkout")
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

    private var connectedCardInfo: some View {
        HStack(spacing: 12) {
            Image(systemName: "creditcard.fill")
                .foregroundColor(rewardsManager.connectedCardType?.brandColor ?? .brandPurple)
            VStack(alignment: .leading, spacing: 2) {
                Text(rewardsManager.connectedCardType?.displayName ?? "Card")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)
                Text("Connected")
                    .font(.caption)
                    .foregroundColor(.successGreen)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.successGreen)
        }
        .padding(20)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }

    // MARK: - Active Rewards

    private var activeRewardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Active Rewards")
                .font(.headline)
                .foregroundColor(.primaryText)
                .padding(.horizontal, 20)

            RewardToggleCard(
                icon: "dollarsign.circle.fill",
                title: "$5 off $100+ purchase",
                subtitle: "Expires in 14 days",
                isEnabled: Binding(
                    get: { rewardsManager.discountRewardEnabled },
                    set: { newValue in
                        rewardsManager.updateRewardState(
                            discountEnabled: newValue,
                            coffeePointsEnabled: rewardsManager.coffeePointsRewardEnabled
                        )
                        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
                    }
                )
            )
            .padding(.horizontal, 20)

            RewardToggleCard(
                icon: "cup.and.saucer.fill",
                title: "100 bonus coffee points",
                subtitle: "Expires in 14 days",
                isEnabled: Binding(
                    get: { rewardsManager.coffeePointsRewardEnabled },
                    set: { newValue in
                        rewardsManager.updateRewardState(
                            discountEnabled: rewardsManager.discountRewardEnabled,
                            coffeePointsEnabled: newValue
                        )
                        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
                    }
                )
            )
            .padding(.horizontal, 20)
        }
    }
}
