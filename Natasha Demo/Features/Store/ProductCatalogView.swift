import SwiftUI

struct ProductCatalogView: View {
    @EnvironmentObject var rewardsManager: RewardsManager
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    @State private var selectedProduct: Product?
    @State private var showPurchaseAlert = false
    @State private var showSuccessAlert = false

    private var giftCards: [Product] {
        Product.catalog.filter { $0.category == .giftCard }
    }

    private var foodAndDrinks: [Product] {
        Product.catalog.filter { $0.category == .food || $0.category == .drink }
    }

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Points Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Redeem Points")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primaryText)
                            HStack(spacing: 4) {
                                Text("\(rewardsManager.loyaltyPoints)")
                                    .fontWeight(.bold)
                                    .foregroundColor(.brandPurple)
                                Text("points available")
                                    .foregroundColor(.secondaryText)
                            }
                            .font(.subheadline)
                        }
                        Spacer()
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.tertiaryText)
                        }
                    }
                    .padding(.horizontal, 20)

                    // Gift Cards Section
                    sectionHeader("Gift Cards")
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(giftCards) { product in
                            ProductCard(product: product, canAfford: rewardsManager.loyaltyPoints >= product.points) {
                                selectedProduct = product
                                showPurchaseAlert = true
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Food & Drinks Section
                    sectionHeader("Food & Drinks")
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(foodAndDrinks) { product in
                            ProductCard(product: product, canAfford: rewardsManager.loyaltyPoints >= product.points) {
                                selectedProduct = product
                                showPurchaseAlert = true
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 20)
                }
                .padding(.top, 16)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            .alert("Redeem Reward", isPresented: $showPurchaseAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Redeem") { purchaseProduct() }
            } message: {
                if let product = selectedProduct {
                    Text("Spend \(product.points) points on \(product.title)?")
                }
            }
            .alert("Success!", isPresented: $showSuccessAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                if let product = selectedProduct {
                    Text("You've redeemed \(product.title)!")
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.primaryText)
            Spacer()
        }
        .padding(.horizontal, 20)
    }

    private func purchaseProduct() {
        guard let product = selectedProduct else { return }
        rewardsManager.deductPoints(product.points, for: authManager.currentUser)

        OneSignalService.shared.trackEvent(
            name: "club_rewards_redeemed",
            properties: ["product_title": product.title, "points_spent": product.points]
        )

        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
        showSuccessAlert = true
    }
}

// MARK: - Product Card

struct ProductCard: View {
    let product: Product
    let canAfford: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            if canAfford { onTap() }
        }) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.sectionBackground)
                        .frame(width: 60, height: 60)

                    Image(systemName: product.systemImageName)
                        .font(.title2)
                        .foregroundColor(canAfford ? .brandPurple : .tertiaryText)
                }

                VStack(spacing: 4) {
                    Text(product.title)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(canAfford ? .primaryText : .tertiaryText)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)

                    Text(product.description)
                        .font(.caption2)
                        .foregroundColor(.secondaryText)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }

                // Points badge
                Text("\(product.points) pts")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(canAfford ? .white : .tertiaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(canAfford ? Color.brandPurple : Color.sectionBackground)
                    .cornerRadius(20)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
            .overlay(
                // Lock overlay when can't afford
                Group {
                    if !canAfford {
                        ZStack {
                            Color.white.opacity(0.6)
                            Image(systemName: "lock.fill")
                                .font(.title3)
                                .foregroundColor(.tertiaryText)
                        }
                        .cornerRadius(12)
                    }
                }
            )
        }
        .disabled(!canAfford)
    }
}
